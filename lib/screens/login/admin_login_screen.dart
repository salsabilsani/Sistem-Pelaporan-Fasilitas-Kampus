import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../admin/admin_dashboard_screen.dart';
import 'login_screen.dart';

class AdminLoginScreen extends StatelessWidget {
  AdminLoginScreen({super.key});

  static const Color _background = Color(0xFFF8F6FA);
  static const Color _primary = Color(0xFF2B124C);

  final AuthService _authService = AuthService();

  Future<String?> _loginAdmin(
    String email,
    String password,
  ) async {
    try {
      await _authService.login(
        email: email,
        password: password,
      );

      final user = _authService.currentUser;

      if (user == null) {
        return 'Login gagal. Silakan coba kembali.';
      }

      final profil =
          await FirestoreService().getProfil(user.uid);

      final role = profil?['role'];

      if (role != 'admin') {
        await _authService.logout();
        return 'Akun ini tidak memiliki akses admin.';
      }

      return null;
    } on FirebaseAuthException catch (e) {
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
          return 'Terlalu banyak percobaan. Coba lagi nanti.';
        default:
          return 'Login gagal. Silakan coba kembali.';
      }
    } catch (e) {
      await _authService.logout();
      return 'Terjadi kesalahan. Silakan coba kembali.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: _primary,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          tooltip: 'Kembali',
          onPressed: () {
            Navigator.of(context).pop();
          },
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text(
          'Login Admin',
          style: TextStyle(
            color: _primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: LoginScreen(
        showRegister: false,
         isAdmin: true,
        onSignIn: _loginAdmin,
        onSignedIn: () {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => const AdminDashboardScreen(),
            ),
          );
        },
      ),
    );
  }
}
