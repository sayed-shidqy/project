class Dosen {
  final String id;
  final String nidn;
  final String namaLengkap;
  final String jabatanFungsional;
  final String status;

  Dosen({
    required this.id,
    required this.nidn,
    required this.namaLengkap,
    required this.jabatanFungsional,
    required this.status,
  });

  Dosen copyWith({
    String? id,
    String? nidn,
    String? namaLengkap,
    String? jabatanFungsional,
    String? status,
  }) {
    return Dosen(
      id: id ?? this.id,
      nidn: nidn ?? this.nidn,
      namaLengkap: namaLengkap ?? this.namaLengkap,
      jabatanFungsional: jabatanFungsional ?? this.jabatanFungsional,
      status: status ?? this.status,
    );
  }
}