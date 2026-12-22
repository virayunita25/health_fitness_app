import 'package:flutter/material.dart';

import '../helpers/api_helper.dart';
import '../models/user_model.dart';

import 'login_page.dart';

class ProfilePage extends StatefulWidget {
  final UserModel currentUser;

  const ProfilePage({super.key, required this.currentUser});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late UserModel user;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();

    user = widget.currentUser;
    loadProfile();
  }

  // AMBIL DATA PROFIL TERBARU DARI MOCKAPI
  Future<void> loadProfile() async {
    final id = widget.currentUser.id;

    if (id == null || id.isEmpty) {
      setState(() {
        isLoading = false;
      });
      return;
    }

    try {
      final data = await ApiHelper.getById('users', id);

      if (!mounted) return;

      setState(() {
        user = UserModel.fromJson(data);
        isLoading = false;
        errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  // LOGOUT
  void logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (route) => false,
    );
  }

  // KONFIRMASI LOGOUT
  void showLogoutDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: const Text('Konfirmasi Logout'),
          content: const Text('Apakah kamu yakin ingin keluar dari akun?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Batal', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                logout();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F6),

      body: RefreshIndicator(
        color: Colors.green,
        onRefresh: loadProfile,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 20),

              // FOTO PROFIL
              const CircleAvatar(
                radius: 55,
                backgroundColor: Colors.green,
                child: Icon(Icons.person, size: 65, color: Colors.white),
              ),

              const SizedBox(height: 15),

              // NAMA PENGGUNA
              Text(
                user.nama,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 5),

              // EMAIL PENGGUNA
              Text(
                user.email,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey, fontSize: 15),
              ),

              const SizedBox(height: 15),

              if (isLoading)
                const CircularProgressIndicator(color: Colors.green),

              if (errorMessage != null && !isLoading)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 15),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Data profil belum dapat diperbarui: $errorMessage',
                    style: const TextStyle(color: Colors.black87),
                  ),
                ),

              const SizedBox(height: 25),

              _sectionTitle('Informasi Akun'),

              const SizedBox(height: 12),

              _profileCard(
                icon: Icons.person_outline,
                title: 'Nama Lengkap',
                value: user.nama,
              ),

              _profileCard(
                icon: Icons.email_outlined,
                title: 'Email',
                value: user.email,
              ),

              _profileCard(
                icon: Icons.verified_user_outlined,
                title: 'Status Akun',
                value: 'Terdaftar',
              ),

              const SizedBox(height: 25),

              _sectionTitle('Tentang Aplikasi'),

              const SizedBox(height: 12),

              _profileCard(
                icon: Icons.favorite_outline,
                title: 'Nama Aplikasi',
                value: 'Health Monitoring',
              ),

              _profileCard(
                icon: Icons.info_outline,
                title: 'Versi Aplikasi',
                value: '1.0.0',
              ),

              const SizedBox(height: 30),

              // TOMBOL LOGOUT
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: showLogoutDialog,
                  icon: const Icon(Icons.logout),
                  label: const Text(
                    'Logout',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 25),
            ],
          ),
        ),
      ),
    );
  }

  // JUDUL BAGIAN
  Widget _sectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  // KARTU INFORMASI PROFIL
  Widget _profileCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.green.shade50,
            child: Icon(icon, color: Colors.green),
          ),

          const SizedBox(width: 15),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),

                const SizedBox(height: 5),

                Text(
                  value.isEmpty ? '-' : value,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
