import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'firebase_options.dart';
import 'services/auth_service.dart';
import 'services/firestore_service.dart';

import 'screens/dashboard/dashboard_screen.dart';
import 'screens/landing/landing_screen.dart';
import 'screens/login/login_screen.dart';
import 'screens/login/admin_login_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/register/register_screen.dart';
import 'screens/reporting/reporting_screen.dart';
import 'screens/history/history_screen.dart';

import 'utils/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

// ==============================================================
// ROOT APPLICATION
// ==============================================================

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SILAPOR',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const AppEntry(),
    );
  }
}

// ==============================================================
// LANDING PAGE
// ==============================================================

class AppEntry extends StatefulWidget {
  const AppEntry({super.key});

  @override
  State<AppEntry> createState() => _AppEntryState();
}

class _AppEntryState extends State<AppEntry> {
  bool _showProfile = const bool.fromEnvironment(
    'PREVIEW_PROFILE',
    defaultValue: false,
  );

  void _openLogin() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const LoginPage(),
      ),
    );
  }

  void _openAdminLogin() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AdminLoginScreen(),
      ),
    );
  }

  void _closeProfilePreview() {
    setState(() {
      _showProfile = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_showProfile) {
      return ProfileScreen(
        name: 'Mahasiswa',
        email: 'mahasiswa@student.uns.ac.id',
        roleLabel: 'Mahasiswa',
        preview: true,
        onSignOut: () async {},
        onSignedOut: _closeProfilePreview,
      );
    }

    return LandingScreen(
      onLogin: _openLogin,
      onAdminLogin: _openAdminLogin,
    );
  }
}

// ==============================================================
// LOGIN KHUSUS MAHASISWA
// ==============================================================

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService =
      FirestoreService();

  User? _authorizedUser;
  Map<String, dynamic>? _authorizedProfile;

  // ============================================================
  // PESAN ERROR LOGIN
  // ============================================================

  String _loginError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau password salah.';

      case 'invalid-email':
        return 'Format email tidak valid.';

      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan.';

      case 'too-many-requests':
        return 'Terlalu banyak percobaan. '
            'Silakan coba lagi nanti.';

      case 'network-request-failed':
        return 'Periksa koneksi internet kamu.';

      default:
        return 'Login gagal. Silakan coba kembali.';
    }
  }

  // ============================================================
  // PESAN ERROR REGISTRASI
  // ============================================================

  String _registerError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'Email ini sudah terdaftar.';

      case 'invalid-email':
        return 'Format email tidak valid.';

      case 'weak-password':
        return 'Password terlalu lemah.';

      case 'operation-not-allowed':
        return 'Registrasi email belum diaktifkan.';

      case 'too-many-requests':
        return 'Terlalu banyak percobaan. '
            'Coba lagi nanti.';

      default:
        return 'Registrasi gagal. Silakan coba kembali.';
    }
  }

  // ============================================================
  // MENOLAK AKSES LOGIN DAN MENGAKHIRI SESI
  // ============================================================

  Future<String> _tolakLogin(String pesan) async {
    _authorizedUser = null;
    _authorizedProfile = null;

    try {
      await _authService.logout();
    } catch (e) {
      debugPrint('ERROR MENGAKHIRI SESI: $e');

      return 'Akses ditolak, tetapi sesi gagal diakhiri. '
          'Silakan tutup aplikasi dan hubungi pengelola.';
    }

    return pesan;
  }

  // ============================================================
  // PROSES LOGIN MAHASISWA
  // ============================================================

  Future<String?> _loginMahasiswa(
    String email,
    String password,
  ) async {
    _authorizedUser = null;
    _authorizedProfile = null;

    // Tahap 1: autentikasi email dan password
    try {
      await _authService.login(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      return _loginError(e);
    } catch (_) {
      return 'Terjadi kesalahan. Silakan coba kembali.';
    }

    final user = _authService.currentUser;

    if (user == null) {
      return await _tolakLogin(
        'Sesi login tidak tersedia.',
      );
    }

    // Tahap 2: pemeriksaan profil dan role
    try {
      final profil = await _firestoreService.getProfil(
        user.uid,
      );

      // Akun tanpa dokumen profil tidak diperbolehkan masuk
      if (profil == null) {
        return await _tolakLogin(
          'Data profil akun tidak ditemukan. '
          'Silakan hubungi pengelola.',
        );
      }

      // Mendukung akun mahasiswa lama yang belum memiliki role
      final role = (profil['role'] ?? 'mahasiswa')
          .toString();

      // Admin tidak boleh masuk melalui login mahasiswa
      if (role == 'admin') {
        return await _tolakLogin(
          'Akun ini merupakan akun admin. '
          'Silakan masuk melalui halaman Login Admin.',
        );
      }

      // Role selain mahasiswa juga ditolak
      if (role != 'mahasiswa') {
        return await _tolakLogin(
          'Akun ini tidak memiliki akses sebagai mahasiswa.',
        );
      }

      // Memastikan sesi masih menggunakan akun yang diperiksa
      if (_authService.currentUser?.uid != user.uid) {
        return await _tolakLogin(
          'Sesi login berubah. Silakan masuk kembali.',
        );
      }

      // Simpan akun yang telah lolos pemeriksaan
      _authorizedUser = user;
      _authorizedProfile = profil;

      return null;
    } catch (e) {
      debugPrint('ERROR PEMERIKSAAN ROLE: $e');

      return await _tolakLogin(
        'Gagal memeriksa hak akses akun. '
        'Silakan coba kembali.',
      );
    }
  }

  // ============================================================
  // NAVIGASI SETELAH LOGIN BERHASIL
  // ============================================================

  void _setelahLogin() {
    final user = _authorizedUser;
    final profil = _authorizedProfile;

    if (!mounted ||
        user == null ||
        profil == null ||
        _authService.currentUser?.uid != user.uid) {
      return;
    }

    // Hanya mahasiswa yang telah lolos pemeriksaan
    // dapat diarahkan ke dashboard pelapor
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => PelaporPage(
          user: user,
          initialNama: (
            profil['nama'] ??
            user.displayName ??
            'Mahasiswa'
          ).toString(),
          initialEmail: (
            user.email ??
            profil['email'] ??
            ''
          ).toString(),
        ),
      ),
    );
  }

  // ============================================================
  // REGISTRASI MAHASISWA
  // ============================================================

  void _bukaRegistrasi() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (registerContext) {
          return RegisterScreen(
            onRegister: (nama, email, password) async {
              try {
                final credential =
                    await _authService.register(
                  email: email,
                  password: password,
                );

                final user = credential.user;

                if (user == null) {
                  return 'Registrasi gagal. '
                      'Silakan coba kembali.';
                }

                await _firestoreService.simpanProfil(
                  uid: user.uid,
                  nama: nama,
                  email: email,
                );

                await _authService.logout();

                return null;
              } on FirebaseAuthException catch (e) {
                return _registerError(e);
              } catch (_) {
                return 'Registrasi atau penyimpanan '
                    'profil gagal. Silakan hubungi pengelola.';
              }
            },
            onBackToLogin: () {
              Navigator.of(registerContext).pop();
            },
          );
        },
      ),
    );
  }

  // ============================================================
  // BUILD LOGIN MAHASISWA
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F6FA),
        foregroundColor: const Color(0xFF2B124C),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          tooltip: 'Kembali ke beranda',
          onPressed: () {
            Navigator.of(context).pop();
          },
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: LoginScreen(
        isAdmin: false,
        showRegister: true,
        onSignIn: _loginMahasiswa,
        onSignedIn: _setelahLogin,
        onRegister: _bukaRegistrasi,
      ),
    );
  }
}

// ==============================================================
// HALAMAN PELAPOR DENGAN PROFIL REAL-TIME
// ==============================================================

class PelaporPage extends StatefulWidget {
  final User user;
  final String initialNama;
  final String initialEmail;

  const PelaporPage({
    super.key,
    required this.user,
    required this.initialNama,
    required this.initialEmail,
  });

  @override
  State<PelaporPage> createState() => _PelaporPageState();
}

class _PelaporPageState extends State<PelaporPage> {
  final AuthService _authService = AuthService();

  late final Stream<DocumentSnapshot<Map<String, dynamic>>>
      _profilStream;

  bool _loggingOut = false;

  @override
  void initState() {
    super.initState();

    // Memantau perubahan profil secara real-time
    _profilStream = FirebaseFirestore.instance
        .collection('users')
        .doc(widget.user.uid)
        .snapshots();
  }

  // ============================================================
  // KEMBALI KE LANDING PAGE
  // ============================================================

  void _kembaliKeBeranda() {
    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => const AppEntry(),
      ),
      (route) => false,
    );
  }

  // ============================================================
  // LOGOUT
  // ============================================================

  Future<void> _akhiriSesi() async {
    if (!mounted || _loggingOut) return;

    setState(() {
      _loggingOut = true;
    });

    try {
      // Lepaskan dashboard dan StreamBuilder sebelum logout.
      await WidgetsBinding.instance.endOfFrame;

      await _authService.logout();
    } catch (_) {
      if (mounted) {
        setState(() {
          _loggingOut = false;
        });
      }

      rethrow;
    }
  }

  Future<void> _logout() async {
    if (_loggingOut) return;

    try {
      await _akhiriSesi();

      if (!mounted) return;

      _kembaliKeBeranda();
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Gagal keluar dari akun. Silakan coba kembali.',
          ),
        ),
      );
    }
  }

  // ============================================================
  // NAVIGASI BUAT LAPORAN
  // ============================================================

  void _bukaBuatLaporan(
    String nama,
    String email,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReportingScreen(
          uid: widget.user.uid,
          nama: nama,
          email: email,
        ),
      ),
    );
  }

  // ============================================================
  // NAVIGASI RIWAYAT LAPORAN
  // ============================================================

  void _bukaRiwayat() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HistoryScreen(
          uid: widget.user.uid,
        ),
      ),
    );
  }

  // ============================================================
  // NAVIGASI PROFIL
  // ============================================================

  void _bukaProfil(
    String nama,
    String email,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProfileScreen(
          name: nama,
          email: email,
          roleLabel: 'Mahasiswa',
          onSignOut: _akhiriSesi,
          onSignedOut: _kembaliKeBeranda,
        ),
      ),
    );
  }

  // ============================================================
  // BUILD DASHBOARD PELAPOR
  // ============================================================

  @override
  Widget build(BuildContext context) {
    if (_loggingOut) {
      return const Scaffold(
        backgroundColor: Color(0xFFF8F6FA),
        body: Center(
          child: CircularProgressIndicator(
            color: Color(0xFF7518C9),
          ),
        ),
      );
    }

    return StreamBuilder<
        DocumentSnapshot<Map<String, dynamic>>>(
      stream: _profilStream,
      builder: (context, snapshot) {
        final profil = snapshot.data?.data();

        final namaTersimpan =
            profil?['nama']?.toString().trim();

        final nama = namaTersimpan != null &&
                namaTersimpan.isNotEmpty
            ? namaTersimpan
            : widget.initialNama;

        final email = widget.user.email ??
            widget.initialEmail;

        return DashboardScreen(
          uid: widget.user.uid,
          nama: nama,
          email: email,

          onBuatLaporan: () {
            _bukaBuatLaporan(nama, email);
          },

          onRiwayat: _bukaRiwayat,

          onProfil: () {
            _bukaProfil(nama, email);
          },

          onLogout: _loggingOut
              ? null
              : _logout,
        );
      },
    );
  }
}
