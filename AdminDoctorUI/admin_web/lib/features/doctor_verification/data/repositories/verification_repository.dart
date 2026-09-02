import '../models/verification_request_model.dart';

class AdminVerificationRepository {
  Future<List<VerificationRequest>> getPendingRequests() async {
    await Future.delayed(const Duration(milliseconds: 800));
    return [
      VerificationRequest(
        id: 'req_1',
        name: 'Trần Văn B',
        email: 'tranvanb@gmail.com',
        submittedAt: DateTime.now().subtract(const Duration(days: 1)),
        certificateUrl:
            'https://images.unsplash.com/photo-1612349317150-e413f6a5b16d?auto=format&fit=crop&w=400&q=80',
      ),
      VerificationRequest(
        id: 'req_2',
        name: 'Lê Thị C',
        email: 'lethic@yahoo.com',
        submittedAt: DateTime.now().subtract(const Duration(hours: 5)),
        certificateUrl:
            'https://images.unsplash.com/photo-1576091160399-112ba8d25d1d?auto=format&fit=crop&w=400&q=80',
      ),
    ];
  }

  Future<void> updateVerificationStatus(
    String id,
    String status, {
    String? reason,
  }) async {
    await Future.delayed(const Duration(seconds: 1)); // Mock PATCH
  }
}
