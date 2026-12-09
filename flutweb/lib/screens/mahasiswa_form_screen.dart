import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/liquid_glass_ui.dart';

class MahasiswaFormScreen extends StatefulWidget {
  final dynamic mahasiswa;

  const MahasiswaFormScreen({super.key, this.mahasiswa});

  @override
  State<MahasiswaFormScreen> createState() => _MahasiswaFormScreenState();
}

class _MahasiswaFormScreenState extends State<MahasiswaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _api = ApiService();

  late final TextEditingController _nimController;
  late final TextEditingController _namaController;
  late final TextEditingController _prodiIdController;
  late final TextEditingController _emailController;
  late final TextEditingController _hpController;
  late final TextEditingController _tempatLahirController;
  late final TextEditingController _tanggalLahirController;
  String _jenisKelamin = '1';
  String _golonganDarah = '';

  bool _saving = false;

  bool get isEditing => widget.mahasiswa != null;

  Map _extractMap(dynamic raw) {
    if (raw == null) return {};
    if (raw is Map) return raw;
    try {
      return {
        'id': (raw as dynamic).id,
        'nim': (raw as dynamic).nim,
        'nama': (raw as dynamic).nama,
        'email': (raw as dynamic).email,
        'nomor_hp': (raw as dynamic).nomorHp ?? (raw as dynamic).nomor_hp,
        'program_studi_id':
            (raw as dynamic).programStudiId ?? (raw as dynamic).program_studi_id,
        'jenis_kelamin':
            (raw as dynamic).jenisKelamin ?? (raw as dynamic).jenis_kelamin,
        'tempat_lahir':
            (raw as dynamic).tempatLahir ?? (raw as dynamic).tempat_lahir,
        'tanggal_lahir':
            (raw as dynamic).tanggalLahir ?? (raw as dynamic).tanggal_lahir,
        'golongan_darah':
            (raw as dynamic).golonganDarah ?? (raw as dynamic).golongan_darah,
      };
    } catch (_) {
      return {};
    }
  }

  @override
  void initState() {
    super.initState();
    final m = _extractMap(widget.mahasiswa);
    _nimController = TextEditingController(text: (m['nim'] ?? '').toString());
    _namaController = TextEditingController(text: (m['nama'] ?? '').toString());
    _prodiIdController = TextEditingController(
      text: (m['program_studi_id'] ?? '1').toString(),
    );
    _emailController = TextEditingController(
      text: (m['email'] ?? '').toString(),
    );
    _hpController = TextEditingController(
      text: (m['nomor_hp'] ?? '').toString(),
    );
    _tempatLahirController = TextEditingController(
      text: (m['tempat_lahir'] ?? '').toString(),
    );
    final tglRaw = (m['tanggal_lahir'] ?? '').toString();
    _tanggalLahirController = TextEditingController(
      text: tglRaw.contains('T') ? tglRaw.split('T').first : tglRaw,
    );

    final jk = m['jenis_kelamin'];
    if (jk == false || jk == 0 || jk == '0' || jk == 'false') {
      _jenisKelamin = '0';
    } else {
      _jenisKelamin = '1';
    }

    final gd = (m['golongan_darah'] ?? '').toString().toUpperCase().trim();
    _golonganDarah = ['A', 'B', 'AB', 'O'].contains(gd) ? gd : '';
  }

  @override
  void dispose() {
    _nimController.dispose();
    _namaController.dispose();
    _prodiIdController.dispose();
    _emailController.dispose();
    _hpController.dispose();
    _tempatLahirController.dispose();
    _tanggalLahirController.dispose();
    super.dispose();
  }

  String _resolveEmail(String nim) {
    final raw = _emailController.text.trim();
    if (raw.isNotEmpty) return raw;
    if (nim.length >= 3) {
      return 'mahasiswa_${nim.substring(nim.length - 3)}@student.pnl.ac.id';
    }
    return 'mahasiswa_$nim@student.pnl.ac.id';
  }

  Future _simpanData() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    final nim = _nimController.text.trim();
    final nama = _namaController.text.trim();
    final email = _resolveEmail(nim);
    final prodiId = int.tryParse(_prodiIdController.text.trim()) ?? 1;

    final payload = <String, dynamic>{
      'nim': nim,
      'nama': nama,
      'program_studi_id': prodiId,
      'email': email,
      'nomor_hp': _hpController.text.trim(),
      'jenis_kelamin': _jenisKelamin == '1' ? 1 : 0,
      'golongan_darah': _golonganDarah.isEmpty ? null : _golonganDarah,
      'tempat_lahir': _tempatLahirController.text.trim(),
      'tanggal_lahir': _tanggalLahirController.text.trim(),
    };

    try {
      if (isEditing) {
        final m = _extractMap(widget.mahasiswa);
        final id = (m['id'] ?? '').toString();
        await _api.updateMahasiswa(id, payload);
      } else {
        await _api.createMahasiswa(payload);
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
        title: isEditing ? 'Edit Mahasiswa' : 'Tambah Mahasiswa',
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
                      controller: _nimController,
                      style: const TextStyle(color: Colors.white),
                      decoration: glassInputDecoration(
                        label: 'NIM',
                        prefixIcon: Icons.tag,
                      ),
                      keyboardType: TextInputType.number,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'NIM wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _namaController,
                      style: const TextStyle(color: Colors.white),
                      decoration: glassInputDecoration(
                        label: 'Nama Lengkap',
                        prefixIcon: Icons.person_outline,
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Nama lengkap wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _prodiIdController,
                      style: const TextStyle(color: Colors.white),
                      decoration: glassInputDecoration(
                        label: 'ID Program Studi',
                        prefixIcon: Icons.school_outlined,
                      ),
                      keyboardType: TextInputType.number,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'ID Program Studi wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _emailController,
                      style: const TextStyle(color: Colors.white),
                      decoration: glassInputDecoration(
                        label: 'Email',
                        prefixIcon: Icons.mail_outline,
                      ),
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _hpController,
                      style: const TextStyle(color: Colors.white),
                      decoration: glassInputDecoration(
                        label: 'Nomor HP',
                        prefixIcon: Icons.phone_android,
                      ),
                      keyboardType: TextInputType.phone,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Nomor HP wajib diisi'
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
                    DropdownButtonFormField<String>(
                      value: _golonganDarah,
                      isExpanded: true,
                      dropdownColor: GlassTheme.bgGreyMid,
                      style: const TextStyle(color: Colors.white),
                      decoration: glassInputDecoration(
                        label: 'Golongan Darah (opsional)',
                        prefixIcon: Icons.bloodtype_outlined,
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: '',
                          child: Text(
                            'Kosongkan',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        DropdownMenuItem(value: 'A', child: Text('A')),
                        DropdownMenuItem(value: 'B', child: Text('B')),
                        DropdownMenuItem(value: 'AB', child: Text('AB')),
                        DropdownMenuItem(value: 'O', child: Text('O')),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _golonganDarah = val);
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _tempatLahirController,
                      style: const TextStyle(color: Colors.white),
                      decoration: glassInputDecoration(
                        label: 'Tempat Lahir',
                        prefixIcon: Icons.location_city_outlined,
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Tempat lahir wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _tanggalLahirController,
                      style: const TextStyle(color: Colors.white),
                      decoration: glassInputDecoration(
                        label: 'Tanggal Lahir (YYYY-MM-DD)',
                        prefixIcon: Icons.calendar_today_outlined,
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Tanggal lahir wajib diisi'
                          : null,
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