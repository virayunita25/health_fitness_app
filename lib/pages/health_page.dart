
import 'package:flutter/material.dart';

import '../models/health_model.dart';
import '../services/health_service.dart';

class HealthPage extends StatefulWidget {
  const HealthPage({super.key});

  @override
  State<HealthPage> createState() => _HealthPageState();
}

class _HealthPageState extends State<HealthPage> {
  final _formKey = GlobalKey<FormState>();

  final namaController = TextEditingController();
  final beratController = TextEditingController();
  final tinggiController = TextEditingController();
  final detakController = TextEditingController();
  final tekananController = TextEditingController();
  final tidurController = TextEditingController();
  final airController = TextEditingController();

  List<HealthModel> daftarHealth = [];

  double? bmi;
  String kategoriBmi = '';

  String? editingId;
  bool isLoading = false;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    ambilData();
  }

  @override
  void dispose() {
    namaController.dispose();
    beratController.dispose();
    tinggiController.dispose();
    detakController.dispose();
    tekananController.dispose();
    tidurController.dispose();
    airController.dispose();
    super.dispose();
  }

  // MEMUAT DATA DARI MOCKAPI
  Future<void> ambilData() async {
    setState(() {
      isLoading = true;
    });

    try {
      final hasil = await HealthService.getAll();

      if (!mounted) return;

      setState(() {
        daftarHealth = hasil.reversed.toList();
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengambil data: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // HITUNG BMI
  void hitungBMI() {
    final berat = double.tryParse(
      beratController.text.replaceAll(',', '.'),
    );

    final tinggi = double.tryParse(
      tinggiController.text.replaceAll(',', '.'),
    );

    if (berat == null || tinggi == null ||
        berat <= 0 || tinggi <= 0) {
      setState(() {
        bmi = null;
        kategoriBmi = '';
      });
      return;
    }

    final tinggiMeter = tinggi / 100;
    final hasil = berat / (tinggiMeter * tinggiMeter);

    String kategori;

    if (hasil < 18.5) {
      kategori = 'Berat Badan Kurang';
    } else if (hasil < 25) {
      kategori = 'Normal';
    } else if (hasil < 30) {
      kategori = 'Berat Badan Berlebih';
    } else {
      kategori = 'Obesitas';
    }

    setState(() {
      bmi = hasil;
      kategoriBmi = kategori;
    });
  }

  // SIMPAN ATAU UPDATE DATA
  Future<void> simpanData() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final health = HealthModel(
      nama: namaController.text.trim(),
      berat: double.parse(
        beratController.text.replaceAll(',', '.'),
      ),
      tinggi: double.parse(
        tinggiController.text.replaceAll(',', '.'),
      ),
      detakjantung: int.parse(detakController.text),
      tekanandarah: tekananController.text.trim(),
      tidur: double.parse(
        tidurController.text.replaceAll(',', '.'),
      ),
      air: double.parse(
        airController.text.replaceAll(',', '.'),
      ),
      createdAt: DateTime.now().toIso8601String(),
    );

    setState(() {
      isSaving = true;
    });

    try {
      if (editingId == null) {
        await HealthService.create(health);
      } else {
        await HealthService.update(editingId!, health);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            editingId == null
                ? 'Data kesehatan berhasil disimpan'
                : 'Data kesehatan berhasil diperbarui',
          ),
          backgroundColor: Colors.green,
        ),
      );

      bersihkanForm();
      await ambilData();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan data: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  // EDIT DATA
  void editData(HealthModel health) {
    setState(() {
      editingId = health.id;
      namaController.text = health.nama;
      beratController.text = health.berat.toString();
      tinggiController.text = health.tinggi.toString();
      detakController.text = health.detakjantung.toString();
      tekananController.text = health.tekanandarah ?? '';
      tidurController.text = health.tidur.toString();
      airController.text = health.air.toString();
    });

    hitungBMI();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Silakan ubah data pada formulir'),
      ),
    );
  }

  // HAPUS DATA
  Future<void> hapusData(String id) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Data'),
          content: const Text(
            'Apakah kamu yakin ingin menghapus data kesehatan ini?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (konfirmasi != true) return;

    try {
      await HealthService.delete(id);

      if (!mounted) return;

      if (editingId == id) {
        bersihkanForm();
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data berhasil dihapus'),
          backgroundColor: Colors.green,
        ),
      );

      await ambilData();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus data: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // KOSONGKAN FORM
  void bersihkanForm() {
    namaController.clear();
    beratController.clear();
    tinggiController.clear();
    detakController.clear();
    tekananController.clear();
    tidurController.clear();
    airController.clear();

    setState(() {
      editingId = null;
      bmi = null;
      kategoriBmi = '';
    });

    _formKey.currentState?.reset();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F6),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Data Kesehatan',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 6),

              const Text(
                'Masukkan dan pantau data kesehatan kamu.',
                style: TextStyle(color: Colors.grey),
              ),

              const SizedBox(height: 25),

              _inputField(
                controller: namaController,
                label: 'Nama Lengkap',
                hint: 'Masukkan nama',
                icon: Icons.person,
              ),

              const SizedBox(height: 15),

              _inputField(
                controller: beratController,
                label: 'Berat Badan',
                hint: 'Contoh: 60',
                suffix: 'kg',
                icon: Icons.monitor_weight,
                numeric: true,
                onChanged: (_) => hitungBMI(),
              ),

              const SizedBox(height: 15),

              _inputField(
                controller: tinggiController,
                label: 'Tinggi Badan',
                hint: 'Contoh: 165',
                suffix: 'cm',
                icon: Icons.height,
                numeric: true,
                onChanged: (_) => hitungBMI(),
              ),

              const SizedBox(height: 15),

              _inputField(
                controller: detakController,
                label: 'Detak Jantung',
                hint: 'Contoh: 78',
                suffix: 'BPM',
                icon: Icons.favorite,
                numeric: true,
                integerOnly: true,
              ),

              const SizedBox(height: 15),

              _inputField(
                controller: tekananController,
                label: 'Tekanan Darah',
                hint: 'Contoh: 120/80',
                suffix: 'mmHg',
                icon: Icons.bloodtype,
              ),

              const SizedBox(height: 15),

              _inputField(
                controller: tidurController,
                label: 'Durasi Tidur',
                hint: 'Contoh: 7.5',
                suffix: 'jam',
                icon: Icons.bedtime,
                numeric: true,
              ),

              const SizedBox(height: 15),

              _inputField(
                controller: airController,
                label: 'Air Minum',
                hint: 'Contoh: 1.5',
                suffix: 'liter',
                icon: Icons.water_drop,
                numeric: true,
              ),

              const SizedBox(height: 25),

              if (bmi != null) _bmiCard(),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: isSaving ? null : simpanData,
                  icon: isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Icon(
                          editingId == null
                              ? Icons.save
                              : Icons.edit,
                        ),
                  label: Text(
                    editingId == null
                        ? 'SIMPAN DATA'
                        : 'UPDATE DATA',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              if (editingId != null) ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: bersihkanForm,
                    child: const Text('BATAL EDIT'),
                  ),
                ),
              ],

              const SizedBox(height: 30),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Riwayat Kesehatan',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: isLoading ? null : ambilData,
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              if (isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(
                      color: Colors.green,
                    ),
                  ),
                )
              else if (daftarHealth.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'Belum ada data kesehatan.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                )
              else
                ...daftarHealth.map(_healthCard),
            ],
          ),
        ),
      ),
    );
  }

  // INPUT FIELD
  Widget _inputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    String? suffix,
    bool numeric = false,
    bool integerOnly = false,
    Function(String)? onChanged,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: numeric
          ? TextInputType.numberWithOptions(
              decimal: !integerOnly,
            )
          : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: Colors.green),
        suffixText: suffix,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
      onChanged: onChanged,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return '$label wajib diisi';
        }

        if (numeric) {
          final angka = integerOnly
              ? int.tryParse(value.trim())
              : double.tryParse(
                  value.trim().replaceAll(',', '.'),
                );

          if (angka == null || angka <= 0) {
            return '$label harus berupa angka lebih dari 0';
          }
        }

        return null;
      },
    );
  }

  // KARTU BMI
  Widget _bmiCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.green,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          const Text(
            'Body Mass Index (BMI)',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            bmi!.toStringAsFixed(1),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 40,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            kategoriBmi,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 15),
          const Text(
            'BMI dihitung berdasarkan berat dan tinggi badan.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // KARTU RIWAYAT KESEHATAN
  Widget _healthCard(HealthModel health) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFFE8F5E9),
                  child: Icon(
                    Icons.favorite,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    health.nama,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: health.id == null
                      ? null
                      : () => editData(health),
                  icon: const Icon(
                    Icons.edit,
                    color: Colors.blue,
                  ),
                ),
                IconButton(
                  onPressed: health.id == null
                      ? null
                      : () => hapusData(health.id!),
                  icon: const Icon(
                    Icons.delete,
                    color: Colors.red,
                  ),
                ),
              ],
            ),

            const Divider(),

            Text('Berat badan: ${health.berat} kg'),
            Text('Tinggi badan: ${health.tinggi} cm'),
            Text('Detak jantung: ${health.detakjantung} BPM'),
            Text('Tekanan darah: ${health.tekanandarah ?? "-"}'),
            Text('Durasi tidur: ${health.tidur} jam'),
            Text('Air minum: ${health.air} liter'),
          ],
        ),
      ),
    );
  }
}
