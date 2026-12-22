
import 'package:flutter/material.dart';

import '../models/nutrition_model.dart';
import '../services/nutrition_service.dart';

class NutritionPage extends StatefulWidget {
  const NutritionPage({super.key});

  @override
  State<NutritionPage> createState() => _NutritionPageState();
}

class _NutritionPageState extends State<NutritionPage> {
  final namaController = TextEditingController();
  final kaloriController = TextEditingController();

  List<NutritionModel> daftarNutrition = [];

  bool loading = false;
  bool menyimpan = false;

  static const Color hijau = Color(0xFF2E7D32);
  static const Color hijauMuda = Color(0xFFE8F5E9);

  @override
  void initState() {
    super.initState();
    ambilData();
  }

  @override
  void dispose() {
    namaController.dispose();
    kaloriController.dispose();
    super.dispose();
  }

  // Mengambil data dari MockAPI
  Future<void> ambilData() async {
    setState(() {
      loading = true;
    });

    try {
      final data = await NutritionService.getAll();

      if (!mounted) return;

      setState(() {
        daftarNutrition = data;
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
    return daftarNutrition
        .where((item) => item.jenis == 'makanan')
        .fold<num>(0, (total, item) => total + item.kalori);
  }

  // Menghitung total air dalam liter
  num get totalAir {
    return daftarNutrition
        .where((item) => item.jenis == 'air')
        .fold<num>(0, (total, item) => total + item.air);
  }

  // Menambahkan makanan
  Future<void> tambahMakanan() async {
    if (namaController.text.trim().isEmpty ||
        kaloriController.text.trim().isEmpty) {
      tampilPesan('Nama makanan dan kalori harus diisi');
      return;
    }

    final kalori = num.tryParse(kaloriController.text);

    if (kalori == null || kalori < 0) {
      tampilPesan('Kalori harus berupa angka yang valid');
      return;
    }

    setState(() {
      menyimpan = true;
    });

    try {
      final nutrition = NutritionModel(
        jenis: 'makanan',
        nama: namaController.text.trim(),
        kalori: kalori,
        air: 0,
        tanggal: DateTime.now().toIso8601String(),
      );

      await NutritionService.create(nutrition);

      namaController.clear();
      kaloriController.clear();

      await ambilData();

      if (!mounted) return;
      tampilPesan('Makanan berhasil ditambahkan');
    } catch (e) {
      if (!mounted) return;
      tampilPesan('Gagal menambahkan makanan: $e');
    } finally {
      if (mounted) {
        setState(() {
          menyimpan = false;
        });
      }
    }
  }

  // Menambahkan konsumsi air 250 ml
  Future<void> tambahAir() async {
    setState(() {
      menyimpan = true;
    });

    try {
      final nutrition = NutritionModel(
        jenis: 'air',
        nama: 'Minum Air',
        kalori: 0,
        air: 0.25,
        tanggal: DateTime.now().toIso8601String(),
      );

      await NutritionService.create(nutrition);

      await ambilData();

      if (!mounted) return;
      tampilPesan('Konsumsi air berhasil ditambahkan');
    } catch (e) {
      if (!mounted) return;
      tampilPesan('Gagal menambahkan air: $e');
    } finally {
      if (mounted) {
        setState(() {
          menyimpan = false;
        });
      }
    }
  }

  // Menghapus data
  Future<void> hapusData(NutritionModel item) async {
    if (item.id == null) return;

    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Data'),
        content: Text('Hapus ${item.nama} dari riwayat?'),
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
      await NutritionService.delete(item.id!);
      await ambilData();

      if (!mounted) return;
      tampilPesan('Data berhasil dihapus');
    } catch (e) {
      if (!mounted) return;
      tampilPesan('Gagal menghapus data: $e');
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

  @override
  Widget build(BuildContext context) {
    final makanan = daftarNutrition
        .where((item) => item.jenis == 'makanan')
        .toList()
      ..sort((a, b) => b.tanggal.compareTo(a.tanggal));

    final riwayatAir = daftarNutrition
        .where((item) => item.jenis == 'air')
        .toList()
      ..sort((a, b) => b.tanggal.compareTo(a.tanggal));

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Nutrition',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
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
                  // Ringkasan kalori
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
                          'Total Air',
                          '${totalAir.toStringAsFixed(2)} L',
                          Icons.water_drop,
                          Colors.blue,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Form makanan
                  const Text(
                    'Tambah Makanan',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  TextField(
                    controller: namaController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Makanan',
                      prefixIcon: Icon(Icons.restaurant),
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
                      labelText: 'Kalori (kcal)',
                      prefixIcon: Icon(Icons.local_fire_department),
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: menyimpan ? null : tambahMakanan,
                      icon: const Icon(Icons.add),
                      label: const Text('Simpan Makanan'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: hijau,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(14),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Konsumsi air
                  const Text(
                    'Konsumsi Air',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: hijauMuda,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.water_drop,
                          color: Colors.blue,
                          size: 40,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${totalAir.toStringAsFixed(2)} Liter',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text('Total air yang sudah diminum'),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: menyimpan ? null : tambahAir,
                          icon: const Icon(Icons.add),
                          label: const Text('Tambah 250 ml'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: hijau,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Riwayat makanan
                  const Text(
                    'Riwayat Makanan',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  if (makanan.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Text('Belum ada data makanan'),
                      ),
                    ),

                  ...makanan.map(
                    (item) => Card(
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: hijauMuda,
                          child: Icon(
                            Icons.restaurant,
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
                          '${item.kalori} kcal • ${formatTanggal(item.tanggal)}',
                        ),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.delete,
                            color: Colors.red,
                          ),
                          onPressed: () => hapusData(item),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Riwayat air
                  const Text(
                    'Riwayat Minum Air',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  if (riwayatAir.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Text('Belum ada riwayat minum air'),
                      ),
                    ),

                  ...riwayatAir.map(
                    (item) => Card(
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Colors.blue,
                          child: Icon(
                            Icons.water_drop,
                            color: Colors.white,
                          ),
                        ),
                        title: Text(item.nama),
                        subtitle: Text(
                          '${(item.air * 1000).toStringAsFixed(0)} ml • '
                          '${formatTanggal(item.tanggal)}',
                        ),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.delete,
                            color: Colors.red,
                          ),
                          onPressed: () => hapusData(item),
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
          Text(
            judul,
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}
