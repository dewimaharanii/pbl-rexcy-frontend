import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/admin_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widget.dart';

class AdminPembayaranScreen extends StatefulWidget {
  const AdminPembayaranScreen({super.key});

  @override
  State<AdminPembayaranScreen> createState() => _AdminPembayaranScreenState();
}

class _AdminPembayaranScreenState extends State<AdminPembayaranScreen> {
  final String baseUrl = 'http://172.19.39.225:8000/api';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AdminProvider>().loadPembayaran();
    });
  }

  Future<void> _validasi(String id, String jenis, String action) async {
    final confirmed = await showConfirmDialog(
      context,
      title: action == 'terima' ? 'Konfirmasi Pembayaran' : 'Tolak Pembayaran',
      message: action == 'terima'
          ? 'Konfirmasi pembayaran ini sebagai lunas?'
          : 'Tolak pembayaran ini? Aksi ini tidak dapat dibatalkan.',
      confirmLabel: action == 'terima' ? 'Konfirmasi' : 'Tolak',
      confirmColor: action == 'terima' ? AppColors.primary : AppColors.error,
    );
    if (!confirmed || !mounted) return;

    final result = await context
        .read<AdminProvider>()
        .validasiPembayaran(id, jenis, action);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(result['success'] == true
          ? (action == 'terima'
              ? 'Pembayaran Dikonfirmasi!'
              : 'Pembayaran Ditolak!')
          : (result['message'] ?? 'Gagal memvalidasi pembayaran')),
      backgroundColor:
          action == 'terima' ? AppColors.successGreen : AppColors.deleteRed,
    ));
  }

  void _lihatBuktiDialog(String? imagePath, {String? buktiUrl}) {
    String url = buktiUrl ?? '';
    if (url.isEmpty && imagePath != null && imagePath.isNotEmpty) {
      String fileName = imagePath.split('/').last;
      url = '$baseUrl/file/bukti/$fileName';
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bukti Pembayaran', style: TextStyle(fontSize: 16)),
        content: url.isNotEmpty
            ? Image.network(
                url,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.broken_image, color: Colors.red, size: 50),
                    const SizedBox(height: 8),
                    Text('Gagal memuat: $url',
                        style:
                            const TextStyle(color: Colors.red, fontSize: 12)),
                  ],
                ),
              )
            : const Text(
                'Tidak ada gambar bukti pembayaran yang diunggah. (Data di Database kosong)'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup')),
        ],
      ),
    );
  }

  String _formatRp(dynamic val) {
    final num = int.tryParse(val.toString()) ?? 0;
    return num.toString()
        .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => '.');
  }

  String _formatTgl(dynamic val) {
    final s = val?.toString() ?? '';
    if (s.isEmpty) return '-';
    try {
      final dt = DateTime.parse(s);
      return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
    } catch (_) {
      return s.length >= 10 ? s.substring(0, 10) : s;
    }
  }

  Widget _buildListContent(String filterJenis) {
    final pembayaran = context.watch<AdminProvider>().pembayaranList;
    final filteredList = pembayaran
        .where((item) => item['jenis'].toString().toUpperCase() == filterJenis)
        .toList();

    if (filteredList.isEmpty) {
      return Center(
        child: Text('Belum ada riwayat $filterJenis',
            style:
                const TextStyle(color: AppColors.textSecondary, fontSize: 16)),
      );
    }

    return RefreshIndicator(
      onRefresh: () => context.read<AdminProvider>().loadPembayaran(),
      child: ListView.builder(
        padding: const EdgeInsets.all(24),
        itemCount: filteredList.length,
        itemBuilder: (context, index) {
          final item = filteredList[index];
          final jenis = item['jenis'].toString().toUpperCase();

          final rawStatus = (item['status']?.toString() ?? '').toLowerCase();
          final bukti = item['bukti']?.toString() ?? '';
          final metode = item['metode_pembayaran']?.toString() ?? '';
          final orderId = item['order_id']?.toString() ?? '';
          final dibayarPada = item['dibayar_pada'];

          // Pembayaran manual lama = ada foto bukti transfer & masih menunggu admin.
          // Pembayaran Midtrans tidak punya bukti, jadi tidak pernah memakai tombol validasi.
          final bool isLegacyPending =
              rawStatus == 'menunggu konfirmasi' && bukti.isNotEmpty;

          Color statusColor = AppColors.warning;
          String statusLabel = 'Menunggu Pembayaran';

          if (rawStatus == 'dikonfirmasi' ||
              rawStatus == 'lunas' ||
              rawStatus == 'dibayar') {
            statusColor = AppColors.successGreen;
            statusLabel = 'Lunas';
          } else if (rawStatus == 'ditolak' ||
              rawStatus == 'gagal' ||
              rawStatus == 'kedaluwarsa' ||
              rawStatus == 'dibatalkan') {
            statusColor = AppColors.deleteRed;
            statusLabel =
                rawStatus == 'ditolak' ? 'Ditolak' : 'Gagal / Kedaluwarsa';
          } else if (isLegacyPending) {
            statusLabel = 'Menunggu Validasi';
          }

          return Card(
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: AppColors.borderCard, width: 0.5),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                            color: AppColors.blue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20)),
                        child: Text('$jenis #${item['id_pesanan']}',
                            style: const TextStyle(
                                color: AppColors.blue,
                                fontWeight: FontWeight.bold,
                                fontSize: 12)),
                      ),
                      Text(statusLabel,
                          style: TextStyle(
                              color: statusColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 12)),
                    ],
                  ),
                  const Divider(height: 24),
                  Text('Mitra: ${item['mitra']}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 14)),
                  if (item['nama_produsen'] != null &&
                      item['nama_produsen'].toString().isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text('Produsen: ${item['nama_produsen']}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 14)),
                  ],
                  const SizedBox(height: 4),
                  Text('Produk: ${item['produk']}',
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 13)),
                  const SizedBox(height: 4),
                  Text('Total Bayar: Rp ${_formatRp(item['total'])}',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: AppColors.successGreen)),
                  if (metode.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text('Metode: ${metode.toUpperCase()} (Midtrans)',
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 12)),
                  ],
                  if (orderId.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text('Order ID: $orderId',
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 12)),
                  ],
                  if (dibayarPada != null &&
                      dibayarPada.toString().isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text('Dibayar: ${_formatTgl(dibayarPada)}',
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 12)),
                  ],
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined,
                          size: 13, color: AppColors.iconGrey),
                      const SizedBox(width: 6),
                      Text(
                          'Dibuat: ${_formatTgl(item['tanggal_pembuatan'] ?? item['tanggal'])}',
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      if (bukti.isNotEmpty)
                        OutlinedButton.icon(
                          onPressed: () => _lihatBuktiDialog(item['bukti'],
                              buktiUrl: item['bukti_url']),
                          icon: const Icon(Icons.receipt_long, size: 16),
                          label: const Text('Lihat Bukti'),
                          style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.blue,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8))),
                        ),
                      const Spacer(),
                      if (isLegacyPending) ...[
                        TextButton(
                          onPressed: () => _validasi(
                              item['id_pesanan'].toString(),
                              item['jenis'],
                              'tolak'),
                          child: const Text('Tolak',
                              style: TextStyle(color: AppColors.deleteRed)),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () => _validasi(
                              item['id_pesanan'].toString(),
                              item['jenis'],
                              'terima'),
                          style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.successGreen,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8))),
                          child: const Text('Validasi',
                              style: TextStyle(color: Colors.white)),
                        ),
                      ] else ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8)),
                          child: Text(statusLabel,
                              style: TextStyle(
                                  color: statusColor,
                                  fontWeight: FontWeight.bold)),
                        )
                      ]
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Row(
            children: [
              const SizedBox(width: 24),
              const Text(
                'Riwayat Pembayaran',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Refresh pembayaran',
                icon: const Icon(Icons.refresh),
                onPressed: () => context.read<AdminProvider>().loadPembayaran(),
              ),
              const SizedBox(width: 12),
            ],
          ),
          Container(
            decoration: const BoxDecoration(
              color: AppColors.white,
              border: Border(
                  bottom: BorderSide(color: AppColors.borderCard, width: 0.5)),
            ),
            child: const TabBar(
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textGrey,
              indicatorColor: AppColors.primary,
              indicatorWeight: 3,
              labelStyle: TextStyle(fontWeight: FontWeight.bold),
              tabs: [
                Tab(text: 'Pembelian'),
                Tab(text: 'Permintaan'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _buildListContent('PEMBELIAN'),
                _buildListContent('PERMINTAAN'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
