import '../models/mahasiswa.dart';
import '../models/dosen.dart';

class KampusService {
  static final KampusService _instance = KampusService._internal();
  factory KampusService() => _instance;
  KampusService._internal();

  final List<Mahasiswa> _mahasiswaList = [
    Mahasiswa(
      id: 'mhs-1',
      nim: '2024573010001',
      namaLengkap: 'Ahmad Fauzi',
      prodi: 'TRKJ',
      kelas: 'TRKJ-3C',
    ),
    Mahasiswa(
      id: 'mhs-2',
      nim: '2024573010002',
      namaLengkap: 'Nadia Putri',
      prodi: 'TRKJ',
      kelas: 'TRKJ-3C',
    ),
  ];

  final List<Dosen> _dosenList = [
    Dosen(
      id: 'dsn-1',
      nidn: '198905102022031006',
      namaLengkap: 'Muhammad Davi, S.Kom., M.Cs.',
      jabatanFungsional: 'lektor',
      status: 'aktif',
    ),
    Dosen(
      id: 'dsn-2',
      nidn: '199104222023042001',
      namaLengkap: 'Rina Marlina, M.T.',
      jabatanFungsional: 'asisten ahli',
      status: 'aktif',
    ),
  ];

  // --- CRUD MAHASISWA ---
  List<Mahasiswa> getMahasiswa() => List.unmodifiable(_mahasiswaList);

  void addMahasiswa(Mahasiswa mhs) {
    _mahasiswaList.add(mhs);
  }

  void updateMahasiswa(Mahasiswa updated) {
    final index = _mahasiswaList.indexWhere((item) => item.id == updated.id);
    if (index != -1) {
      _mahasiswaList[index] = updated;
    }
  }

  void deleteMahasiswa(String id) {
    _mahasiswaList.removeWhere((item) => item.id == id);
  }

  // --- CRUD DOSEN ---
  List<Dosen> getDosen() => List.unmodifiable(_dosenList);

  void addDosen(Dosen dsn) {
    _dosenList.add(dsn);
  }

  void updateDosen(Dosen updated) {
    final index = _dosenList.indexWhere((item) => item.id == updated.id);
    if (index != -1) {
      _dosenList[index] = updated;
    }
  }

  void deleteDosen(String id) {
    _dosenList.removeWhere((item) => item.id == id);
  }
}