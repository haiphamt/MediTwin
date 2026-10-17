from fastapi.exception_handlers import http_exception_handler, request_validation_exception_handler
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from starlette.exceptions import HTTPException

from app.core.schemas import api_error


def install_community_errors(app):
    def applies(request):
        return any(part in request.url.path for part in ("/auth/", "/forum/", "/community/", "/chat/", "/admin/"))

    @app.exception_handler(HTTPException)
    async def http_error(request, exc):
        if not applies(request):
            return await http_exception_handler(request, exc)
        message = exc.detail if isinstance(exc.detail, str) else "Không thể hoàn tất thao tác. Vui lòng thử lại."
        return JSONResponse(api_error(str(exc.status_code), message), status_code=exc.status_code, headers=exc.headers)

    @app.exception_handler(RequestValidationError)
    async def validation_error(request, exc):
        if not applies(request):
            return await request_validation_exception_handler(request, exc)
        # Do not echo submitted passwords, evidence or personal content into errors.
        details = [{"field": ".".join(map(str, error["loc"])), "message": error["msg"]} for error in exc.errors()]
        return JSONResponse(api_error("INVALID_INPUT", "Thông tin chưa hợp lệ. Vui lòng kiểm tra các trường đã nhập.", details), status_code=422)
