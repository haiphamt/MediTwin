import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/admin_api.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/admin_data_widgets.dart';

class VerificationListScreen extends ConsumerStatefulWidget {
  const VerificationListScreen({super.key});
  @override
  ConsumerState<VerificationListScreen> createState() =>
      _VerificationListScreenState();
}

class _VerificationListScreenState
    extends ConsumerState<VerificationListScreen> {
  List<Map<String, dynamic>> _doctors = [];
  final _viewed = <String>{};
  bool _loading = true;
  String? _busyId;
  String? _error;
  String _status = 'pending';
  int _offset = 0;
  int _requestId = 0;
  static const _limit = 30;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final requestId = ++_requestId;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await ref
          .read(adminApiProvider)
          .get(
            '/admin/doctor-verifications',
            query: {
              'status': _status,
              'offset': '$_offset',
              'limit': '$_limit',
            },
          );
      if (mounted && requestId == _requestId) {
        setState(
          () => _doctors = (data as List)
              .map((e) => Map<String, dynamic>.from(e as Map))
              .toList(),
        );
      }
    } catch (error) {
      if (mounted && requestId == _requestId) {
        setState(() => _error = error.toString());
      }
    } finally {
      if (mounted && requestId == _requestId) setState(() => _loading = false);
    }
  }

  Future<void> _evidence(Map<String, dynamic> doctor) async {
    final id = doctor['id'].toString();
    setState(() => _busyId = id);
    try {
      final bytes = await ref
          .read(adminApiProvider)
          .getBytes('/admin/doctor-verifications/$id/evidence');
      if (!mounted) return;
      final image = MemoryImage(bytes);
      var readable = true;
      await precacheImage(image, context, onError: (_, _) => readable = false);
      if (!readable) {
        throw const AdminApiException(
          'Không thể đọc ảnh giấy phép. Vui lòng yêu cầu bác sĩ gửi lại.',
        );
      }
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => Dialog(
          child: SizedBox(
            width: 900,
            height: MediaQuery.sizeOf(context).height * .85,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Giấy phép hành nghề',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Đóng',
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: InteractiveViewer(
                    minScale: .5,
                    maxScale: 5,
                    child: Image(
                      image: image,
                      fit: BoxFit.contain,
                      semanticLabel: 'Giấy phép do bác sĩ cung cấp',
                      errorBuilder: (_, _, _) => const Center(
                        child: Text(
                          'Không thể đọc ảnh giấy phép. Vui lòng yêu cầu bác sĩ gửi lại.',
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      if (mounted) {
        setState(() => _viewed.add(doctor['evidence_id'].toString()));
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _review(Map<String, dynamic> doctor, String action) async {
    final label = switch (action) {
      'approve' => 'Duyệt hồ sơ',
      'reject' => 'Từ chối hồ sơ',
      _ => 'Đình chỉ xác minh',
    };
    final reason = await askAdminReason(
      context,
      title: '$label?',
      description: action == 'approve'
          ? 'Xác nhận giấy phép và thông tin bác sĩ đã được kiểm tra. Huy hiệu xác minh sẽ hiển thị trên cộng đồng.'
          : 'Trạng thái xác minh và quyền bác sĩ trên cộng đồng sẽ được cập nhật ngay.',
      action: label,
      requiredReason: action != 'approve',
    );
    if (reason == null || !mounted) return;
    setState(() => _busyId = doctor['id'].toString());
    try {
      await ref.read(adminApiProvider).post(
        '/admin/doctor-verifications/${doctor['id']}/review',
        {
          'action': action,
          'reason': reason,
          if (action == 'approve') ...{
            'expected_evidence_id': doctor['evidence_id'],
            'expected_updated_at': doctor['updated_at'],
          },
        },
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã cập nhật trạng thái xác minh.')),
      );
      await _load();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
        if (error is AdminApiException && error.statusCode == 409) {
          await _load();
        }
      }
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: _load,
    child: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text(
          'Kiểm tra thông tin và giấy phép trước khi cấp huy hiệu bác sĩ đã xác minh.',
          style: TextStyle(color: AppColors.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final entry in {
              'pending': 'Chờ xác minh',
              'verified': 'Đã xác minh',
              'rejected': 'Đã từ chối',
              'suspended': 'Đã đình chỉ',
            }.entries)
              ChoiceChip(
                label: Text(entry.value),
                selected: _status == entry.key,
                onSelected: _busyId != null
                    ? null
                    : (_) {
                        setState(() {
                          _status = entry.key;
                          _offset = 0;
                        });
                        _load();
                      },
              ),
            IconButton(
              tooltip: 'Tải lại hồ sơ',
              onPressed: _loading || _busyId != null ? null : _load,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        const SizedBox(height: 24),
        if (_loading) const LinearProgressIndicator(),
        if (_error != null)
          AdminErrorPanel(error: _error!, onRetry: _load)
        else if (!_loading && _doctors.isEmpty)
          const AdminEmptyState(
            title: 'Chưa có hồ sơ trong bộ lọc này',
            message: 'Hồ sơ thật do bác sĩ gửi sẽ xuất hiện tại đây.',
          )
        else if (!_loading)
          ..._doctors.map(_doctorCard),
        if (!_loading && _error == null)
          Wrap(
            spacing: 16,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton(
                onPressed: _offset > 0 && _busyId == null
                    ? () {
                        setState(() => _offset -= _limit);
                        _load();
                      }
                    : null,
                child: const Text('Trang trước'),
              ),
              Text('Trang ${_offset ~/ _limit + 1}'),
              OutlinedButton(
                onPressed: _doctors.length == _limit && _busyId == null
                    ? () {
                        setState(() => _offset += _limit);
                        _load();
                      }
                    : null,
                child: const Text('Trang sau'),
              ),
            ],
          ),
      ],
    ),
  );

  Widget _doctorCard(Map<String, dynamic> doctor) {
    final hasEvidence = doctor['evidence_id'] != null;
    final viewed = _viewed.contains(doctor['evidence_id'].toString());
    final verified = doctor['status'] == 'verified';
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                doctor['display_name']?.toString() ?? '',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              SelectableText('Email: ${doctor['email'] ?? ''}'),
              SelectableText(
                'Số giấy phép: ${doctor['license_number'] ?? 'Chưa cung cấp'}',
              ),
              Text('Chuyên khoa: ${doctor['specialty'] ?? 'Chưa cung cấp'}'),
              Text(
                'Nơi công tác: ${doctor['hospital_name'] ?? 'Chưa cung cấp'}',
              ),
              if (doctor['verified_at'] != null)
                Text('Xác minh: ${adminDate(doctor['verified_at'])}'),
              if ((doctor['reject_reason']?.toString() ?? '').isNotEmpty)
                Text('Lý do: ${doctor['reject_reason']}'),
              const SizedBox(height: 20),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: hasEvidence && _busyId == null
                        ? () => _evidence(doctor)
                        : null,
                    icon: const Icon(Icons.image_outlined),
                    label: const Text('Xem giấy phép'),
                  ),
                  if (!verified)
                    ElevatedButton.icon(
                      onPressed:
                          hasEvidence &&
                              viewed &&
                              doctor['updated_at'] != null &&
                              _busyId == null
                          ? () => _review(doctor, 'approve')
                          : null,
                      icon: const Icon(Icons.verified_outlined),
                      label: const Text('Duyệt hồ sơ'),
                    ),
                  if (doctor['status'] == 'pending')
                    OutlinedButton(
                      onPressed: _busyId == null
                          ? () => _review(doctor, 'reject')
                          : null,
                      child: const Text('Từ chối'),
                    ),
                  if (verified)
                    OutlinedButton(
                      onPressed: _busyId == null
                          ? () => _review(doctor, 'suspend')
                          : null,
                      child: const Text('Đình chỉ xác minh'),
                    ),
                  if (_busyId == doctor['id'].toString())
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                ],
              ),
              if (!verified)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    hasEvidence
                        ? 'Xem giấy phép trước khi duyệt hồ sơ.'
                        : 'Chưa có giấy phép đính kèm. Chưa thể duyệt hồ sơ.',
                    style: const TextStyle(color: AppColors.onSurfaceVariant),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
