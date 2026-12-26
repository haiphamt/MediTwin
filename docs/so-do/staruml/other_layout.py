# Bố cục đặt tay cho các sơ đồ: kiến trúc, triển khai, lớp, trạng thái, mô hình quan hệ.
# Nội dung khớp mã nguồn MediTwin; ERD ký hiệu Chen nằm ở docs/so-do/05_du_lieu.puml.

def box(i, kind, name, x, y, w, h):
    return {"id": i, "kind": kind, "name": name, "x": x, "y": y, "w": w, "h": h}

def ln(kind, a, b, label="", m1="", m2="", style=1):
    return {"kind": kind, "from": a, "to": b, "label": label, "m1": m1, "m2": m2, "style": style}

# ---------------------------------------------------------------- kiến trúc, triển khai
def architecture():
    n = [
        box("pk_cli", "package", "Ứng dụng khách (Flutter)", 30, 40, 260, 420),
        box("pk_srv", "package", "Máy chủ FastAPI", 380, 40, 300, 420),
        box("pk_data", "package", "Dữ liệu và dịch vụ ngoài", 780, 40, 270, 420),
        box("app", "component", "MediTwinUI (bệnh nhân)", 60, 90, 200, 60),
        box("local", "component", "SQLite và hàng đợi", 60, 190, 200, 60),
        box("doc", "component", "AdminDoctorUI (bác sĩ)", 60, 290, 200, 60),
        box("web", "component", "admin_web (quản trị)", 60, 380, 200, 60),
        box("api", "component", "REST API và WebSocket", 420, 90, 220, 60),
        box("biz", "component", "Module nghiệp vụ", 420, 210, 220, 60),
        box("wk", "component", "Worker nhắc thuốc", 420, 350, 220, 60),
        box("pg", "component", "PostgreSQL hệ thống (RLS)", 810, 90, 210, 60),
        box("drug", "component", "Drug DB (chỉ đọc)", 810, 180, 210, 60),
        box("gem", "component", "Gemini API", 810, 270, 210, 60),
        box("fcm", "component", "Firebase Cloud Messaging", 810, 370, 210, 60),
    ]
    l = [ln("dep", "app", "local"), ln("dep", "app", "api"), ln("dep", "doc", "api"), ln("dep", "web", "api"),
         ln("dep", "api", "biz"), ln("dep", "biz", "pg"), ln("dep", "biz", "drug"), ln("dep", "biz", "gem"),
         ln("dep", "wk", "pg"), ln("dep", "wk", "fcm")]
    return {"kind": "structure", "diagramType": "UMLComponentDiagram", "name": "01_kien_truc", "nodes": n, "links": l}

def deployment():
    n = [
        box("phone", "node", "Điện thoại Android", 30, 40, 270, 215),
        box("pc", "node", "Trình duyệt quản trị", 30, 290, 270, 110),
        box("srv", "node", "Máy chủ ứng dụng", 420, 40, 270, 360),
        box("db", "node", "Máy chủ CSDL", 820, 40, 240, 230),
        box("ext", "node", "Dịch vụ Google", 820, 300, 240, 100),
        box("apk", "artifact", "MediTwin.apk", 60, 80, 130, 50),
        box("apk2", "artifact", "Doctor.apk", 60, 165, 130, 50),
        box("webapp", "artifact", "admin_web (build web)", 60, 325, 180, 50),
        box("fast", "artifact", "uvicorn app.main", 460, 100, 180, 60),
        box("work", "artifact", "run_notifications", 460, 260, 180, 60),
        box("sys", "artifact", "meditwin_system", 860, 100, 160, 55),
        box("drug", "artifact", "meditwin_drug", 860, 190, 160, 55),
    ]
    l = [ln("assoc", "phone", "srv", "HTTPS / WSS"), ln("assoc", "pc", "srv", "HTTPS"),
         ln("assoc", "srv", "db", "TCP 5432"), ln("assoc", "srv", "ext", "HTTPS")]
    return {"kind": "structure", "diagramType": "UMLDeploymentDiagram", "name": "01_trien_khai", "nodes": n, "links": l}

# ---------------------------------------------------------------- lớp
def C(i, name, x, y, stereo=None, attrs=(), ops=(), w=None):
    return {"id": i, "kind": "class", "name": name, "x": x, "y": y, "stereo": stereo,
            "attrs": [list(a) for a in attrs], "ops": list(ops), "w": w or 200}

def ACT(i, name, x, y):
    return {"id": i, "kind": "actor", "name": name, "x": x, "y": y}

def S_(name):
    return [(a.split(":")[0], a.split(":")[1]) for a in name.split()]

def class_diagrams():
    out = []
    out.append({"kind": "class", "name": "06_lop_thuoc_lich", "nodes": [
        ACT("u", "Bệnh nhân", 20, 80),
        C("gui", "Màn hình thuốc và lịch", 130, 40, "boundary", ops=["AddMedicineScreen", "ScheduleCreateScreen", "HomeDashboardScreen"], w=220),
        C("repo", "LocalMedicineRepository", 460, 20, "control", ops=["getMedicines", "addMedicine", "updateQuantity", "deleteMedicine",
          "addPrescription", "expandOccurrences", "takeOccurrence", "adherenceSummary"], w=230),
        C("noti", "NotificationService", 800, 20, "control", ops=["reconcile", "handleResponse", "cancelOccurrence", "registerToken"]),
        C("sync", "MobileSyncService", 800, 220, "control", ops=["flush"]),
        C("lot", "STOCK_LOTS", 130, 340, "entity", S_("id:uuid drug_name_snapshot:text unit:text source_type:text")),
        C("mv", "STOCK_MOVEMENTS", 380, 340, "entity", S_("movement_type:text quantity_delta:real")),
        C("rule", "SCHEDULE_RULES", 630, 340, "entity", S_("dose_amount:real recurrence_type:text status:text")),
        C("occ", "DOSE_OCCURRENCES", 880, 340, "entity", S_("scheduled_for:datetime status:text")),
        C("q", "MUTATION_QUEUE", 880, 500, "entity", S_("mutation_id:uuid operation:text status:text")),
    ], "links": [ln("assoc", "u", "gui"), ln("dep", "gui", "repo"), ln("dep", "noti", "repo"),
                 ln("dep", "noti", "sync"), ln("dep", "repo", "lot"), ln("dep", "repo", "mv"), ln("dep", "repo", "rule"),
                 ln("dep", "repo", "occ"), ln("dep", "sync", "q")]})
    out.append({"kind": "class", "name": "06_lop_dong_bo_thong_bao", "nodes": [
        C("mr", "mobile_router", 40, 30, "boundary", ops=["sync_batch", "sync_pull"]),
        C("ss", "sync.service", 360, 30, "control", ops=["apply_batch_mutations", "pull_changes", "resolve_conflict"], w=220),
        C("is", "intake_service", 680, 30, "control", ops=["confirm_intake"]),
        C("jobs", "scheduler_jobs", 40, 420, "control", ops=["finalize_daily_missed_doses", "scan_secondary_reminders",
          "scan_due_dependent_reminders", "scan_caregiver_alerts"], w=250),
        C("ob", "outbox_consumer", 360, 420, "control", ops=["process_outbox_batch"], w=220),
        C("fcm", "FCMClient", 680, 420, "control", ops=["send"]),
        C("cm", "CLIENT_MUTATIONS", 40, 240, "entity", S_("mutation_id:uuid status:text")),
        C("cf", "CHANGE_FEED", 320, 240, "entity", S_("server_seq:bigint payload:json"), w=190),
        C("cx", "CONFLICTS", 600, 240, "entity", S_("base_version:bigint resolution:text"), w=190),
        C("out", "OUTBOX", 200, 640, "entity", S_("deduplication_key:text attempts:int"), w=210),
    ], "links": [ln("dep", "mr", "ss"), ln("dep", "ss", "is"), ln("dep", "ss", "cm"), ln("dep", "ss", "cf"), ln("dep", "ss", "cx"),
                 ln("dep", "jobs", "out"), ln("dep", "ob", "out"), ln("dep", "ob", "fcm")]})
    out.append({"kind": "class", "name": "06_lop_cong_dong_ai", "nodes": [
        C("app", "Màn hình cộng đồng và chat", 40, 30, "boundary", ops=["CommunityScreen", "ChatScreen", "VerificationScreen", "ForumModerationScreen"], w=250),
        C("cr", "community.router", 360, 30, "control", ops=["forum", "chat", "doctor_verification"]),
        C("cs", "CommunityService", 640, 30, "control", ops=["create_post", "report", "review_verification", "resolve_report"]),
        C("ai", "AiAssistantScreen", 40, 440, "boundary", ops=["send"], w=250),
        C("bot", "chatbot.service", 360, 440, "control", ops=["answer_chat"]),
        C("gem", "Gemini client", 640, 440, "control", ops=["extract_question", "generate"]),
        C("fp", "FORUM_POSTS", 40, 240, "entity", S_("title:text content:text")),
        C("cv", "CONSULTATION_CONVERSATIONS", 320, 240, "entity", S_("status:text source:text"), w=260),
        C("dv", "DOCTOR_VERIFICATIONS", 660, 240, "entity", S_("license_number:text status:text"), w=220),
        C("dr", "DRUG_REFERENCES", 360, 620, "entity", S_("drug_name:text source:text")),
    ], "links": [ln("dep", "app", "cr"), ln("dep", "cr", "cs"), ln("dep", "ai", "bot"), ln("dep", "bot", "gem"),
                 ln("dep", "cs", "fp"), ln("dep", "cs", "cv"), ln("dep", "cs", "dv"), ln("dep", "bot", "dr")]})
    out.append({"kind": "class", "name": "06_lop_thuc_the", "nodes": [
        C("u", "User", 40, 30, attrs=S_("id:uuid email:text role:text status:text")),
        C("p", "Profile", 340, 30, attrs=S_("id:uuid profile_type:text display_name:text")),
        C("cab", "Cabinet", 940, 30, attrs=S_("id:uuid name:text cabinet_type:text")),
        C("fam", "Family", 1240, 30, attrs=S_("id:uuid name:text")),
        C("rx", "Prescription", 340, 260, attrs=S_("id:uuid diagnosis:text status:text")),
        C("it", "PrescriptionItem", 640, 260, attrs=S_("id:uuid dose_amount:decimal dose_unit:text")),
        C("lot", "StockLot", 940, 260, attrs=S_("id:uuid drug_name_snapshot:text unit:text")),
        C("mem", "FamilyMember", 1240, 260, attrs=S_("member_role:text left_at:datetime")),
        C("r", "ScheduleRule", 640, 480, attrs=S_("id:uuid recurrence_type:text status:text")),
        C("o", "DoseOccurrence", 340, 480, attrs=S_("scheduled_for:datetime status:text")),
        C("e", "IntakeEvent", 40, 480, attrs=S_("event_type:text actual_at:datetime")),
        C("mv", "StockMovement", 940, 480, attrs=S_("movement_type:text quantity_delta:decimal")),
    ], "links": [ln("assoc", "u", "p", m1="1", m2="0..*"), ln("assoc", "p", "cab", m1="1", m2="0..*"),
                 ln("assoc", "fam", "mem", m1="1", m2="1..*"), ln("comp", "it", "rx", m1="1..*", m2="1"),
                 ln("comp", "lot", "cab", m1="0..*", m2="1"), ln("assoc", "it", "lot", m1="1", m2="0..*"), ln("comp", "mv", "lot", m1="0..*", m2="1"),
                 ln("assoc", "it", "r", m1="1", m2="0..*"), ln("comp", "o", "r", m1="0..*", m2="1"),
                 ln("comp", "e", "o", m1="0..*", m2="1"), ln("assoc", "p", "rx", m1="1", m2="0..*")]})
    return out

# ---------------------------------------------------------------- trạng thái
def S(i, name, x, y, w=180):
    return {"id": i, "kind": "state", "name": name, "x": x, "y": y, "w": w}

def P(i, kind, x, y):
    return {"id": i, "kind": kind, "x": x, "y": y}

def T(a, b, label="", points=None):
    d = {"from": a, "to": b, "label": label}
    if points:
        d["points"] = points
    return d

def state_diagrams():
    def st(name, nodes, links):
        return {"kind": "state", "name": name, "nodes": nodes, "links": links}
    return [
        st("07_tt_cu_uong", [
            P("i", "initial", 447, 20), S("sc", "scheduled", 40, 120, 840), S("tk", "taken", 40, 320), S("tl", "taken_late", 260, 320),
            S("sk", "skipped", 480, 320), S("ms", "missed", 700, 320), S("cc", "cancelled", 1020, 120),
            P("f1", "final", 117, 460), P("f2", "final", 337, 460), P("f3", "final", 557, 460), P("f4", "final", 777, 460)],
           [T("i", "sc", "Sinh từ lịch"), T("sc", "tk", "Xác nhận đúng giờ"), T("sc", "tl", "Trễ quá 30 phút"),
            T("sc", "sk", "Bỏ qua có lý do (API)"), T("sc", "ms", "Quá 23:59"), T("sc", "cc", "Sửa / xóa lịch"),
            T("cc", "sc", "Lịch khớp lại"), T("tk", "f1"), T("tl", "f2"), T("sk", "f3"), T("ms", "f4")]),
        st("07_tt_lich", [
            P("i", "initial", 127, 20), S("a", "active", 50, 120), S("p", "paused", 420, 120), S("c", "cancelled", 50, 320), P("f", "final", 127, 460)],
           [T("i", "a", "Tạo lịch có giờ nhắc"), T("a", "p", "Bỏ hết giờ nhắc", [[230, 135], [420, 135]]),
            T("p", "a", "Thêm giờ nhắc", [[420, 160], [230, 160]]), T("a", "c", "Xóa thuốc"), T("c", "f")]),
        st("07_tt_dong_bo", [
            P("i", "initial", 397, 20), S("pd", "pending", 40, 110, 740), S("ap", "applied", 40, 280), S("cf", "conflict", 320, 280),
            S("rj", "rejected", 600, 280), P("f1", "final", 117, 420), P("f2", "final", 397, 420), P("f3", "final", 677, 420)],
           [T("i", "pd", "Trigger ghi hàng đợi"), T("pd", "ap", "Máy chủ áp dụng"), T("pd", "cf", "Lệch phiên bản"),
            T("pd", "rj", "Không hợp lệ / không đủ quyền"), T("ap", "f1"), T("cf", "f2"), T("rj", "f3")]),
        st("07_tt_xac_minh_bac_si", [
            P("i", "initial", 357, 20), S("pd", "pending", 280, 100), S("vf", "verified", 40, 300), S("rj", "rejected", 520, 300),
            S("sp", "suspended", 40, 500)],
           [T("i", "pd", "Đăng ký / nộp hồ sơ"), T("pd", "vf", "Duyệt"), T("pd", "rj", "Từ chối kèm lý do"),
            T("rj", "pd", "Nộp lại", [[610, 300], [610, 125], [460, 125]]), T("vf", "sp", "Đình chỉ")]),
        st("07_tt_hoi_thoai", [
            P("i", "initial", 367, 20), S("pd", "pending", 40, 180), S("a", "active", 290, 320), S("rj", "rejected", 40, 460),
            P("f", "final", 367, 600)],
           [T("i", "a", "Bệnh nhân mở"), T("i", "pd", "Bác sĩ mời"), T("pd", "a", "Chấp nhận"), T("pd", "rj", "Từ chối"),
            T("rj", "a", "Bệnh nhân mở lại"), T("a", "f")]),
        st("07_tt_loi_moi", [
            P("i", "initial", 347, 20), S("pd", "pending", 270, 100), S("ac", "accepted", 40, 300), S("ex", "expired", 500, 300),
            P("f", "final", 347, 460)],
           [T("i", "pd", "Quản lý mời"), T("pd", "ac", "Nhập đúng mã, đúng email"), T("pd", "ex", "Quá 7 ngày"),
            T("ac", "f"), T("ex", "f")]),
    ]

# ---------------------------------------------------------------- mô hình quan hệ
def E(i, name, x, y, cols):
    out = []
    for c in cols.split():
        p = c.split(":")
        out.append([p[0], p[1], "", p[2] if len(p) > 2 else ""])
    return {"id": i, "name": name, "x": x, "y": y, "cols": out}

def R(a, b, c1="1", c2="0..*", label=""):
    return {"from": a, "to": b, "c1": c1, "c2": c2, "label": label}

def erd():
    health = {"kind": "erd", "name": "05_quan_he_thuoc", "nodes": [
        E("u", "users", 40, 40, "id:uuid:PK email:varchar:UK role:varchar status:varchar"),
        E("p", "profiles", 340, 40, "id:uuid:PK owner_user_id:uuid:FK family_id:uuid:FK profile_type:varchar display_name:varchar"),
        E("cab", "cabinets", 640, 40, "id:uuid:PK profile_id:uuid:FK family_id:uuid:FK cabinet_type:varchar"),
        E("lot", "stock_lots", 940, 40, "id:uuid:PK cabinet_id:uuid:FK prescription_item_id:uuid:FK drug_name_snapshot:varchar unit:varchar"),
        E("rx", "prescriptions", 340, 360, "id:uuid:PK profile_id:uuid:FK diagnosis:text status:varchar"),
        E("it", "prescription_items", 940, 360, "id:uuid:PK prescription_id:uuid:FK dose_amount:numeric dose_unit:varchar"),
        E("sr", "schedule_rules", 940, 600, "id:uuid:PK prescription_item_id:uuid:FK dose_amount:numeric recurrence_type:varchar status:varchar"),
        E("mv", "stock_movements", 1260, 40, "id:uuid:PK stock_lot_id:uuid:FK movement_type:varchar quantity_delta:numeric"),
        E("st", "schedule_times", 620, 600, "id:uuid:PK schedule_id:uuid:FK local_time:time"),
        E("oc", "dose_occurrences", 1300, 600, "id:uuid:PK schedule_id:uuid:FK scheduled_for:timestamptz status:varchar"),
        E("ie", "intake_events", 1300, 860, "id:uuid:PK occurrence_id:uuid:FK event_type:varchar actual_at:timestamptz"),
    ], "links": [R("u", "p"), R("p", "cab"), R("cab", "lot"), R("p", "rx"), R("rx", "it", "1", "1..*"), R("it", "sr"),
                 R("it", "lot"), R("lot", "mv"), R("sr", "st"), R("sr", "oc"), R("oc", "ie")]}
    social = {"kind": "erd", "name": "05_quan_he_cong_dong", "nodes": [
        E("u", "users", 40, 300, "id:uuid:PK role:varchar"),
        E("dv", "doctor_verifications", 40, 40, "id:uuid:PK doctor_user_id:uuid:FK license_number:text status:varchar"),
        E("tp", "forum_topics", 640, 40, "id:uuid:PK name:varchar"),
        E("po", "forum_posts", 940, 40, "id:uuid:PK topic_id:uuid:FK author_user_id:uuid:FK title:text"),
        E("cm", "forum_comments", 940, 240, "id:uuid:PK post_id:uuid:FK author_user_id:uuid:FK"),
        E("rp", "forum_reports", 660, 140, "id:uuid:PK post_id:uuid:FK reporter_user_id:uuid:FK status:varchar"),
        E("cv", "consultation_conversations", 340, 260, "id:uuid:PK patient_user_id:uuid:FK doctor_user_id:uuid:FK status:varchar"),
        E("ms", "consultation_messages", 640, 260, "id:uuid:PK conversation_id:uuid:FK sender_user_id:uuid:FK content:text"),
        E("fa", "families", 340, 480, "id:uuid:PK created_by_user_id:uuid:FK name:varchar"),
        E("fm", "family_members", 640, 440, "id:uuid:PK family_id:uuid:FK user_id:uuid:FK member_role:varchar"),
        E("fi", "family_invitations", 640, 620, "id:uuid:PK family_id:uuid:FK invite_code_hash:varchar status:varchar"),
    ], "links": [R("u", "dv", "1", "0..1"), R("tp", "po"), R("po", "cm"), R("po", "rp"), R("u", "cv"), R("cv", "ms"),
                 R("u", "fa"), R("fa", "fm", "1", "1..*"), R("fa", "fi")]}
    return [health, social]

def other_diagrams():
    return [architecture(), deployment()] + class_diagrams() + state_diagrams() + erd()
