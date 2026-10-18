from typing import Literal

from pydantic import BaseModel, Field


class PrescriptionItem(BaseModel):
    drug_name: str
    dosage: str | None = None
    frequency: str | None = None
    duration: str | None = None
    diagnosis: str | None = None
    refill_date: str | None = None
    notes: str | None = None


class ChatRequest(BaseModel):
    message: str = Field(default="", max_length=8000)
    prescription_context: list[PrescriptionItem] | None = Field(default=None, max_length=50)
    revoke_prescription_access: bool = False
    image_data: str | None = Field(default=None, max_length=14_000_000)
    image_mime_type: str | None = None
    language: Literal["vi", "en"] = "vi"
    # Same convention as the cabinet API: client passes the current user's id.
    user_id: str | None = Field(default=None, max_length=64)


class ChatSource(BaseModel):
    id: int
    kind: Literal["database", "web", "prescription"]
    title: str
    url: str | None = None
    excerpt: str = ""
    page: int | None = None
    section: str | None = None
    release_id: str | None = None


class DrugChoice(BaseModel):
    name: str
    strength: str | None = None
    dosage_form: str | None = None
    registration_number: str | None = None


class ChatResponse(BaseModel):
    reply: str
    matched_drug: str | None = None
    intent: str
    prescription_mode: bool
    sources: list[ChatSource] = Field(default_factory=list)
    retrieval_status: Literal[
        "answered", "partial", "insufficient_evidence", "needs_confirmation", "unavailable"
    ] = "insufficient_evidence"
    database_status: Literal["ready", "unavailable", "no_published_release", "no_match"] = "unavailable"
    drug_choices: list[DrugChoice] = Field(default_factory=list)
    search_suggestions_html: str | None = None
    image_reading: str | None = None
