import base64
import io
import json
from types import SimpleNamespace

import httpx
from fastapi.testclient import TestClient
from PIL import Image

from app.main import app
from app.modules.auth.dependencies import get_current_user
from app.modules.chatbot import prescription_ocr as ocr


def test_prescription_ocr_requires_image_and_auth_preserves_missing_fields(monkeypatch):
    calls = []

    async def gemini(parts, system, **kwargs):
        calls.append(parts)
        assert kwargs['schema'] == ocr.output_schema()
        assert '$defs' not in kwargs['schema']
        assert kwargs['schema']['properties']['medications']['items']['type'] == 'object'
        return {'content': {'parts': [{'text': json.dumps({
            'doctor_name': 'Dr. F. Gomez', 'prescribed_on': '2024-12-16',
            'medications': [{'name': 'Ibuprofen', 'strength': '5mg',
                             'directions': 'Take twice daily'}],
        })}]}}

    monkeypatch.setattr(ocr, '_gemini', gemini)
    buffer = io.BytesIO()
    Image.new('RGB', (2, 2)).save(buffer, format='PNG')
    payload = {'image_data': base64.b64encode(buffer.getvalue()).decode(), 'image_mime_type': 'image/png'}
    try:
        with TestClient(app) as client:
            assert client.post('/api/v1/assistant/prescription-ocr', json=payload).status_code == 401
            app.dependency_overrides[get_current_user] = lambda: SimpleNamespace(id='patient-ocr')
            assert client.post('/api/v1/assistant/prescription-ocr', json={**payload, 'image_data': 'invalid'}).status_code == 400
            assert not calls
            result = client.post('/api/v1/assistant/prescription-ocr', json=payload)
            assert result.status_code == 200
            data = result.json()
            assert data['doctor_name'] == 'Dr. F. Gomez' and data['prescribed_on'] == '2024-12-16'
            assert data['diagnosis'] is None and data['prescription_name'] is None
            medicine = data['medications'][0]
            assert medicine['strength'] == '5mg' and medicine['quantity'] is None and medicine['unit'] is None
            assert medicine['directions'] == 'Take twice daily'

            async def unavailable(*args, **kwargs):
                response = httpx.Response(429, request=httpx.Request('POST', 'https://example.test'))
                raise httpx.HTTPStatusError('secret upstream error', request=response.request, response=response)

            monkeypatch.setattr(ocr, '_gemini', unavailable)
            failure = client.post('/api/v1/assistant/prescription-ocr', json=payload)
            assert failure.status_code == 503 and 'secret' not in failure.text
    finally:
        app.dependency_overrides.clear()
