import 'package:flutter/material.dart';

import '../models/progress_model.dart';
import '../services/progress_service.dart';

class ProgressPage extends StatefulWidget {
  const ProgressPage({super.key});

  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage> {
  final langkahController = TextEditingController();
  final kaloriController = TextEditingController();
  final durasiController = TextEditingController();
  final beratController = TextEditingController();

  List<ProgressModel> daftarProgress = [];

  bool loading = false;
  bool menyimpan = false;
  String? editingId;

  static const Color hijau = Color(0xFF2E7D32);

  @override
  void initState() {
    super.initState();
    ambilData();
  }

  @override
  void dispose() {
    langkahController.dispose();
    kaloriController.dispose();
    durasiController.dispose();
    beratController.dispose();
    super.dispose();
  }

  Future<void> ambilData() async {
    setState(() {
      loading = true;
    });

    try {
      final data = await ProgressService.getAll();

      if (!mounted) return;

      data.sort((a, b) => b.tanggal.compareTo(a.tanggal));

      setState(() {
        daftarProgress = data;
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

  num get totalLangkah {
    return daftarProgress.fold<num>(0, (total, item) => total + item.langkah);
  }

  num get totalKalori {
    return daftarProgress.fold<num>(0, (total, item) => total + item.kalori);
  }

  num get totalDurasi {
    return daftarProgress.fold<num>(0, (total, item) => total + item.durasi);
  }

  num get beratTerakhir {
    if (daftarProgress.isEmpty) return 0;

    return daftarProgress.first.berat;
  }

  void tampilPesan(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
  }

  void resetForm() {
    langkahController.clear();
    kaloriController.clear();
    durasiController.clear();
    beratController.clear();
    editingId = null;
  }

  Future<void> simpanData() async {
    final langkah = num.tryParse(langkahController.text);
    final kalori = num.tryParse(kaloriController.text);
    final durasi = num.tryParse(durasiController.text);
    final berat = num.tryParse(beratController.text);

    if (langkah == null || kalori == null || durasi == null || berat == null) {
      tampilPesan('Semua kolom harus diisi dengan angka');
      return;
    }

    if (langkah < 0 || kalori < 0 || durasi < 0 || berat <= 0) {
      tampilPesan('Periksa kembali nilai yang dimasukkan');
      return;
    }

    setState(() {
      menyimpan = true;
    });

    try {
      final progress = ProgressModel(
        langkah: langkah,
        kalori: kalori,
        durasi: durasi,
        berat: berat,
        tanggal: DateTime.now().toIso8601String(),
      );

      if (editingId == null) {
        await ProgressService.create(progress);
      } else {
        await ProgressService.update(editingId!, progress);
      }

      resetForm();
      await ambilData();

      if (!mounted) return;

      Navigator.pop(context);
      tampilPesan('Data progress berhasil disimpan');
    } catch (e) {
      if (!mounted) return;
      tampilPesan('Gagal menyimpan data: $e');
    } finally {
      if (mounted) {
        setState(() {
          menyimpan = false;
        });
      }
    }
  }

  void bukaForm({ProgressModel? item}) {
    if (item != null) {
      editingId = item.id;
      langkahController.text = item.langkah.toString();
      kaloriController.text = item.kalori.toString();
      durasiController.text = item.durasi.toString();
      beratController.text = item.berat.toString();
    } else {
      resetForm();
    }

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(item == null ? 'Tambah Progress' : 'Edit Progress'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    inputAngka(
                      langkahController,
                      'Jumlah Langkah',
                      Icons.directions_walk,
                    ),
                    const SizedBox(height: 12),
                    inputAngka(
                      kaloriController,
                      'Kalori Terbakar',
                      Icons.local_fire_department,
                    ),
                    const SizedBox(height: 12),
                    inputAngka(
                      durasiController,
                      'Durasi Olahraga (menit)',
                      Icons.timer,
                    ),
                    const SizedBox(height: 12),
                    inputAngka(
                      beratController,
                      'Berat Badan (kg)',
                      Icons.monitor_weight,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: menyimpan
                      ? null
                      : () {
                          resetForm();
                          Navigator.pop(dialogContext);
                        },
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: menyimpan
                      ? null
                      : () async {
                          setDialogState(() {});
                          await simpanData();
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: hijau,
                    foregroundColor: Colors.white,
                  ),
                  child: menyimpan
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget inputAngka(
    TextEditingController controller,
    String label,
    IconData icon,
  ) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
    );
  }

  Future<void> hapusData(ProgressModel item) async {
    if (item.id == null) return;

    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Progress'),
        content: const Text('Apakah kamu yakin ingin menghapus data ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (konfirmasi != true) return;

    try {
      await ProgressService.delete(item.id!);
      await ambilData();

      if (!mounted) return;
      tampilPesan('Data berhasil dihapus');
    } catch (e) {
      if (!mounted) return;
      tampilPesan('Gagal menghapus data: $e');
    }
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
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Progress',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: hijau,
        foregroundColor: Colors.white,
        actions: [
          IconButton(onPressed: ambilData, icon: const Icon(Icons.refresh)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: hijau,
        foregroundColor: Colors.white,
        onPressed: () => bukaForm(),
        child: const Icon(Icons.add),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: ambilData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.35,
                    children: [
                      kartu(
                        'Total Langkah',
                        totalLangkah.toStringAsFixed(0),
                        Icons.directions_walk,
                        Colors.blue,
                      ),
                      kartu(
                        'Total Kalori',
                        '${totalKalori.toStringAsFixed(0)} kcal',
                        Icons.local_fire_department,
                        Colors.orange,
                      ),
                      kartu(
                        'Total Durasi',
                        '${totalDurasi.toStringAsFixed(0)} menit',
                        Icons.timer,
                        Colors.purple,
                      ),
                      kartu(
                        'Berat Terakhir',
                        '${beratTerakhir.toStringAsFixed(1)} kg',
                        Icons.monitor_weight,
                        hijau,
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    'Riwayat Progress',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 12),

                  if (daftarProgress.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text('Belum ada data progress'),
                      ),
                    ),

                  ...daftarProgress.map(
                    (item) => Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today,
                                  size: 16,
                                  color: hijau,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    formatTanggal(item.tanggal),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => bukaForm(item: item),
                                  icon: const Icon(
                                    Icons.edit,
                                    color: Colors.blue,
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => hapusData(item),
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                ),
                              ],
                            ),
                            const Divider(),
                            Text('Langkah: ${item.langkah} langkah'),
                            Text('Kalori: ${item.kalori} kcal'),
                            Text('Durasi: ${item.durasi} menit'),
                            Text('Berat badan: ${item.berat} kg'),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget kartu(String judul, String nilai, IconData icon, Color warna) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: warna, size: 28),
          const SizedBox(height: 8),
          Text(
            nilai,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          Text(
            judul,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}
