import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/user_provider.dart';
import '../theme/app_theme.dart';
import '../providers/cart_provider.dart';
import '../services/mitra_api_service.dart';
import 'home_screen.dart';

class _AlamatItem {
  String nama;
  String phone;
  String jalan;
  String detail;

  _AlamatItem({
    required this.nama,
    required this.phone,
    required this.jalan,
    this.detail = '',
  });

  String get lengkap => detail.isEmpty ? jalan : '$jalan, $detail';

  Map<String, dynamic> toJson() => {
        'nama': nama,
        'phone': phone,
        'jalan': jalan,
        'detail': detail,
      };

  factory _AlamatItem.fromJson(Map<String, dynamic> json) => _AlamatItem(
        nama: json['nama']?.toString() ?? '',
        phone: json['phone']?.toString() ?? '',
        jalan: json['jalan']?.toString() ?? '',
        detail: json['detail']?.toString() ?? '',
      );
}

class PaymentScreen extends StatefulWidget {
  final String? permintaanId;
  final int? permintaanTotal;
  final String? permintaanProdukNama;

  const PaymentScreen({
    Key? key,
    this.permintaanId,
    this.permintaanTotal,
    this.permintaanProdukNama,
  }) : super(key: key);

  bool get isModePermintaan => permintaanId != null;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _namaCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _jalanCtrl = TextEditingController();
  final _detailCtrl = TextEditingController();

  List<_AlamatItem> _alamatList = [];
  int? _selectedAlamatIndex;

  final List<String> _orderIds = [];
  final List<String> _snapUrls = [];
  bool _isLoadingPayment = false;

  @override
  void initState() {
    super.initState();
    _initAlamat();
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _phoneCtrl.dispose();
    _jalanCtrl.dispose();
    _detailCtrl.dispose();
    super.dispose();
  }

  String _prefKey() =>
      'mitra_alamat_list_${context.read<UserProvider>().user?.email ?? ''}';

  Future<void> _initAlamat() async {
    final user = context.read<UserProvider>().user;
    final key = _prefKey();
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(key) ?? [];
    final List<_AlamatItem> items = [];
    for (final s in raw) {
      try {
        items.add(_AlamatItem.fromJson(jsonDecode(s)));
      } catch (_) {}
    }

    if (items.isEmpty) {
      var jalan = (user?.alamat ?? '').trim();
      if (jalan.isEmpty) {
        try {
          final res = await MitraApiService.getMitraPesananAll();
          for (final o in (res['data'] ?? [])) {
            final a = (o['alamat_pengiriman'] ?? o['alamat_pemesan'] ?? '')
                .toString()
                .trim();
            if (a.isNotEmpty) {
              jalan = a;
              break;
            }
          }
        } catch (_) {}
      }
      items.add(_AlamatItem(
        nama: user?.name ?? '',
        phone: user?.phone ?? '',
        jalan: jalan,
      ));
    }

    if (!mounted) return;
    setState(() {
      _alamatList = items;
      _selectedAlamatIndex = items.isEmpty ? null : 0;
      _applySelected();
    });
  }

  void _applySelected() {
    final i = _selectedAlamatIndex;
    final a = i != null && i >= 0 && i < _alamatList.length
        ? _alamatList[i]
        : _AlamatItem(nama: '', phone: '', jalan: '');
    _namaCtrl.text = a.nama;
    _phoneCtrl.text = a.phone;
    _jalanCtrl.text = a.jalan;
    _detailCtrl.text = a.detail;
  }

  Future<void> _simpanAlamat() async {
    final key = _prefKey();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      key,
      _alamatList.map((a) => jsonEncode(a.toJson())).toList(),
    );
  }

  Future<void> _simpanAlamatSaatIni({bool tambahBaru = false}) async {
    if (_jalanCtrl.text.trim().isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Alamat wajib diisi')),
      );
      return;
    }
    final item = _AlamatItem(
      nama: _namaCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      jalan: _jalanCtrl.text.trim(),
      detail: _detailCtrl.text.trim(),
    );
    setState(() {
      if (tambahBaru || _selectedAlamatIndex == null) {
        _alamatList.add(item);
        _selectedAlamatIndex = _alamatList.length - 1;
      } else {
        _alamatList[_selectedAlamatIndex!] = item;
      }
      _applySelected();
    });
    await _simpanAlamat();
  }

  String _formatRp(int val) =>
      'Rp ${val.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => '.')}';

  String get _alamatLengkap {
    final jalan = _jalanCtrl.text.trim();
    final detail = _detailCtrl.text.trim();
    return detail.isEmpty ? jalan : '$jalan, $detail';
  }

  Widget _buildInputLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(label,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
    );
  }

  Widget _buildTextField(TextEditingController ctrl, String hint,
      {bool isNumber = false, int maxLines = 1}) {
    return TextField(
      controller: ctrl,
      maxLines: maxLines,
      keyboardType: isNumber ? TextInputType.phone : TextInputType.text,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle:
            const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        filled: true,
        fillColor: AppColors.bgPrimary,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Future<void> _prosesPembayaran(CartProvider cart) async {
    setState(() => _isLoadingPayment = true);
    _orderIds.clear();
    _snapUrls.clear();

    try {
      if (widget.isModePermintaan) {
        final res = await MitraApiService.bayarPermintaan(
          widget.permintaanId!,
          namaPemesan: _namaCtrl.text.trim(),
          noTelp: _phoneCtrl.text.trim(),
          alamat: _alamatLengkap,
        );
        if (res['success'] != true) {
          throw Exception(res['message'] ?? 'Gagal memproses pembayaran');
        }
        _tambahOrder(res);
      } else {
        for (final item in cart.items) {
          final res = await MitraApiService.buatTransaksi(
            idProduksi: item.product.id,
            jumlah: item.qty,
            totalHarga: item.product.price * item.qty,
            namaPemesan: _namaCtrl.text.trim(),
            noTelp: _phoneCtrl.text.trim(),
            alamat: _alamatLengkap,
            catatan: 'Pesanan dari ${_namaCtrl.text.trim()}',
          );
          if (res['success'] != true) {
            throw Exception(res['message'] ?? 'Gagal membuat transaksi');
          }
          _tambahOrder(res);
        }
      }

      if (_orderIds.isEmpty) {
        throw Exception('Tidak ada pesanan yang dibuat');
      }

      await _bukaSnapDanCekStatus();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Terjadi kesalahan: $e'),
          backgroundColor: AppColors.deleteRed,
        ));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingPayment = false);
      }
    }
  }

  void _tambahOrder(Map<String, dynamic> res) {
    final id = (res['order_id'] ?? '').toString();
    if (id.isNotEmpty) _orderIds.add(id);
    final url = (res['snap_url'] ?? '').toString();
    if (url.isNotEmpty) _snapUrls.add(url);
  }

  Future<void> _bukaSnapDanCekStatus() async {
    for (final url in _snapUrls) {
      final uri = Uri.tryParse(url);
      if (uri == null) continue;
      try {
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      } catch (_) {}
    }

    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Selesaikan Pembayaran'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Halaman Midtrans sudah dibuka. Selesaikan pembayaran, lalu tekan Cek Status.',
            ),
            const SizedBox(height: 12),
            Text(
              'Order: ${_orderIds.join(', ')}',
              style:
                  const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Nanti'),
          ),
          ElevatedButton(
            onPressed: () => _cekStatusOrders(Navigator.of(dialogContext)),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.blue),
            child: const Text('CEK STATUS'),
          ),
        ],
      ),
    );
  }

  Future<void> _cekStatusOrders(NavigatorState navigator) async {
    var semuaLunas = true;
    var adaGagal = false;

    for (final id in _orderIds) {
      final res = await MitraApiService.cekStatusPembayaran(id);
      if (res['success'] != true) {
        semuaLunas = false;
        break;
      }
      final status = res['status'];
      if (status == 'dibayar') continue;
      if (status == 'gagal') adaGagal = true;
      semuaLunas = false;
    }

    if (!mounted) return;
    if (semuaLunas) {
      if (!widget.isModePermintaan) {
        context.read<CartProvider>().clearCart();
      }
      navigator.pop();
      _showSuccessDialog();
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(adaGagal
          ? 'Pembayaran Midtrans gagal. Silakan buat pesanan baru.'
          : 'Pembayaran belum selesai. Cek lagi setelah membayar.'),
      backgroundColor: AppColors.deleteRed,
    ));
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle,
                    color: Colors.green, size: 64),
              ),
              const SizedBox(height: 24),
              Text(
                'Pembayaran Midtrans berhasil dikonfirmasi',
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const HomeScreen()),
                      (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.blue,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('KEMBALI KE BERANDA',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    final int totalBelanja = widget.isModePermintaan
        ? (widget.permintaanTotal ?? 0)
        : cart.totalPrice;

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        centerTitle: true,
        title: const Text('Bayar Sekarang',
            style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 16)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Container(
            height: 16,
            decoration: const BoxDecoration(
              color: AppColors.bgPrimary,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                children: [
                  if (widget.isModePermintaan)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 20),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.bgCard,
                        borderRadius: BorderRadius.circular(16),
                        border:
                            Border.all(color: AppColors.borderCard, width: 0.5),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.send_outlined,
                              color: AppColors.primary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Permintaan #${widget.permintaanId}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  widget.permintaanProdukNama ?? 'Produk Laut',
                                  style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.bgCard,
                      borderRadius: BorderRadius.circular(16),
                      border:
                          Border.all(color: AppColors.borderCard, width: 0.5),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Alamat Pengiriman',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 13)),
                            if (_alamatList.isNotEmpty)
                              SizedBox(
                                width: 170,
                                child: DropdownButton<int>(
                                  value: _selectedAlamatIndex ?? 0,
                                  isExpanded: true,
                                  underline: const SizedBox(),
                                  items: List.generate(_alamatList.length, (i) {
                                    final a = _alamatList[i];
                                    return DropdownMenuItem<int>(
                                      value: i,
                                      child: Text(
                                        a.nama.isNotEmpty
                                            ? '${a.nama} — ${a.jalan}'
                                            : a.jalan,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                    );
                                  }),
                                  onChanged: (v) {
                                    setState(() {
                                      _selectedAlamatIndex = v;
                                      _applySelected();
                                    });
                                  },
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _buildInputLabel('Nama Lengkap'),
                        _buildTextField(_namaCtrl, 'Masukkan nama'),
                        const SizedBox(height: 12),
                        _buildInputLabel('Nomor Telepon'),
                        _buildTextField(_phoneCtrl, 'Masukkan nomor telepon',
                            isNumber: true),
                        const SizedBox(height: 12),
                        _buildInputLabel('Alamat'),
                        _buildTextField(_jalanCtrl, 'Masukkan alamat lengkap',
                            maxLines: 2),
                        const SizedBox(height: 12),
                        _buildInputLabel('Detail alamat (opsional)'),
                        _buildTextField(_detailCtrl, 'Patokan, blok, dll'),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          children: [
                            TextButton.icon(
                              onPressed: () => _simpanAlamatSaatIni(),
                              icon: const Icon(Icons.check, size: 16),
                              label: const Text('Simpan Alamat'),
                            ),
                            TextButton.icon(
                              onPressed: () =>
                                  _simpanAlamatSaatIni(tambahBaru: true),
                              icon: const Icon(Icons.add, size: 16),
                              label: const Text('Tambah Alamat'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.bgCard,
                      borderRadius: BorderRadius.circular(16),
                      border:
                          Border.all(color: AppColors.borderCard, width: 0.5),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Pembayaran',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 14)),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'Midtrans Sandbox',
                            style: TextStyle(
                              color: Colors.blue,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Anda akan diarahkan ke halaman Midtrans setelah menekan BAYAR SEKARANG. Status pesanan otomatis diperbarui setelah pembayaran berhasil.',
                          style: TextStyle(
                              fontSize: 12, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
              border: Border.all(color: AppColors.borderCard, width: 0.5),
            ),
            child: Column(
              children: [
                Text('Total Belanja : ${_formatRp(totalBelanja)}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: (_jalanCtrl.text.trim().isNotEmpty &&
                            !_isLoadingPayment)
                        ? () => _prosesPembayaran(cart)
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.blue,
                      disabledBackgroundColor:
                          AppColors.iconGrey.withOpacity(0.5),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: _isLoadingPayment
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2))
                        : const Text('BAYAR SEKARANG',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
