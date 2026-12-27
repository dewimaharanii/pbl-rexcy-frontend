import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/produksi_provider.dart';
import '../../models/produksi_model.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widget.dart';
import '../../screens/produsen/edit_produksi_screen.dart';
import '../../screens/produsen/detail_produksi_screen.dart';

class DaftarProduksiScreen extends StatefulWidget {
  const DaftarProduksiScreen({super.key});
  @override
  State<DaftarProduksiScreen> createState() => _DaftarProduksiScreenState();
}

class _DaftarProduksiScreenState extends State<DaftarProduksiScreen> {
  String _filter = 'Semua';
  final _filterList = ['Semua', 'Ikan', 'Udang', 'Cumi'];

  @override
  void initState() {
    super.initState();
    // Load data dari API saat halaman pertama kali dibuka
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProduksiProvider>().loadProduksi();
    });
  }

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

  Color _kategoriColor(String k) {
    if (k == 'Ikan') return AppColors.successGreen;
    if (k == 'Udang') return AppColors.primary;
    return AppColors.barAmber;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProduksiProvider>();
    final filtered = _filter == 'Semua'
        ? provider.list
        : provider.list.where((e) => e.kategori == _filter).toList();
    final totalKg = filtered.fold(0.0, (s, e) => s + e.jumlahKg);
    final totalNilai = filtered.fold(0.0, (s, e) => s + e.totalHarga);

    return Scaffold(
      backgroundColor: AppColors.bgPage,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Daftar Produksi',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary)),
            Text('${filtered.length} data tercatat',
                style: const TextStyle(
                    fontSize: 11, color: AppColors.textSecondary)),
          ],
        ),
        toolbarHeight: 64,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(0.5),
          child: Container(height: 0.5, color: AppColors.divider),
        ),
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                  child: Row(children: [
                    MetricCard(
                        label: 'Total produksi',
                        value: '${totalKg.toStringAsFixed(0)} kg',
                        accent: true),
                    const SizedBox(width: 10),
                    MetricCard(
                        label: 'Total nilai', value: _rupiah(totalNilai)),
                  ]),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 34,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _filterList.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) => CategoryChip(
                      _filterList[i],
                      isActive: _filter == _filterList[i],
                      onTap: () => setState(() => _filter = _filterList[i]),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: AppDivider()),
                const SizedBox(height: 4),
                Expanded(
                  child: filtered.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.inbox_outlined,
                                  size: 52, color: AppColors.textSecondary),
                              SizedBox(height: 10),
                              Text('Belum ada data produksi',
                                  style: TextStyle(
                                      fontSize: 14,
                                      color: AppColors.textSecondary,
                                      fontWeight: FontWeight.w500)),
                              SizedBox(height: 4),
                              Text('Tap tombol + untuk menambahkan',
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary)),
                            ],
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (_, i) => _ProduksiCard(
                            item: filtered[i],
                            rupiah: _rupiah,
                            kategoriColor: _kategoriColor(filtered[i].kategori),
                            onHapus: () => _hapus(context, filtered[i]),
                            onEdit: () => _edit(context, filtered[i]),
                            onDetail: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    DetailProduksiScreen(item: filtered[i]),
                              ),
                            ),
                          ),
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            Navigator.pushNamed(context, '/produsen/input-produksi'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Produksi',
            style: TextStyle(fontWeight: FontWeight.w500)),
      ),
    );
  }

  void _edit(BuildContext context, ProduksiModel item) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EditProduksiScreen(item: item)),
    );
  }

  void _hapus(BuildContext context, ProduksiModel item) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text('Hapus Data?',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary)),
        content: Text(
            'Data "${item.jenisProduk}" (${item.kategori}) pada ${item.tanggal} akan dihapus.',
            style:
                const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal',
                style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await context.read<ProduksiProvider>().hapus(item.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Data berhasil dihapus'),
                      backgroundColor: AppColors.error),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.deleteRed,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}

class _ProduksiCard extends StatelessWidget {
  final ProduksiModel item;
  final String Function(double) rupiah;
  final Color kategoriColor;
  final VoidCallback onHapus;
  final VoidCallback onEdit;
  final VoidCallback onDetail;

  const _ProduksiCard({
    required this.item,
    required this.rupiah,
    required this.kategoriColor,
    required this.onHapus,
    required this.onEdit,
    required this.onDetail,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onDetail,
      child: AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (item.gambarUrl != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    item.gambarUrl!,
                    width: 70,
                    height: 70,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        color: AppColors.bgCard,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.image_not_supported_outlined,
                          color: AppColors.textSecondary),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                            color: kategoriColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20)),
                        child: Text(item.kategori,
                            style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: kategoriColor)),
                      ),
                      const SizedBox(height: 6),
                      Text(item.jenisProduk,
                          style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary)),
                      const SizedBox(height: 3),
                      Row(children: [
                        Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle)),
                        const SizedBox(width: 5),
                        Text(item.tanggal,
                            style: const TextStyle(
                                fontSize: 11, color: AppColors.textSecondary)),
                      ]),
                    ]),
              ),
              // Tombol edit & hapus
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: onEdit,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                          color: AppColors.chipDefault,
                          borderRadius: BorderRadius.circular(8)),
                      child: const Icon(Icons.edit_outlined,
                          size: 16, color: AppColors.primary),
                    ),
                  ),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: onHapus,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                          color: AppColors.badgeRedBg,
                          borderRadius: BorderRadius.circular(8)),
                      child: const Icon(Icons.delete_outline,
                          size: 16, color: AppColors.deleteRed),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          const AppDivider(),
          const SizedBox(height: 10),
          Row(children: [
            _InfoCell(
                label: 'Jumlah',
                value: '${item.jumlahKg.toStringAsFixed(0)} kg'),
            _InfoCell(label: 'Harga /kg', value: rupiah(item.hargaPerKg)),
            _InfoCell(
                label: 'Total nilai',
                value: rupiah(item.totalHarga),
                highlight: true),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            const Icon(Icons.location_on_outlined,
                size: 13, color: AppColors.textSecondary),
            const SizedBox(width: 4),
            Expanded(
                child: Text(item.lokasiTangkap,
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textSecondary))),
          ]),
          if (item.catatan.isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.notes_outlined,
                  size: 13, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Expanded(
                  child: Text(item.catatan,
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textSecondary))),
            ]),
          ],
        ]),
      ),
    );
  }
}

class _InfoCell extends StatelessWidget {
  final String label, value;
  final bool highlight;
  const _InfoCell(
      {required this.label, required this.value, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style:
                const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
        const SizedBox(height: 2),
        Text(value,
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color:
                    highlight ? AppColors.textSuccess : AppColors.textPrimary)),
      ]),
    );
  }
}
