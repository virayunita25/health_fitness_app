
import 'package:flutter/material.dart';

import '../models/workout_model.dart';
import '../services/workout_service.dart';

class WorkoutPage extends StatefulWidget {
  const WorkoutPage({super.key});

  @override
  State<WorkoutPage> createState() => _WorkoutPageState();
}

class _WorkoutPageState extends State<WorkoutPage> {
  final namaController = TextEditingController();
  final durasiController = TextEditingController();
  final kaloriController = TextEditingController();

  List<WorkoutModel> daftarWorkout = [];

  String kategoriDipilih = 'Kardio';
  bool loading = false;
  bool menyimpan = false;

  static const Color hijau = Color(0xFF2E7D32);
  static const Color hijauMuda = Color(0xFFE8F5E9);

  final List<String> kategori = [
    'Kardio',
    'Kekuatan',
    'Fleksibilitas',
    'Olahraga Lainnya',
  ];

  @override
  void initState() {
    super.initState();
    ambilData();
  }

  @override
  void dispose() {
    namaController.dispose();
    durasiController.dispose();
    kaloriController.dispose();
    super.dispose();
  }

  // Mengambil data workout dari MockAPI
  Future<void> ambilData() async {
    setState(() {
      loading = true;
    });

    try {
      final data = await WorkoutService.getAll();

      if (!mounted) return;

      setState(() {
        daftarWorkout = data;
      });
    } catch (e) {
      if (!mounted) return;
      tampilPesan('Gagal mengambil data: $e');
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  // Menghitung total kalori
  num get totalKalori {
    return daftarWorkout.fold<num>(
      0,
      (total, item) => total + item.kalori,
    );
  }

  // Menghitung total durasi
  num get totalDurasi {
    return daftarWorkout.fold<num>(
      0,
      (total, item) => total + item.durasi,
    );
  }

  // Menambahkan workout
  Future<void> tambahWorkout() async {
    if (namaController.text.trim().isEmpty ||
        durasiController.text.trim().isEmpty ||
        kaloriController.text.trim().isEmpty) {
      tampilPesan('Semua data harus diisi');
      return;
    }

    final durasi = num.tryParse(durasiController.text);
    final kalori = num.tryParse(kaloriController.text);

    if (durasi == null || durasi <= 0) {
      tampilPesan('Durasi harus lebih dari 0');
      return;
    }

    if (kalori == null || kalori < 0) {
      tampilPesan('Kalori tidak valid');
      return;
    }

    setState(() {
      menyimpan = true;
    });

    try {
      final workout = WorkoutModel(
        nama: namaController.text.trim(),
        kategori: kategoriDipilih,
        durasi: durasi,
        kalori: kalori,
        tanggal: DateTime.now().toIso8601String(),
      );

      await WorkoutService.create(workout);

      namaController.clear();
      durasiController.clear();
      kaloriController.clear();

      await ambilData();

      if (!mounted) return;
      tampilPesan('Aktivitas berhasil disimpan');
    } catch (e) {
      if (!mounted) return;
      tampilPesan('Gagal menyimpan aktivitas: $e');
    } finally {
      if (mounted) {
        setState(() {
          menyimpan = false;
        });
      }
    }
  }

  // Menghapus workout
  Future<void> hapusWorkout(WorkoutModel item) async {
    if (item.id == null) return;

    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Aktivitas'),
        content: Text('Hapus aktivitas ${item.nama}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (konfirmasi != true) return;

    try {
      await WorkoutService.delete(item.id!);
      await ambilData();

      if (!mounted) return;
      tampilPesan('Aktivitas berhasil dihapus');
    } catch (e) {
      if (!mounted) return;
      tampilPesan('Gagal menghapus aktivitas: $e');
    }
  }

  void tampilPesan(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan)),
    );
  }

  String formatTanggal(String tanggal) {
    final date = DateTime.tryParse(tanggal);

    if (date == null) return tanggal;

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  IconData iconKategori(String kategori) {
    switch (kategori) {
      case 'Kardio':
        return Icons.directions_run;
      case 'Kekuatan':
        return Icons.fitness_center;
      case 'Fleksibilitas':
        return Icons.self_improvement;
      default:
        return Icons.sports;
    }
  }

  @override
  Widget build(BuildContext context) {
    final riwayat = [...daftarWorkout]
      ..sort((a, b) => b.tanggal.compareTo(a.tanggal));

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Workout',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: hijau,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: ambilData,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: ambilData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Ringkasan workout
                  Row(
                    children: [
                      Expanded(
                        child: kartuRingkasan(
                          'Total Kalori',
                          '${totalKalori.toStringAsFixed(0)} kcal',
                          Icons.local_fire_department,
                          Colors.orange,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: kartuRingkasan(
                          'Total Durasi',
                          '${totalDurasi.toStringAsFixed(0)} menit',
                          Icons.timer,
                          Colors.blue,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Form workout
                  const Text(
                    'Tambah Aktivitas Olahraga',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  TextField(
                    controller: namaController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Olahraga',
                      prefixIcon: Icon(Icons.sports_gymnastics),
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 12),

                  DropdownButtonFormField<String>(
                    value: kategoriDipilih,
                    decoration: const InputDecoration(
                      labelText: 'Kategori Olahraga',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.category),
                    ),
                    items: kategori.map((item) {
                      return DropdownMenuItem(
                        value: item,
                        child: Text(item),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          kategoriDipilih = value;
                        });
                      }
                    },
                  ),

                  const SizedBox(height: 12),

                  TextField(
                    controller: durasiController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Durasi (menit)',
                      prefixIcon: Icon(Icons.timer),
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 12),

                  TextField(
                    controller: kaloriController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Kalori Terbakar (kcal)',
                      prefixIcon: Icon(Icons.local_fire_department),
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: menyimpan ? null : tambahWorkout,
                      icon: const Icon(Icons.add),
                      label: const Text('Simpan Aktivitas'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: hijau,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(14),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Riwayat workout
                  const Text(
                    'Riwayat Olahraga',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  if (riwayat.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text('Belum ada aktivitas olahraga'),
                      ),
                    ),

                  ...riwayat.map(
                    (item) => Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: hijauMuda,
                          child: Icon(
                            iconKategori(item.kategori),
                            color: hijau,
                          ),
                        ),
                        title: Text(
                          item.nama,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          '${item.kategori} • '
                          '${item.durasi} menit • '
                          '${item.kalori} kcal\n'
                          '${formatTanggal(item.tanggal)}',
                        ),
                        isThreeLine: true,
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.delete,
                            color: Colors.red,
                          ),
                          onPressed: () => hapusWorkout(item),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget kartuRingkasan(
    String judul,
    String nilai,
    IconData icon,
    Color warna,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: warna, size: 30),
          const SizedBox(height: 8),
          Text(
            nilai,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(judul),
        ],
      ),
    );
  }
}
