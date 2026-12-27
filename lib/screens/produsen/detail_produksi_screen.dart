import 'package:flutter/material.dart';
import '../../models/produksi_model.dart';
import '../../theme/app_theme.dart';

class DetailProduksiScreen extends StatelessWidget {
  final ProduksiModel item;

  const DetailProduksiScreen({super.key, required this.item});

  String _rupiah(double v) {
    final s = v.toStringAsFixed(0);
    final buf = StringBuffer();
    int c = 0;
    for (int i = s.length - 1; i >= 0; i--) {
      if (c > 0 && c % 3 == 0) buf.write('.');
      buf.write(s[i]);
      c++;
    }
    return 'Rp ${buf.toString().split('').reversed.join()}';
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
          'Detail Produksi',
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
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            height: 180,
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderCard, width: 0.5),
            ),
            clipBehavior: Clip.antiAlias,
            child: item.gambarUrl != null
                ? Image.network(
                    item.gambarUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.image_not_supported_outlined,
                      size: 56,
                      color: AppColors.textSecondary,
                    ),
                  )
                : const Center(
                    child: Icon(
                      Icons.set_meal_outlined,
                      size: 56,
                      color: AppColors.textSecondary,
                    ),
                  ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderCard, width: 0.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Informasi Produksi',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                _detailRow(
                  icon: Icons.inventory_2_outlined,
                  label: 'Nama Produksi',
                  value: item.namaProduksi,
                ),
                _detailRow(
                  icon: Icons.category_outlined,
                  label: 'Kategori',
                  value: item.kategori,
                ),
                _detailRow(
                  icon: Icons.info_outline,
                  label: 'ID Produksi',
                  value: item.id.isEmpty ? '-' : item.id,
                ),
                _detailRow(
                  icon: Icons.calendar_today_outlined,
                  label: 'Tanggal',
                  value: item.tanggal.isEmpty ? '-' : item.tanggal,
                ),
                const Divider(height: 24, color: AppColors.divider),
                _detailRow(
                  icon: Icons.set_meal_outlined,
                  label: 'Jumlah',
                  value: '${item.jumlahKg.toStringAsFixed(0)} kg',
                ),
                _detailRow(
                  icon: Icons.payments_outlined,
                  label: 'Harga per kg',
                  value: _rupiah(item.hargaPerKg),
                ),
                _detailRow(
                  icon: Icons.payments_outlined,
                  label: 'Total nilai',
                  value: _rupiah(item.totalHarga),
                  highlight: true,
                ),
                const Divider(height: 24, color: AppColors.divider),
                _detailRow(
                  icon: Icons.location_on_outlined,
                  label: 'Lokasi tangkap',
                  value: item.lokasiTangkap.isEmpty ? '-' : item.lokasiTangkap,
                ),
                _detailRow(
                  icon: Icons.notes_outlined,
                  label: 'Catatan',
                  value: item.catatan.isEmpty ? '-' : item.catatan,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _detailRow({
    required IconData icon,
    required String label,
    required String value,
    bool highlight = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    )),
                const SizedBox(height: 3),
                Text(value,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: highlight
                          ? AppColors.successGreen
                          : AppColors.textPrimary,
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
