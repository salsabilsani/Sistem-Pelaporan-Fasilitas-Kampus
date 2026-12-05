import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileScreen extends StatefulWidget {
  final String name;
  final String email;
  final String roleLabel;
  final Future<void> Function() onSignOut;
  final VoidCallback onSignedOut;
  final bool preview;

  const ProfileScreen({
    super.key,
    required this.name,
    required this.email,
    required this.roleLabel,
    required this.onSignOut,
    required this.onSignedOut,
    this.preview = false,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const _primary = Color(0xFF2B124C);
  static const _purple = Color(0xFF7518C9);
  static const _background = Color(0xFFF8F6FA);
  static const _muted = Color(0xFF72617E);
  static const _border = Color(0xFFECE3F2);
  static const _green = Color(0xFF16803C);
  static const _red = Color(0xFFB3261E);

  late String _nama;

  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _nama = widget.name;
  }

  String get _initials {
    final words = _nama
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty);

    if (words.isEmpty) return '?';

    return words
        .take(2)
        .map((word) => word.characters.first)
        .join()
        .toUpperCase();
  }

  // ============================================================
  // PESAN NOTIFIKASI
  // ============================================================

  void _pesan(String message, {bool error = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: error ? _red : _green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
  }

  // ============================================================
  // EDIT PROFIL
  // ============================================================

  Future<void> _editProfil() async {
    if (_loading || widget.preview) return;

    final formKey = GlobalKey<FormState>();
    String namaBaru = _nama;

    final hasil = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          scrollable: true,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          icon: const Icon(
            Icons.manage_accounts_outlined,
            color: _purple,
            size: 38,
          ),
          title: const Text('Edit Profil'),
          content: SizedBox(
            width: 380,
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Perbarui nama lengkap yang digunakan '
                    'pada akun SILAPOR.',
                    style: TextStyle(
                      color: _muted,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Nama Lengkap',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    initialValue: _nama,
                    maxLength: 100,
                    textCapitalization: TextCapitalization.words,
                    onChanged: (value) {
                      namaBaru = value;
                    },
                    validator: (value) {
                      if (value == null ||
                          value.trim().isEmpty) {
                        return 'Nama lengkap wajib diisi.';
                      }

                      if (value.trim().length < 3) {
                        return 'Nama minimal 3 karakter.';
                      }

                      if (value.trim().length > 100) {
                        return 'Nama maksimal 100 karakter.';
                      }

                      return null;
                    },
                    decoration: InputDecoration(
                      prefixIcon: const Icon(
                        Icons.person_outline_rounded,
                        color: _purple,
                      ),
                      hintText: 'Masukkan nama lengkap',
                      filled: true,
                      fillColor: _background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Email dan peran akun tidak dapat '
                    'diubah melalui menu ini.',
                    style: TextStyle(
                      color: _muted,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState?.validate() != true) {
                  return;
                }

                Navigator.pop(
                  dialogContext,
                  namaBaru.trim(),
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor: _primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    if (!mounted || hasil == null || hasil == _nama) {
      return;
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      _pesan(
        'Sesi login tidak tersedia. Silakan masuk kembali.',
        error: true,
      );
      return;
    }

    setState(() {
      _loading = true;
    });

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update({
        'nama': hasil,
      });

      if (!mounted) return;

      setState(() {
        _nama = hasil;
      });

      _pesan('Profil berhasil diperbarui.');
    } on FirebaseException catch (e) {
      debugPrint('ERROR EDIT PROFIL: ${e.code}');

      _pesan(
        e.code == 'permission-denied'
            ? 'Tidak memiliki izin memperbarui profil.'
            : 'Gagal memperbarui profil. Coba kembali.',
        error: true,
      );
    } catch (_) {
      _pesan(
        'Terjadi kesalahan saat menyimpan profil.',
        error: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  // ============================================================
  // UBAH PASSWORD
  // ============================================================

  Future<void> _ubahPassword() async {
    if (_loading || widget.preview) return;

    final berhasil = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => const ChangePasswordScreen(),
      ),
    );

    if (!mounted) return;

    if (berhasil == true) {
      _pesan('Password berhasil diperbarui.');
    }
  }

  // ============================================================
  // LOGOUT
  // ============================================================

  Future<void> _logout() async {
    if (_loading) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          icon: const Icon(
            Icons.logout_rounded,
            color: _purple,
            size: 36,
          ),
          title: Text(
            widget.preview
                ? 'Tutup pratinjau?'
                : 'Keluar dari akun?',
          ),
          content: const Text(
            'Kamu dapat masuk kembali untuk melaporkan '
            'dan memantau fasilitas kampus.',
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: FilledButton.styleFrom(
                backgroundColor: _primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _loading = true;
    });

    try {
      await widget.onSignOut();

      if (!mounted) return;

      widget.onSignedOut();
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _loading = false;
      });

      _pesan(
        'Gagal keluar dari akun.',
        error: true,
      );
    }
  }

  // ============================================================
  // DEKORASI CARD
  // ============================================================

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: _border),
      boxShadow: [
        BoxShadow(
          color: _primary.withValues(alpha: 0.045),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }

  // ============================================================
  // HEADER PROFIL
  // ============================================================

  Widget _header() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            _primary,
            Color(0xFF4C1587),
            _purple,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _purple.withValues(alpha: 0.18),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 88,
            height: 88,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.17),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.4),
                width: 2,
              ),
            ),
            child: Text(
              _initials,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            _nama,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.email,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.school_outlined,
                  size: 16,
                  color: Colors.white,
                ),
                const SizedBox(width: 8),
                Text(
                  widget.roleLabel,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // INFORMASI AKUN
  // ============================================================

  Widget _infoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: const Color(0xFFF0E5FC),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              icon,
              color: _purple,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: const TextStyle(
                    color: _primary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _informasiAkun() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Informasi Akun',
                  style: TextStyle(
                    color: _primary,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: _loading || widget.preview
                    ? null
                    : _editProfil,
                icon: const Icon(
                  Icons.edit_outlined,
                  size: 16,
                ),
                label: const Text('Edit'),
                style: TextButton.styleFrom(
                  foregroundColor: _purple,
                ),
              ),
            ],
          ),
          _infoRow(
            icon: Icons.person_outline_rounded,
            label: 'Nama Lengkap',
            value: _nama,
          ),
          const Divider(color: _border, height: 1),
          _infoRow(
            icon: Icons.mail_outline_rounded,
            label: 'Email',
            value: widget.email,
          ),
          const Divider(color: _border, height: 1),
          _infoRow(
            icon: Icons.school_outlined,
            label: 'Peran',
            value: widget.roleLabel,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PENGATURAN AKUN
  // ============================================================


Widget _menu({
  required IconData icon,
  required String title,
  required String subtitle,
  required VoidCallback? onTap,
}) {
  return Material(
    type: MaterialType.transparency,
    child: ListTile(
      enabled: onTap != null,
      contentPadding: const EdgeInsets.symmetric(
        vertical: 7,
      ),
      onTap: onTap,
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: const Color(0xFFF0E5FC),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Icon(
          icon,
          color: _purple,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: _primary,
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 5),
        child: Text(
          subtitle,
          style: const TextStyle(
            color: _muted,
            fontSize: 12,
            height: 1.4,
          ),
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: _muted,
      ),
    ),
  );
}

  Widget _pengaturanAkun() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pengaturan Akun',
            style: TextStyle(
              color: _primary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          _menu(
            icon: Icons.manage_accounts_outlined,
            title: 'Edit Profil',
            subtitle: 'Perbarui informasi nama lengkap',
            onTap: _loading || widget.preview
                ? null
                : _editProfil,
          ),
          const Divider(color: _border, height: 1),
          _menu(
            icon: Icons.lock_outline_rounded,
            title: 'Ubah Password',
            subtitle: 'Perbarui keamanan akun kamu',
            onTap: _loading || widget.preview
                ? null
                : _ubahPassword,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // BUILD PROFILE
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_loading,
      child: Scaffold(
        backgroundColor: _background,
        appBar: AppBar(
          backgroundColor: _background,
          foregroundColor: _primary,
          surfaceTintColor: Colors.transparent,
          title: const Text(
            'Profil Saya',
            style: TextStyle(
              fontWeight: FontWeight.w800,
            ),
          ),
          leading: IconButton(
            tooltip: 'Kembali',
            onPressed: _loading
                ? null
                : () {
                    if (widget.preview) {
                      widget.onSignedOut();
                    } else {
                      Navigator.of(context).maybePop();
                    }
                  },
            icon: const Icon(Icons.arrow_back_rounded),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 620,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _header(),
                    if (_loading) ...[
                      const SizedBox(height: 14),
                      const LinearProgressIndicator(
                        color: _purple,
                      ),
                    ],
                    const SizedBox(height: 22),
                    _informasiAkun(),
                    const SizedBox(height: 18),
                    _pengaturanAkun(),
                    const SizedBox(height: 24),
                    OutlinedButton.icon(
                      onPressed: _loading ? null : _logout,
                      icon: const Icon(Icons.logout_rounded),
                      label: const Text(
                        'Keluar dari Akun',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _red,
                        side: const BorderSide(
                          color: Color(0xFFE9B9B9),
                        ),
                        padding: const EdgeInsets.symmetric(
                          vertical: 17,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    const Text(
                      'SILAPOR',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _primary,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Sistem Pelaporan Fasilitas Kampus\n'
                      'Universitas Sebelas Maret',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _muted,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 12),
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

// ==============================================================
// HALAMAN UBAH PASSWORD
// ==============================================================

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState
    extends State<ChangePasswordScreen> {
  static const _primary = Color(0xFF2B124C);
  static const _purple = Color(0xFF7518C9);
  static const _background = Color(0xFFF8F6FA);
  static const _muted = Color(0xFF72617E);
  static const _red = Color(0xFFB3261E);

  final _formKey = GlobalKey<FormState>();

  final _oldController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _hideOld = true;
  bool _hideNew = true;
  bool _hideConfirm = true;
  bool _loading = false;

  String? _errorMessage;

  @override
  void dispose() {
    _oldController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  // ============================================================
  // MENGUBAH PASSWORD MELALUI FIREBASE AUTH
  // ============================================================

  Future<void> _simpanPassword() async {
    if (_loading) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _errorMessage = null;
    });

    if (_formKey.currentState?.validate() != true) {
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email;

    if (user == null || email == null) {
      setState(() {
        _errorMessage = 'Sesi login tidak tersedia.';
      });
      return;
    }

    setState(() {
      _loading = true;
    });

    try {
      // Verifikasi password lama
      final credential = EmailAuthProvider.credential(
        email: email,
        password: _oldController.text,
      );

      await user.reauthenticateWithCredential(credential);

      // Simpan password baru di Firebase Authentication
      await user.updatePassword(
        _newController.text,
      );

      if (!mounted) return;

      _oldController.clear();
      _newController.clear();
      _confirmController.clear();

      setState(() {
        _loading = false;
      });

      Navigator.of(context).pop(true);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      String pesan;

      switch (e.code) {
        case 'wrong-password':
        case 'invalid-credential':
          pesan = 'Password lama salah.';
          break;

        case 'weak-password':
          pesan = 'Password baru terlalu lemah.';
          break;

        case 'requires-recent-login':
        case 'user-token-expired':
          pesan = 'Silakan login kembali sebelum '
              'mengubah password.';
          break;

        case 'too-many-requests':
          pesan = 'Terlalu banyak percobaan. '
              'Silakan coba kembali nanti.';
          break;

        case 'network-request-failed':
          pesan = 'Periksa koneksi internet kamu.';
          break;

        default:
          pesan = 'Gagal mengubah password. '
              'Silakan coba kembali.';
      }

      setState(() {
        _loading = false;
        _errorMessage = pesan;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _errorMessage = 'Terjadi kesalahan. '
            'Silakan coba kembali.';
      });
    }
  }

  // ============================================================
  // KOMPONEN PASSWORD
  // ============================================================

  Widget _passwordField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required bool obscure,
    required VoidCallback toggle,
    required String? Function(String?) validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: _primary,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 9),
        TextFormField(
          controller: controller,
          enabled: !_loading,
          obscureText: obscure,
          autocorrect: false,
          enableSuggestions: false,
          keyboardType: TextInputType.visiblePassword,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              color: _muted,
              fontSize: 13,
            ),
            prefixIcon: const Icon(
              Icons.lock_outline_rounded,
              color: _primary,
            ),
            suffixIcon: IconButton(
              tooltip: obscure
                  ? 'Tampilkan password'
                  : 'Sembunyikan password',
              onPressed: _loading ? null : toggle,
              icon: Icon(
                obscure
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: _primary,
              ),
            ),
            filled: true,
            fillColor: _background,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFFCEBFD9),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: _purple,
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
  // BUILD UBAH PASSWORD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_loading,
      child: Scaffold(
        backgroundColor: _background,
        appBar: AppBar(
          backgroundColor: _background,
          foregroundColor: _primary,
          surfaceTintColor: Colors.transparent,
          automaticallyImplyLeading: false,
          leading: IconButton(
            tooltip: 'Kembali',
            onPressed: _loading
                ? null
                : () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: const Text(
            'Ubah Password',
            style: TextStyle(
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Center(
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(
                  maxWidth: 480,
                ),
                padding: const EdgeInsets.all(26),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: const Color(0xFFE6D9F0),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: _primary.withValues(alpha: 0.05),
                      blurRadius: 20,
                      offset: const Offset(0, 7),
                    ),
                  ],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 84,
                          height: 84,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0E5FC),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: const Icon(
                            Icons.lock_reset_rounded,
                            size: 43,
                            color: _purple,
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      const Center(
                        child: Text(
                          'Perbarui Password',
                          style: TextStyle(
                            color: _primary,
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Masukkan password lama untuk '
                        'memverifikasi akun sebelum membuat '
                        'password baru.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _muted,
                          fontSize: 13,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Password lama
                      _passwordField(
                        label: 'Password Lama',
                        hint: 'Masukkan password lama',
                        controller: _oldController,
                        obscure: _hideOld,
                        toggle: () {
                          setState(() {
                            _hideOld = !_hideOld;
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Password lama wajib diisi.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      // Password baru
                      _passwordField(
                        label: 'Password Baru',
                        hint: 'Minimal 8 karakter',
                        controller: _newController,
                        obscure: _hideNew,
                        toggle: () {
                          setState(() {
                            _hideNew = !_hideNew;
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Password baru wajib diisi.';
                          }

                          if (value.length < 8) {
                            return 'Password minimal 8 karakter.';
                          }

                          if (value.trim().isEmpty) {
                            return 'Password tidak valid.';
                          }

                          if (value == _oldController.text) {
                            return 'Password baru harus berbeda.';
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      // Konfirmasi password baru
                      _passwordField(
                        label: 'Konfirmasi Password Baru',
                        hint: 'Masukkan kembali password baru',
                        controller: _confirmController,
                        obscure: _hideConfirm,
                        toggle: () {
                          setState(() {
                            _hideConfirm = !_hideConfirm;
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Konfirmasi password wajib diisi.';
                          }

                          if (value != _newController.text) {
                            return 'Konfirmasi password tidak sama.';
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      Container(
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3ECFA),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              color: _purple,
                              size: 19,
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Gunakan password yang unik dan '
                                'sulit ditebak. Jangan gunakan '
                                'password yang sama dengan akun lain.',
                                style: TextStyle(
                                  color: _purple,
                                  fontSize: 12,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      if (_errorMessage != null) ...[
                        const SizedBox(height: 15),
                        Semantics(
                          liveRegion: true,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(13),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFEBEE),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _errorMessage!,
                              style: const TextStyle(
                                color: _red,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ],

                      const SizedBox(height: 25),

                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: FilledButton(
                          onPressed: _loading
                              ? null
                              : _simpanPassword,
                          style: FilledButton.styleFrom(
                            backgroundColor: _primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _loading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text(
                                  'Simpan Password Baru',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: TextButton(
                          onPressed: _loading
                              ? null
                              : () => Navigator.of(context).maybePop(),
                          child: const Text('Batal'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
