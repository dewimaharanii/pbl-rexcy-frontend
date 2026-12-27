import 'package:flutter/material.dart';
import '../services/mitra_api_service.dart';
import '../theme/app_theme.dart';

class TrackingHistorySection extends StatefulWidget {
  final String idPesanan;
  final bool isProdusen;

  const TrackingHistorySection({
    super.key,
    required this.idPesanan,
    this.isProdusen = false,
  });

  @override
  State<TrackingHistorySection> createState() => _TrackingHistorySectionState();
}

class _TrackingHistorySectionState extends State<TrackingHistorySection> {
  Map<String, dynamic>? _data;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final res = await MitraApiService.getTracking(
      widget.idPesanan,
      produsen: widget.isProdusen,
    );
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (res['success'] == true) {
        _data = (res['data'] as Map<String, dynamic>?) ?? {};
      } else {
        _error = (res['message'] ?? 'Gagal memuat riwayat lacak').toString();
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.timeline, size: 16, color: AppColors.blue),
            const SizedBox(width: 6),
            const Text(
              'Riwayat Lacak Pengiriman',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            const Spacer(),
            IconButton(
              tooltip: 'Muat ulang',
              icon: const Icon(Icons.refresh, size: 16),
              onPressed: _load,
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (_loading)
          const Padding(
            padding: EdgeInsets.all(8),
            child: SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          )
        else if (_error != null)
          Text(
            _error!,
            style:
                const TextStyle(fontSize: 12, color: AppColors.textSecondary),
          )
        else
          _buildRiwayat(),
      ],
    );
  }

  Widget _buildRiwayat() {
    final riwayat = (_data?['riwayat'] as List?) ?? [];
    final kurir = (_data?['nama_kurir'] ?? '').toString();
    final resi = (_data?['no_resi'] ?? '').toString();
    final info = [
      if (kurir.isNotEmpty) 'Kurir: $kurir',
      if (resi.isNotEmpty) 'No. Resi: $resi',
    ].join('  •  ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (info.isNotEmpty) ...[
          Text(info,
              style: const TextStyle(
                  fontSize: 11, color: AppColors.textSecondary)),
          const SizedBox(height: 10),
        ],
        if (riwayat.isEmpty)
          const Text(
            'Produsen belum memperbarui status pengiriman',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          )
        else
          ...List.generate(riwayat.length, (i) {
            final r = riwayat[i] as Map<String, dynamic>;
            final terbaru = i == 0;
            final terakhir = i == riwayat.length - 1;
            final warna =
                terbaru ? AppColors.statusDone : AppColors.borderInput;
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 24,
                    child: Column(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                              color: warna, shape: BoxShape.circle),
                        ),
                        if (!terakhir)
                          Expanded(
                              child: Container(
                                  width: 2, color: AppColors.borderCard)),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            (r['status'] ?? '').toString(),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight:
                                  terbaru ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                          Text(
                            _fmt(r['waktu']),
                            style: const TextStyle(
                                fontSize: 10, color: AppColors.textSecondary),
                          ),
                          if ((r['keterangan'] ?? '').toString().isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                r['keterangan'].toString(),
                                style: const TextStyle(
                                    fontSize: 11, color: AppColors.textMuted),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}
