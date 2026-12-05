import 'package:flutter/material.dart';

typedef RegisterAction = Future<String?> Function(
  String nama,
  String email,
  String password,
);

class RegisterScreen extends StatefulWidget {
  final RegisterAction? onRegister;
  final VoidCallback? onBackToLogin;

  const RegisterScreen({
    super.key,
    this.onRegister,
    this.onBackToLogin,
  });

  @override
  State<RegisterScreen> createState() =>
      _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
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

  final _namaController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController =
      TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;

  String? _errorMessage;

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();

    super.dispose();
  }

  // ============================================================
  // PROSES REGISTRASI
  // ============================================================

  Future<void> _register() async {
    if (_isLoading) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _errorMessage = null;
    });

    if (_formKey.currentState?.validate() != true) {
      return;
    }

    final registerAction = widget.onRegister;

    if (registerAction == null) {
      setState(() {
        _errorMessage =
            'Registrasi belum terhubung ke layanan autentikasi.';
      });

      return;
    }

    setState(() {
      _isLoading = true;
    });

    String? error;

    try {
      error = await registerAction(
        _namaController.text.trim(),
        _emailController.text.trim(),
        _passwordController.text,
      );
    } catch (_) {
      error = 'Registrasi gagal. Silakan coba kembali.';
    }

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      _errorMessage = error;
    });

    if (error == null) {
      _passwordController.clear();
      _confirmPasswordController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Registrasi berhasil. Silakan masuk ke akunmu.',
          ),
          backgroundColor: const Color(0xFF16A34A),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );

      _kembaliKeLogin();
    }
  }

  // ============================================================
  // KEMBALI KE LOGIN
  // ============================================================

  void _kembaliKeLogin() {
    if (_isLoading) return;

    FocusScope.of(context).unfocus();

    if (widget.onBackToLogin != null) {
      widget.onBackToLogin!();
    } else {
      Navigator.of(context).maybePop();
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

  // ============================================================
  // INPUT DECORATION
  // ============================================================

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
  // LOGO DAN IDENTITAS SILAPOR
  // ============================================================

  Widget _buildBrand() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        24,
        16,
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

        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: const Color(0xFFEDE2FA),
            alignment: Alignment.center,
            child: const Icon(
              Icons.apartment_rounded,
              color: _primary,
              size: 58,
            ),
          );
        },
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
  // KOMPONEN FORM FIELD
  // ============================================================

  Widget _buildField({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
    TextInputAction textInputAction = TextInputAction.next,
    TextCapitalization textCapitalization =
        TextCapitalization.none,
    bool obscureText = false,
    bool enableSuggestions = true,
    bool autocorrect = true,
    List<String>? autofillHints,
    Widget? suffixIcon,
    ValueChanged<String>? onFieldSubmitted,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label),

        Semantics(
          label: label,
          child: TextFormField(
            controller: controller,
            enabled: !_isLoading,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            textCapitalization: textCapitalization,
            obscureText: obscureText,
            autofillHints: autofillHints,
            autocorrect: autocorrect,
            enableSuggestions: enableSuggestions,
            onFieldSubmitted: onFieldSubmitted,

            style: const TextStyle(
              color: _textColor,
              fontSize: 14,
            ),

            decoration: _inputDecoration(
              hint: hint,
              icon: icon,
              suffixIcon: suffixIcon,
            ),

            validator: validator,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // INPUT NAMA LENGKAP
  // ============================================================

  Widget _buildNameField() {
    return _buildField(
      label: 'Nama Lengkap',
      hint: 'Masukkan nama lengkap',
      icon: Icons.person_outline_rounded,
      controller: _namaController,

      keyboardType: TextInputType.name,

      textCapitalization: TextCapitalization.words,

      autofillHints: const [
        AutofillHints.name,
      ],

      validator: (value) {
        final nama = value?.trim() ?? '';

        if (nama.isEmpty) {
          return 'Nama lengkap wajib diisi.';
        }

        return null;
      },
    );
  }

  // ============================================================
  // INPUT EMAIL
  // ============================================================

  Widget _buildEmailField() {
    return _buildField(
      label: 'Email',
      hint: 'nama@student.uns.ac.id',
      icon: Icons.mail_outline_rounded,
      controller: _emailController,

      keyboardType: TextInputType.emailAddress,

      autocorrect: false,
      enableSuggestions: false,

      autofillHints: const [
        AutofillHints.email,
      ],

      validator: (value) {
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
      },
    );
  }

  // ============================================================
  // INPUT PASSWORD
  // ============================================================

  Widget _buildPasswordField() {
    return _buildField(
      label: 'Password',
      hint: 'Minimal 6 karakter',
      icon: Icons.lock_outline_rounded,
      controller: _passwordController,

      obscureText: _obscurePassword,

      keyboardType: TextInputType.visiblePassword,

      autocorrect: false,
      enableSuggestions: false,

      autofillHints: const [
        AutofillHints.newPassword,
      ],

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

      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Password wajib diisi.';
        }

        if (value.length < 6) {
          return 'Password minimal 6 karakter.';
        }

        return null;
      },
    );
  }

  // ============================================================
  // INPUT KONFIRMASI PASSWORD
  // ============================================================

  Widget _buildConfirmPasswordField() {
    return _buildField(
      label: 'Konfirmasi Password',
      hint: 'Masukkan kembali password',
      icon: Icons.lock_outline_rounded,
      controller: _confirmPasswordController,

      obscureText: _obscureConfirmPassword,

      keyboardType: TextInputType.visiblePassword,

      textInputAction: TextInputAction.done,

      autocorrect: false,
      enableSuggestions: false,

      autofillHints: const [
        AutofillHints.newPassword,
      ],

      onFieldSubmitted: (_) => _register(),

      suffixIcon: IconButton(
        tooltip: _obscureConfirmPassword
            ? 'Tampilkan konfirmasi password'
            : 'Sembunyikan konfirmasi password',

        onPressed: _isLoading
            ? null
            : () {
                setState(() {
                  _obscureConfirmPassword =
                      !_obscureConfirmPassword;
                });
              },

        icon: Icon(
          _obscureConfirmPassword
              ? Icons.visibility_outlined
              : Icons.visibility_off_outlined,
          color: _primary,
          size: 22,
        ),
      ),

      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Konfirmasi password wajib diisi.';
        }

        if (value != _passwordController.text) {
          return 'Password dan konfirmasi tidak sama.';
        }

        return null;
      },
    );
  }

  // ============================================================
  // PESAN ERROR
  // ============================================================

  Widget _buildErrorMessage() {
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 18),
        padding: const EdgeInsets.all(12),

        decoration: BoxDecoration(
          color: const Color(0xFFFFEBEE),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFFFFCDD2),
          ),
        ),

        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: _errorColor,
              size: 20,
            ),

            const SizedBox(width: 10),

            Expanded(
              child: Text(
                _errorMessage ?? '',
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
  // TOMBOL DAFTAR
  // ============================================================

  Widget _buildRegisterButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,

      child: ElevatedButton(
        onPressed: _isLoading ? null : _register,

        style: ElevatedButton.styleFrom(
          backgroundColor: _buttonColor,
          foregroundColor: Colors.white,

          disabledBackgroundColor:
              const Color(0xFF9C83B0),

          disabledForegroundColor: Colors.white,

          elevation: 0,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),

        child: _isLoading
            ? const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  ),

                  SizedBox(width: 12),

                  Text(
                    'Mendaftarkan...',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              )
            : const Text(
                'Daftar',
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
  // LINK KE HALAMAN LOGIN
  // ============================================================

  Widget _buildLoginLink() {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,

      children: [
        const Text(
          'Sudah punya akun?',
          style: TextStyle(
            color: _secondaryText,
            fontSize: 14,
          ),
        ),

        TextButton(
          onPressed: _isLoading
              ? null
              : _kembaliKeLogin,

          style: TextButton.styleFrom(
            foregroundColor: _primary,

            minimumSize: const Size(48, 48),

            padding: const EdgeInsets.symmetric(
              horizontal: 6,
            ),
          ),

          child: const Text(
            'Masuk',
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
  // FORM REGISTRASI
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
              // Judul halaman
              const Text(
                'Buat akun baru',
                style: TextStyle(
                  color: _primary,
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.7,
                  height: 1.2,
                ),
              ),

              const SizedBox(height: 9),

              const Text(
                'Daftar untuk mulai melaporkan fasilitas kampus.',
                style: TextStyle(
                  color: _secondaryText,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 26),

              // Nama lengkap
              _buildNameField(),

              const SizedBox(height: 19),

              // Email
              _buildEmailField(),

              const SizedBox(height: 19),

              // Password
              _buildPasswordField(),

              const SizedBox(height: 19),

              // Konfirmasi password
              _buildConfirmPasswordField(),

              // Pesan error Firebase
              if (_errorMessage != null)
                _buildErrorMessage(),

              const SizedBox(height: 26),

              // Tombol daftar
              _buildRegisterButton(),

              const SizedBox(height: 10),

              // Link login
              Center(
                child: _buildLoginLink(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // TOMBOL KEMBALI
  // ============================================================

  Widget _buildBackButton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        12,
        10,
        12,
        0,
      ),

      child: Align(
        alignment: Alignment.centerLeft,

        child: IconButton(
          tooltip: 'Kembali ke halaman masuk',

          onPressed: _isLoading
              ? null
              : _kembaliKeLogin,

          icon: const Icon(
            Icons.arrow_back_rounded,
            color: _primary,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // BUILD HALAMAN REGISTRASI
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isLoading,

      child: Scaffold(
        backgroundColor: _background,

        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide =
                  constraints.maxWidth >= 600;

              final outerPadding =
                  isWide ? 32.0 : 0.0;

              final minimumHeight =
                  constraints.maxHeight >
                          outerPadding * 2
                      ? constraints.maxHeight -
                          outerPadding * 2
                      : 0.0;

              return SingleChildScrollView(
                padding: EdgeInsets.all(
                  outerPadding,
                ),

                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior
                        .onDrag,

                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: minimumHeight,
                  ),

                  child: Center(
                    child: Container(
                      width: double.infinity,

                      constraints:
                          const BoxConstraints(
                        maxWidth: 440,
                      ),

                      clipBehavior: Clip.antiAlias,

                      decoration: BoxDecoration(
                        color: _background,

                        borderRadius:
                            BorderRadius.circular(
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
                                  color: Color(
                                    0x162B124C,
                                  ),
                                  blurRadius: 32,
                                  offset: Offset(
                                    0,
                                    12,
                                  ),
                                ),
                              ]
                            : null,
                      ),

                      child: Column(
                        mainAxisSize: MainAxisSize.min,

                        children: [
                          _buildBackButton(),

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
      ),
    );
  }
}
