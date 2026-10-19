import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/community_provider.dart';
import '../widgets/community_widgets.dart';
import '../../domain/models/community_models.dart';

final _doctorProvider = FutureProvider.autoDispose
    .family<CommunityDoctor?, String>((ref, id) async {
      final doctors = await ref.watch(communityDoctorsProvider.future);
      for (final doctor in doctors) {
        if (doctor.id == id) return doctor;
      }
      return null;
    });

class DoctorProfileScreen extends ConsumerStatefulWidget {
  const DoctorProfileScreen({
    super.key,
    required this.doctorId,
    required this.doctorName,
    required this.specialty,
  });
  final String doctorId;
  final String doctorName;
  final String specialty;
  @override
  ConsumerState<DoctorProfileScreen> createState() =>
      _DoctorProfileScreenState();
}

class _DoctorProfileScreenState extends ConsumerState<DoctorProfileScreen> {
  bool _busy = false;
  Future<void> _connect() async {
    setState(() => _busy = true);
    try {
      final conversation = await ref
          .read(communityRepositoryProvider)
          .startConversation(widget.doctorId);
      ref.invalidate(communityConversationsProvider);
      if (mounted) context.push('/chat/${conversation.id}');
    } catch (error) {
      if (mounted) showCommunityError(context, error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Hồ sơ bác sĩ')),
    body: ref
        .watch(_doctorProvider(widget.doctorId))
        .when(
          loading: () => const CommunityStatusView(loading: true),
          error: (error, _) => CommunityStatusView(
            message: error.toString(),
            onRetry: () async {
              ref.invalidate(communityDoctorsProvider);
              ref.invalidate(_doctorProvider(widget.doctorId));
            },
          ),
          data: (doctor) => doctor == null
              ? const CommunityStatusView(
                  message: 'Bác sĩ không còn khả dụng để tư vấn.',
                )
              : Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.verified_outlined, size: 48),
                      const SizedBox(height: 16),
                      Text(
                        doctor.name,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      const Text('Bác sĩ đã được quản trị viên xác minh'),
                      const SizedBox(height: 24),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.medical_services_outlined),
                        title: Text(doctor.specialty),
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.local_hospital_outlined),
                        title: Text(doctor.hospital),
                      ),
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        onPressed: _busy ? null : _connect,
                        icon: const Icon(Icons.chat_bubble_outline),
                        label: Text(
                          _busy ? 'Đang kết nối…' : 'Gửi yêu cầu tư vấn',
                        ),
                      ),
                    ],
                  ),
                ),
        ),
  );
}
