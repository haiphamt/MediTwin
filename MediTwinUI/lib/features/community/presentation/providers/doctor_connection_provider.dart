import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/network_provider.dart';

// ============================================================
// Doctor–Patient Connection State Machine
// ============================================================
// Valid transitions:
//   NONE → REQUESTED → ACTIVE
//   REQUESTED → REJECTED
//   ACTIVE → REVOKED
//   ACTIVE → BLOCKED
//
// IMPORTANT: This is a DEVELOPMENT/MOCK SIMULATOR.
// It does NOT grant real authorization. Never allow a real
// patient account to become a doctor account.
// ============================================================

enum DoctorConnectionStatus {
  none,
  requested,
  active,
  rejected,
  revoked,
  blocked,
}

enum MessageStatus { sending, sent, failed }

// ─────────────────────────────────────────────
// Permissions: Patient controls what doctor sees
// ALL permissions default to OFF (least privilege)
// ─────────────────────────────────────────────
class ConnectionPermissions {
  final bool shareProfile;
  final bool shareMedications;
  final bool shareAdherence;
  final bool shareMetrics;

  const ConnectionPermissions({
    this.shareProfile = false,
    this.shareMedications = false,
    this.shareAdherence = false,
    this.shareMetrics = false,
  });

  const ConnectionPermissions.allOff()
    : shareProfile = false,
      shareMedications = false,
      shareAdherence = false,
      shareMetrics = false;

  ConnectionPermissions copyWith({
    bool? shareProfile,
    bool? shareMedications,
    bool? shareAdherence,
    bool? shareMetrics,
  }) {
    return ConnectionPermissions(
      shareProfile: shareProfile ?? this.shareProfile,
      shareMedications: shareMedications ?? this.shareMedications,
      shareAdherence: shareAdherence ?? this.shareAdherence,
      shareMetrics: shareMetrics ?? this.shareMetrics,
    );
  }

  bool get hasAny =>
      shareProfile || shareMedications || shareAdherence || shareMetrics;

  List<String> get activeLabels {
    final labels = <String>[];
    if (shareProfile) labels.add('Hồ sơ sức khỏe');
    if (shareMedications) labels.add('Thuốc');
    if (shareAdherence) labels.add('Lịch sử uống thuốc');
    if (shareMetrics) labels.add('Chỉ số');
    return labels;
  }
}

// ─────────────────────────────────────────────
// Doctor Profile Model
// Only contains real data available in mock data.
// NO fake ratings, reviews, or statistics.
// ─────────────────────────────────────────────
class DoctorModel {
  final String id;
  final String name;
  final String specialty;
  final String hospital;
  final String bio;
  final String expertise;
  final String verifiedInfo;
  final bool isVerified;
  final String avatar; // Single character for initials avatar
  final int yearsOfExperience;
  final List<String> education;
  final List<String> experienceTimeline;
  final String workingHours;
  final String clinicAddress;
  final List<String> languages;
  final List<String> achievements;
  final String? avatarUrl;

  const DoctorModel({
    required this.id,
    required this.name,
    required this.specialty,
    required this.hospital,
    required this.bio,
    required this.expertise,
    required this.verifiedInfo,
    this.isVerified = true,
    required this.avatar,
    required this.yearsOfExperience,
    required this.education,
    required this.experienceTimeline,
    required this.workingHours,
    required this.clinicAddress,
    required this.languages,
    required this.achievements,
    this.avatarUrl,
  });
}

// ─────────────────────────────────────────────
// Connection Record
// ─────────────────────────────────────────────
class DoctorConnection {
  final String doctorId;
  final DoctorConnectionStatus state;
  final ConnectionPermissions permissions;

  const DoctorConnection({
    required this.doctorId,
    this.state = DoctorConnectionStatus.none,
    this.permissions = const ConnectionPermissions.allOff(),
  });

  DoctorConnection copyWith({
    DoctorConnectionStatus? state,
    ConnectionPermissions? permissions,
  }) {
    return DoctorConnection(
      doctorId: doctorId,
      state: state ?? this.state,
      permissions: permissions ?? this.permissions,
    );
  }
}

// ─────────────────────────────────────────────
// Message Model
// Doctor actions are limited to communication ONLY.
// Doctor MUST NOT change medication, schedules, or health data.
// ─────────────────────────────────────────────
class MessageModel {
  final String id;
  final String text;
  final bool isMe; // true = sent by patient, false = sent by doctor
  final String senderName;
  final DateTime time;
  final bool isSystem; // System/audit notification messages
  final bool isRead;
  final MessageStatus status;

  MessageModel({
    required this.id,
    required this.text,
    required this.isMe,
    required this.senderName,
    required this.time,
    this.isSystem = false,
    this.isRead = false,
    this.status = MessageStatus.sent,
  });

  MessageModel copyWith({
    String? id,
    String? text,
    bool? isMe,
    String? senderName,
    DateTime? time,
    bool? isSystem,
    bool? isRead,
    MessageStatus? status,
  }) {
    return MessageModel(
      id: id ?? this.id,
      text: text ?? this.text,
      isMe: isMe ?? this.isMe,
      senderName: senderName ?? this.senderName,
      time: time ?? this.time,
      isSystem: isSystem ?? this.isSystem,
      isRead: isRead ?? this.isRead,
      status: status ?? this.status,
    );
  }
}

// ─────────────────────────────────────────────
// Audit Event Log
// For security & control simulation only
// ─────────────────────────────────────────────
class AuditEvent {
  final String id;
  final String actorRole; // 'Bệnh nhân', 'Bác sĩ', 'Hệ thống'
  final String action;
  final String targetName;
  final DateTime timestamp;
  final String result;

  const AuditEvent({
    required this.id,
    required this.actorRole,
    required this.action,
    required this.targetName,
    required this.timestamp,
    required this.result,
  });
}

// ─────────────────────────────────────────────
// Provider State
// ─────────────────────────────────────────────
class DoctorConnectionState {
  final List<DoctorModel> doctors;
  final List<DoctorConnection> connections;
  final Map<String, List<MessageModel>> messages;
  final List<AuditEvent> auditLogs;

  const DoctorConnectionState({
    required this.doctors,
    required this.connections,
    required this.messages,
    required this.auditLogs,
  });

  DoctorConnectionState copyWith({
    List<DoctorModel>? doctors,
    List<DoctorConnection>? connections,
    Map<String, List<MessageModel>>? messages,
    List<AuditEvent>? auditLogs,
  }) {
    return DoctorConnectionState(
      doctors: doctors ?? this.doctors,
      connections: connections ?? this.connections,
      messages: messages ?? this.messages,
      auditLogs: auditLogs ?? this.auditLogs,
    );
  }
}

// ─────────────────────────────────────────────
// Riverpod Notifier
// ─────────────────────────────────────────────
class DoctorConnectionNotifier extends Notifier<DoctorConnectionState> {
  @override
  DoctorConnectionState build() {
    final doctors = [
      const DoctorModel(
        id: 'doc_01',
        name: 'BS. Trần Văn A',
        specialty: 'Nội tổng quát',
        hospital: 'Bệnh viện Bạch Mai',
        bio:
            'Bác sĩ Trần Văn A chuyên ngành Nội khoa tổng quát, có hơn 10 năm kinh nghiệm chẩn đoán và theo dõi các bệnh lý mãn tính. Ông là bác sĩ uy tín đã được xác minh trên MediTwin.',
        expertise:
            'Điều trị nội khoa tổng quát, tăng huyết áp, gout, tiểu đường.',
        verifiedInfo: 'Giấy phép hành nghề số 012938/BYT cấp ngày 12/04/2018.',
        avatar: 'A',
        yearsOfExperience: 10,
        education: [
          'Bác sĩ Đa khoa - Đại học Y Hà Nội (2012)',
          'Thạc sĩ Y khoa chuyên ngành Nội khoa - Đại học Y Hà Nội (2015)',
        ],
        experienceTimeline: [
          '2015 - 2018: Bác sĩ Nội trú - Bệnh viện Bạch Mai',
          '2018 - Nay: Bác sĩ điều trị, Khoa Nội tổng hợp - Bệnh viện Bạch Mai',
        ],
        workingHours: 'Thứ 2 - Thứ 6: 08:00 - 17:00 | Thứ 7: 08:00 - 12:00',
        clinicAddress:
            'Phòng khám số 102, Tòa nhà Việt Nhật, Bệnh viện Bạch Mai, 78 Giải Phóng, Phương Mai, Đống Đa, Hà Nội',
        languages: ['Tiếng Việt', 'Tiếng Anh'],
        achievements: [
          'Bằng khen Thầy thuốc trẻ tiêu biểu Bệnh viện Bạch Mai (2020)',
          'Tác giả 3 bài báo khoa học về quản lý bệnh đái tháo đường',
        ],
        avatarUrl: null,
      ),
      const DoctorModel(
        id: 'doc_02',
        name: 'BS. Nguyễn Thị B',
        specialty: 'Tim mạch',
        hospital: 'Viện Tim mạch Quốc gia',
        bio:
            'Bác sĩ Nguyễn Thị B chuyên tư vấn về phòng ngừa đột quỵ, theo dõi chỉ số huyết áp và sức khỏe tim mạch. Có phong cách tư vấn chuyên nghiệp, tận tâm.',
        expertise: 'Tim mạch học lâm sàng, điện tâm đồ, kiểm soát huyết áp.',
        verifiedInfo: 'Giấy phép hành nghề số 048293/BYT cấp ngày 20/09/2015.',
        avatar: 'B',
        yearsOfExperience: 12,
        education: [
          'Bác sĩ Y khoa - Đại học Y Dược TP.HCM (2010)',
          'Bác sĩ chuyên khoa I chuyên ngành Tim mạch - Đại học Y Dược TP.HCM (2014)',
        ],
        experienceTimeline: [
          '2011 - 2015: Bác sĩ Tim mạch - Bệnh viện Chợ Rẫy',
          '2015 - Nay: Bác sĩ điều trị - Viện Tim mạch Quốc gia',
        ],
        workingHours: 'Thứ 2 - Thứ 6: 08:30 - 16:30',
        clinicAddress:
            'Khoa Tim mạch Lâm sàng, Viện Tim mạch Quốc gia, 78 Giải Phóng, Phương Mai, Đống Đa, Hà Nội',
        languages: ['Tiếng Việt', 'Tiếng Pháp'],
        achievements: [
          'Thành viên Hội Tim mạch học Việt Nam (VNHA)',
          'Chứng chỉ Điện tâm đồ nâng cao từ Hiệp hội Tim mạch Hoa Kỳ (AHA)',
        ],
        avatarUrl: null,
      ),
      const DoctorModel(
        id: 'doc_03',
        name: 'BS. Lê C',
        specialty: 'Nhi khoa',
        hospital: 'Bệnh viện Nhi Trung ương',
        bio:
            'Bác sĩ Lê C chuyên theo dõi sức khỏe trẻ em, dinh dưỡng và tiêm chủng. Bác sĩ hỗ trợ tư vấn chăm sóc sức khỏe chủ động cho bé.',
        expertise:
            'Dinh dưỡng trẻ em, bệnh đường hô hấp nhi khoa, tư vấn tiêm chủng.',
        verifiedInfo: 'Giấy phép hành nghề số 092837/BYT cấp ngày 05/11/2020.',
        avatar: 'C',
        yearsOfExperience: 8,
        education: [
          'Bác sĩ chuyên khoa Nhi - Đại học Y Hà Nội (2014)',
          'Chứng chỉ đào tạo chuyên sâu Nhi khoa - Bệnh viện Nhi Trung ương (2017)',
        ],
        experienceTimeline: [
          '2015 - 2018: Bác sĩ lâm sàng - Khoa Nhi, Bệnh viện Xanh Pôn',
          '2018 - Nay: Bác sĩ chuyên khoa - Bệnh viện Nhi Trung ương',
        ],
        workingHours: 'Thứ 2 - Thứ 6: 08:00 - 17:00 | Chủ nhật: 08:30 - 11:30',
        clinicAddress:
            'Phòng khám Nhi tự nguyện, Khoa Khám bệnh, Bệnh viện Nhi Trung ương, 18/879 La Thành, Đống Đa, Hà Nội',
        languages: ['Tiếng Việt', 'Tiếng Anh'],
        achievements: [
          'Bằng khen hoàn thành xuất sắc nhiệm vụ y tế cộng đồng (2021)',
          'Tư vấn tiêm chủng phòng chống dịch bệnh trẻ em quốc gia',
        ],
        avatarUrl: null,
      ),
      const DoctorModel(
        id: 'doc_04',
        name: 'BS. Phạm Văn D',
        specialty: 'Da liễu',
        hospital: 'Bệnh viện Da liễu Trung ương',
        bio:
            'Bác sĩ Phạm Văn D chuyên điều trị các bệnh lý về da, dị ứng và tư vấn chăm sóc da liễu thẩm mỹ cho mọi lứa tuổi.',
        expertise: 'Điều trị chàm, vảy nến, mụn trứng cá nặng, viêm da cơ địa.',
        verifiedInfo: 'Giấy phép hành nghề số 039847/BYT cấp ngày 15/06/2012.',
        avatar: 'D',
        yearsOfExperience: 15,
        education: [
          'Bác sĩ Đa khoa - Học viện Quân y (2007)',
          'Bác sĩ chuyên khoa II chuyên ngành Da liễu - Học viện Quân y (2011)',
        ],
        experienceTimeline: [
          '2008 - 2012: Bác sĩ Da liễu - Bệnh viện Quân y 103',
          '2012 - Nay: Bác sĩ điều trị - Bệnh viện Da liễu Trung ương',
        ],
        workingHours: 'Thứ 3, Thứ 5: 09:00 - 17:00 | Thứ 7: 08:00 - 16:00',
        clinicAddress:
            'Khoa Laser và Săn sóc da, Bệnh viện Da liễu Trung ương, 15A Phương Mai, Đống Đa, Hà Nội',
        languages: ['Tiếng Việt', 'Tiếng Anh'],
        achievements: [
          'Hội viên Hội Da liễu Việt Nam',
          'Chứng chỉ công nghệ Laser thẩm mỹ quốc tế',
        ],
        avatarUrl: null,
      ),
      const DoctorModel(
        id: 'doc_05',
        name: 'BS. Hoàng Thị E',
        specialty: 'Răng hàm mặt',
        hospital: 'Bệnh viện Răng Hàm Mặt Trung ương',
        bio:
            'Bác sĩ Hoàng Thị E chuyên khám răng trẻ em và người lớn, nhổ răng khôn không đau và điều trị tuỷ chuyên sâu.',
        expertise: 'Nha khoa tổng quát, niềng răng thẩm mỹ, điều trị ê buốt.',
        verifiedInfo: 'Giấy phép hành nghề số 083749/BYT cấp ngày 28/02/2017.',
        avatar: 'E',
        yearsOfExperience: 9,
        education: [
          'Bác sĩ Răng Hàm Mặt - Đại học Y Hà Nội (2013)',
          'Chứng chỉ Chỉnh nha lâm sàng nâng cao (2016)',
        ],
        experienceTimeline: [
          '2014 - 2017: Bác sĩ nha khoa - Nha khoa thẩm mỹ quốc tế',
          '2017 - Nay: Bác sĩ khoa Răng hàm mặt - Bệnh viện Răng Hàm Mặt Trung ương',
        ],
        workingHours: 'Thứ 2 - Thứ 6: 08:00 - 16:30 | Thứ 7: 08:30 - 11:30',
        clinicAddress:
            'Khoa Nắn chỉnh răng, Bệnh viện Răng Hàm Mặt Trung ương, 40 Tràng Thi, Hoàn Kiếm, Hà Nội',
        languages: ['Tiếng Việt', 'Tiếng Anh'],
        achievements: [
          'Hội viên Hội nắn chỉnh răng Việt Nam (VAO)',
          'Tham gia báo cáo chuyên đề tại Hội nghị Nha khoa Quốc tế VIDEC',
        ],
        avatarUrl: null,
      ),
      const DoctorModel(
        id: 'doc_06',
        name: 'BS. Ngô Văn F',
        specialty: 'Nhãn khoa',
        hospital: 'Bệnh viện Mắt Trung ương',
        bio:
            'Bác sĩ Ngô Văn F chuyên chẩn đoán tật khúc xạ, đo thị lực, tư vấn phẫu thuật cận thị và chăm sóc mắt học đường.',
        expertise:
            'Khám mắt tổng quát, tật khúc xạ, điều trị mỏi mắt kỹ thuật số.',
        verifiedInfo: 'Giấy phép hành nghề số 054928/BYT cấp ngày 19/10/2019.',
        avatar: 'F',
        yearsOfExperience: 7,
        education: [
          'Bác sĩ Đa khoa - Đại học Y Dược Thái Bình (2015)',
          'Bác sĩ định hướng chuyên khoa Mắt - Đại học Y Hà Nội (2017)',
        ],
        experienceTimeline: [
          '2017 - 2019: Bác sĩ Mắt - Khoa Mắt Bệnh viện Hà Đông',
          '2019 - Nay: Bác sĩ điều trị - Bệnh viện Mắt Trung ương',
        ],
        workingHours: 'Thứ 2 - Thứ 6: 08:00 - 17:00',
        clinicAddress:
            'Khoa Khám bệnh chất lượng cao, Bệnh viện Mắt Trung ương, 85 Bà Triệu, Nguyễn Du, Hai Bà Trưng, Hà Nội',
        languages: ['Tiếng Việt', 'Tiếng Anh'],
        achievements: [
          'Chứng chỉ Phẫu thuật Phaco điều trị đục thuỷ tinh thể',
          'Nhiều bài giảng chăm sóc mắt học đường cộng đồng',
        ],
        avatarUrl: null,
      ),
    ];

    final connections = [
      const DoctorConnection(
        doctorId: 'doc_01',
        state: DoctorConnectionStatus.none,
      ),
      const DoctorConnection(
        doctorId: 'doc_02',
        state: DoctorConnectionStatus.active,
        permissions: ConnectionPermissions(
          shareProfile: true,
          shareMedications: true,
        ),
      ),
      const DoctorConnection(
        doctorId: 'doc_03',
        state: DoctorConnectionStatus.requested,
      ),
      const DoctorConnection(
        doctorId: 'doc_04',
        state: DoctorConnectionStatus.rejected,
      ),
      const DoctorConnection(
        doctorId: 'doc_05',
        state: DoctorConnectionStatus.revoked,
      ),
      const DoctorConnection(
        doctorId: 'doc_06',
        state: DoctorConnectionStatus.blocked,
      ),
    ];

    final Map<String, List<MessageModel>> messages = {
      'doc_01': [],
      'doc_02': [
        MessageModel(
          id: 'init_msg_01',
          text: 'Chào bác sĩ B, em bị đau đầu nhẹ từ chiều.',
          isMe: true,
          senderName: 'Bệnh nhân',
          time: DateTime.now().subtract(const Duration(hours: 2)),
          status: MessageStatus.sent,
          isRead: true,
        ),
        MessageModel(
          id: 'init_msg_02',
          text: 'Chào bạn, bạn có bị sốt hay chóng mặt kèm theo không?',
          isMe: false,
          senderName: 'BS. Nguyễn Thị B',
          time: DateTime.now().subtract(const Duration(hours: 1)),
          status: MessageStatus.sent,
          isRead: false,
        ),
      ],
      'doc_03': [],
      'doc_04': [],
      'doc_05': [
        MessageModel(
          id: 'init_msg_03',
          text: 'Bác sĩ E ơi, răng của em hết buốt rồi ạ.',
          isMe: true,
          senderName: 'Bệnh nhân',
          time: DateTime.now().subtract(const Duration(days: 1)),
          status: MessageStatus.sent,
          isRead: true,
        ),
        MessageModel(
          id: 'init_msg_04',
          text:
              'Tốt lắm, bạn nhớ giữ vệ sinh răng miệng và dùng bàn chải mềm nhé.',
          isMe: false,
          senderName: 'BS. Hoàng Thị E',
          time: DateTime.now().subtract(const Duration(hours: 23)),
          status: MessageStatus.sent,
          isRead: true,
        ),
      ],
      'doc_06': [],
    };

    return DoctorConnectionState(
      doctors: doctors,
      connections: connections,
      messages: messages,
      auditLogs: [
        AuditEvent(
          id: 'a_init',
          actorRole: 'Hệ thống',
          action: 'Khởi tạo hệ thống',
          targetName: 'MediTwin',
          timestamp: DateTime.now().subtract(const Duration(minutes: 10)),
          result: 'Thành công',
        ),
      ],
    );
  }

  // ── Helpers ──────────────────────────────────

  DoctorConnection getConnection(String doctorId) {
    return state.connections.firstWhere(
      (c) => c.doctorId == doctorId,
      orElse: () => DoctorConnection(doctorId: doctorId),
    );
  }

  DoctorModel getDoctor(String doctorId) {
    return state.doctors.firstWhere((d) => d.id == doctorId);
  }

  // ── State Transitions (Patient-initiated) ────

  /// NONE → REQUESTED
  void requestConnection(String doctorId, ConnectionPermissions permissions) {
    final conn = getConnection(doctorId);
    // Only allow from NONE, REJECTED, or REVOKED
    if (conn.state != DoctorConnectionStatus.none &&
        conn.state != DoctorConnectionStatus.rejected &&
        conn.state != DoctorConnectionStatus.revoked) {
      return;
    }

    final updatedConnections = state.connections.map((c) {
      if (c.doctorId == doctorId) {
        return DoctorConnection(
          doctorId: doctorId,
          state: DoctorConnectionStatus.requested,
          permissions: permissions,
        );
      }
      return c;
    }).toList();

    final doc = getDoctor(doctorId);
    state = state.copyWith(
      connections: updatedConnections,
      auditLogs: [
        _audit(
          'Bệnh nhân',
          'Gửi yêu cầu kết nối',
          doc.name,
          'Chờ xác nhận (Quyền: ${permissions.activeLabels.join(", ")})',
        ),
        ...state.auditLogs,
      ],
    );
  }

  /// REQUESTED → NONE (patient cancels)
  void cancelRequest(String doctorId) {
    final conn = getConnection(doctorId);
    if (conn.state != DoctorConnectionStatus.requested) return;

    final updatedConnections = state.connections.map((c) {
      if (c.doctorId == doctorId) {
        return DoctorConnection(
          doctorId: doctorId,
          state: DoctorConnectionStatus.none,
          permissions: const ConnectionPermissions.allOff(),
        );
      }
      return c;
    }).toList();

    final doc = getDoctor(doctorId);
    state = state.copyWith(
      connections: updatedConnections,
      auditLogs: [
        _audit('Bệnh nhân', 'Hủy yêu cầu kết nối', doc.name, 'Thành công'),
        ...state.auditLogs,
      ],
    );
  }

  /// REQUESTED → ACTIVE (simulated doctor accepts)
  void acceptConnection(String doctorId) {
    final conn = getConnection(doctorId);
    if (conn.state != DoctorConnectionStatus.requested) return;

    final updatedConnections = state.connections.map((c) {
      if (c.doctorId == doctorId) {
        return c.copyWith(state: DoctorConnectionStatus.active);
      }
      return c;
    }).toList();

    final systemMsg = _systemMessage(
      doctorId,
      'Yêu cầu kết nối đã được bác sĩ chấp nhận. Kênh trao đổi riêng tư đã được mở.',
    );

    state = state.copyWith(
      connections: updatedConnections,
      messages: _appendMessage(doctorId, systemMsg),
      auditLogs: [
        _audit(
          'Bác sĩ',
          'Chấp nhận kết nối',
          'Bệnh nhân',
          'Trạng thái → ACTIVE',
        ),
        ...state.auditLogs,
      ],
    );
  }

  /// REQUESTED → REJECTED (simulated doctor rejects)
  void rejectConnection(String doctorId) {
    final conn = getConnection(doctorId);
    if (conn.state != DoctorConnectionStatus.requested) return;

    final updatedConnections = state.connections.map((c) {
      if (c.doctorId == doctorId) {
        return c.copyWith(
          state: DoctorConnectionStatus.rejected,
          permissions: const ConnectionPermissions.allOff(),
        );
      }
      return c;
    }).toList();

    state = state.copyWith(
      connections: updatedConnections,
      auditLogs: [
        _audit(
          'Bác sĩ',
          'Từ chối kết nối',
          'Bệnh nhân',
          'Trạng thái → REJECTED',
        ),
        ...state.auditLogs,
      ],
    );
  }

  /// ACTIVE → REVOKED (patient disconnects)
  void revokeConnection(String doctorId) {
    final updatedConnections = state.connections.map((c) {
      if (c.doctorId == doctorId) {
        return DoctorConnection(
          doctorId: doctorId,
          state: DoctorConnectionStatus.revoked,
          permissions: const ConnectionPermissions.allOff(),
        );
      }
      return c;
    }).toList();

    final systemMsg = _systemMessage(
      doctorId,
      'Bệnh nhân đã ngắt kết nối. Bác sĩ không còn quyền truy cập dữ liệu sức khỏe.',
    );

    final doc = getDoctor(doctorId);
    state = state.copyWith(
      connections: updatedConnections,
      messages: _appendMessage(doctorId, systemMsg),
      auditLogs: [
        _audit(
          'Bệnh nhân',
          'Ngắt kết nối',
          doc.name,
          'Trạng thái → REVOKED, Mọi quyền = OFF',
        ),
        ...state.auditLogs,
      ],
    );
  }

  /// ACTIVE → BLOCKED (patient blocks doctor)
  void blockDoctor(String doctorId) {
    final updatedConnections = state.connections.map((c) {
      if (c.doctorId == doctorId) {
        return DoctorConnection(
          doctorId: doctorId,
          state: DoctorConnectionStatus.blocked,
          permissions: const ConnectionPermissions.allOff(),
        );
      }
      return c;
    }).toList();

    final systemMsg = _systemMessage(
      doctorId,
      'Bạn đã chặn bác sĩ này. Mọi liên lạc và truy cập dữ liệu đã bị khoá.',
    );

    final doc = getDoctor(doctorId);
    state = state.copyWith(
      connections: updatedConnections,
      messages: _appendMessage(doctorId, systemMsg),
      auditLogs: [
        _audit(
          'Bệnh nhân',
          'Chặn bác sĩ',
          doc.name,
          'Trạng thái → BLOCKED, Mọi quyền = OFF',
        ),
        ...state.auditLogs,
      ],
    );
  }

  // ── Permission Management (Patient-controlled) ─

  /// Update permissions for an active connection
  void updatePermissions(String doctorId, ConnectionPermissions permissions) {
    final updatedConnections = state.connections.map((c) {
      if (c.doctorId == doctorId) {
        return c.copyWith(permissions: permissions);
      }
      return c;
    }).toList();

    final doc = getDoctor(doctorId);
    state = state.copyWith(
      connections: updatedConnections,
      auditLogs: [
        _audit(
          'Bệnh nhân',
          'Cập nhật quyền truy cập',
          doc.name,
          'Quyền: ${permissions.activeLabels.join(", ")}',
        ),
        ...state.auditLogs,
      ],
    );
  }

  /// Mark all doctor messages in a conversation as read
  void markAsRead(String doctorId) {
    final doctorMsgs = state.messages[doctorId];
    if (doctorMsgs == null || doctorMsgs.isEmpty) return;

    final hasUnread = doctorMsgs.any(
      (m) => !m.isMe && !m.isSystem && !m.isRead,
    );
    if (!hasUnread) return;

    final updatedMsgs = doctorMsgs.map((m) {
      if (!m.isMe && !m.isSystem && !m.isRead) {
        return m.copyWith(isRead: true);
      }
      return m;
    }).toList();

    final updatedMessagesMap = Map<String, List<MessageModel>>.from(
      state.messages,
    );
    updatedMessagesMap[doctorId] = updatedMsgs;

    state = state.copyWith(messages: updatedMessagesMap);
  }

  // ── Messaging (ACTIVE connections only) ──────

  /// Send a plain text message (patient or doctor role in simulator)
  void sendMessage(
    String doctorId,
    String text, {
    required bool isMe,
    String? messageId,
  }) {
    final conn = getConnection(doctorId);
    // Guard: chat is ONLY available for ACTIVE connections
    if (conn.state != DoctorConnectionStatus.active) return;

    final doc = getDoctor(doctorId);
    final id = messageId ?? 'msg_${DateTime.now().millisecondsSinceEpoch}';

    final msgs = state.messages[doctorId] ?? [];
    final existingIndex = msgs.indexWhere((m) => m.id == id);

    final msg = MessageModel(
      id: id,
      text: text,
      isMe: isMe,
      senderName: isMe ? 'Bệnh nhân' : doc.name,
      time: DateTime.now(),
      status: isMe ? MessageStatus.sending : MessageStatus.sent,
      isRead: !isMe, // Doctor outgoing message is already read
    );

    if (existingIndex != -1) {
      // Retrying failed message
      final updated = [...msgs];
      updated[existingIndex] = msg;
      final updatedMessagesMap = Map<String, List<MessageModel>>.from(
        state.messages,
      );
      updatedMessagesMap[doctorId] = updated;
      state = state.copyWith(messages: updatedMessagesMap);
    } else {
      // New message
      state = state.copyWith(
        messages: _appendMessage(doctorId, msg),
        auditLogs: [
          _audit(
            isMe ? 'Bệnh nhân' : 'Bác sĩ',
            'Gửi tin nhắn',
            isMe ? doc.name : 'Bệnh nhân',
            'Thành công',
          ),
          ...state.auditLogs,
        ],
      );
    }

    if (isMe) {
      final isOffline = ref.read(networkProvider) == NetworkStatus.offline;

      Future.delayed(const Duration(milliseconds: 600), () {
        final currentMsgs = state.messages[doctorId] ?? [];
        final idx = currentMsgs.indexWhere((m) => m.id == id);
        if (idx == -1) return;

        if (isOffline) {
          final updated = [...currentMsgs];
          updated[idx] = currentMsgs[idx].copyWith(
            status: MessageStatus.failed,
          );
          final updatedMessagesMap = Map<String, List<MessageModel>>.from(
            state.messages,
          );
          updatedMessagesMap[doctorId] = updated;
          state = state.copyWith(messages: updatedMessagesMap);
        } else {
          final updated = [...currentMsgs];
          updated[idx] = currentMsgs[idx].copyWith(status: MessageStatus.sent);
          final updatedMessagesMap = Map<String, List<MessageModel>>.from(
            state.messages,
          );
          updatedMessagesMap[doctorId] = updated;
          state = state.copyWith(messages: updatedMessagesMap);

          _simulateDoctorAutoResponse(doctorId, text);
        }
      });
    }
  }

  /// Doctor sends general health guidance (advice only — NOT medication change)
  void sendDoctorGuidance(String doctorId, String text) {
    final conn = getConnection(doctorId);
    if (conn.state != DoctorConnectionStatus.active) return;

    final doc = getDoctor(doctorId);
    final msg = MessageModel(
      id: 'guid_${DateTime.now().millisecondsSinceEpoch}',
      text: text,
      isMe: false,
      senderName: doc.name,
      time: DateTime.now(),
    );

    state = state.copyWith(
      messages: _appendMessage(doctorId, msg),
      auditLogs: [
        _audit('Bác sĩ', 'Gửi hướng dẫn', 'Bệnh nhân', 'Thành công'),
        ...state.auditLogs,
      ],
    );
  }

  // ── Private Helpers ───────────────────────────

  Map<String, List<MessageModel>> _appendMessage(
    String doctorId,
    MessageModel msg,
  ) {
    final updated = Map<String, List<MessageModel>>.from(state.messages);
    updated[doctorId] = [...(updated[doctorId] ?? []), msg];
    return updated;
  }

  MessageModel _systemMessage(String doctorId, String text) {
    return MessageModel(
      id: 'sys_${DateTime.now().millisecondsSinceEpoch}',
      text: text,
      isMe: false,
      senderName: 'Hệ thống',
      time: DateTime.now(),
      isSystem: true,
    );
  }

  AuditEvent _audit(String actor, String action, String target, String result) {
    return AuditEvent(
      id: 'audit_${DateTime.now().millisecondsSinceEpoch}',
      actorRole: actor,
      action: action,
      targetName: target,
      timestamp: DateTime.now(),
      result: result,
    );
  }

  void _simulateDoctorAutoResponse(String doctorId, String patientText) {
    Future.delayed(const Duration(milliseconds: 1500), () {
      final conn = getConnection(doctorId);
      if (conn.state != DoctorConnectionStatus.active) return;

      // Simulate doctor reading patient messages before replying
      final msgs = state.messages[doctorId] ?? [];
      final updatedMsgs = msgs.map((m) {
        if (m.isMe && !m.isSystem && !m.isRead) {
          return m.copyWith(isRead: true);
        }
        return m;
      }).toList();

      final updatedMap = Map<String, List<MessageModel>>.from(state.messages);
      updatedMap[doctorId] = updatedMsgs;
      state = state.copyWith(messages: updatedMap);

      final clean = patientText.toLowerCase();
      String reply;

      if (clean.contains('quên') || clean.contains('trễ')) {
        reply =
            'Tôi ghi nhận điều này. Bạn có thể thử đặt nhắc nhở cố định mỗi ngày cùng một giờ để tạo thói quen. Nếu tình trạng tiếp diễn hãy liên hệ lại với tôi.';
      } else if (clean.contains('đau') || clean.contains('sốt')) {
        reply =
            'Bạn nên theo dõi thêm và uống đủ nước. Nếu triệu chứng nặng hơn hoặc kéo dài hãy tới cơ sở y tế gần nhất.';
      } else if (clean.contains('kết quả') || clean.contains('xét nghiệm')) {
        reply =
            'Tôi đã nhận được thông tin. Tôi sẽ xem xét và phản hồi khi sắp xếp được thời gian. Đây là trao đổi tư vấn và không thay thế khám lâm sàng trực tiếp.';
      } else {
        reply =
            'Cảm ơn thông tin của bạn. Bác sĩ đã nhận được tin nhắn và sẽ phản hồi sớm. Lưu ý: đây là kênh tư vấn — không thay thế thăm khám trực tiếp.';
      }

      sendMessage(doctorId, reply, isMe: false);
    });
  }
}

// ─────────────────────────────────────────────
// Global Provider
// ─────────────────────────────────────────────
final doctorConnectionProvider =
    NotifierProvider<DoctorConnectionNotifier, DoctorConnectionState>(() {
      return DoctorConnectionNotifier();
    });
