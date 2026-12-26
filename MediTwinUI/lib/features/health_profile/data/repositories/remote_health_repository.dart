import '../../../../core/auth/auth_session.dart';
import '../../domain/models/health_profile_model.dart';
import '../../domain/models/lab_result_model.dart';
import '../../domain/models/vaccine_model.dart';
import '../../domain/repositories/health_profile_repository.dart';
import '../../domain/repositories/health_records_repository.dart';

class RemoteHealthRepository
    implements HealthProfileRepository, HealthRecordsRepository {
  RemoteHealthRepository({AuthSession? session})
    : _session = session ?? authSession;
  final AuthSession _session;

  @override
  Future<HealthProfileModel> getProfile() async =>
      _profile(await _session.request('GET', '/health/profile') as Map);

  @override
  Future<HealthProfileModel> updateProfile(HealthProfileModel profile) async =>
      _profile(
        await _session.request(
              'PATCH',
              '/health/profile',
              body: {
                'heightCm': profile.height > 0 ? profile.height : null,
                'weightKg': profile.weight > 0 ? profile.weight : null,
                'bloodType': profile.bloodType.isEmpty
                    ? null
                    : profile.bloodType,
                'allergies': profile.allergies,
                'conditions': profile.conditions,
              },
            )
            as Map,
      );

  HealthProfileModel _profile(Map data) => HealthProfileModel(
    id: data['id'] as String,
    userId: data['userId'] as String,
    height: (data['heightCm'] as num?)?.toDouble() ?? 0,
    weight: (data['weightKg'] as num?)?.toDouble() ?? 0,
    bloodType: data['bloodType'] as String? ?? '',
    allergies: (data['allergies'] as List).cast<String>(),
    conditions: (data['conditions'] as List).cast<String>(),
    lastUpdated: DateTime.parse(data['updatedAt'] as String),
  );

  @override
  Future<List<VaccineModel>> getVaccines() async {
    final rows = await _session.request('GET', '/health/vaccinations') as List;
    return rows.map((entry) {
      final data = entry as Map;
      return VaccineModel(
        id: data['id'] as String,
        name: data['name'] as String,
        date: DateTime.parse(data['date'] as String),
        dose: data['dose'] as String,
        isScheduled: data['isScheduled'] as bool,
        location: data['location'] as String?,
        batch: data['batch'] as String?,
        doctor: data['doctor'] as String?,
        reactions: data['reactions'] as String?,
      );
    }).toList();
  }

  @override
  Future<void> addVaccine(VaccineModel vaccine) async {
    await _session.request(
      'POST',
      '/health/vaccinations',
      body: {
        'id': vaccine.id,
        'name': vaccine.name,
        'date': _date(vaccine.date),
        'dose': vaccine.dose,
        'isScheduled': vaccine.isScheduled,
        'location': vaccine.location,
        'batch': vaccine.batch,
        'doctor': vaccine.doctor,
        'reactions': vaccine.reactions,
      },
    );
  }

  @override
  Future<void> deleteVaccine(String id) async {
    await _session.request('DELETE', '/health/vaccinations/$id');
  }

  @override
  Future<List<LabResultModel>> getLabResults() async {
    final rows = await _session.request('GET', '/health/lab-results') as List;
    return rows.map((entry) {
      final data = entry as Map;
      return LabResultModel(
        id: data['id'] as String,
        title: data['title'] as String,
        date: DateTime.parse(data['date'] as String),
        summary: data['summary'] as String,
        status: switch (data['status']) {
          'normal' => 'Bình thường',
          'abnormal' => 'Bất thường',
          _ => 'Chưa phân loại',
        },
        doctorName: data['doctorName'] as String?,
        labCenter: data['labCenter'] as String?,
      );
    }).toList();
  }

  @override
  Future<void> addLabResult(LabResultModel result) async {
    await _session.request(
      'POST',
      '/health/lab-results',
      body: {
        'id': result.id,
        'title': result.title,
        'date': _date(result.date),
        'summary': result.summary,
        'status': switch (result.status) {
          'Bình thường' || 'Normal' => 'normal',
          'Bất thường' || 'Abnormal' => 'abnormal',
          _ => 'unspecified',
        },
        'doctorName': result.doctorName,
        'labCenter': result.labCenter,
      },
    );
  }

  @override
  Future<void> deleteLabResult(String id) async {
    await _session.request('DELETE', '/health/lab-results/$id');
  }

  String _date(DateTime value) => value.toIso8601String().split('T').first;
}
