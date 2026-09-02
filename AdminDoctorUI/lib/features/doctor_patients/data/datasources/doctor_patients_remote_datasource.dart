class DoctorPatientsRemoteDatasource {
  Future<List<Map<String, dynamic>>> getPatients() async {
    await Future.delayed(const Duration(milliseconds: 800));
    return [
      {
        'id': 'p1',
        'name': 'Nguyễn Văn A',
        'email': 'a@gmail.com',
        'age': 35,
        'gender': 'Nam',
        'lastVisit': '2026-07-10',
      },
      {
        'id': 'p2',
        'name': 'Trần Thị B',
        'email': 'b@gmail.com',
        'age': 28,
        'gender': 'Nữ',
        'lastVisit': '2026-07-08',
      },
    ];
  }
}
