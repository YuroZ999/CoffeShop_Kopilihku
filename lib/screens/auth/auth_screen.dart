import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../providers/app_providers.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/primary_button.dart';
import '../main_shell.dart';

class AuthScreen extends StatefulWidget {
  final bool initialLogin;

  const AuthScreen({super.key, this.initialLogin = true});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  late bool _isLogin;
  bool _obscure = true;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _isLogin = widget.initialLogin;
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _loading = true);

    final email = _emailController.text.trim();
    final username = _isLogin
        ? email.split('@').first
        : _usernameController.text.trim();

    final auth = context.read<AuthProvider>();
    await auth.login(username: username, email: email);

    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MainShell()),
      (route) => false,
    );
  }

  void _toggleMode() {
    setState(() {
      _isLogin = !_isLogin;
      _formKey.currentState?.reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(_isLogin ? 'Masuk' : 'Buat Akun'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.caramel.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.coffee_rounded,
                    color: AppColors.caramel,
                    size: 30,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  _isLogin ? 'Selamat datang kembali' : 'Selamat datang di Kopilihku',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 6),
                Text(
                  _isLogin
                      ? 'Masuk untuk melanjutkan pesanan kopimu.'
                      : 'Buat akun lokal untuk menyimpan favorit dan pesananmu.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.muted,
                      ),
                ),
                const SizedBox(height: 26),
                if (!_isLogin) ...[
                  AppTextField(
                    controller: _usernameController,
                    label: 'Nama Pengguna',
                    hint: 'Contoh: Rozi',
                    icon: Icons.person_outline_rounded,
                    validator: Validators.username,
                  ),
                  const SizedBox(height: 14),
                ],
                AppTextField(
                  controller: _emailController,
                  label: 'Email',
                  hint: 'nama@email.com',
                  icon: Icons.mail_outline_rounded,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  controller: _passwordController,
                  label: 'Kata Sandi',
                  hint: 'Minimal 6 karakter',
                  icon: Icons.lock_outline_rounded,
                  obscureText: _obscure,
                  validator: Validators.password,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
                if (!_isLogin) ...[
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: _confirmController,
                    label: 'Konfirmasi Kata Sandi',
                    hint: 'Ulangi kata sandi',
                    icon: Icons.lock_outline_rounded,
                    obscureText: _obscure,
                    validator: (value) => Validators.confirmPassword(
                      value,
                      _passwordController.text,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                PrimaryButton(
                  label: _isLogin ? 'Masuk' : 'Daftar Sekarang',
                  loading: _loading,
                  onPressed: _submit,
                ),
                const SizedBox(height: 14),
                Center(
                  child: TextButton(
                    onPressed: _loading ? null : _toggleMode,
                    child: Text(
                      _isLogin
                          ? 'Belum punya akun? Daftar'
                          : 'Sudah punya akun? Masuk',
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Center(
                  child: Text(
                    'Password tidak disimpan. Ini autentikasi simulasi lokal.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
