from pydantic import BaseModel


class PrescriptionItem(BaseModel):
    drug_name: str
    dosage: str | None = None
    frequency: str | None = None
    duration: str | None = None
    diagnosis: str | None = None
    refill_date: str | None = None
    notes: str | None = None


class ChatRequest(BaseModel):
    message: str
    prescription_context: list[PrescriptionItem] | None = None
    revoke_prescription_access: bool = False
    image_data: str | None = None
    image_mime_type: str | None = None


class ChatResponse(BaseModel):
    reply: str
    matched_drug: str | None = None
    intent: str
    prescription_mode: bool
