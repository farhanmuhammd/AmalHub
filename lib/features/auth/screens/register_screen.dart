import 'package:flutter/material.dart';
import '../../../constants/colors.dart';
import '../widgets/custom_text_field.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  bool _isAgreed = false;
  bool isLoading = false;
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final communityController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  Future<void> register() async {
    try {
      if (nameController.text.trim().isEmpty) {
        throw Exception('Nama lengkap wajib diisi');
      }

      if (emailController.text.trim().isEmpty) {
        throw Exception('Email wajib diisi');
      }

      if (passwordController.text.length < 8) {
        throw Exception('Password minimal 8 karakter');
      }

      if (passwordController.text != confirmPasswordController.text) {
        throw Exception('Konfirmasi password tidak cocok');
      }

      setState(() {
        isLoading = true;
      });

      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: emailController.text.trim(),
            password: passwordController.text,
          );

      await FirebaseFirestore.instance
          .collection('users')
          .doc(credential.user!.uid)
          .set({
            'uid': credential.user!.uid,
            'name': nameController.text.trim(),
            'email': emailController.text.trim(),
            'community': communityController.text.trim(),
            'role': 'user',
            'createdAt': Timestamp.now(),
          });

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Pendaftaran berhasil')));

      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message ?? 'Pendaftaran gagal')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Daftar Account',
          style: TextStyle(
            color: AppColors.textDark,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Bergabung dengan\nAmalHub',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Mulailah perjalanan spiritual Anda dan berikan kontribusi terbaik bagi komunitas.',
                style: TextStyle(color: AppColors.textGrey, fontSize: 14),
              ),
              const SizedBox(height: 32),

              // Form fields
              CustomTextField(
                controller: nameController,
                label: 'Nama Lengkap',
                hintText: 'Masukkan nama lengkap Anda',
                prefixIcon: Icons.person_outline,
              ),
              CustomTextField(
                controller: emailController,
                label: 'Email',
                hintText: 'Contoh: amalhub@email.com',
                prefixIcon: Icons.email_outlined,
              ),
              CustomTextField(
                controller: communityController,
                label: 'Nama Masjid / Komunitas (Opsional)',
                hintText: 'Masukkan nama komunitas Anda',
                prefixIcon: Icons.mosque_outlined,
              ),
              CustomTextField(
                controller: passwordController,
                label: 'Kata Sandi',
                hintText: 'Minimal 8 karakter',
                prefixIcon: Icons.lock_outline,
                isPassword: true,
                suffixIcon: Icons.visibility_outlined,
              ),
              CustomTextField(
                controller: confirmPasswordController,
                label: 'Konfirmasi Kata Sandi',
                hintText: 'Ulangi kata sandi Anda',
                prefixIcon: Icons.lock_outline,
                isPassword: true,
                suffixIcon: Icons.visibility_outlined,
              ),

              // Checkbox Syarat & Ketentuan
              Row(
                children: [
                  Checkbox(
                    value: _isAgreed,
                    activeColor: AppColors.primary,
                    onChanged: (value) {
                      setState(() {
                        _isAgreed = value ?? false;
                      });
                    },
                  ),
                  const Expanded(
                    child: Text.rich(
                      TextSpan(
                        text: 'Saya setuju dengan ',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textDark,
                        ),
                        children: [
                          TextSpan(
                            text: 'Syarat & Ketentuan',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextSpan(text: ' serta '),
                          TextSpan(
                            text: 'Kebijakan Privasi',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextSpan(text: ' AmalHub.'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Tombol Daftar
              ElevatedButton(
                onPressed: (_isAgreed && !isLoading) ? register : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  disabledBackgroundColor: AppColors.primary.withOpacity(0.5),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Daftar Sekarang',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward, color: Colors.white),
                        ],
                      ),
              ),
              const SizedBox(height: 24),

              // Footer keamanan data
              const Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      color: Colors.orange,
                      size: 16,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'DATA ANDA TERENKRIPSI SECARA AMAN',
                      style: TextStyle(
                        color: AppColors.textGrey,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
