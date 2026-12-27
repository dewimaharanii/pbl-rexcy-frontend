import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../services/mitra_api_service.dart';
import '../tracking_screen.dart';
import '../../widgets/tracking_history_section.dart';

// ════════════════════════════════════════════════════════════
//  RIWAYAT TRANSAKSI PRODUSEN
//  Tab: Pembelian | Permintaan | Pencairan
// ════════════════════════════════════════════════════════════
class RiwayatTransaksiScreen extends StatefulWidget {
  const RiwayatTransaksiScreen({super.key});
  @override
  State<RiwayatTransaksiScreen> createState() => _RiwayatTransaksiScreenState();
}

class _RiwayatTransaksiScreenState extends State<RiwayatTransaksiScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<dynamic> _rawPembelian = [];
  List<dynamic> _rawPermintaan = [];
  List<dynamic> _rawPencairan = [];
  int _saldoTersedia = 0;
  bool _isLoading = true;

  // Filter hanya yang sudah final
  static const _final = ['selesai', 'ditolak'];

  List<dynamic> get _pembelian =>
      _rawPembelian.where((o) => _final.contains(_status(o))).toList();
  List<dynamic> get _permintaan =>
      _rawPermintaan.where((o) => _final.contains(_status(o))).toList();

  String _status(dynamic o) =>
      (o['status'] ?? o['Status'] ?? '').toString().toLowerCase();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final result = await MitraApiService.getProdusenRiwayatAll();
      final pencairan = await MitraApiService.getRiwayatPencairan();
      final saldo = await MitraApiService.getSaldoProdusen();
      if (!mounted) return;

      final allData = List<dynamic>.from(result['data'] ?? []);

      setState(() {
        // Pisah berdasarkan jenis_pesanan dari response backend
        _rawPembelian =
            allData.where((o) => o['jenis_pesanan'] == 'pembelian').toList();
        _rawPermintaan =
            allData.where((o) => o['jenis_pesanan'] == 'permintaan').toList();
        _rawPencairan = List<dynamic>.from(pencairan['data'] ?? []);
        _saldoTersedia = saldo['success'] == true
            ? (saldo['data']['saldo_tersedia'] ?? 0)
            : 0;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Gagal memuat data: $e'),
            backgroundColor: AppColors.deleteRed),
      );
    }
  }

  // ── HELPERS ────────────────────────────────────────────────
  Color _statusColor(String s) {
    switch (s) {
      case 'selesai':
        return AppColors.statusDone;
      case 'ditolak':
        return AppColors.statusRejected;
      default:
        return AppColors.iconGrey;
    }
  }

  String _statusLabel(String s) {
    switch (s) {
      case 'selesai':
        return 'Selesai';
      case 'ditolak':
        return 'Ditolak';
      default:
        return s.toUpperCase();
    }
  }

  String _rp(dynamic v) => (int.tryParse(v.toString()) ?? 0)
      .toString()
      .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.');

  String _tgl(dynamic v) {
    final s = v?.toString() ?? '';
    return s.length >= 10 ? s.substring(0, 10) : (s.isEmpty ? '-' : s);
  }

  Map<String, dynamic> _pencairanStatusInfo(String rawStatus) {
    switch (rawStatus) {
      case 'Disetujui':
        return {'color': AppColors.blue, 'label': 'Disetujui'};
      case 'Selesai':
        return {'color': AppColors.successGreen, 'label': 'Selesai'};
      case 'Ditolak':
        return {'color': AppColors.deleteRed, 'label': 'Ditolak'};
      default:
        return {'color': AppColors.warning, 'label': 'Menunggu'};
    }
  }

  // ── FORM AJUKAN PENCAIRAN ──────────────────────────────────
  void _showFormAjukan() {
    final formKey = GlobalKey<FormState>();
    final jumlahController = TextEditingController();
    final rekeningSebelumnya =
        _rawPencairan.isNotEmpty ? _rawPencairan.first : null;
    final bankController = TextEditingController(
        text: rekeningSebelumnya?['nama_bank']?.toString() ?? '');
    final rekeningController = TextEditingController(
        text: rekeningSebelumnya?['no_rekening']?.toString() ?? '');
    final namaRekeningController = TextEditingController(
        text: rekeningSebelumnya?['nama_pemilik_rekening']?.toString() ?? '');
    bool isSubmitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Ajukan Pencairan Dana',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.blue.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline,
                              size: 16, color: AppColors.blue),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Saldo tersedia: Rp ${_rp(_saldoTersedia)}',
                              style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.blue),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: jumlahController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Jumlah Dana (Rp)',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Wajib diisi';
                        final jumlah = int.tryParse(v) ?? 0;
                        if (jumlah <= 0) return 'Jumlah harus lebih dari 0';
                        if (jumlah > _saldoTersedia) {
                          return 'Saldo tidak cukup (maks Rp ${_rp(_saldoTersedia)})';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: bankController,
                      decoration: const InputDecoration(
                        labelText: 'Nama Bank',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) =>
                          (v == null || v.isEmpty) ? 'Wajib diisi' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: rekeningController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Nomor Rekening',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Wajib diisi';
                        if (!RegExp(r'^\d+$').hasMatch(v.trim()))
                          return 'Nomor rekening harus angka';
                        if (v.trim().length < 6)
                          return 'Nomor rekening minimal 6 digit';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: namaRekeningController,
                      decoration: const InputDecoration(
                        labelText: 'Nama Pemilik Rekening',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) =>
                          (v == null || v.isEmpty) ? 'Wajib diisi' : null,
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.blue,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: isSubmitting
                            ? null
                            : () async {
                                if (!formKey.currentState!.validate()) return;
                                setModalState(() => isSubmitting = true);

                                final result =
                                    await MitraApiService.ajukanPencairan(
                                  jumlahDana:
                                      int.tryParse(jumlahController.text) ?? 0,
                                  namaBank: bankController.text,
                                  noRekening: rekeningController.text,
                                  namaPemilikRekening:
                                      namaRekeningController.text,
                                );

                                setModalState(() => isSubmitting = false);

                                if (!mounted) return;
                                if (result['success'] == true) {
                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(context)
                                      .showSnackBar(SnackBar(
                                    content: Text(result['message'] ??
                                        'Pengajuan berhasil dikirim'),
                                    backgroundColor: AppColors.successGreen,
                                  ));
                                  _loadData();
                                } else {
                                  ScaffoldMessenger.of(context)
                                      .showSnackBar(SnackBar(
                                    content: Text(result['message'] ??
                                        'Gagal mengajukan'),
                                    backgroundColor: AppColors.deleteRed,
                                  ));
                                }
                              },
                        child: isSubmitting
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white),
                              )
                            : const Text('Ajukan Sekarang',
                                style: TextStyle(color: Colors.white)),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ── BUILD ──────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPage,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text('Riwayat Transaksi',
            style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.iconGrey),
            onPressed: _loadData,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48.5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TabBar(
                controller: _tabController,
                indicatorColor: AppColors.primary,
                indicatorWeight: 3,
                labelColor: AppColors.textPrimary,
                unselectedLabelColor: AppColors.textSecondary,
                labelStyle:
                    const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                unselectedLabelStyle:
                    const TextStyle(fontWeight: FontWeight.w400, fontSize: 13),
                tabs: [
                  _tab('Pembelian', Icons.shopping_bag_outlined,
                      _pembelian.length),
                  _tab('Permintaan', Icons.send_outlined, _permintaan.length),
                  _tab('Pencairan', Icons.account_balance_wallet_outlined,
                      _rawPencairan.length),
                ],
              ),
              const SizedBox(
                  height: 0.5, child: ColoredBox(color: AppColors.divider)),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: _showFormAjukan,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildList(
                  data: _pembelian,
                  emptyText: 'Belum ada riwayat pembelian',
                  emptyIcon: Icons.shopping_bag_outlined,
                  label: 'Pembelian',
                  labelColor: AppColors.blue,
                  labelIcon: Icons.shopping_bag_outlined,
                  idKey: 'id_permintaan',
                ),
                _buildList(
                  data: _permintaan,
                  emptyText: 'Belum ada riwayat permintaan',
                  emptyIcon: Icons.send_outlined,
                  label: 'Permintaan',
                  labelColor: AppColors.primary,
                  labelIcon: Icons.send_outlined,
                  idKey: 'id_permintaan',
                ),
                _buildPencairanList(),
              ],
            ),
    );
  }

  Tab _tab(String text, IconData icon, int count) => Tab(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14),
              const SizedBox(width: 4),
              Text(text),
              if (count > 0) ...[
                const SizedBox(width: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: AppColors.chipDefault,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text('$count',
                      style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: AppColors.chipDefaultText)),
                ),
              ],
            ],
          ),
        ),
      );

  // ── LIST ───────────────────────────────────────────────────
  Widget _buildList({
    required List<dynamic> data,
    required String emptyText,
    required IconData emptyIcon,
    required String label,
    required Color labelColor,
    required IconData labelIcon,
    required String idKey,
  }) {
    if (data.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(emptyIcon,
                size: 64, color: AppColors.iconGrey.withOpacity(0.4)),
            const SizedBox(height: 16),
            Text(emptyText,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 14)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: data.length,
        itemBuilder: (_, i) => _buildCard(
          order: data[i],
          label: label,
          labelColor: labelColor,
          labelIcon: labelIcon,
          idKey: idKey,
        ),
      ),
    );
  }

  Widget _buildCard({
    required dynamic order,
    required String label,
    required Color labelColor,
    required IconData labelIcon,
    required String idKey,
  }) {
    final id = (order[idKey] ?? '-').toString();
    final rawStatus = _status(order);
    final mitra = (order['nama_mitra'] ?? 'Mitra').toString();
    final produk = (order['nama_produk'] ?? '-').toString();
    final jumlah = order['jumlah_permintaan'] ?? order['Jumlah'] ?? 0;
    final total = order['total_harga'] ?? order['estimasi_total'] ?? 0;
    final tgl = _tgl(order['tanggal_permintaan']);
    final alamat = (order['alamat_pengiriman'] ?? order['alamat_pemesan'] ?? '')
        .toString();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderCard, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: label + status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(children: [
                Icon(labelIcon, size: 14, color: labelColor.withOpacity(0.8)),
                const SizedBox(width: 6),
                Text('$label #$id',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: labelColor.withOpacity(0.9))),
              ]),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _statusColor(rawStatus).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(_statusLabel(rawStatus),
                    style: TextStyle(
                        color: _statusColor(rawStatus),
                        fontSize: 11,
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Divider(height: 1, color: AppColors.divider),
          ),
          // Info rows
          _row(Icons.person_outline, mitra),
          const SizedBox(height: 6),
          _row(Icons.set_meal_outlined, '$produk ($jumlah kg)'),
          const SizedBox(height: 6),
          _row(Icons.payments_outlined, 'Rp ${_rp(total)}'),
          const SizedBox(height: 6),
          _row(Icons.calendar_today_outlined, tgl),
          const SizedBox(height: 6),
          _row(
              Icons.local_shipping_outlined,
              alamat.isEmpty
                  ? 'Alamat pengiriman belum diisi'
                  : 'Alamat: $alamat'),

          // Tombol Detail Pesanan & Riwayat Lacak
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _showDetailPesanan(order, id),
                  icon: const Icon(Icons.info_outline, size: 13),
                  label: const Text('Detail', style: TextStyle(fontSize: 11)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.blue,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                    side: const BorderSide(color: AppColors.blue),
                    padding: const EdgeInsets.symmetric(vertical: 6),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          TrackingScreen(idPesanan: id, isProdusen: true),
                    ),
                  ),
                  icon: const Icon(Icons.timeline, size: 13),
                  label: const Text('Riwayat Lacak',
                      style: TextStyle(fontSize: 11)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                    side: BorderSide(color: AppColors.primary),
                    padding: const EdgeInsets.symmetric(vertical: 6),
                  ),
                ),
              ),
            ],
          ),

          // Banner ditolak
          if (rawStatus == 'ditolak') ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.statusRejected.withOpacity(0.07),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline,
                      size: 13,
                      color: AppColors.statusRejected.withOpacity(0.8)),
                  const SizedBox(width: 6),
                  Text('Pesanan ini ditolak',
                      style: TextStyle(
                          fontSize: 11,
                          color: AppColors.statusRejected.withOpacity(0.8))),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── PENCAIRAN LIST ─────────────────────────────────────────
  Widget _buildPencairanList() {
    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Card Saldo ──
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.primaryDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.account_balance_wallet_outlined,
                        color: AppColors.white.withOpacity(0.85), size: 18),
                    const SizedBox(width: 8),
                    Text('Saldo Tersedia',
                        style: TextStyle(
                            color: AppColors.white.withOpacity(0.85),
                            fontSize: 12,
                            fontWeight: FontWeight.w500)),
                  ],
                ),
                const SizedBox(height: 6),
                Text('Rp ${_rp(_saldoTersedia)}',
                    style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Berasal dari pesanan yang sudah selesai',
                    style: TextStyle(
                        color: AppColors.white.withOpacity(0.7), fontSize: 11)),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── Daftar Pencairan ──
          if (_rawPencairan.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 40),
                child: Column(
                  children: [
                    Icon(Icons.account_balance_wallet_outlined,
                        size: 64, color: AppColors.iconGrey.withOpacity(0.4)),
                    const SizedBox(height: 16),
                    const Text('Belum ada pengajuan pencairan dana',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 14)),
                  ],
                ),
              ),
            )
          else
            ..._rawPencairan.map((item) {
              final info = _pencairanStatusInfo(
                  item['status']?.toString() ?? 'Menunggu');
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.bgCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderCard, width: 0.5),
                ),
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
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text('#${item['id_pencairan']}',
                              style: const TextStyle(
                                  color: AppColors.blue,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12)),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: (info['color'] as Color).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(info['label'],
                              style: TextStyle(
                                  color: info['color'],
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12)),
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Divider(height: 1, color: AppColors.divider),
                    ),
                    Text('Rp ${_rp(item['jumlah_dana'])}',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: AppColors.successGreen)),
                    const SizedBox(height: 8),
                    _row(Icons.account_balance,
                        'Bank: ${item['nama_bank'] ?? '-'}'),
                    const SizedBox(height: 6),
                    _row(Icons.credit_card,
                        'No. Rek: ${item['no_rekening'] ?? '-'}'),
                    const SizedBox(height: 6),
                    _row(Icons.person_outline,
                        'a.n: ${item['nama_pemilik_rekening'] ?? '-'}'),
                    if (item['keterangan_admin'] != null &&
                        item['keterangan_admin'].toString().isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.deleteRed.withOpacity(0.07),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                            'Keterangan Admin: ${item['keterangan_admin']}',
                            style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.deleteRed,
                                fontStyle: FontStyle.italic)),
                      ),
                    ],
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  void _showDetailPesanan(dynamic order, String id) {
    final namaPemesan = (order['nama_pemesan'] ?? '').toString();
    final noTelp = (order['no_telp'] ?? '').toString();
    final alamat = (order['alamat_pengiriman'] ?? order['alamat_pemesan'] ?? '')
        .toString();
    final catatan = (order['catatan'] ?? '').toString();
    final mitraNama = (order['nama_mitra'] ?? '-').toString();
    final namaProduksi =
        (order['nama_produksi'] ?? order['nama_produk'] ?? '-').toString();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.person_outline, color: AppColors.blue),
            SizedBox(width: 8),
            Text('Detail Pesanan',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _rowDialog(Icons.person, 'Nama Pemesan',
                    namaPemesan.isNotEmpty ? namaPemesan : mitraNama),
                const SizedBox(height: 12),
                _rowDialog(Icons.phone, 'No. Telepon',
                    noTelp.isNotEmpty ? noTelp : '-'),
                const SizedBox(height: 12),
                _rowDialog(
                    Icons.inventory_2_outlined, 'Nama Produksi', namaProduksi),
                const SizedBox(height: 12),
                _rowDialog(Icons.local_shipping_outlined, 'Alamat Pengiriman',
                    alamat.isNotEmpty ? alamat : 'Belum diisi'),
                if (catatan.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _rowDialog(Icons.notes_outlined, 'Catatan', catatan),
                ],
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Divider(height: 1, color: AppColors.divider),
                ),
                TrackingHistorySection(idPesanan: id, isProdusen: true),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup', style: TextStyle(color: AppColors.blue)),
          ),
        ],
      ),
    );
  }

  Widget _rowDialog(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.iconGrey),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    fontSize: 11, color: AppColors.textSecondary)),
            const SizedBox(height: 2),
            Text(value,
                style:
                    const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          ],
        ),
      ],
    );
  }

  Widget _row(IconData icon, String text) => Row(
        children: [
          Icon(icon, size: 14, color: AppColors.iconGrey),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text,
                style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500)),
          ),
        ],
      );
}
