import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../services/auth_service.dart';

typedef SignInAction = Future<String?> Function(
  String email,
  String password,
);

class LoginScreen extends StatefulWidget {
  final SignInAction? onSignIn;
  final VoidCallback? onSignedIn;
  final VoidCallback? onRegister;
  final VoidCallback? onPreview;
  final bool showRegister;
  final bool isAdmin;

  const LoginScreen({
    super.key,
    this.onSignIn,
    this.onSignedIn,
    this.onRegister,
    this.onPreview,
    this.showRegister = true,
    this.isAdmin = false,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // ============================================================
  // WARNA DAN TEMA
  // ============================================================

  static const _primary = Color(0xFF2B124C);
  static const _buttonColor = Color(0xFF42165C);
  static const _background = Color(0xFFF8F6FA);
  static const _textColor = Color(0xFF281735);
  static const _secondaryText = Color(0xFF695A75);
  static const _borderColor = Color(0xFFBCA9CA);
  static const _errorColor = Color(0xFFB3261E);

  // ============================================================
  // CONTROLLER DAN STATE
  // ============================================================

  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;

  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ============================================================
  // VALIDASI EMAIL
  // ============================================================

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';

    if (email.isEmpty) {
      return 'Email wajib diisi.';
    }

    final emailPattern = RegExp(
      r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
    );

    if (!emailPattern.hasMatch(email)) {
      return 'Masukkan alamat email yang valid.';
    }

    return null;
  }

  // ============================================================
  // PROSES LOGIN
  // ============================================================

  Future<void> _login() async {
    if (_isLoading) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _errorMessage = null;
    });

    if (_formKey.currentState?.validate() != true) {
      return;
    }

    final signIn = widget.onSignIn;

    if (signIn == null) {
      setState(() {
        _errorMessage =
            'Login belum terhubung ke layanan autentikasi.';
      });

      return;
    }

    setState(() {
      _isLoading = true;
    });

    String? error;

    try {
      error = await signIn(
        _emailController.text.trim(),
        _passwordController.text,
      );
    } catch (_) {
      error = 'Belum bisa masuk. Silakan coba kembali.';
    }

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      _errorMessage = error;
    });

    if (error == null) {
      _passwordController.clear();
      widget.onSignedIn?.call();
    }
  }

  // ============================================================
  // BUKA HALAMAN REGISTRASI
  // ============================================================

  void _openRegistration() {
    if (_isLoading) return;

    FocusScope.of(context).unfocus();

    if (widget.onRegister != null) {
      widget.onRegister!();
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Halaman registrasi belum tersedia.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ============================================================
  // BUKA HALAMAN LUPA PASSWORD
  // ============================================================

  Future<void> _openForgotPassword() async {
    if (_isLoading) return;

    FocusScope.of(context).unfocus();

    final email = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => ForgotPasswordScreen(
          initialEmail: _emailController.text.trim(),
        ),
      ),
    );

    if (!mounted) return;

    if (email != null) {
      setState(() {
        _emailController.text = email;
        _passwordController.clear();
        _errorMessage = null;
      });
    }
  }

  // ============================================================
  // INPUT BORDER
  // ============================================================

  OutlineInputBorder _inputBorder(
    Color color, {
    double width = 1,
  }) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(
        color: color,
        width: width,
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Color(0xFF8D7C9B),
        fontSize: 14,
      ),
      filled: true,
      fillColor: const Color(0xFFFCFAFF),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 16,
      ),
      prefixIcon: Icon(
        icon,
        color: _primary,
        size: 22,
      ),
      prefixIconConstraints: const BoxConstraints(
        minWidth: 48,
        minHeight: 48,
      ),
      suffixIcon: suffixIcon,
      border: _inputBorder(_borderColor),
      enabledBorder: _inputBorder(_borderColor),
      focusedBorder: _inputBorder(
        _primary,
        width: 1.6,
      ),
      disabledBorder: _inputBorder(
        const Color(0xFFDDD3E5),
      ),
      errorBorder: _inputBorder(_errorColor),
      focusedErrorBorder: _inputBorder(
        _errorColor,
        width: 1.6,
      ),
      errorMaxLines: 2,
      errorStyle: const TextStyle(
        fontSize: 12,
        height: 1.3,
      ),
    );
  }

  // ============================================================
  // LOGO SILAPOR
  // ============================================================

  Widget _buildBrand() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        24,
        32,
        24,
        20,
      ),
      child: Column(
        children: [
          Semantics(
            label: 'SILAPOR',
            header: true,
            child: const ExcludeSemantics(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.apartment_rounded,
                      size: 48,
                      color: _primary,
                    ),
                    SizedBox(width: 9),
                    Text(
                      'SILAPOR',
                      style: TextStyle(
                        color: _primary,
                        fontSize: 38,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Fasilitas baik, kampus nyaman.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _secondaryText,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // GAMBAR KAMPUS
  // ============================================================

  Widget _buildCampusImage() {
    return AspectRatio(
      aspectRatio: 2.45,
      child: Image.asset(
        'assets/images/kampus_silapor.png',
        width: double.infinity,
        fit: BoxFit.cover,
        alignment: Alignment.center,
        excludeFromSemantics: true,
      ),
    );
  }

  // ============================================================
  // LABEL INPUT
  // ============================================================

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: _textColor,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // ============================================================
  // INPUT EMAIL
  // ============================================================

  Widget _buildEmailField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Email'),
        Semantics(
          label: 'Email',
          child: TextFormField(
            controller: _emailController,
            enabled: !_isLoading,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [
              AutofillHints.username,
            ],
            autocorrect: false,
            enableSuggestions: false,
            style: const TextStyle(
              color: _textColor,
              fontSize: 14,
            ),
            decoration: _inputDecoration(
              hint: widget.isAdmin
                  ? 'Masukkan email admin'
                  : 'nama@student.uns.ac.id',
              icon: Icons.mail_outline_rounded,
            ),
            validator: _validateEmail,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // INPUT PASSWORD
  // ============================================================

  Widget _buildPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Password'),
        Semantics(
          label: 'Password',
          child: TextFormField(
            controller: _passwordController,
            enabled: !_isLoading,
            obscureText: _obscurePassword,
            keyboardType: TextInputType.visiblePassword,
            textInputAction: TextInputAction.done,
            autofillHints: const [
              AutofillHints.password,
            ],
            autocorrect: false,
            enableSuggestions: false,
            onFieldSubmitted: (_) => _login(),
            style: const TextStyle(
              color: _textColor,
              fontSize: 14,
            ),
            decoration: _inputDecoration(
              hint: 'Masukkan password',
              icon: Icons.lock_outline_rounded,
              suffixIcon: IconButton(
                tooltip: _obscurePassword
                    ? 'Tampilkan password'
                    : 'Sembunyikan password',
                onPressed: _isLoading
                    ? null
                    : () {
                        setState(() {
                          _obscurePassword =
                              !_obscurePassword;
                        });
                      },
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: _primary,
                  size: 22,
                ),
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Password wajib diisi.';
              }

              return null;
            },
          ),
        ),
      ],
    );
  }

  // ============================================================
  // LINK LUPA PASSWORD
  // ============================================================

  Widget _buildForgotPasswordLink() {
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton(
        onPressed: _isLoading
            ? null
            : _openForgotPassword,
        style: TextButton.styleFrom(
          foregroundColor: _primary,
          padding: const EdgeInsets.symmetric(
            horizontal: 0,
            vertical: 8,
          ),
        ),
        child: const Text(
          'Lupa Password?',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // PESAN ERROR LOGIN
  // ============================================================

  Widget _buildErrorMessage() {
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFEBEE),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.info_outline_rounded,
              size: 20,
              color: _errorColor,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _errorMessage!,
                style: const TextStyle(
                  color: _errorColor,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // TOMBOL LOGIN
  // ============================================================

  Widget _buildLoginButton() {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: _isLoading ? null : _login,
        style: FilledButton.styleFrom(
          backgroundColor: _buttonColor,
          foregroundColor: Colors.white,
          disabledBackgroundColor:
              const Color(0xFFD8C8E2),
          minimumSize: const Size.fromHeight(52),
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 14,
          ),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: _primary,
                ),
              )
            : const Text(
                'Masuk',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
      ),
    );
  }

  // ============================================================
  // LINK REGISTRASI
  // ============================================================

  Widget _buildRegisterLink() {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const Text(
          'Belum punya akun?',
          style: TextStyle(
            color: _secondaryText,
            fontSize: 14,
          ),
        ),
        TextButton(
          onPressed: _isLoading
              ? null
              : _openRegistration,
          style: TextButton.styleFrom(
            foregroundColor: _primary,
            minimumSize: const Size(48, 48),
            padding: const EdgeInsets.symmetric(
              horizontal: 6,
            ),
          ),
          child: const Text(
            'Daftar',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              decoration: TextDecoration.underline,
              decorationColor: _primary,
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // FORM LOGIN
  // ============================================================

  Widget _buildForm() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        24,
        24,
        24,
        22,
      ),
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          autovalidateMode:
              AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.isAdmin
                    ? 'Selamat datang Admin'
                    : 'Selamat datang kembali',
                style: const TextStyle(
                  color: _primary,
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.7,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                widget.isAdmin
                    ? 'Masuk untuk mengelola laporan fasilitas kampus.'
                    : 'Masuk untuk melaporkan fasilitas kampus.',
                style: const TextStyle(
                  color: _secondaryText,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 26),

              _buildEmailField(),

              const SizedBox(height: 19),

              _buildPasswordField(),

              // Fitur lupa password khusus pelapor
              if (!widget.isAdmin)
                _buildForgotPasswordLink(),

              if (_errorMessage != null)
                _buildErrorMessage(),

              const SizedBox(height: 12),

              _buildLoginButton(),

              if (widget.showRegister) ...[
                const SizedBox(height: 10),
                Center(
                  child: _buildRegisterLink(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // BUILD HALAMAN LOGIN
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 600;
            final outerPadding = isWide ? 32.0 : 0.0;

            final minimumHeight =
                constraints.maxHeight > outerPadding * 2
                    ? constraints.maxHeight -
                        outerPadding * 2
                    : 0.0;

            return SingleChildScrollView(
              padding: EdgeInsets.all(outerPadding),
              keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: minimumHeight,
                ),
                child: Center(
                  child: Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(
                      maxWidth: 440,
                    ),
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: _background,
                      borderRadius: BorderRadius.circular(
                        isWide ? 28 : 0,
                      ),
                      border: isWide
                          ? Border.all(
                              color: const Color(
                                0xFFD9CDE4,
                              ),
                            )
                          : null,
                      boxShadow: isWide
                          ? const [
                              BoxShadow(
                                color: Color(0x162B124C),
                                blurRadius: 32,
                                offset: Offset(0, 12),
                              ),
                            ]
                          : null,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildBrand(),
                        _buildCampusImage(),
                        _buildForm(),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ==============================================================
// HALAMAN LUPA PASSWORD
// ==============================================================

class ForgotPasswordScreen extends StatefulWidget {
  final String initialEmail;

  const ForgotPasswordScreen({
    super.key,
    this.initialEmail = '',
  });

  @override
  State<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState
    extends State<ForgotPasswordScreen> {
  // ============================================================
  // WARNA DAN STATE
  // ============================================================

  static const _primary = Color(0xFF2B124C);
  static const _purple = Color(0xFF7518C9);
  static const _buttonColor = Color(0xFF42165C);
  static const _background = Color(0xFFF8F6FA);
  static const _muted = Color(0xFF695A75);
  static const _border = Color(0xFFBCA9CA);
  static const _errorColor = Color(0xFFB3261E);
  static const _green = Color(0xFF16803C);

  final AuthService _authService = AuthService();

  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _emailController;

  bool _isLoading = false;
  bool _emailSent = false;

  String? _errorMessage;

  // ============================================================
  // INITIAL STATE
  // ============================================================

  @override
  void initState() {
    super.initState();

    _emailController = TextEditingController(
      text: widget.initialEmail,
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  // ============================================================
  // VALIDASI EMAIL
  // ============================================================

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';

    if (email.isEmpty) {
      return 'Email wajib diisi.';
    }

    if (!RegExp(
      r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
    ).hasMatch(email)) {
      return 'Masukkan alamat email yang valid.';
    }

    return null;
  }

  // ============================================================
  // PESAN ERROR FIREBASE
  // ============================================================

  String _firebaseError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Format email tidak valid.';

      case 'too-many-requests':
        return 'Terlalu banyak permintaan. '
            'Silakan coba lagi nanti.';

      case 'network-request-failed':
        return 'Tidak dapat terhubung ke internet. '
            'Periksa koneksi dan coba kembali.';

      case 'operation-not-allowed':
        return 'Layanan reset password belum tersedia. '
            'Silakan hubungi pengelola.';

      default:
        return 'Permintaan reset password gagal. '
            'Silakan coba kembali.';
    }
  }

  // ============================================================
  // KIRIM EMAIL RESET PASSWORD
  // ============================================================

  Future<void> _sendResetEmail() async {
    if (_isLoading || _emailSent) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _errorMessage = null;
    });

    if (_formKey.currentState?.validate() != true) {
      return;
    }

    final email = _emailController.text.trim();

    setState(() {
      _isLoading = true;
    });

    bool success = false;
    String? error;

    try {
      await _authService.resetPassword(
        email: email,
      );

      success = true;
    } on FirebaseAuthException catch (e) {
      // Tidak mengungkap apakah email terdaftar.
      if (e.code == 'user-not-found') {
        success = true;
      } else {
        error = _firebaseError(e);
      }
    } catch (_) {
      error = 'Terjadi kesalahan. Silakan coba kembali.';
    }

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      _emailSent = success;
      _errorMessage = error;
    });
  }

  // ============================================================
  // KEMBALI KE LOGIN
  // ============================================================

  void _backToLogin() {
    if (_isLoading) return;

    Navigator.of(context).pop(
      _emailController.text.trim(),
    );
  }

  // ============================================================
  // GANTI ALAMAT EMAIL
  // ============================================================

  void _changeEmail() {
    if (_isLoading) return;

    setState(() {
      _emailSent = false;
      _errorMessage = null;
    });
  }

  // ============================================================
  // HEADER LUPA PASSWORD
  // ============================================================

  Widget _buildHeader() {
    return Column(
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.apartment_rounded,
              color: _primary,
              size: 27,
            ),
            SizedBox(width: 8),
            Text(
              'SILAPOR',
              style: TextStyle(
                color: _primary,
                fontSize: 23,
                fontWeight: FontWeight.w900,
                letterSpacing: 1,
              ),
            ),
          ],
        ),

        const SizedBox(height: 30),

        Container(
          width: 92,
          height: 92,
          decoration: BoxDecoration(
            color: _emailSent
                ? const Color(0xFFE6F6EB)
                : const Color(0xFFEDE2FA),
            borderRadius: BorderRadius.circular(28),
          ),
          child: Icon(
            _emailSent
                ? Icons.mark_email_read_outlined
                : Icons.lock_reset_rounded,
            color: _emailSent ? _green : _purple,
            size: 45,
          ),
        ),

        const SizedBox(height: 24),

        Text(
          _emailSent
              ? 'Periksa Email Kamu'
              : 'Lupa Password?',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: _primary,
            fontSize: 25,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),

        const SizedBox(height: 12),

        Text(
          _emailSent
              ? 'Jika alamat email terdaftar, tautan untuk '
                  'mengatur ulang password akan dikirim '
                  'ke email tersebut.'
              : 'Jangan khawatir! Masukkan alamat email '
                  'akunmu untuk mendapatkan tautan '
                  'pengaturan ulang password.',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: _muted,
            fontSize: 13,
            height: 1.7,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // INPUT EMAIL
  // ============================================================

  Widget _buildEmailField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Email',
          style: TextStyle(
            color: _primary,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),

        const SizedBox(height: 9),

        TextFormField(
          controller: _emailController,
          enabled: !_isLoading,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          autofillHints: const [
            AutofillHints.email,
          ],
          autocorrect: false,
          enableSuggestions: false,
          onFieldSubmitted: (_) => _sendResetEmail(),
          validator: _validateEmail,
          style: const TextStyle(
            color: _primary,
            fontSize: 14,
          ),
          decoration: InputDecoration(
            hintText: 'Masukkan alamat email',
            hintStyle: const TextStyle(
              color: Color(0xFF8D7C9B),
              fontSize: 13,
            ),
            prefixIcon: const Icon(
              Icons.mail_outline_rounded,
              color: _primary,
            ),
            filled: true,
            fillColor: const Color(0xFFFCFAFF),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 17,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: _border,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: _border,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: _primary,
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: _errorColor,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: _errorColor,
                width: 1.5,
              ),
            ),
            errorMaxLines: 2,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // KOTAK INFORMASI
  // ============================================================

  Widget _infoBox({
    required IconData icon,
    required String text,
    required Color color,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.065),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: color.withValues(alpha: 0.17),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: color,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: color,
                fontSize: 12,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // TOMBOL UTAMA
  // ============================================================

  Widget _primaryButton({
    required String label,
    required IconData icon,
    required VoidCallback? onPressed,
    bool loading = false,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: loading ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: _buttonColor,
          foregroundColor: Colors.white,
          disabledBackgroundColor:
              const Color(0xFF9C83B0),
          disabledForegroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (loading)
              const SizedBox(
                width: 19,
                height: 19,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            else
              Icon(
                icon,
                size: 19,
              ),

            const SizedBox(width: 10),

            Flexible(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // FORM RESET PASSWORD
  // ============================================================

  Widget _buildResetForm() {
    return Form(
      key: _formKey,
      autovalidateMode:
          AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildEmailField(),

          const SizedBox(height: 18),

          _infoBox(
            icon: Icons.info_outline_rounded,
            text: 'Pastikan kamu masih memiliki akses '
                'ke email yang digunakan saat registrasi.',
            color: _purple,
          ),

          if (_errorMessage != null) ...[
            const SizedBox(height: 15),
            Semantics(
              liveRegion: true,
              child: _infoBox(
                icon: Icons.error_outline_rounded,
                text: _errorMessage!,
                color: _errorColor,
              ),
            ),
          ],

          const SizedBox(height: 24),

          _primaryButton(
            label: _isLoading
                ? 'Mengirim...'
                : 'Kirim Tautan Reset',
            icon: Icons.send_rounded,
            onPressed: _sendResetEmail,
            loading: _isLoading,
          ),

          const SizedBox(height: 12),

          Center(
            child: TextButton.icon(
              onPressed:
                  _isLoading ? null : _backToLogin,
              style: TextButton.styleFrom(
                foregroundColor: _primary,
              ),
              icon: const Icon(
                Icons.arrow_back_rounded,
                size: 18,
              ),
              label: const Text(
                'Kembali ke Login',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // TAMPILAN SETELAH PERMINTAAN RESET
  // ============================================================

  Widget _buildSuccessState() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: const Color(0xFFE6D9F0),
            ),
          ),
          child: Column(
            children: [
              const Icon(
                Icons.mail_outline_rounded,
                color: _purple,
                size: 25,
              ),

              const SizedBox(height: 9),

              const Text(
                'Alamat email tujuan',
                style: TextStyle(
                  color: _muted,
                  fontSize: 12,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                _emailController.text.trim(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: _primary,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        _infoBox(
          icon: Icons.info_outline_rounded,
          text: 'Periksa kotak masuk dan folder Spam. '
              'Buka tautan reset password, kemudian '
              'buat password baru sebelum kembali login.',
          color: _green,
        ),

        const SizedBox(height: 24),

        _primaryButton(
          label: 'Kembali ke Login',
          icon: Icons.login_rounded,
          onPressed: _backToLogin,
        ),

        const SizedBox(height: 12),

        TextButton(
          onPressed: _changeEmail,
          style: TextButton.styleFrom(
            foregroundColor: _purple,
          ),
          child: const Text(
            'Gunakan Email Lain',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // BUILD HALAMAN LUPA PASSWORD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isLoading,
      child: Scaffold(
        backgroundColor: _background,

        appBar: AppBar(
          backgroundColor: _background,
          foregroundColor: _primary,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          automaticallyImplyLeading: false,
          leading: IconButton(
            tooltip: 'Kembali',
            onPressed:
                _isLoading ? null : _backToLogin,
            icon: const Icon(
              Icons.arrow_back_rounded,
            ),
          ),
        ),

        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              const outerPadding = 24.0;

              final minHeight =
                  constraints.maxHeight > 48
                      ? constraints.maxHeight - 48
                      : 0.0;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(
                  outerPadding,
                ),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior
                        .onDrag,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: minHeight,
                  ),
                  child: Center(
                    child: Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(
                        maxWidth: 440,
                      ),
                      padding: EdgeInsets.all(
                        constraints.maxWidth >= 600
                            ? 30
                            : 23,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                            BorderRadius.circular(26),
                        border: Border.all(
                          color: const Color(0xFFE6D9F0),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: _primary.withValues(
                              alpha: 0.07,
                            ),
                            blurRadius: 25,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildHeader(),

                          const SizedBox(height: 28),

                          if (_emailSent)
                            _buildSuccessState()
                          else
                            _buildResetForm(),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
