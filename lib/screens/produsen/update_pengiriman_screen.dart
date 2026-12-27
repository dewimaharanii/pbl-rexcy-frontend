import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../services/mitra_api_service.dart';

Future<void> showUpdatePengirimanSheet(
  BuildContext context, {
  required String idPesanan,
  VoidCallback? onSaved,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
    builder: (_) => _UpdateSheet(idPesanan: idPesanan, onSaved: onSaved),
  );
}

class _UpdateSheet extends StatefulWidget {
  final String idPesanan;
  final VoidCallback? onSaved;
  const _UpdateSheet({required this.idPesanan, this.onSaved});

  @override
  State<_UpdateSheet> createState() => _UpdateSheetState();
}

class _UpdateSheetState extends State<_UpdateSheet> {
  static const _tahap = ['Dikemas', 'Dikirim', 'Dalam Perjalanan', 'Tiba'];

  String _status = _tahap.first;
  final _ket = TextEditingController();
  final _kurir = TextEditingController();
  final _resi = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _ket.dispose();
    _kurir.dispose();
    _resi.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    setState(() => _saving = true);
    final res = await MitraApiService.tambahTracking(
      idPesanan: widget.idPesanan,
      status: _status,
      keterangan: _ket.text.trim().isEmpty ? null : _ket.text.trim(),
      namaKurir: _kurir.text.trim().isEmpty ? null : _kurir.text.trim(),
      noResi: _resi.text.trim().isEmpty ? null : _resi.text.trim(),
    );
    if (!mounted) return;
    setState(() => _saving = false);

    final ok = res['success'] == true;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text((res['message'] ?? (ok ? 'Berhasil' : 'Gagal')).toString()),
      backgroundColor: ok ? AppColors.successGreen : AppColors.error,
    ));
    if (ok) {
      Navigator.pop(context);
      widget.onSaved?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 16),
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Update Pengiriman',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _status,
            decoration: const InputDecoration(labelText: 'Status', border: OutlineInputBorder()),
            items: _tahap.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
            onChanged: (v) => setState(() => _status = v ?? _status),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _kurir,
            decoration: const InputDecoration(labelText: 'Nama kurir (opsional)', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _resi,
            decoration: const InputDecoration(labelText: 'No. resi (opsional)', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _ket,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Keterangan (opsional)', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: _saving ? null : _simpan,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: _saving
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Simpan'),
            ),
          ),
        ]),
      ),
    );
  }
}