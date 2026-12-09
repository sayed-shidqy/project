import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/liquid_glass_ui.dart';

class DosenFormScreen extends StatefulWidget {
  final dynamic dosen;

  const DosenFormScreen({super.key, this.dosen});

  @override
  State<DosenFormScreen> createState() => _DosenFormScreenState();
}

class _DosenFormScreenState extends State<DosenFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _api = ApiService();

  late final TextEditingController _nidnController;
  late final TextEditingController _nipController;
  late final TextEditingController _tmtController;
  late final TextEditingController _namaController;
  late final TextEditingController _pangkatIdController;
  late final TextEditingController _kbkIdController;
  late final TextEditingController _prodiIdController;
  late final TextEditingController _bidangKeilmuanController;
  late final TextEditingController _fotoController;

  String _jenisKelamin = '1';
  late String _jabatanFungsional;
  late String _status;

  bool _saving = false;

  bool get isEditing => widget.dosen != null;

  final List<String> _opsiJabatan = [
    'tenaga pengajar',
    'asisten ahli',
    'lektor',
    'lektor kepala',
    'guru besar',
  ];

  final List<String> _opsiStatus = [
    'aktif',
    'cuti',
    'tugas di instansi lain',
    'nonaktif',
  ];

  String _labelJabatan(String val) {
    switch (val) {
      case 'tenaga pengajar':
        return 'Tenaga Pengajar';
      case 'asisten ahli':
        return 'Asisten Ahli';
      case 'lektor':
        return 'Lektor';
      case 'lektor kepala':
        return 'Lektor Kepala';
      case 'guru besar':
        return 'Guru Besar';
      default:
        return val;
    }
  }

  String _labelStatus(String val) {
    switch (val) {
      case 'aktif':
        return 'Aktif';
      case 'cuti':
        return 'Cuti';
      case 'tugas di instansi lain':
        return 'Tugas Di Instansi Lain';
      case 'nonaktif':
        return 'Nonaktif';
      default:
        return val;
    }
  }

  Map _extractDosenMap(dynamic raw) {
    if (raw == null) return {};
    if (raw is Map) return raw;
    try {
      return {
        'id': (raw as dynamic).id,
        'nidn': (raw as dynamic).nidn,
        'nip': (raw as dynamic).nip,
        'tmt': (raw as dynamic).tmt,
        'nama_lengkap': (raw as dynamic).namaLengkap ?? (raw as dynamic).nama,
        'jenis_kelamin':
            (raw as dynamic).jenisKelamin ?? (raw as dynamic).jenis_kelamin,
        'pangkat_id': (raw as dynamic).pangkatId ?? (raw as dynamic).pangkat_id,
        'kelompok_bidang_keahlian_id':
            (raw as dynamic).kelompokBidangKeahlianId ??
                (raw as dynamic).kelompok_bidang_keahlian_id ??
                (raw as dynamic).kbk_id,
        'program_studi_id':
            (raw as dynamic).programStudiId ?? (raw as dynamic).program_studi_id,
        'bidang_keilmuan':
            (raw as dynamic).bidangKeilmuan ?? (raw as dynamic).bidang_keilmuan,
        'jabatan_fungsional':
            (raw as dynamic).jabatanFungsional ?? (raw as dynamic).jabatan,
        'status': (raw as dynamic).status,
        'foto': (raw as dynamic).foto ?? (raw as dynamic).url_foto,
      };
    } catch (_) {
      return {};
    }
  }

  @override
  void initState() {
    super.initState();
    final d = _extractDosenMap(widget.dosen);
    _nidnController = TextEditingController(text: (d['nidn'] ?? '').toString());
    _nipController = TextEditingController(text: (d['nip'] ?? '').toString());

    final tmtRaw = (d['tmt'] ?? '').toString();
    _tmtController = TextEditingController(
      text: tmtRaw.contains('T') ? tmtRaw.split('T').first : tmtRaw,
    );

    _namaController = TextEditingController(
      text: (d['nama_lengkap'] ?? d['nama'] ?? '').toString(),
    );
    _pangkatIdController = TextEditingController(
      text: (d['pangkat_id'] ?? '').toString(),
    );
    _kbkIdController = TextEditingController(
      text: (d['kelompok_bidang_keahlian_id'] ?? d['kbk_id'] ?? '').toString(),
    );
    _prodiIdController = TextEditingController(
      text: (d['program_studi_id'] ?? '').toString(),
    );
    _bidangKeilmuanController = TextEditingController(
      text: (d['bidang_keilmuan'] ?? '').toString(),
    );
    _fotoController = TextEditingController(
      text: (d['foto'] ?? d['url_foto'] ?? '').toString(),
    );

    final jk = d['jenis_kelamin'];
    if (jk == false || jk == 0 || jk == '0' || jk == 'false' || jk == 'P') {
      _jenisKelamin = '0';
    } else {
      _jenisKelamin = '1';
    }

    final jab = (d['jabatan_fungsional'] ?? d['jabatan'] ?? 'tenaga pengajar')
        .toString()
        .toLowerCase()
        .trim();
    _jabatanFungsional = _opsiJabatan.contains(jab) ? jab : 'tenaga pengajar';

    final st = (d['status'] ?? 'aktif').toString().toLowerCase().trim();
    _status = _opsiStatus.contains(st) ? st : 'aktif';
  }

  @override
  void dispose() {
    _nidnController.dispose();
    _nipController.dispose();
    _tmtController.dispose();
    _namaController.dispose();
    _pangkatIdController.dispose();
    _kbkIdController.dispose();
    _prodiIdController.dispose();
    _bidangKeilmuanController.dispose();
    _fotoController.dispose();
    super.dispose();
  }

  int? _toIntOrNull(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    return int.tryParse(trimmed);
  }

  Future _simpanData() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    final nidn = _nidnController.text.trim();
    final nip = _nipController.text.trim();
    final tmt = _tmtController.text.trim();
    final nama = _namaController.text.trim();
    final bidangKeilmuan = _bidangKeilmuanController.text.trim();
    final foto = _fotoController.text.trim();
    final kbkId = _toIntOrNull(_kbkIdController.text);

    final payload = <String, dynamic>{
      'nidn': nidn.isEmpty ? null : nidn,
      'nip': nip.isEmpty ? null : nip,
      'tmt': tmt.isEmpty ? null : tmt,
      'nama': nama,
      'nama_lengkap': nama,
      'jenis_kelamin': _jenisKelamin == '1' ? 1 : 0,
      'pangkat_id': _toIntOrNull(_pangkatIdController.text),
      'kelompok_bidang_keahlian_id': kbkId,
      'kbk_id': kbkId,
      'program_studi_id': _toIntOrNull(_prodiIdController.text),
      'bidang_keilmuan': bidangKeilmuan.isEmpty ? null : bidangKeilmuan,
      'jabatan_fungsional': _jabatanFungsional,
      'status': _status,
      'foto': foto.isEmpty ? null : foto,
    };

    try {
      if (isEditing) {
        final d = _extractDosenMap(widget.dosen);
        final id = (d['id'] ?? '').toString();
        await _api.updateDosen(id, payload);
      } else {
        await _api.createDosen(payload);
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.redAccent,
          content: Text(e.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: buildGlassAppBar(
        title: isEditing ? 'Edit Dosen' : 'Tambah Dosen',
      ),
      body: LiquidGlassBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: LiquidGlassCard(
              padding: const EdgeInsets.all(18),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    TextFormField(
                      controller: _nidnController,
                      maxLength: 10,
                      style: const TextStyle(color: Colors.white),
                      decoration: glassInputDecoration(
                        label: 'NIDN (maks. 10 digit)',
                        prefixIcon: Icons.badge_outlined,
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _nipController,
                      maxLength: 18,
                      style: const TextStyle(color: Colors.white),
                      decoration: glassInputDecoration(
                        label: 'NIP (maks. 18 digit)',
                        prefixIcon: Icons.credit_card_outlined,
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _tmtController,
                      style: const TextStyle(color: Colors.white),
                      decoration: glassInputDecoration(
                        label: 'TMT (YYYY-MM-DD)',
                        prefixIcon: Icons.calendar_today_outlined,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _namaController,
                      style: const TextStyle(color: Colors.white),
                      decoration: glassInputDecoration(
                        label: 'Nama Lengkap *',
                        prefixIcon: Icons.person_outline,
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Nama lengkap wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      value: _jenisKelamin,
                      isExpanded: true,
                      dropdownColor: GlassTheme.bgGreyMid,
                      style: const TextStyle(color: Colors.white),
                      decoration: glassInputDecoration(
                        label: 'Jenis Kelamin',
                        prefixIcon: Icons.wc,
                      ),
                      items: const [
                        DropdownMenuItem(value: '1', child: Text('Laki-laki')),
                        DropdownMenuItem(value: '0', child: Text('Perempuan')),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _jenisKelamin = val);
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _pangkatIdController,
                      style: const TextStyle(color: Colors.white),
                      decoration: glassInputDecoration(
                        label: 'ID Pangkat',
                        prefixIcon: Icons.military_tech_outlined,
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _kbkIdController,
                      style: const TextStyle(color: Colors.white),
                      decoration: glassInputDecoration(
                        label: 'ID Kelompok Bidang Keahlian',
                        prefixIcon: Icons.category_outlined,
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _prodiIdController,
                      style: const TextStyle(color: Colors.white),
                      decoration: glassInputDecoration(
                        label: 'ID Program Studi',
                        prefixIcon: Icons.account_balance_outlined,
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _bidangKeilmuanController,
                      style: const TextStyle(color: Colors.white),
                      decoration: glassInputDecoration(
                        label: 'Bidang Keilmuan',
                        prefixIcon: Icons.work_outline,
                      ),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      value: _jabatanFungsional,
                      isExpanded: true,
                      dropdownColor: GlassTheme.bgGreyMid,
                      style: const TextStyle(color: Colors.white),
                      decoration: glassInputDecoration(
                        label: 'Jabatan Fungsional',
                        prefixIcon: Icons.school_outlined,
                      ),
                      items: _opsiJabatan
                          .map(
                            (item) => DropdownMenuItem(
                              value: item,
                              child: Text(_labelJabatan(item)),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _jabatanFungsional = val);
                      },
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      value: _status,
                      isExpanded: true,
                      dropdownColor: GlassTheme.bgGreyMid,
                      style: const TextStyle(color: Colors.white),
                      decoration: glassInputDecoration(
                        label: 'Status',
                        prefixIcon: Icons.verified_user_outlined,
                      ),
                      items: _opsiStatus
                          .map(
                            (item) => DropdownMenuItem(
                              value: item,
                              child: Text(_labelStatus(item)),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _status = val);
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _fotoController,
                      style: const TextStyle(color: Colors.white),
                      decoration: glassInputDecoration(
                        label: 'URL Foto (opsional)',
                        prefixIcon: Icons.image_outlined,
                      ),
                      keyboardType: TextInputType.url,
                    ),
                    const SizedBox(height: 22),
                    _saving
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: GlassTheme.burgundySoft,
                            ),
                          )
                        : LiquidGlassButton(
                            label: isEditing ? 'PERBARUI' : 'SIMPAN',
                            icon: Icons.save,
                            onPressed: _simpanData,
                          ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}