from __future__ import annotations

from datetime import datetime, timezone
from typing import Any, Dict, Generic, List, Optional, TypeVar
from pydantic import BaseModel, ConfigDict
from pydantic.alias_generators import to_camel

T = TypeVar("T")


class CoreApiSchema(BaseModel):
    """Base Pydantic schema with camelCase alias generation and name population."""
    model_config = ConfigDict(
        alias_generator=to_camel,
        populate_by_name=True,
        from_attributes=True,
    )


class ApiMeta(CoreApiSchema):
    timestamp: str
    cursor: Optional[int] = None
    has_more: Optional[bool] = None


class ApiErrorDetail(CoreApiSchema):
    field: Optional[str] = None
    message: str


class ApiError(CoreApiSchema):
    code: str
    message: str
    details: List[ApiErrorDetail] = []


class ApiResponse(CoreApiSchema, Generic[T]):
    """Chuẩn JSON Response Envelope của MediTwin."""
    success: bool = True
    data: Optional[T] = None
    meta: Optional[Dict[str, Any]] = None
    error: Optional[ApiError] = None


def api_success(data: Any = None, meta: Optional[Dict[str, Any]] = None) -> Dict[str, Any]:
    """Helper bọc response envelope thành công."""
    current_meta = meta or {}
    if "timestamp" not in current_meta:
        current_meta["timestamp"] = datetime.now(timezone.utc).isoformat()

    return {
        "success": True,
        "data": data,
        "meta": current_meta,
    }


def api_error(code: str, message: str, details: Optional[List[Any]] = None) -> Dict[str, Any]:
    """Helper bọc response envelope báo lỗi."""
    return {
        "success": False,
        "error": {
            "code": code,
            "message": message,
            "details": details or [],
        },
    }
