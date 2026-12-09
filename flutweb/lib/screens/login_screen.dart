import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/liquid_glass_ui.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _api = ApiService();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _rememberAccount = true;
  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _errorMsg;
  List<SavedAccount> _savedAccounts = [];

  @override
  void initState() {
    super.initState();
    _loadSavedAccounts();
  }

  Future<void> _loadSavedAccounts() async {
    final list = await _api.getSavedAccounts();
    if (!mounted) return;
    setState(() => _savedAccounts = list);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin({String? emailOverride, String? passOverride}) async {
    final email = (emailOverride ?? _emailController.text).trim();
    final pass = passOverride ?? _passwordController.text;

    if (emailOverride == null && passOverride == null) {
      if (!_formKey.currentState!.validate()) return;
    }

    setState(() {
      _isLoading = true;
      _errorMsg = null;
    });

    final result = await _api.login(
      email: email,
      password: pass,
      rememberAccount: _rememberAccount,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (!result.success) {
      setState(() => _errorMsg = result.message);
      return;
    }

    await _loadSavedAccounts();
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => HomeScreen(user: result.user)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LiquidGlassBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LiquidGlassCard(
                    padding: const EdgeInsets.all(22),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Login Laraweb',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'laraweb.tik-pnl.my.id • JWT Auth',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: GlassTheme.greyText,
                            ),
                          ),
                          const SizedBox(height: 22),
                          if (_errorMsg != null) ...[
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.redAccent.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: Colors.redAccent.withValues(alpha: 0.6),
                                ),
                              ),
                              child: Text(
                                _errorMsg!,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12.5,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                          ],
                          TextFormField(
                            controller: _emailController,
                            style: const TextStyle(color: Colors.white),
                            decoration: glassInputDecoration(
                              label: 'Email',
                              prefixIcon: Icons.email,
                            ),
                            keyboardType: TextInputType.emailAddress,
                            validator: (v) {
                              final s = (v ?? '').trim();
                              if (s.isEmpty) return 'Email wajib diisi';
                              if (!s.contains('@')) return 'Format email salah';
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _passwordController,
                            style: const TextStyle(color: Colors.white),
                            obscureText: _obscurePassword,
                            decoration: glassInputDecoration(
                              label: 'Password',
                              prefixIcon: Icons.lock,
                            ).copyWith(
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: GlassTheme.greyText,
                                ),
                                onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                              ),
                            ),
                            validator: (v) => (v == null || v.isEmpty)
                                ? 'Password wajib diisi'
                                : null,
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Checkbox(
                                value: _rememberAccount,
                                activeColor: GlassTheme.burgundyAccent,
                                onChanged: (val) => setState(
                                  () => _rememberAccount = val ?? true,
                                ),
                              ),
                              const Expanded(
                                child: Text(
                                  'Simpan akun agar mudah dibuka kalau lupa',
                                  style: TextStyle(
                                    color: GlassTheme.greyText,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _isLoading
                              ? const Center(
                                  child: Padding(
                                    padding: EdgeInsets.all(10),
                                    child: CircularProgressIndicator(
                                      color: GlassTheme.burgundySoft,
                                    ),
                                  ),
                                )
                              : LiquidGlassButton(
                                  label: 'LOGIN',
                                  icon: Icons.login,
                                  onPressed: () => _handleLogin(),
                                ),
                        ],
                      ),
                    ),
                  ),
                  if (_savedAccounts.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    LiquidGlassCard(
                      tintBurgundy: true,
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Akun Tersimpan',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ..._savedAccounts.map(
                            (acc) => Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.28),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: InkWell(
                                      onTap: () {
                                        _emailController.text = acc.email;
                                        _passwordController.text = acc.password;
                                      },
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            acc.email,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 12.5,
                                            ),
                                          ),
                                          Text(
                                            'Password: ${acc.password}',
                                            style: const TextStyle(
                                              color: GlassTheme.greyText,
                                              fontSize: 11.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.login,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                    onPressed: () => _handleLogin(
                                      emailOverride: acc.email,
                                      passOverride: acc.password,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: Colors.redAccent,
                                      size: 18,
                                    ),
                                    onPressed: () async {
                                      await _api.removeSavedAccount(acc.email);
                                      await _loadSavedAccounts();
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}