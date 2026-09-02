import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/shared_widgets/offline_banner_wrapper.dart';
import '../../../../core/shared_widgets/app_text_field.dart';
import '../widgets/share_record_bottom_sheet.dart';
import '../providers/doctor_connection_provider.dart' as doc_conn;
import '../../../../l10n/app_localizations.dart';

// ============================================================
// ChatScreen — Private Doctor–Patient messaging
//
// INVARIANT: Chat is ONLY available when connection = ACTIVE.
// Doctor actions are limited to communication only.
// Doctor MUST NOT change medication, schedules, or health data.
// ============================================================

class ChatScreen extends ConsumerStatefulWidget {
  final String doctorId;
  final String title;
  final bool isGroup;

  const ChatScreen({
    super.key,
    required this.doctorId,
    required this.title,
    this.isGroup = false,
  });

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final connState = ref.watch(doc_conn.doctorConnectionProvider);
    final connNotifier = ref.read(doc_conn.doctorConnectionProvider.notifier);

    final doc = connNotifier.getDoctor(widget.doctorId);
    final conn = connNotifier.getConnection(widget.doctorId);
    final messages = connState.messages[widget.doctorId] ?? [];

    // Auto-scroll when new messages arrive
    ref.listen(doc_conn.doctorConnectionProvider, (_, _) {
      _scrollToBottom();
    });

    // Mark messages as read when building if active
    if (conn.state == doc_conn.DoctorConnectionStatus.active) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(doc_conn.doctorConnectionProvider.notifier)
            .markAsRead(widget.doctorId);
      });
    }

    // Chat is only available for active or revoked connections
    final bool canShowChat =
        conn.state == doc_conn.DoctorConnectionStatus.active ||
        conn.state == doc_conn.DoctorConnectionStatus.revoked;

    if (!canShowChat) {
      return _buildLockedScreen(context, conn.state, doc);
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(context, doc),
      body: OfflineBannerWrapper(
        child: SafeArea(
          child: Column(
            children: [
              // Privacy status (patient view only)
              _buildPrivacyBanner(conn.permissions),

              // Messages list
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    return msg.isSystem
                        ? _buildSystemBubble(msg)
                        : _buildMessageBubble(msg);
                  },
                ),
              ),

              // Input area — stays above keyboard
              _buildInputArea(connNotifier),
            ],
          ),
        ),
      ),
    );
  }

  // ── Locked Screen (non-ACTIVE state) ─────────

  Widget _buildLockedScreen(
    BuildContext context,
    doc_conn.DoctorConnectionStatus status,
    doc_conn.DoctorModel doc,
  ) {
    final l10n = AppLocalizations.of(context);
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    String statusLabel;
    switch (status) {
      case doc_conn.DoctorConnectionStatus.requested:
        statusLabel =
            l10n?.connectionPending ?? 'Yêu cầu kết nối đang chờ xác nhận';
        break;
      case doc_conn.DoctorConnectionStatus.rejected:
        statusLabel =
            l10n?.connectionRejected ?? 'Yêu cầu kết nối đã bị từ chối';
        break;
      case doc_conn.DoctorConnectionStatus.revoked:
        statusLabel = l10n?.connectionDisconnected ?? 'Kết nối đã bị ngắt';
        break;
      case doc_conn.DoctorConnectionStatus.blocked:
        statusLabel = isEn
            ? 'This doctor has been blocked'
            : 'Bác sĩ này đã bị chặn';
        break;
      default:
        statusLabel = isEn ? 'No connection' : 'Chưa có kết nối';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(doc.name, overflow: TextOverflow.ellipsis),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.lock_outline_rounded,
                size: 40,
                color: AppColors.textSecondary,
              ),
              const SizedBox(height: 20),
              Text(
                isEn ? 'Chat Unavailable' : 'Cuộc trò chuyện chưa khả dụng',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                isEn
                    ? '$statusLabel. Messaging is only available when connection is Active.'
                    : '$statusLabel. Chỉ có thể nhắn tin khi kết nối ở trạng thái Hoạt động.',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),
              TextButton(
                onPressed: () => context.pop(),
                child: Text(
                  l10n?.back ?? 'Quay lại',
                  style: const TextStyle(color: AppColors.primary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── App Bar ───────────────────────────────────

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    doc_conn.DoctorModel doc,
  ) {
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    return AppBar(
      backgroundColor: AppColors.surface,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_rounded,
          color: AppColors.textPrimary,
        ),
        onPressed: () => context.pop(),
      ),
      title: Row(
        children: [
          CircleAvatar(
            radius: 15,
            backgroundColor: AppColors.accent,
            child: Text(
              doc.avatar,
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        doc.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                          fontSize: 14,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 4),
                    if (doc.isVerified)
                      const Icon(
                        Icons.verified_rounded,
                        color: AppColors.primary,
                        size: 13,
                      ),
                  ],
                ),
                Text(
                  doc.specialty,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(
            Icons.info_outline_rounded,
            color: AppColors.textSecondary,
          ),
          tooltip: isEn ? 'Doctor Profile' : 'Hồ sơ bác sĩ',
          onPressed: () {
            context.push(
              '/doctor-profile',
              extra: {
                'id': doc.id,
                'name': doc.name,
                'specialty': doc.specialty,
              },
            );
          },
        ),
      ],
    );
  }

  // ── Privacy Status Banner (patient view) ─────

  Widget _buildPrivacyBanner(doc_conn.ConnectionPermissions permissions) {
    final l10n = AppLocalizations.of(context);
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final labels = <String>[];
    if (permissions.shareProfile) {
      labels.add(
        l10n?.shareBasicHealthProfile ??
            (isEn ? 'Health Profile' : 'Hồ sơ sức khỏe'),
      );
    }
    if (permissions.shareMedications) {
      labels.add(l10n?.shareMedicationList ?? (isEn ? 'Medications' : 'Thuốc'));
    }
    if (permissions.shareAdherence) {
      labels.add(
        l10n?.shareAdherenceHistory ??
            (isEn ? 'Medication History' : 'Lịch sử uống thuốc'),
      );
    }
    if (permissions.shareMetrics) {
      labels.add(l10n?.shareHealthMetrics ?? (isEn ? 'Metrics' : 'Chỉ số'));
    }

    final text = labels.isEmpty
        ? (isEn ? 'No data shared' : 'Không chia sẻ dữ liệu')
        : (isEn
              ? 'Sharing: ${labels.join(", ")}'
              : 'Đang chia sẻ: ${labels.join(", ")}');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Icon(
            labels.isEmpty ? Icons.lock_outline_rounded : Icons.share_outlined,
            color: labels.isEmpty ? AppColors.textSecondary : AppColors.primary,
            size: 13,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          GestureDetector(
            onTap: () => _showPermissionsSheet(context),
            child: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Text(
                isEn ? 'Manage' : 'Quản lý',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Message Bubbles ───────────────────────────

  Widget _buildSystemBubble(doc_conn.MessageModel msg) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      alignment: Alignment.center,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.border.withAlpha(160),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          msg.text,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textSecondary,
            fontStyle: FontStyle.italic,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildMessageBubble(doc_conn.MessageModel msg) {
    final isOutgoing = msg.isMe;
    final isRecord = msg.text.startsWith('[RECORD]:');

    if (isRecord) {
      final recordTitle = msg.text.replaceFirst('[RECORD]:', '').trim();
      return Container(
        margin: const EdgeInsets.only(bottom: 10),
        alignment: isOutgoing ? Alignment.centerRight : Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75,
          ),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppConstants.radiusCard),
              border: Border.all(color: AppColors.primary, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.description_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        isOutgoing
                            ? 'Bạn đã chia sẻ hồ sơ'
                            : 'Bệnh nhân đã chia sẻ hồ sơ',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: AppColors.primary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24, color: AppColors.border),
                Text(
                  recordTitle,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                const Row(
                  children: [
                    Icon(
                      Icons.lock_person_rounded,
                      size: 12,
                      color: AppColors.textSecondary,
                    ),
                    SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'Bác sĩ đã được cấp quyền truy cập',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${msg.time.hour.toString().padLeft(2, "0")}:${msg.time.minute.toString().padLeft(2, "0")}',
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      if (isOutgoing) ...[
                        const SizedBox(width: 4),
                        _buildStatusIndicator(msg),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      alignment: isOutgoing ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.72,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: isOutgoing ? AppColors.primary : AppColors.surface,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(14),
              topRight: const Radius.circular(14),
              bottomLeft: Radius.circular(isOutgoing ? 14 : 2),
              bottomRight: Radius.circular(isOutgoing ? 2 : 14),
            ),
            border: isOutgoing ? null : Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!isOutgoing) ...[
                Text(
                  msg.senderName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 3),
              ],
              Text(
                msg.text,
                style: TextStyle(
                  color: isOutgoing
                      ? AppColors.onPrimary
                      : AppColors.textPrimary,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${msg.time.hour.toString().padLeft(2, "0")}:${msg.time.minute.toString().padLeft(2, "0")}',
                      style: TextStyle(
                        fontSize: 10,
                        color: isOutgoing
                            ? AppColors.onPrimary.withAlpha(160)
                            : AppColors.textSecondary,
                      ),
                    ),
                    if (isOutgoing) ...[
                      const SizedBox(width: 4),
                      _buildStatusIndicator(msg),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusIndicator(doc_conn.MessageModel msg) {
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    switch (msg.status) {
      case doc_conn.MessageStatus.sending:
        return const SizedBox(
          width: 8,
          height: 8,
          child: CircularProgressIndicator(
            strokeWidth: 1.5,
            color: Colors.white70,
          ),
        );
      case doc_conn.MessageStatus.failed:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: Colors.redAccent,
              size: 11,
            ),
            const SizedBox(width: 2),
            GestureDetector(
              onTap: () {
                ref
                    .read(doc_conn.doctorConnectionProvider.notifier)
                    .sendMessage(
                      widget.doctorId,
                      msg.text,
                      isMe: true,
                      messageId: msg.id,
                    );
              },
              child: Text(
                isEn ? 'Resend' : 'Gửi lại',
                style: const TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.bold,
                  fontSize: 9,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        );
      case doc_conn.MessageStatus.sent:
        if (msg.isRead) {
          return const Text(
            '✓✓',
            style: TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          );
        } else {
          return const Text(
            '✓',
            style: TextStyle(color: Colors.white70, fontSize: 10),
          );
        }
    }
  }

  // ── Input Area ────────────────────────────────

  void _showShareRecordSheet(doc_conn.DoctorConnectionNotifier connNotifier) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppConstants.radiusBottomSheet),
        ),
      ),
      builder: (context) => ShareRecordBottomSheet(
        onShare: (record) {
          connNotifier.sendMessage(
            widget.doctorId,
            '[RECORD]: $record',
            isMe: true,
          );
        },
      ),
    );
  }

  Widget _buildInputArea(doc_conn.DoctorConnectionNotifier connNotifier) {
    final conn = connNotifier.getConnection(widget.doctorId);
    final l10n = AppLocalizations.of(context);
    final isEn = Localizations.localeOf(context).languageCode == 'en';

    if (conn.state == doc_conn.DoctorConnectionStatus.revoked) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).padding.bottom + 16,
        ),
        color: AppColors.background,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.info_outline_rounded,
                color: AppColors.textSecondary,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isEn
                      ? 'Connection with doctor has ended. You cannot send new messages.'
                      : 'Kết nối với bác sĩ đã kết thúc. Bạn không thể gửi tin nhắn mới.',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 10,
        bottom: MediaQuery.of(context).padding.bottom + 10,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          IconButton(
            icon: const Icon(
              Icons.add_circle_outline_rounded,
              color: AppColors.primary,
              size: 28,
            ),
            onPressed: () => _showShareRecordSheet(connNotifier),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: AppTextField(
              controller: _messageController,
              isExpandable: true,
              minHeight: 44,
              maxHeight: 120,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _handleSend(connNotifier),
              borderRadius: 20,
              fillColor: AppColors.background,
              borderColor: Colors.transparent,
              hintText:
                  l10n?.chatInputHint ?? 'Nhập câu hỏi hoặc mô tả triệu chứng…',
              hintStyle: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.send_rounded, color: AppColors.primary),
            onPressed: () => _handleSend(connNotifier),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          ),
        ],
      ),
    );
  }

  void _handleSend(doc_conn.DoctorConnectionNotifier connNotifier) {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    connNotifier.sendMessage(widget.doctorId, text, isMe: true);
    _messageController.clear();
  }

  // ── Permission Management Sheet ───────────────

  void _showPermissionsSheet(BuildContext context) {
    final connNotifier = ref.read(doc_conn.doctorConnectionProvider.notifier);
    final conn = connNotifier.getConnection(widget.doctorId);
    final l10n = AppLocalizations.of(context);

    bool shareProfile = conn.permissions.shareProfile;
    bool shareMedications = conn.permissions.shareMedications;
    bool shareAdherence = conn.permissions.shareAdherence;
    bool shareMetrics = conn.permissions.shareMetrics;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheet) {
            return Padding(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 32,
                        height: 3,
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      l10n?.managePermissionsTitle ?? 'Quản lý quyền chia sẻ',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n?.managePermissionsSubtitle ??
                          'Bác sĩ chỉ xem được các danh mục bạn bật.',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _consentTile(
                      title:
                          l10n?.shareBasicHealthProfile ??
                          'Hồ sơ sức khỏe cơ bản',
                      subtitle:
                          l10n?.shareBasicHealthProfileSubtitle ??
                          'Họ tên, tuổi, số điện thoại, email.',
                      value: shareProfile,
                      onChanged: (v) => setSheet(() => shareProfile = v),
                    ),
                    const Divider(height: 1),
                    _consentTile(
                      title: l10n?.shareMedicationList ?? 'Thuốc đang sử dụng',
                      subtitle:
                          l10n?.shareMedicationListSubtitle ??
                          'Danh sách thuốc trong tủ thuốc.',
                      value: shareMedications,
                      onChanged: (v) => setSheet(() => shareMedications = v),
                    ),
                    const Divider(height: 1),
                    _consentTile(
                      title:
                          l10n?.shareAdherenceHistory ?? 'Lịch sử uống thuốc',
                      subtitle:
                          l10n?.shareAdherenceHistorySubtitle ??
                          'Lịch báo và tỷ lệ tuân thủ thực tế.',
                      value: shareAdherence,
                      onChanged: (v) => setSheet(() => shareAdherence = v),
                    ),
                    const Divider(height: 1),
                    _consentTile(
                      title: l10n?.shareHealthMetrics ?? 'Chỉ số sức khỏe',
                      subtitle:
                          l10n?.shareHealthMetricsSubtitle ??
                          'Chiều cao, cân nặng, chỉ số BMI.',
                      value: shareMetrics,
                      onChanged: (v) => setSheet(() => shareMetrics = v),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.pop(ctx);
                              _confirmRevoke(context, connNotifier);
                            },
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppColors.error),
                              foregroundColor: AppColors.error,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                            ),
                            child: Text(
                              l10n?.disconnectAction ?? 'Ngắt kết nối',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              connNotifier.updatePermissions(
                                widget.doctorId,
                                doc_conn.ConnectionPermissions(
                                  shareProfile: shareProfile,
                                  shareMedications: shareMedications,
                                  shareAdherence: shareAdherence,
                                  shareMetrics: shareMetrics,
                                ),
                              );
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    l10n?.permissionsUpdated ??
                                        'Đã cập nhật quyền chia sẻ',
                                  ),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.onPrimary,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                            ),
                            child: Text(l10n?.save ?? 'Lưu'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _consentTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.primary,
          ),
        ],
      ),
    );
  }

  void _confirmRevoke(
    BuildContext context,
    doc_conn.DoctorConnectionNotifier connNotifier,
  ) {
    final doc = connNotifier.getDoctor(widget.doctorId);
    final l10n = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(l10n?.confirmDisconnectTitle ?? 'Ngắt kết nối?'),
        content: Text(
          l10n?.confirmDisconnectContent(doc.name) ??
              'Hành động này sẽ hủy liên kết hoàn toàn với ${doc.name}. Bác sĩ sẽ không thể xem dữ liệu và kênh chat sẽ đóng.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              l10n?.cancel ?? 'Hủy',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () {
              connNotifier.revokeConnection(widget.doctorId);
              Navigator.pop(ctx);
              context.pop(); // Exit chat screen
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    l10n?.disconnectedWithDoctor(doc.name) ??
                        'Đã ngắt kết nối với ${doc.name}',
                  ),
                ),
              );
            },
            child: Text(
              l10n?.disconnectAction ?? 'Ngắt kết nối',
              style: const TextStyle(
                color: AppColors.error,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
