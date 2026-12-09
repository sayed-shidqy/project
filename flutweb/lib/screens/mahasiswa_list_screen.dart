import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/liquid_glass_ui.dart';
import 'mahasiswa_form_screen.dart';

const Map<String, String> _kProdiMap = {
  '1': 'IT',
  '2': 'TRMM',
  '3': 'TRKJ',
};

class MahasiswaListScreen extends StatefulWidget {
  const MahasiswaListScreen({super.key});

  @override
  State<MahasiswaListScreen> createState() => _MahasiswaListScreenState();
}

class _MahasiswaListScreenState extends State<MahasiswaListScreen> {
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
      final list = await _api.fetchMahasiswa(query: _searchController.text);
      if (!mounted) return;
      setState(() {
        _items = list;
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
        'nim': (item as dynamic).nim,
        'nama': (item as dynamic).nama,
        'program_studi_id':
            (item as dynamic).programStudiId ?? (item as dynamic).program_studi_id,
        'prodi_id': (item as dynamic).prodiId ?? (item as dynamic).prodi_id,
        'prodi': (item as dynamic).prodi,
        'program_studi': (item as dynamic).programStudi ?? (item as dynamic).program_studi,
        'kelas': (item as dynamic).kelas,
        'email': (item as dynamic).email,
        'nomor_hp': (item as dynamic).nomorHp ?? (item as dynamic).nomor_hp,
        'jenis_kelamin':
            (item as dynamic).jenisKelamin ?? (item as dynamic).jenis_kelamin,
        'golongan_darah':
            (item as dynamic).golonganDarah ?? (item as dynamic).golongan_darah,
        'tempat_lahir':
            (item as dynamic).tempatLahir ?? (item as dynamic).tempat_lahir,
        'tanggal_lahir':
            (item as dynamic).tanggalLahir ?? (item as dynamic).tanggal_lahir,
      };
    } catch (_) {
      return {};
    }
  }

  String _namaMhs(dynamic item) {
    final m = _asMap(item);
    return (m['nama'] ?? m['nama_lengkap'] ?? 'Tanpa Nama').toString();
  }

  String _nimMhs(dynamic item) {
    final m = _asMap(item);
    return (m['nim'] ?? '-').toString();
  }

  String _formatProdi(Map m) {
    final prodi = m['prodi'];
    if (prodi is String && prodi.trim().isNotEmpty) {
      return prodi.trim();
    }
    if (prodi is Map) {
      final nama = (prodi['nama'] ?? prodi['nama_prodi'] ?? prodi['program_studi'] ?? '').toString().trim();
      if (nama.isNotEmpty) return nama;
    }

    final progStudi = m['program_studi'];
    if (progStudi is String && progStudi.trim().isNotEmpty) {
      return progStudi.trim();
    }
    if (progStudi is Map) {
      final nama = (progStudi['nama'] ?? progStudi['nama_prodi'] ?? progStudi['program_studi'] ?? '').toString().trim();
      if (nama.isNotEmpty) return nama;
    }

    final rawId = m['program_studi_id'] ??
        m['prodi_id'] ??
        (prodi is Map ? prodi['id'] : null) ??
        (progStudi is Map ? progStudi['id'] : null);

    if (rawId == null || rawId.toString().trim().isEmpty) {
      return '';
    }

    final key = rawId.toString().trim();
    final label = _kProdiMap[key];
    return label != null ? '$label (ID: $key)' : 'Prodi ID: $key';
  }

  String _infoTambahan(dynamic item) {
    final m = _asMap(item);
    final prodi = _formatProdi(m);
    final kelas = (m['kelas'] ?? '').toString().trim();
    final golDarah = (m['golongan_darah'] ?? '').toString().trim();
    final email = (m['email'] ?? '').toString().trim();
    final parts = [
      'NIM: ${_nimMhs(m)}',
      if (prodi.isNotEmpty) prodi,
      if (kelas.isNotEmpty) kelas,
      if (golDarah.isNotEmpty) 'Gol. $golDarah',
      if (prodi.isEmpty && kelas.isEmpty && email.isNotEmpty) email,
    ];
    return parts.join(' • ');
  }

  Future _bukaForm({dynamic mahasiswa}) async {
    final mapData = mahasiswa == null ? null : _asMap(mahasiswa);
    final saved = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MahasiswaFormScreen(mahasiswa: mapData),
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
                ? 'Data mahasiswa berhasil diperbarui'
                : 'Data mahasiswa berhasil ditambahkan',
          ),
        ),
      );
    }
  }

  Future _konfirmasiHapus(dynamic item) async {
    final mhs = _asMap(item);
    final id = (mhs['id'] ?? '').toString();
    if (id.isEmpty) return;

    final yakin = await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: GlassTheme.bgGreyMid,
        title: const Text('Hapus Mahasiswa'),
        content: Text('Yakin ingin menghapus ${_namaMhs(mhs)} (${_nimMhs(mhs)})?'),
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
        await _api.deleteMahasiswa(id);
        await _loadData();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: GlassTheme.burgundyAccent,
            content: Text('Data mahasiswa berhasil dihapus'),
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
        title: 'Data Mahasiswa',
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
                    label: 'Cari NIM / Nama / Prodi...',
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
                                  'Belum ada data mahasiswa.',
                                  style: TextStyle(color: GlassTheme.greyText),
                                ),
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.all(14),
                                itemCount: _items.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 10),
                                itemBuilder: (_, index) {
                                  final mhs = _items[index];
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
                                          child: const Icon(Icons.person),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                _namaMhs(mhs),
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.white,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              const SizedBox(height: 3),
                                              Text(
                                                _infoTambahan(mhs),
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
                                              _bukaForm(mahasiswa: mhs),
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete,
                                            color: Colors.redAccent,
                                          ),
                                          onPressed: () =>
                                              _konfirmasiHapus(mhs),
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