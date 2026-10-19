from typing import Annotated, Literal
from datetime import datetime
from uuid import UUID

from pydantic import BaseModel, ConfigDict, Field, StringConstraints, model_validator


ShortText = Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=200)]
BodyText = Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=10000)]


class Input(BaseModel):
    model_config = ConfigDict(extra="forbid")


class PostCreate(Input):
    topic_id: UUID
    title: ShortText
    content: BodyText


class CommentCreate(Input):
    content: BodyText
    parent_comment_id: UUID | None = None


class ReportCreate(Input):
    reason: Annotated[str, StringConstraints(strip_whitespace=True, min_length=3, max_length=1000)]


class ConversationCreate(Input):
    recipient_user_id: UUID
    initial_message: BodyText | None = None


class ConversationRespond(Input):
    accept: bool


class MessageCreate(Input):
    content: Annotated[str, StringConstraints(strip_whitespace=True, max_length=10000)] = ""
    attachment_type: Literal["prescription_card"] | None = None
    attachment_id: UUID | None = None

    @model_validator(mode="after")
    def validate_message(self):
        if not self.content and not self.attachment_id:
            raise ValueError("Tin nhắn không được để trống.")
        if bool(self.attachment_type) != bool(self.attachment_id):
            raise ValueError("Cần cung cấp đầy đủ loại và mã thẻ đính kèm.")
        return self


class PostUpdate(Input):
    title: ShortText | None = None
    content: BodyText | None = None
    topic_id: UUID | None = None


class CommentUpdate(Input):
    content: BodyText


class TopicCreate(Input):
    name: Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=100)]
    description: Annotated[str, StringConstraints(strip_whitespace=True, max_length=2000)] = ""
    icon: Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=40)] = "forum"
    sort_order: int = Field(0, ge=0, le=10000)


class TopicUpdate(Input):
    name: Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=100)] | None = None
    description: Annotated[str, StringConstraints(strip_whitespace=True, max_length=2000)] | None = None
    icon: Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=40)] | None = None
    sort_order: int | None = Field(None, ge=0, le=10000)
    is_active: bool | None = None


class ReportResolve(Input):
    action: Literal["hide", "dismiss"]
    note: Annotated[str, StringConstraints(strip_whitespace=True, min_length=3, max_length=1000)]
    expected_target_updated_at: datetime


class DoctorApplication(Input):
    license_number: Annotated[str, StringConstraints(strip_whitespace=True, min_length=3, max_length=100)]
    hospital_name: ShortText
    specialty: ShortText
    evidence_id: UUID


class DoctorReview(Input):
    action: Literal["approve", "reject", "suspend"]
    reason: Annotated[str, StringConstraints(strip_whitespace=True, max_length=1000)] = ""
    expected_evidence_id: UUID | None = None
    expected_updated_at: datetime | None = None
