import re
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field, field_validator


class LoginInput(BaseModel):
    model_config = ConfigDict(extra="forbid")
    email: str = Field(min_length=3, max_length=255)
    password: str = Field(min_length=1, max_length=1024, repr=False)
    platform: Literal["web", "android", "ios"] = "web"

    @field_validator("email")
    @classmethod
    def normalize_email(cls, value):
        value = value.strip().lower()
        if not re.fullmatch(r"[^\s@]+@[^\s@]+\.[^\s@]+", value):
            raise ValueError("Email không hợp lệ.")
        return value


class RegisterInput(LoginInput):
    display_name: str = Field(min_length=1, max_length=255)
    password: str = Field(min_length=8, max_length=1024, repr=False)
    role: Literal["patient", "doctor"] = "patient"

    @field_validator("display_name")
    @classmethod
    def clean_name(cls, value):
        value = value.strip()
        if not value:
            raise ValueError("Tên hiển thị không được để trống.")
        return value


class RefreshInput(BaseModel):
    model_config = ConfigDict(extra="forbid")
    refresh_token: str = Field(min_length=32, max_length=512, repr=False)
