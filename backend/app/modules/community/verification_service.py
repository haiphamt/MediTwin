from io import BytesIO
import uuid
import warnings

from fastapi import HTTPException
from PIL import Image, UnidentifiedImageError

from app.modules.community.admin_service import evidence_directory
from app.modules.community.models import DoctorVerification, VerificationEvidence
from app.modules.community.service import timestamp


def require_applicant(svc):
    if svc.actor.role != "doctor":
        raise HTTPException(403, "Chỉ tài khoản bác sĩ được gửi hồ sơ xác minh.")


def own_verification(svc):
    require_applicant(svc)
    record = svc.db.query(DoctorVerification).filter_by(doctor_user_id=svc.user_id).first()
    if not record:
        return None
    return {"id": str(record.id), "doctor_user_id": str(record.doctor_user_id), "license_number": record.license_number,
            "hospital_name": record.hospital_name, "specialty": record.specialty, "status": record.status,
            "verified_at": timestamp(record.verified_at), "reject_reason": record.reject_reason,
            "evidence_id": record.evidence_id}


def store_evidence(svc, content, mime_type):
    require_applicant(svc)
    if not content or len(content) > 5 * 1024 * 1024:
        raise HTTPException(413, "Ảnh chứng chỉ phải có dung lượng tối đa 5 MB.")
    try:
        with warnings.catch_warnings():
            warnings.simplefilter("error", Image.DecompressionBombWarning)
            with Image.open(BytesIO(content)) as image:
                actual_mime = {"PNG": "image/png", "JPEG": "image/jpeg"}.get(image.format)
                if actual_mime != mime_type or image.width * image.height > 20_000_000:
                    raise ValueError("Invalid image")
                image.verify()
    except (UnidentifiedImageError, OSError, ValueError, Image.DecompressionBombError, Image.DecompressionBombWarning):
        raise HTTPException(422, "Vui lòng chọn ảnh PNG hoặc JPEG hợp lệ, tối đa 20 triệu điểm ảnh.")
    directory = evidence_directory()
    directory.mkdir(parents=True, exist_ok=True)
    key = uuid.uuid4().hex + (".png" if mime_type == "image/png" else ".jpg")
    path = directory / key
    path.write_bytes(content)
    record = VerificationEvidence(user_id=svc.user_id, storage_key=key, mime_type=mime_type, size=len(content))
    svc.db.add(record)
    try:
        svc.db.flush()
    except Exception:
        path.unlink(missing_ok=True)
        raise
    return {"id": str(record.id), "mime_type": mime_type, "size": len(content)}


def submit_verification(svc, data):
    require_applicant(svc)
    record = svc.db.query(DoctorVerification).filter_by(doctor_user_id=svc.user_id).with_for_update().first()
    if record and record.status in ("verified", "suspended"):
        raise HTTPException(409, "Hồ sơ hiện không thể gửi lại. Vui lòng liên hệ quản trị viên.")
    evidence = svc.db.get(VerificationEvidence, str(data.evidence_id))
    if not evidence or evidence.user_id != svc.user_id:
        raise HTTPException(403, "Ảnh chứng chỉ không thuộc tài khoản của bạn.")
    record = record or DoctorVerification(doctor_user_id=svc.user_id)
    for key in ("license_number", "hospital_name", "specialty"):
        setattr(record, key, getattr(data, key))
    record.evidence_id = str(data.evidence_id)
    record.status, record.verified_at, record.reject_reason = "pending", None, None
    svc.db.add(record)
    svc.db.flush()
    return own_verification(svc)
