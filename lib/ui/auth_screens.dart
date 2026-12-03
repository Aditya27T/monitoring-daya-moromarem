import 'package:material_ui/material_ui.dart';

import '../data/user_store.dart';
import 'theme.dart';

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

bool _isEmail(String? v) => v != null && _emailPattern.hasMatch(v.trim());

InputDecoration _fieldDecoration(String hint) {
  OutlineInputBorder border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: color),
  );

  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Color(0xFFB5B5B5)),
    filled: true,
    fillColor: const Color(0xFFF6F6F6),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    border: border(const Color(0xFFD9D9D9)),
    enabledBorder: border(const Color(0xFFD9D9D9)),
    focusedBorder: border(kPrimary),
  );
}

Widget _label(String text) => Padding(
  padding: const EdgeInsets.only(bottom: 8),
  child: Text(
    text,
    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
  ),
);

class _AuthCard extends StatelessWidget {
  const _AuthCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
        decoration: cardDecoration(radius: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(subtitle, style: const TextStyle(color: kMuted, fontSize: 14)),
            const SizedBox(height: 24),
            child,
          ],
        ),
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink({
    required this.prefix,
    required this.action,
    required this.onTap,
  });

  final String prefix;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(prefix, style: const TextStyle(color: kMuted)),
        TextButton(
          onPressed: onTap,
          child: Text(
            action,
            style: const TextStyle(color: kPrimary, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.store, required this.onLoggedIn});

  final UserStore store;
  final ValueChanged<UserAccount> onLoggedIn;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    final user = await widget.store.login(_email.text, _password.text);
    if (!mounted) return;
    if (user == null) {
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email atau password salah')),
      );
      return;
    }
    widget.onLoggedIn(user);
  }

  void _openRegister() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => RegisterScreen(store: widget.store)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _AuthCard(
                  title: 'Selamat Datang',
                  subtitle: 'Masuk ke akun Anda untuk melanjutkan',
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label('Email'),
                        TextFormField(
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          decoration: _fieldDecoration('nama@gmail.com'),
                          validator: (v) =>
                              _isEmail(v) ? null : 'Email tidak valid',
                        ),
                        const SizedBox(height: 16),
                        _label('Password'),
                        TextFormField(
                          controller: _password,
                          obscureText: true,
                          decoration: _fieldDecoration('Password'),
                          validator: (v) => (v == null || v.isEmpty)
                              ? 'Password wajib diisi'
                              : null,
                        ),
                        const SizedBox(height: 28),
                        PrimaryButton(
                          label: 'Masuk',
                          onPressed: _busy ? null : _submit,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _FooterLink(
                  prefix: 'Belum punya akun? ',
                  action: 'Daftar',
                  onTap: _openRegister,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, required this.store});

  final UserStore store;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    final error = await widget.store.register(
      name: _name.text,
      email: _email.text,
      password: _password.text,
    );
    if (!mounted) return;
    if (error != null) {
      setState(() => _busy = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Akun dibuat, silakan masuk')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _AuthCard(
                  title: 'Buat Akun Baru',
                  subtitle: 'Daftarkan akun untuk memulai',
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label('Nama Lengkap'),
                        TextFormField(
                          controller: _name,
                          decoration: _fieldDecoration('Nama Kamu'),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Nama wajib diisi'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        _label('Email'),
                        TextFormField(
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          decoration: _fieldDecoration('nama@gmail.com'),
                          validator: (v) =>
                              _isEmail(v) ? null : 'Email tidak valid',
                        ),
                        const SizedBox(height: 16),
                        _label('Password'),
                        TextFormField(
                          controller: _password,
                          obscureText: true,
                          decoration: _fieldDecoration('Minimal 8 karakter'),
                          validator: (v) => (v == null || v.length < 8)
                              ? 'Minimal 8 karakter'
                              : null,
                        ),
                        const SizedBox(height: 28),
                        PrimaryButton(
                          label: 'Daftar',
                          onPressed: _busy ? null : _submit,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _FooterLink(
                  prefix: 'Sudah punya akun? ',
                  action: 'Masuk',
                  onTap: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
