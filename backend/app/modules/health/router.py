from datetime import date, datetime, timezone
from decimal import Decimal
from typing import Annotated, Literal
from uuid import UUID, uuid4

from fastapi import APIRouter, Depends, HTTPException
from pydantic import Field, StringConstraints
from sqlalchemy.exc import IntegrityError

from app.core.database import get_db
from app.core.schemas import CoreApiSchema, api_success
from app.modules.health.models import Allergy, ChronicCondition, LabResult, Vaccination
from app.modules.identity.firebase_auth import authenticated_user
from app.modules.identity.router import self_profile

router = APIRouter(prefix='/health', tags=['Personal health records'])
Label = Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=160)]
ShortText = Annotated[str, StringConstraints(strip_whitespace=True, max_length=200)]
Notes = Annotated[str, StringConstraints(strip_whitespace=True, max_length=4000)]


class ProfileInput(CoreApiSchema):
    height_cm: Decimal | None = Field(default=None, gt=0, le=300, decimal_places=2)
    weight_kg: Decimal | None = Field(default=None, gt=0, le=700, decimal_places=2)
    blood_type: Literal['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-', 'unknown'] | None = None
    allergies: list[Label] = Field(default_factory=list, max_length=40)
    conditions: list[Label] = Field(default_factory=list, max_length=40)


class VaccineInput(CoreApiSchema):
    id: UUID = Field(default_factory=uuid4)
    name: Label
    date: date
    dose: Label
    location: ShortText | None = None
    batch: ShortText | None = None
    doctor: ShortText | None = None
    reactions: Notes | None = None
    is_scheduled: bool


class LabInput(CoreApiSchema):
    id: UUID = Field(default_factory=uuid4)
    title: Label
    date: date
    summary: Notes = ''
    status: Literal['normal', 'abnormal', 'unspecified'] = 'unspecified'
    doctor_name: ShortText | None = None
    lab_center: ShortText | None = None


def active_entries(db, model, profile_id):
    return db.query(model).filter_by(profile_id=profile_id, deleted_at=None)


def profile_data(db, profile):
    allergies = active_entries(db, Allergy, profile.id).order_by(Allergy.substance, Allergy.id).all()
    conditions = active_entries(db, ChronicCondition, profile.id).order_by(ChronicCondition.condition_name, ChronicCondition.id).all()
    return {
        'id': profile.id, 'userId': profile.owner_user_id, 'updatedAt': profile.updated_at,
        'heightCm': float(profile.height_cm) if profile.height_cm is not None else None,
        'weightKg': float(profile.weight_kg) if profile.weight_kg is not None else None,
        'bloodType': profile.blood_type,
        'allergies': [row.substance for row in allergies],
        'conditions': [row.condition_name for row in conditions],
    }


def replace_names(db, model, column, profile_id, names, now):
    incoming = {name.casefold(): name for name in reversed(names)}
    retained = set()
    for entry in active_entries(db, model, profile_id).order_by(model.id).all():
        key = getattr(entry, column).casefold()
        if key in incoming:
            # Retain the existing row and its clinical metadata.
            setattr(entry, column, incoming[key])
            retained.add(key)
        else:
            entry.deleted_at = now
    db.add_all(model(profile_id=profile_id, **{column: label}) for key, label in incoming.items() if key not in retained)


@router.get('/profile')
def get_profile(user=Depends(authenticated_user), db=Depends(get_db)):
    data = profile_data(db, self_profile(db, user))
    db.commit()
    return api_success(data)


@router.patch('/profile')
def update_profile(body: ProfileInput, user=Depends(authenticated_user), db=Depends(get_db)):
    profile = self_profile(db, user, lock=True)
    now = datetime.now(timezone.utc)
    scalar_fields = body.model_dump(exclude_unset=True, exclude={'allergies', 'conditions'})
    for key, value in scalar_fields.items():
        setattr(profile, key, value)
    if 'allergies' in body.model_fields_set:
        replace_names(db, Allergy, 'substance', profile.id, body.allergies, now)
    if 'conditions' in body.model_fields_set:
        replace_names(db, ChronicCondition, 'condition_name', profile.id, body.conditions, now)
    profile.updated_at = now
    db.flush()
    data = profile_data(db, profile)
    db.commit()
    return api_success(data)


def vaccine_data(row):
    return {'id': row.id, 'name': row.name, 'date': row.vaccination_date, 'dose': row.dose,
            'location': row.location, 'batch': row.batch, 'doctor': row.doctor,
            'reactions': row.reactions, 'isScheduled': row.is_scheduled}


def lab_data(row):
    return {'id': row.id, 'title': row.title, 'date': row.test_date, 'summary': row.summary,
            'status': row.status, 'doctorName': row.doctor_name, 'labCenter': row.lab_center}


def create_record(db, model, profile_id, values, serialize):
    existing = active_entries(db, model, profile_id).filter_by(id=values['id']).first()
    if existing:
        if any(getattr(existing, field) != value for field, value in values.items()):
            raise HTTPException(409, 'Mã hồ sơ đã được sử dụng.')
        return api_success(serialize(existing))
    row = model(profile_id=profile_id, **values)
    try:
        with db.begin_nested():
            db.add(row)
            db.flush()
    except IntegrityError:
        row = active_entries(db, model, profile_id).filter_by(id=values['id']).first()
        if row is None or any(getattr(row, field) != value for field, value in values.items()):
            raise HTTPException(409, 'Mã hồ sơ đã được sử dụng.') from None
    data = serialize(row)
    db.commit()
    return api_success(data)


def delete_record(db, model, profile_id, record_id):
    row = db.query(model).filter_by(profile_id=profile_id, id=str(record_id)).first()
    if row is None:
        raise HTTPException(404, 'Không tìm thấy hồ sơ.')
    if row.deleted_at is None:
        row.deleted_at = datetime.now(timezone.utc)
        db.commit()
    return api_success()


@router.get('/vaccinations')
def get_vaccines(user=Depends(authenticated_user), db=Depends(get_db)):
    rows = active_entries(db, Vaccination, self_profile(db, user).id).order_by(Vaccination.vaccination_date.desc(), Vaccination.id).all()
    data = [vaccine_data(row) for row in rows]
    db.commit()
    return api_success(data)


@router.post('/vaccinations', status_code=201)
def add_vaccine(body: VaccineInput, user=Depends(authenticated_user), db=Depends(get_db)):
    values = body.model_dump(exclude={'id', 'date'})
    return create_record(db, Vaccination, self_profile(db, user).id,
                         dict(values, id=str(body.id), vaccination_date=body.date), vaccine_data)


@router.delete('/vaccinations/{record_id}')
def delete_vaccine(record_id: UUID, user=Depends(authenticated_user), db=Depends(get_db)):
    return delete_record(db, Vaccination, self_profile(db, user).id, record_id)


@router.get('/lab-results')
def get_labs(user=Depends(authenticated_user), db=Depends(get_db)):
    rows = active_entries(db, LabResult, self_profile(db, user).id).order_by(LabResult.test_date.desc(), LabResult.id).all()
    data = [lab_data(row) for row in rows]
    db.commit()
    return api_success(data)


@router.post('/lab-results', status_code=201)
def add_lab(body: LabInput, user=Depends(authenticated_user), db=Depends(get_db)):
    values = body.model_dump(exclude={'id', 'date'})
    return create_record(db, LabResult, self_profile(db, user).id,
                         dict(values, id=str(body.id), test_date=body.date), lab_data)


@router.delete('/lab-results/{record_id}')
def delete_lab(record_id: UUID, user=Depends(authenticated_user), db=Depends(get_db)):
    return delete_record(db, LabResult, self_profile(db, user).id, record_id)
