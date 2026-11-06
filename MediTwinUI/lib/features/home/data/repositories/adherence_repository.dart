import '../../../../core/auth/auth_session.dart';
import '../../domain/models/adherence_summary.dart';

class AdherenceRepository {
  AdherenceRepository({AuthSession? session})
    : _session = session ?? authSession;
  final AuthSession _session;

  Future<AdherenceSummary> fetch(String profileId) async {
    final json = await _session.request(
      'GET',
      '/medications/adherence',
      query: {'profileID': profileId, 'timezone': 'Asia/Ho_Chi_Minh'},
    );
    return AdherenceSummary.fromJson(Map<String, dynamic>.from(json as Map));
  }
}
