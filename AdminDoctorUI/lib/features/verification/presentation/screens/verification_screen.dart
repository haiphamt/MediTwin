import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../core/auth/auth_session.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

final ownVerificationProvider =
    FutureProvider.autoDispose<Map<String, dynamic>?>((ref) async {
      ref.watch(authProvider.select((state) => state.user?.userID));
      final data = await authSession.request(
        'GET',
        '/community/doctor-verification',
      );
      return data == null ? null : Map<String, dynamic>.from(data as Map);
    });

class VerificationScreen extends ConsumerStatefulWidget {
  const VerificationScreen({super.key});
  @override
  ConsumerState<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends ConsumerState<VerificationScreen> {
  final _form = GlobalKey<FormState>();
  final _license = TextEditingController();
  final _hospital = TextEditingController();
  final _specialty = TextEditingController();
  PlatformFile? _file;
  bool _busy = false;
  String? _error;
  @override
  void dispose() {
    _license.dispose();
    _hospital.dispose();
    _specialty.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['png', 'jpg', 'jpeg'],
        withData: true,
      );
      if (!mounted || result == null) return;
      final file = result.files.single;
      if (file.bytes == null || file.size > 5 * 1024 * 1024) {
        setState(() => _error = 'Chọn ảnh PNG/JPEG tối đa 5 MB.');
        return;
      }
      setState(() {
        _file = file;
        _error = null;
      });
    } catch (_) {
      if (mounted)
        setState(() => _error = 'Không mở được ảnh. Vui lòng chọn lại.');
    }
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    if (_file?.bytes == null) {
      setState(() => _error = 'Chọn ảnh giấy phép hành nghề trước khi gửi.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final file = _file!;
      final uploaded =
          await authSession.request(
                'POST',
                '/community/doctor-verification/evidence',
                bytes: file.bytes,
                contentType: file.extension?.toLowerCase() == 'png'
                    ? 'image/png'
                    : 'image/jpeg',
              )
              as Map;
      await authSession.request(
        'POST',
        '/community/doctor-verification',
        body: {
          'license_number': _license.text.trim(),
          'hospital_name': _hospital.text.trim(),
          'specialty': _specialty.text.trim(),
          'evidence_id': uploaded['id'],
        },
      );
      ref.invalidate(ownVerificationProvider);
      await ref.read(authProvider.notifier).refreshUser();
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đã gửi hồ sơ để quản trị viên xét duyệt.'),
          ),
        );
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _refresh() async {
    ref.invalidate(ownVerificationProvider);
    await ref.read(authProvider.notifier).refreshUser();
  }

  @override
  Widget build(BuildContext context) {
    final verification = ref.watch(ownVerificationProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Xác minh bác sĩ'),
        actions: [
          IconButton(
            tooltip: 'Đăng xuất',
            icon: const Icon(Icons.logout),
            onPressed: _busy
                ? null
                : () => ref.read(authProvider.notifier).logout(),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  'Hồ sơ hành nghề',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Gửi thông tin và ảnh giấy phép để quản trị viên xác minh. Bạn có thể tham gia diễn đàn và nhắn tin sau khi được duyệt.',
                ),
                const SizedBox(height: 24),
                verification.when(
                  loading: () => const LinearProgressIndicator(),
                  error: (error, _) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        error.toString(),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                      TextButton(
                        onPressed: _refresh,
                        child: const Text('Tải lại'),
                      ),
                    ],
                  ),
                  data: (data) {
                    final status = data?['status'] as String? ?? 'none';
                    final label = switch (status) {
                      'pending' => 'Đang chờ xét duyệt',
                      'verified' => 'Đã được xác minh',
                      'suspended' => 'Tài khoản bác sĩ đã bị đình chỉ',
                      'rejected' => 'Hồ sơ bị từ chối',
                      _ => 'Chưa gửi hồ sơ',
                    };
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          label,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        if (data?['reject_reason'] != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text('Lý do: ${data!['reject_reason']}'),
                          ),
                        const SizedBox(height: 20),
                        // Màn này không có thanh điều hướng.
                        if (status == 'verified')
                          FilledButton(
                            onPressed: () => context.go('/forum'),
                            child: const Text('Vào diễn đàn'),
                          ),
                        // máy chủ từ chối nộp lại khi đang verified hoặc suspended
                        if (!const {
                          'verified',
                          'pending',
                          'suspended',
                        }.contains(status))
                          Form(
                            key: _form,
                            child: Column(
                              children: [
                                TextFormField(
                                  controller: _license,
                                  enabled: !_busy,
                                  maxLength: 100,
                                  decoration: const InputDecoration(
                                    labelText: 'Số giấy phép hành nghề',
                                  ),
                                  validator: (value) =>
                                      (value?.trim().isEmpty ?? true)
                                      ? 'Nhập số giấy phép.'
                                      : null,
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: _hospital,
                                  enabled: !_busy,
                                  maxLength: 255,
                                  decoration: const InputDecoration(
                                    labelText: 'Cơ sở công tác',
                                  ),
                                  validator: (value) =>
                                      (value?.trim().isEmpty ?? true)
                                      ? 'Nhập cơ sở công tác.'
                                      : null,
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: _specialty,
                                  enabled: !_busy,
                                  maxLength: 255,
                                  decoration: const InputDecoration(
                                    labelText: 'Chuyên khoa',
                                  ),
                                  validator: (value) =>
                                      (value?.trim().isEmpty ?? true)
                                      ? 'Nhập chuyên khoa.'
                                      : null,
                                ),
                                const SizedBox(height: 20),
                                OutlinedButton.icon(
                                  onPressed: _busy ? null : _pick,
                                  icon: const Icon(Icons.upload_file),
                                  label: Text(
                                    _file?.name ??
                                        'Chọn ảnh giấy phép (PNG/JPEG, tối đa 5 MB)',
                                  ),
                                ),
                                const SizedBox(height: 20),
                                if (_error != null)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 16),
                                    child: Text(
                                      _error!,
                                      style: TextStyle(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.error,
                                      ),
                                    ),
                                  ),
                                SizedBox(
                                  width: double.infinity,
                                  child: FilledButton(
                                    onPressed: _busy ? null : _submit,
                                    child: Text(
                                      _busy
                                          ? 'Đang gửi hồ sơ…'
                                          : 'Gửi hồ sơ xét duyệt',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _refresh,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Cập nhật trạng thái'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
