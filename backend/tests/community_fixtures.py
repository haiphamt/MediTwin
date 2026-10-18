"""Isolated integration-test fixtures. Never imported or seeded by the application."""
from datetime import date

from app.modules.community.models import (ConsultationMessage, Conversation,
    DoctorVerification, ForumComment, ForumLike, ForumPost, ForumReport, ForumTopic, VerificationEvidence, now)
from app.modules.health.models import Profile
from app.modules.identity.models import User
from app.modules.medication.models import Prescription, PrescriptionItem


PATIENT_ID = "10000000-0000-0000-0000-000000000001"
DOCTOR_ID = "10000000-0000-0000-0000-000000000002"
SECOND_PATIENT_ID = "10000000-0000-0000-0000-000000000003"
PROFILE_ID = "30000000-0000-0000-0000-000000000001"
PRESCRIPTION_ID = "40000000-0000-0000-0000-000000000001"
POST_ID = "72000000-0000-0000-0000-000000000001"
TOPICS = [
    ("Sức khỏe tổng quát", "Cùng trao đổi kiến thức chăm sóc sức khỏe hằng ngày.", "health"),
    ("Tim mạch & Huyết áp", "Theo dõi huyết áp và chăm sóc sức khỏe tim mạch.", "heart"),
    ("Đái tháo đường", "Dinh dưỡng, vận động và quản lý đường huyết.", "diabetes"),
    ("Dùng thuốc an toàn", "Hỏi đáp về cách dùng và bảo quản thuốc.", "medication"),
    ("Dinh dưỡng & Vận động", "Chia sẻ lối sống lành mạnh cho cả gia đình.", "nutrition"),
]
COMMUNITY_TABLES = [VerificationEvidence, DoctorVerification, ForumTopic, ForumPost, ForumComment, ForumLike, ForumReport, Conversation, ConsultationMessage]


def seed(db):
    for user_id, name, role, email in [
        (PATIENT_ID, "Bệnh nhân Demo", "patient", "patient.demo@meditwin.local"),
        (DOCTOR_ID, "BS. Trần Minh Tâm", "doctor", "doctor.demo@meditwin.local"),
        (SECOND_PATIENT_ID, "Nguyễn Minh Anh", "patient", "patient.second@meditwin.local"),
    ]:
        user = db.get(User, user_id)
        if user and (user.role != role or user.email != email):
            raise RuntimeError("Demo ID already belongs to another identity; setup did not overwrite it.")
        if not user:
            db.add(User(id=user_id, display_name=name, role=role, email=email, status="active"))
    db.flush()
    if not db.query(DoctorVerification).filter_by(doctor_user_id=DOCTOR_ID).first():
        db.add(DoctorVerification(doctor_user_id=DOCTOR_ID, license_number="DEMO-ONLY-001", hospital_name="Phòng khám Demo", specialty="Nội tổng quát", status="verified", verified_at=now()))
    for i, (name, description, icon) in enumerate(TOPICS, 1):
        topic_id = f"71000000-0000-0000-0000-{i:012d}"
        if not db.get(ForumTopic, topic_id):
            db.add(ForumTopic(id=topic_id, name=name, description=description, icon=icon, sort_order=i - 1))
    if not db.get(Profile, PROFILE_ID):
        db.add(Profile(id=PROFILE_ID, owner_user_id=PATIENT_ID, display_name="Bệnh nhân Demo", profile_type="self"))
    db.flush()
    if not db.get(Prescription, PRESCRIPTION_ID):
        db.add(Prescription(id=PRESCRIPTION_ID, profile_id=PROFILE_ID, status="draft", diagnosis="Đơn thuốc minh họa", prescriber_name="Bác sĩ Demo", prescribed_on=date.today()))
    if not db.get(ForumPost, POST_ID):
        db.add(ForumPost(id=POST_ID, topic_id="71000000-0000-0000-0000-000000000001", author_user_id=PATIENT_ID,
            title="Tôi nên chuẩn bị gì trước buổi tư vấn với bác sĩ?", content="Tôi muốn trao đổi rõ hơn về đơn thuốc hiện tại. Mọi người thường chuẩn bị những thông tin gì trước buổi tư vấn?"))
    db.flush()
    comment_id = "73000000-0000-0000-0000-000000000001"
    if not db.get(ForumComment, comment_id):
        db.add(ForumComment(id=comment_id, post_id=POST_ID, author_user_id=DOCTOR_ID,
            content="Bạn có thể chuẩn bị danh sách câu hỏi và đơn thuốc đang dùng để trao đổi với bác sĩ điều trị. Khi nhắn tin, chỉ chia sẻ thẻ đơn thuốc mà bạn muốn bác sĩ xem."))
    db.commit()
