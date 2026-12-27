import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/mitra_api_service.dart';

class TrackingScreen extends StatefulWidget {
  final String idPesanan;
  final bool isProdusen;
  const TrackingScreen({super.key, required this.idPesanan, this.isProdusen = false});

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  Map<String, dynamic>? _data;
  bool _loading = true;
  String? _error;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _load();

    _timer = Timer.periodic(const Duration(seconds: 8), (_) => _load(silent: true));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent) setState(() => _loading = true);
    final res = await MitraApiService.getTracking(widget.idPesanan,
        produsen: widget.isProdusen);
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (res['success'] == true) {
        _data = res['data'] as Map<String, dynamic>;
        _error = null;
      } else if (_data == null) {
        _error = (res['message'] ?? 'Gagal memuat tracking').toString();
      }
    });
  }

  String _fmt(dynamic w) {
    final s = (w ?? '').toString();
    if (s.length < 16) return s;
    return '${s.substring(8, 10)}/${s.substring(5, 7)}/${s.substring(0, 4)} ${s.substring(11, 16)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPage,
      appBar: AppBar(
        title: const Text('Lacak Pengiriman'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!, style: const TextStyle(color: AppColors.textSecondary)))
              : RefreshIndicator(onRefresh: _load, child: _buildBody()),
    );
  }

  Widget _buildBody() {
    final riwayat = (_data?['riwayat'] as List?) ?? [];
    final kurir = (_data?['nama_kurir'] ?? '').toString();
    final resi = (_data?['no_resi'] ?? '').toString();

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [

        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.bgWhite,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderCard),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Pesanan ${widget.idPesanan}',
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            const SizedBox(height: 6),
            Text((_data?['status_terakhir'] ?? 'Belum ada pembaruan').toString(),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            if (kurir.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('Kurir: $kurir', style: const TextStyle(fontSize: 13)),
            ],
            if (resi.isNotEmpty)
              Text('No. Resi: $resi', style: const TextStyle(fontSize: 13)),
          ]),
        ),
        const SizedBox(height: 16),
        if (riwayat.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 40),
            child: Center(
              child: Text('Produsen belum memperbarui status pengiriman',
                  style: TextStyle(color: AppColors.textSecondary)),
            ),
          )
        else

          ...List.generate(riwayat.length, (i) {
            final r = riwayat[i] as Map<String, dynamic>;
            final terbaru = i == 0;
            final warna = terbaru ? AppColors.statusDone : AppColors.borderInput;
            final terakhir = i == riwayat.length - 1;
            return IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                SizedBox(
                  width: 28,
                  child: Column(children: [
                    Container(
                      width: 14, height: 14,
                      decoration: BoxDecoration(color: warna, shape: BoxShape.circle),
                    ),
                    if (!terakhir) Expanded(child: Container(width: 2, color: AppColors.borderCard)),
                  ]),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text((r['status'] ?? '').toString(),
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: terbaru ? FontWeight.w700 : FontWeight.w500)),
                      Text(_fmt(r['waktu']),
                          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      if ((r['keterangan'] ?? '').toString().isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(r['keterangan'].toString(),
                              style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                        ),
                    ]),
                  ),
                ),
              ]),
            );
          }),
      ],
    );
  }
}