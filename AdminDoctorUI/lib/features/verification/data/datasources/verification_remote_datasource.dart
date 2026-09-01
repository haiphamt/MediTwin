class VerificationRemoteDatasource {
  Future<Map<String, dynamic>> uploadCertificate(String filePath) async {
    await Future.delayed(const Duration(seconds: 2));
    return {'success': true};
  }

  Future<Map<String, dynamic>> getStatus() async {
    await Future.delayed(const Duration(seconds: 1));
    return {'status': 'pending', 'reason': null};
  }
}
