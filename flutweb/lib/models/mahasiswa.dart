class Mahasiswa {
  final String id;
  final String nim;
  final String namaLengkap;
  final String prodi;
  final String kelas;

  Mahasiswa({
    required this.id,
    required this.nim,
    required this.namaLengkap,
    required this.prodi,
    required this.kelas,
  });

  Mahasiswa copyWith({
    String? id,
    String? nim,
    String? namaLengkap,
    String? prodi,
    String? kelas,
  }) {
    return Mahasiswa(
      id: id ?? this.id,
      nim: nim ?? this.nim,
      namaLengkap: namaLengkap ?? this.namaLengkap,
      prodi: prodi ?? this.prodi,
      kelas: kelas ?? this.kelas,
    );
  }
}