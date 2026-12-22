
import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../models/health_model.dart';
import '../models/nutrition_model.dart';
import '../models/workout_model.dart';
import '../models/progress_model.dart';

import '../services/health_service.dart';
import '../services/nutrition_service.dart';
import '../services/workout_service.dart';
import '../services/progress_service.dart';

import 'health_page.dart';
import 'workout_page.dart';
import 'nutrition_page.dart';
import 'progress_page.dart';
import 'profile_page.dart';
import 'login_page.dart';

class HomePage extends StatefulWidget {
  final UserModel currentUser;

  const HomePage({
    super.key,
    required this.currentUser,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;
  bool isLoading = true;
  String? errorMessage;

  List<HealthModel> healthList = [];
  List<NutritionModel> nutritionList = [];
  List<WorkoutModel> workoutList = [];
  List<ProgressModel> progressList = [];

  final List<String> titles = [
    'Beranda',
    'Health',
    'Workout',
    'Nutrition',
    'Progress',
    'Profile',
  ];

  String get displayName {
    final nama = widget.currentUser.nama.trim();
    return nama.isEmpty ? 'Pengguna' : nama;
  }

  String get displayEmail => widget.currentUser.email;

  @override
  void initState() {
    super.initState();
    loadDashboardData();
  }

  // MENGAMBIL DATA DATABASE
  Future<void> loadDashboardData() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final results = await Future.wait([
        HealthService.getAll(),
        NutritionService.getAll(),
        WorkoutService.getAll(),
        ProgressService.getAll(),
      ]);

      if (!mounted) return;

      setState(() {
        healthList = results[0] as List<HealthModel>;
        nutritionList = results[1] as List<NutritionModel>;
        workoutList = results[2] as List<WorkoutModel>;
        progressList = results[3] as List<ProgressModel>;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage =
            e.toString().replaceFirst('Exception: ', '');
        isLoading = false;
      });
    }
  }

  // DATA HEALTH SESUAI NAMA AKUN LOGIN
  HealthModel? get activeHealth {
    final namaLogin = displayName.trim().toLowerCase();

    final dataPengguna = healthList.where((item) {
      return item.nama.trim().toLowerCase() == namaLogin;
    }).toList();

    if (dataPengguna.isEmpty) return null;

    dataPengguna.sort((a, b) {
      final tanggalA =
          DateTime.tryParse(a.createdAt ?? '') ??
              DateTime(2000);

      final tanggalB =
          DateTime.tryParse(b.createdAt ?? '') ??
              DateTime(2000);

      return tanggalB.compareTo(tanggalA);
    });

    return dataPengguna.first;
  }

  // CEK TANGGAL HARI INI
  bool isToday(String tanggal) {
    final date = DateTime.tryParse(tanggal);

    if (date == null) return false;

    final now = DateTime.now();

    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  // KALORI MAKANAN
  num get totalKaloriMakanan {
    return nutritionList
        .where((item) =>
            item.jenis.toLowerCase() == 'makanan' &&
            isToday(item.tanggal))
        .fold<num>(0, (total, item) => total + item.kalori);
  }

  // AIR MINUM
  num get totalAir {
    return nutritionList
        .where((item) =>
            item.jenis.toLowerCase() == 'air' &&
            isToday(item.tanggal))
        .fold<num>(0, (total, item) => total + item.air);
  }

  // KALORI OLAHRAGA
  num get totalKaloriOlahraga {
    return workoutList
        .where((item) => isToday(item.tanggal))
        .fold<num>(0, (total, item) => total + item.kalori);
  }

  // DURASI OLAHRAGA
  num get totalDurasiOlahraga {
    return workoutList
        .where((item) => isToday(item.tanggal))
        .fold<num>(0, (total, item) => total + item.durasi);
  }

  // LANGKAH
  num get totalLangkah {
    return progressList
        .where((item) => isToday(item.tanggal))
        .fold<num>(0, (total, item) => total + item.langkah);
  }

  // BMI
  double get bmi {
    final health = activeHealth;

    if (health == null || health.tinggi <= 0) {
      return 0;
    }

    final tinggiMeter = health.tinggi / 100;

    return health.berat / (tinggiMeter * tinggiMeter);
  }

  String get bmiCategory {
    if (activeHealth == null) return 'Belum tersedia';
    if (bmi < 18.5) return 'Kurus';
    if (bmi < 25) return 'Normal';
    if (bmi < 30) return 'Berlebih';
    return 'Obesitas';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F6),

      appBar: AppBar(
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          titles[selectedIndex],
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Muat ulang data',
            icon: const Icon(Icons.refresh),
            onPressed: loadDashboardData,
          ),
          IconButton(
            tooltip: 'Notifikasi',
            icon: const Icon(Icons.notifications_none),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Tidak ada notifikasi baru'),
                ),
              );
            },
          ),
        ],
      ),

      drawer: _buildDrawer(),

      body: _buildBody(),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Health',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.fitness_center),
            label: 'Workout',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant),
            label: 'Nutrition',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.timer),
            label: 'Progress',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  // NAVIGASI HALAMAN
  Widget _buildBody() {
    switch (selectedIndex) {
      case 0:
        return _buildDashboard();

      case 1:
        return const HealthPage();

      case 2:
        return const WorkoutPage();

      case 3:
        return const NutritionPage();

      case 4:
        return const ProgressPage();

      case 5:
        return ProfilePage(
          currentUser: widget.currentUser,
        );

      default:
        return _buildDashboard();
    }
  }

  // DASHBOARD
  Widget _buildDashboard() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: Colors.green,
        ),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off,
                size: 55,
                color: Colors.red,
              ),
              const SizedBox(height: 12),
              const Text(
                'Gagal mengambil data dari database',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 15),
              ElevatedButton.icon(
                onPressed: loadDashboardData,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final health = activeHealth;

    return RefreshIndicator(
      color: Colors.green,
      onRefresh: loadDashboardData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Halo, $displayName! 👋',
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Tetap sehat dan aktif hari ini.',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 15,
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Health Overview',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            Row(
              children: [
                Expanded(
                  child: _healthCard(
                    title: 'Berat',
                    value: health == null
                        ? '-'
                        : '${health.berat} kg',
                    icon: Icons.monitor_weight,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _healthCard(
                    title: 'Tinggi',
                    value: health == null
                        ? '-'
                        : '${health.tinggi} cm',
                    icon: Icons.height,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _healthCard(
                    title: 'BMI',
                    value: health == null
                        ? '-'
                        : bmi.toStringAsFixed(1),
                    icon: Icons.accessibility_new,
                    subtitle: bmiCategory,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _healthCard(
                    title: 'Detak Jantung',
                    value: health == null
                        ? '-'
                        : '${health.detakjantung} bpm',
                    icon: Icons.favorite,
                  ),
                ),
              ],
            ),

            if (health == null) ...[
              const SizedBox(height: 12),
              _infoMessage(
                'Belum ada data kesehatan untuk $displayName. Silakan isi melalui menu Health.',
              ),
            ],

            const SizedBox(height: 25),

            const Text(
              'Aktivitas Hari Ini',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            _activityCard(
              icon: Icons.local_fire_department,
              title: 'Kalori Terbakar',
              value:
                  '${totalKaloriOlahraga.toStringAsFixed(0)} kcal',
            ),

            _activityCard(
              icon: Icons.timer,
              title: 'Waktu Olahraga',
              value:
                  '${totalDurasiOlahraga.toStringAsFixed(0)} menit',
            ),

            _activityCard(
              icon: Icons.water_drop,
              title: 'Air Minum',
              value:
                  '${(totalAir * 1000).toStringAsFixed(0)} ml',
            ),

            _activityCard(
              icon: Icons.directions_walk,
              title: 'Langkah',
              value:
                  '${totalLangkah.toStringAsFixed(0)} langkah',
            ),

            const SizedBox(height: 25),

            const Text(
              'Asupan Nutrisi Hari Ini',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            _activityCard(
              icon: Icons.restaurant,
              title: 'Kalori Makanan',
              value:
                  '${totalKaloriMakanan.toStringAsFixed(0)} kcal',
            ),

            const SizedBox(height: 15),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.format_quote,
                    color: Colors.white,
                    size: 35,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Kesehatan adalah investasi terbaik untuk masa depan.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Tetap semangat menjaga kesehatan!',
                    style: TextStyle(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // PESAN INFORMASI
  Widget _infoMessage(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline,
            color: Colors.orange,
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(message)),
        ],
      ),
    );
  }

  // DRAWER
  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(
              color: Colors.green,
            ),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(
                Icons.person,
                size: 40,
                color: Colors.green,
              ),
            ),
            accountName: Text(
              displayName,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            accountEmail: Text(displayEmail),
          ),

          _drawerItem(
            icon: Icons.home,
            title: 'Beranda',
            index: 0,
          ),
          _drawerItem(
            icon: Icons.favorite,
            title: 'Health Monitoring',
            index: 1,
          ),
          _drawerItem(
            icon: Icons.fitness_center,
            title: 'Workout',
            index: 2,
          ),
          _drawerItem(
            icon: Icons.restaurant,
            title: 'Nutrition',
            index: 3,
          ),
          _drawerItem(
            icon: Icons.timer,
            title: 'Progress',
            index: 4,
          ),

          const Divider(),

          _drawerItem(
            icon: Icons.person,
            title: 'Profile',
            index: 5,
          ),

          ListTile(
            leading: const Icon(
              Icons.logout,
              color: Colors.red,
            ),
            title: const Text('Logout'),
            onTap: logout,
          ),
        ],
      ),
    );
  }

  // LOGOUT
  void logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginPage(),
      ),
      (route) => false,
    );
  }

  // ITEM DRAWER
  Widget _drawerItem({
    required IconData icon,
    required String title,
    required int index,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: selectedIndex == index
            ? Colors.green
            : Colors.grey,
      ),
      title: Text(title),
      selected: selectedIndex == index,
      selectedTileColor: Colors.green.withOpacity(0.08),
      onTap: () {
        setState(() {
          selectedIndex = index;
        });
        Navigator.pop(context);
      },
    );
  }

  // KARTU HEALTH
  Widget _healthCard({
    required String title,
    required String value,
    required IconData icon,
    String? subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 35,
            color: Colors.green,
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                color: Colors.green,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // KARTU AKTIVITAS
  Widget _activityCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.green.shade100,
            child: Icon(
              icon,
              color: Colors.green,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 16),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
