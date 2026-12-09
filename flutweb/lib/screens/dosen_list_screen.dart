import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/liquid_glass_ui.dart';
import 'dosen_form_screen.dart';

const Map<String, String> _kProdiDosenMap = {
  '1': 'IT',
  '2': 'TRMM',
  '3': 'TRKJ',
};

class DosenListScreen extends StatefulWidget {
  const DosenListScreen({super.key});

  @override
  State<DosenListScreen> createState() => _DosenListScreenState();
}

class _DosenListScreenState extends State<DosenListScreen> {
  final _api = ApiService();
  final _searchController = TextEditingController();

  List _items = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future _loadData() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await _api.fetchDosen(query: _searchController.text);
      if (!mounted) return;
      setState(() {
        _items = list is List ? list : [];
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  Map _asMap(dynamic item) {
    if (item is Map) return item;
    if (item == null) return {};
    try {
      return {
        'id': (item as dynamic).id,
        'nidn': (item as dynamic).nidn,
        'nip': (item as dynamic).nip,
        'tmt': (item as dynamic).tmt,
        'nama_lengkap': (item as dynamic).namaLengkap ?? (item as dynamic).nama,
        'jenis_kelamin':
            (item as dynamic).jenisKelamin ?? (item as dynamic).jenis_kelamin,
        'pangkat_id': (item as dynamic).pangkatId ?? (item as dynamic).pangkat_id,
        'kelompok_bidang_keahlian_id':
            (item as dynamic).kelompokBidangKeahlianId ??
                (item as dynamic).kelompok_bidang_keahlian_id ??
                (item as dynamic).kbk_id,
        'program_studi_id':
            (item as dynamic).programStudiId ?? (item as dynamic).program_studi_id,
        'bidang_keilmuan':
            (item as dynamic).bidangKeilmuan ?? (item as dynamic).bidang_keilmuan,
        'jabatan_fungsional':
            (item as dynamic).jabatanFungsional ?? (item as dynamic).jabatan,
        'status': (item as dynamic).status,
        'foto': (item as dynamic).foto ?? (item as dynamic).url_foto,
      };
    } catch (_) {
      return {};
    }
  }

  String _namaDosen(dynamic item) {
    final d = _asMap(item);
    return (d['nama_lengkap'] ?? d['nama'] ?? 'Tanpa Nama').toString();
  }

  String _ekstrakId(dynamic directId, dynamic relasi, {Map<String, String>? map}) {
    dynamic idVal = directId;
    String namaVal = '';

    if (relasi is String && relasi.trim().isNotEmpty) {
      namaVal = relasi.trim();
    } else if (relasi is Map) {
      if (idVal == null || idVal.toString().trim().isEmpty) {
        idVal = relasi['id'];
      }
      namaVal = (relasi['nama'] ?? relasi['nama_prodi'] ?? relasi['program_studi'] ?? '')
          .toString()
          .trim();
    }

    final key = (idVal == null || idVal.toString().trim().isEmpty)
        ? ''
        : idVal.toString().trim();

    if (namaVal.isNotEmpty && key.isNotEmpty) return '$namaVal ($key)';
    if (namaVal.isNotEmpty) return namaVal;
    if (key.isEmpty) return '';
    if (map != null && map.containsKey(key)) return '${map[key]} ($key)';
    return key;
  }

  String _infoDosen(dynamic item) {
    final d = _asMap(item);
    final nidn = (d['nidn'] ?? '').toString().trim();
    final nip = (d['nip'] ?? '').toString().trim();
    final pangkat = _ekstrakId(d['pangkat_id'], d['pangkat']);
    final kbk = _ekstrakId(
      d['kelompok_bidang_keahlian_id'] ?? d['kbk_id'],
      d['kelompok_bidang_keahlian'] ?? d['kbk'],
    );
    final prodi = _ekstrakId(
      d['program_studi_id'] ?? d['prodi_id'],
      d['program_studi'] ?? d['prodi'],
      map: _kProdiDosenMap,
    );
    final bidang = (d['bidang_keilmuan'] ?? '').toString().trim();
    final jabatan = (d['jabatan_fungsional'] ?? d['jabatan'] ?? '').toString().trim();
    final status = (d['status'] ?? '').toString().trim();

    final parts = [
      if (nidn.isNotEmpty) 'NIDN: $nidn',
      if (nip.isNotEmpty) 'NIP: $nip',
      if (pangkat.isNotEmpty) 'Pangkat: $pangkat',
      if (kbk.isNotEmpty) 'KBK: $kbk',
      if (prodi.isNotEmpty) 'Prodi: $prodi',
      if (bidang.isNotEmpty) bidang,
      if (jabatan.isNotEmpty) jabatan,
      if (status.isNotEmpty) status,
    ];
    return parts.isEmpty ? '-' : parts.join(' • ');
  }

  Future _bukaForm({dynamic dosen}) async {
    final mapData = dosen == null ? null : _asMap(dosen);
    final saved = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DosenFormScreen(dosen: mapData),
      ),
    );
    if (saved == true) {
      await _loadData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: GlassTheme.burgundyAccent,
          content: Text(
            mapData != null
                ? 'Data dosen berhasil diperbarui'
                : 'Data dosen berhasil ditambahkan',
          ),
        ),
      );
    }
  }

  Future _konfirmasiHapus(dynamic item) async {
    final dsn = _asMap(item);
    final id = (dsn['id'] ?? '').toString();
    if (id.isEmpty) return;

    final yakin = await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: GlassTheme.bgGreyMid,
        title: const Text('Hapus Dosen'),
        content: Text('Yakin ingin menghapus data ${_namaDosen(dsn)}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal', style: TextStyle(color: GlassTheme.greyText)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: GlassTheme.burgundyAccent),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (yakin == true) {
      try {
        await _api.deleteDosen(id);
        await _loadData();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: GlassTheme.burgundyAccent,
            content: Text('Data dosen berhasil dihapus'),
          ),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.redAccent,
            content: Text(e.toString().replaceFirst('Exception: ', '')),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: buildGlassAppBar(
        title: 'Data Dosen',
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadData,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: GlassTheme.burgundyAccent,
        foregroundColor: Colors.white,
        onPressed: () => _bukaForm(),
        child: const Icon(Icons.add),
      ),
      body: LiquidGlassBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
                child: TextField(
                  controller: _searchController,
                  style: const TextStyle(color: Colors.white),
                  onSubmitted: (_) => _loadData(),
                  decoration: glassInputDecoration(
                    label: 'Cari NIDN / NIP / Nama Dosen...',
                    prefixIcon: Icons.search,
                  ).copyWith(
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.send, color: GlassTheme.burgundySoft),
                      onPressed: _loadData,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: _loading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: GlassTheme.burgundySoft,
                        ),
                      )
                    : _error != null
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: LiquidGlassCard(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      _error!,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(color: Colors.white),
                                    ),
                                    const SizedBox(height: 12),
                                    LiquidGlassButton(
                                      label: 'Coba Lagi',
                                      icon: Icons.refresh,
                                      onPressed: _loadData,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                        : _items.isEmpty
                            ? const Center(
                                child: Text(
                                  'Belum ada data dosen.',
                                  style: TextStyle(color: GlassTheme.greyText),
                                ),
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.all(14),
                                itemCount: _items.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 10),
                                itemBuilder: (_, index) {
                                  final dsn = _items[index];
                                  return LiquidGlassCard(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 10,
                                    ),
                                    child: Row(
                                      children: [
                                        CircleAvatar(
                                          backgroundColor: GlassTheme.burgundyAccent
                                              .withValues(alpha: 0.45),
                                          foregroundColor: Colors.white,
                                          child: const Icon(Icons.badge),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                _namaDosen(dsn),
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.white,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              const SizedBox(height: 3),
                                              Text(
                                                _infoDosen(dsn),
                                                style: const TextStyle(
                                                  color: GlassTheme.greyText,
                                                  fontSize: 12.5,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.edit,
                                            color: GlassTheme.burgundySoft,
                                          ),
                                          onPressed: () =>
                                              _bukaForm(dosen: dsn),
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete,
                                            color: Colors.redAccent,
                                          ),
                                          onPressed: () =>
                                              _konfirmasiHapus(dsn),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}