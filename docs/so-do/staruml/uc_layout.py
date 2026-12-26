# Sơ đồ Use Case MediTwin: toạ độ đặt tay, cùng kiểu với sơ đồ của SignBridge.

def U(i, name, cx, cy, w=240, h=46):
    return {"id": i, "kind": "usecase", "name": name, "x1": cx - w // 2, "y1": cy - h // 2, "x2": cx + w // 2, "y2": cy + h // 2}

def A(i, name, cx, cy):
    return {"id": i, "kind": "actor", "name": name, "x1": cx - 25, "y1": cy - 40, "x2": cx + 25, "y2": cy + 40}

def uc_diagram(name, nodes, rels, subject=None):
    d = {"kind": "usecase", "name": name, "nodes": nodes,
         "links": [{"kind": k, "from": a, "to": b, "style": 1} for k, a, b in rels]}
    if subject:
        d["subject"] = subject
    return d

def column(items, cx, top=70, step=64):
    return [U(i, n, cx, top + k * step) for k, (i, n) in enumerate(items)]

def uc_overview():
    # Bệnh nhân bên trái, bác sĩ và quản trị viên bên phải; hai cột Use Case tương ứng để đường nối không cắt nhau
    left = [("ai", "Hỏi trợ lý AI"), ("dt", "Quản lý đơn thuốc"), ("tt", "Quản lý tủ thuốc"), ("lich", "Quản lý lịch uống thuốc"),
            ("uong", "Nhận nhắc và xác nhận uống"), ("tk", "Theo dõi tuân thủ"), ("hs", "Quản lý hồ sơ sức khỏe"),
            ("gd", "Quản lý gia đình"), ("tv", "Tư vấn với bác sĩ"), ("dd", "Tham gia diễn đàn")]
    right = [("duyet", "Xét duyệt bác sĩ"), ("kd", "Kiểm duyệt diễn đàn"), ("khoa", "Khóa, mở khóa tài khoản"),
             ("sync", "Đồng bộ dữ liệu ngoại tuyến"), ("acc", "Đăng ký, đăng nhập, đăng xuất"), ("xm", "Nộp hồ sơ xác minh")]
    n = column(left, 360) + column(right, 780, 110, 90)
    n += [A("bn", "Bệnh nhân", 80, 350), A("cs", "Người chăm sóc", 80, 640), A("bs", "Bác sĩ", 1080, 640),
          A("qt", "Quản trị viên", 1080, 200), A("g", "Gemini API", 80, 90), A("f", "FCM", 80, 760),
          U("cb", "Nhận cảnh báo người thân", 360, 720)]
    r = [("assoc", "bn", i) for i, _ in left] + [("assoc", "cs", "cb"), ("assoc", "f", "cb"),
         ("assoc", "bs", "xm"), ("assoc", "bs", "acc"), ("assoc", "bs", "tv"), ("assoc", "bs", "dd"),
         ("assoc", "qt", "duyet"), ("assoc", "qt", "kd"), ("assoc", "qt", "khoa"),
         ("assoc", "g", "ai"), ("assoc", "g", "dt"), ("extend", "sync", "uong")]
    return uc_diagram("02_uc_tong_quat", n, r, {"name": "Hệ thống MediTwin", "x1": 180, "y1": 20, "x2": 950, "y2": 780})

def uc_details():
    out = []
    out.append(uc_diagram("02_uc_tu_thuoc", [
        A("bn", "Bệnh nhân", 60, 300), A("g", "Gemini API", 1000, 520),
        U("tu", "UC01 Quản lý tủ thuốc", 300, 140), U("them", "UC02 Thêm thuốc", 640, 50),
        U("ton", "UC03 Cập nhật tồn kho", 640, 130), U("xoa", "UC04 Xóa thuốc", 640, 210),
        U("quen", "UC14 Trừ tồn khi quên xác nhận", 920, 130, 250),
        U("don", "UC05 Xem đơn thuốc", 300, 420), U("ocr", "UC06 Quét đơn thuốc", 640, 520),
        U("tay", "UC07 Tạo đơn thủ công", 640, 420), U("sua", "UC08 Điều chỉnh, xóa đơn", 640, 320),
    ], [("assoc", "bn", "tu"), ("assoc", "bn", "don"), ("extend", "them", "tu"), ("extend", "ton", "tu"),
        ("extend", "xoa", "tu"), ("extend", "quen", "ton"), ("extend", "ocr", "don"), ("extend", "tay", "don"),
        ("extend", "sua", "don"), ("include", "ocr", "tay"), ("assoc", "g", "ocr")]))
    out.append(uc_diagram("02_uc_lich_uong", [
        A("bn", "Bệnh nhân", 60, 260),
        U("xem", "UC09 Xem lịch hôm nay", 320, 120), U("tao", "UC10 Tạo lịch uống", 660, 50),
        U("sua", "UC11 Điều chỉnh, tạm ngưng", 660, 140, 250), U("nhac", "UC12 Nhận nhắc uống thuốc", 320, 280),
        U("uong", "UC13 Xác nhận uống thuốc", 660, 280), U("tk", "UC15 Thống kê tuân thủ", 320, 420),
        U("dong", "UC28 Đồng bộ ngoại tuyến", 660, 400),
    ], [("assoc", "bn", "xem"), ("assoc", "bn", "nhac"), ("assoc", "bn", "tk"), ("extend", "tao", "xem"),
        ("extend", "sua", "xem"), ("extend", "uong", "nhac"), ("include", "uong", "dong")]))
    out.append(uc_diagram("02_uc_tai_khoan", [
        A("u", "Người dùng", 60, 240),
        U("dx", "UC26 Đăng xuất", 330, 80), U("hs", "UC27 Quản lý hồ sơ sức khỏe", 330, 190, 260),
        U("dn", "UC25 Đăng nhập", 330, 300), U("dk", "UC24 Đăng ký", 330, 400),
    ], [("assoc", "u", "dk"), ("assoc", "u", "dn"), ("assoc", "u", "dx"), ("assoc", "u", "hs"), ("include", "hs", "dn")]))
    out.append(uc_diagram("02_uc_gia_dinh", [
        A("u", "Người dùng", 60, 100), A("cs", "Người chăm sóc", 60, 320), A("pt", "Người được chăm sóc", 900, 220),
        U("gd", "UC16 Quản lý gia đình", 340, 100), U("cn", "UC17 Kết nối chăm sóc", 600, 220),
        U("cb", "UC18 Nhận cảnh báo người thân", 340, 320, 260),
    ], [("assoc", "u", "gd"), ("assoc", "cs", "cn"), ("assoc", "cs", "cb"), ("assoc", "pt", "cn"),
        ("include", "cb", "cn")]))
    out.append(uc_diagram("02_uc_ai_cong_dong", [
        A("bn", "Bệnh nhân", 60, 220), A("bs", "Bác sĩ", 940, 220), A("g", "Gemini API", 940, 60),
        U("ai", "UC19 Hỏi trợ lý AI", 430, 60), U("tv", "UC20 Tư vấn với bác sĩ", 430, 180),
        U("dd", "UC21 Tham gia diễn đàn", 430, 300), U("xm", "UC29 Nộp hồ sơ xác minh", 650, 400),
    ], [("assoc", "bn", "ai"), ("assoc", "bn", "tv"), ("assoc", "bn", "dd"), ("assoc", "g", "ai"),
        ("assoc", "bs", "tv"), ("assoc", "bs", "dd"), ("assoc", "bs", "xm")]))
    out.append(uc_diagram("02_uc_quan_tri", [
        A("qt", "Quản trị viên", 60, 180),
        U("duyet", "UC22 Xét duyệt bác sĩ", 340, 80), U("khoa", "UC23 Khóa, mở khóa tài khoản", 340, 180, 260),
        U("kd", "UC30 Kiểm duyệt báo cáo", 340, 280),
    ], [("assoc", "qt", "duyet"), ("assoc", "qt", "khoa"), ("assoc", "qt", "kd")]))
    return out
