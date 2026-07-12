import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import '../../providers/produksi_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widget.dart';

class InputProduksiScreen extends StatefulWidget {
  const InputProduksiScreen({super.key});
  @override
  State<InputProduksiScreen> createState() => _InputProduksiScreenState();
}

class _InputProduksiScreenState extends State<InputProduksiScreen> {
  final _formKey     = GlobalKey<FormState>();
  String _kategori   = 'Ikan';
  final _jenisCtrl   = TextEditingController();
  final _tanggalCtrl = TextEditingController();
  final _jumlahCtrl  = TextEditingController();
  final _hargaCtrl   = TextEditingController();
  final _lokasiCtrl  = TextEditingController();
  final _catatanCtrl = TextEditingController();

  Uint8List? _gambarBytes;
  String?    _gambarNama;

  final _kategoriList = ['Ikan', 'Udang', 'Cumi'];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _tanggalCtrl.text =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
  }

  @override
  void dispose() {
    _jenisCtrl.dispose();
    _tanggalCtrl.dispose();
    _jumlahCtrl.dispose();
    _hargaCtrl.dispose();
    _lokasiCtrl.dispose();
    _catatanCtrl.dispose();
    super.dispose();
  }

  Future<void> _pilihGambar() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 80,
    );
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    setState(() {
      _gambarBytes = bytes;
      _gambarNama  = picked.name;
    });
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;

    final jumlah = double.tryParse(_jumlahCtrl.text.replaceAll(',', '.')) ?? 0;
    final harga  = double.tryParse(_hargaCtrl.text.replaceAll(',', '.')) ?? 0;

    final result = await context.read<ProduksiProvider>().tambahProduksi(
      namaProduk:    '$_kategori - ${_jenisCtrl.text.trim()}',
      hargaPerKg:    harga,
      jumlahKg:      jumlah,
      lokasiTangkap: _lokasiCtrl.text.trim(),
      catatan:       _catatanCtrl.text.trim(),
      gambarBytes:   _gambarBytes,
      gambarNama:    _gambarNama,
    );

    if (!mounted) return;

    if (result['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data produksi berhasil disimpan!'),
          backgroundColor: AppColors.successGreen,
          duration: Duration(seconds: 2),
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Gagal menyimpan data'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPage,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Input Produksi',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(0.5),
          child: Container(height: 0.5, color: AppColors.divider),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ── Gambar Produk ──────────────────────────────
            fieldLabel('Foto Produk (opsional)'),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _pilihGambar,
              child: Container(
                height: 160,
                decoration: BoxDecoration(
                  color: AppColors.bgCard,
                  border: Border.all(
                      color: AppColors.borderInput, width: 0.5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: _gambarBytes != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.memory(
                          _gambarBytes!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                        ),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.add_photo_alternate_outlined,
                              size: 40, color: AppColors.textSecondary),
                          SizedBox(height: 8),
                          Text('Tap untuk pilih foto',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary)),
                        ],
                      ),
              ),
            ),
            if (_gambarBytes != null) ...[
              const SizedBox(height: 6),
              TextButton.icon(
                onPressed: () =>
                    setState(() { _gambarBytes = null; _gambarNama = null; }),
                icon: const Icon(Icons.delete_outline,
                    size: 14, color: AppColors.deleteRed),
                label: const Text('Hapus foto',
                    style: TextStyle(fontSize: 12, color: AppColors.deleteRed)),
              ),
            ],
            const SizedBox(height: 14),

            // ── Form Fields ────────────────────────────────
            fieldLabel('Tanggal produksi'),
            TextFormField(
              controller: _tanggalCtrl,
              style: const TextStyle(fontSize: 13),
              decoration: fieldDeco('DD/MM/YYYY'),
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 14),
            fieldLabel('Kategori'),
            Container(
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                border: Border.all(color: AppColors.borderInput, width: 0.5),
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _kategori,
                  isExpanded: true,
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.textPrimary),
                  dropdownColor: AppColors.bgCard,
                  items: _kategoriList
                      .map((k) =>
                          DropdownMenuItem(value: k, child: Text(k)))
                      .toList(),
                  onChanged: (v) => setState(() {
                    _kategori = v!;
                    _jenisCtrl.clear();
                  }),
                ),
              ),
            ),
            const SizedBox(height: 14),
            fieldLabel('Jenis $_kategori'),
            TextFormField(
              controller: _jenisCtrl,
              style: const TextStyle(fontSize: 13),
              decoration: fieldDeco(
                _kategori == 'Ikan'
                    ? 'Contoh: Kerapu, Kakap, Tongkol...'
                    : _kategori == 'Udang'
                        ? 'Contoh: Vaname, Windu, Galah...'
                        : 'Contoh: Cumi Putih, Sotong...',
              ),
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'Jenis wajib diisi' : null,
            ),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    fieldLabel('Jumlah (kg)'),
                    TextFormField(
                      controller: _jumlahCtrl,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(fontSize: 13),
                      decoration: fieldDeco('0'),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Wajib diisi';
                        if (double.tryParse(v) == null) return 'Angka saja';
                        if (double.parse(v) <= 0) return 'Harus > 0';
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    fieldLabel('Harga jual /kg (Rp)'),
                    TextFormField(
                      controller: _hargaCtrl,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(fontSize: 13),
                      decoration: fieldDeco('0'),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Wajib diisi';
                        if (double.tryParse(v) == null) return 'Angka saja';
                        if (double.parse(v) <= 0) return 'Harus > 0';
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ]),
            const SizedBox(height: 14),
            fieldLabel('Lokasi tangkap'),
            TextFormField(
              controller: _lokasiCtrl,
              style: const TextStyle(fontSize: 13),
              decoration: fieldDeco('Masukkan lokasi tangkap'),
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 14),
            fieldLabel('Catatan (opsional)'),
            TextFormField(
              controller: _catatanCtrl,
              maxLines: 3,
              style: const TextStyle(fontSize: 13),
              decoration: fieldDeco('Tuliskan catatan tambahan...'),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _simpan,
                icon: const Icon(Icons.save_outlined, size: 16),
                label: const Text('Simpan Data Produksi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  textStyle: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w500),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.list_alt_outlined,
                    size: 16, color: AppColors.primary),
                label: const Text('Lihat Daftar Produksi',
                    style: TextStyle(
                        fontSize: 13,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w500)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.primary),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
      bottomNavigationBar: buildProdusenNav(context, 2),
    );
  }
}