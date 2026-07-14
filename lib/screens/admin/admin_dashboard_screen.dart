import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rempang_eco_city/screens/admin/admin_pencairan_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../providers/admin_provider.dart';
import '../../theme/app_theme.dart';
import 'admin_data_produsen_screen.dart';
import 'admin_data_mitra_screen.dart';
import 'admin_data_produksi_screen.dart';
import 'admin_data_transaksi_screen.dart';
import 'admin_laporan_screen.dart';
import 'admin_kelola_akun_screen.dart';
import 'admin_pembayaran_screen.dart';
import 'admin_pencairan_screen.dart';
import '../../widgets/shared_widget.dart';
import '../../widgets/app_logo.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedIndex = 0;

  final List<_NavItem> _navItems = [
    _NavItem(icon: Icons.dashboard, label: 'Dashboard'),
    _NavItem(icon: Icons.people, label: 'Produsen'),
    _NavItem(icon: Icons.store, label: 'Mitra Hilir'),
    _NavItem(icon: Icons.inventory_2, label: 'Produksi'),
    _NavItem(icon: Icons.swap_horiz, label: 'Transaksi'),
    _NavItem(icon: Icons.bar_chart, label: 'Laporan'),
    _NavItem(icon: Icons.manage_accounts, label: 'Kelola Akun'),
    _NavItem(icon: Icons.payment, label: 'Pembayaran'),
    _NavItem(icon: Icons.account_balance_wallet, label: 'Pencairan Dana'),
  ];

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return const _DashboardHome();
      case 1:
        return const AdminDataProdusenScreen();
      case 2:
        return const AdminDataMitraScreen();
      case 3:
        return const AdminDataProduksiScreen();
      case 4:
        return const AdminDataTransaksiScreen();
      case 5:
        return const AdminLaporanScreen();
      case 6:
        return const AdminKelolaAkunScreen();
      case 7:
        return const AdminPembayaranScreen();
      case 8:
        return const AdminPencairanScreen();
      default:
        return const _DashboardHome();
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminProvider>().loadAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.adminBg,
      body: Row(
        children: [
          // ── Sidebar ──
          Container(
            width: 220,
            color: AppColors.sidebarBg,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white12,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Image.asset(
  'assets/images/logo.png',
  height: 40,
  fit: BoxFit.contain,
),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Rempang Eco City',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const Text(
                        'Admin Panel',
                        style: TextStyle(color: AppColors.sidebarText, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                Container(height: 0.5, color: Colors.white12),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView.builder(
                    itemCount: _navItems.length,
                    itemBuilder: (ctx, i) {
                      final item = _navItems[i];
                      final selected = _selectedIndex == i;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 1),
                        child: Material(
                          color: selected ? AppColors.sidebarActive : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          child: InkWell(
                            onTap: () => setState(() => _selectedIndex = i),
                            borderRadius: BorderRadius.circular(8),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                              child: Row(
                                children: [
                                  Icon(item.icon,
                                      color: selected ? AppColors.white : AppColors.sidebarText,
                                      size: 18),
                                  const SizedBox(width: 12),
                                  Text(
                                    item.label,
                                    style: TextStyle(
                                      color: selected ? AppColors.white : AppColors.sidebarText,
                                      fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(height: 0.5, color: Colors.white12),
                InkWell(
                  onTap: () async {
                    final confirmed = await showConfirmDialog(
                      context,
                      title: 'Logout',
                      message: 'Apakah kamu yakin ingin keluar dari akun ini?',
                      confirmLabel: 'Keluar',
                      confirmColor: AppColors.error,
                    );
                    if (!confirmed || !context.mounted) return;
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.clear();
                    Navigator.pushReplacementNamed(context, '/login');
                  },
                  child: const Padding(
                    padding: EdgeInsets.all(18),
                    child: Row(
                      children: [
                        Icon(Icons.logout, color: AppColors.sidebarText, size: 18),
                        SizedBox(width: 12),
                        Text('Logout',
                            style: TextStyle(color: AppColors.sidebarText, fontSize: 12)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          // ── Main Content ──
          Expanded(
            child: Column(
              children: [
                Container(
                  height: 56,
                  color: AppColors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    children: [
                      Text(
                        _navItems[_selectedIndex].label,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      IconButton(
                        icon: const Icon(Icons.refresh, color: AppColors.textSecondary),
                        onPressed: () {
                          context.read<AdminProvider>().loadAll();
                        },
                      ),
                      const Spacer(),
                      const CircleAvatar(
                        backgroundColor: AppColors.primary,
                        radius: 16,
                        child: Text('A',
                            style: TextStyle(color: AppColors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                      ),
                      const SizedBox(width: 8),
                      const Text('Admin',
                          style: TextStyle(fontWeight: FontWeight.w500, color: AppColors.textPrimary, fontSize: 13)),
                    ],
                  ),
                ),
                Container(height: 0.5, color: AppColors.divider),
                Expanded(child: _buildBody()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem({required this.icon, required this.label});
}

// ─── Dashboard Home ──────────────────────────────────────────────

class _DashboardHome extends StatelessWidget {
  const _DashboardHome();

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();

    final cards = [
      _StatCard('Total Produsen', admin.totalProdusen.toString(), Icons.people, AppColors.primary),
      _StatCard('Total Mitra Hilir', admin.totalMitra.toString(), Icons.store, AppColors.primaryDark),
      _StatCard('Data Produksi', admin.totalProduksi.toString(), Icons.inventory_2, AppColors.primary),
      _StatCard('Total Transaksi', admin.totalTransaksi.toString(), Icons.swap_horiz, AppColors.warning),
      _StatCard('Menunggu Pembayaran', admin.transaksiMenunggu.toString(), Icons.pending_actions, AppColors.error),
      _StatCard('Total Pendapatan', 'Rp ${_fmt(admin.totalPendapatan)}', Icons.account_balance_wallet, AppColors.success),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Selamat Datang, Admin',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          const Text('Sistem Informasi Rantai Pasok Pangan Rempang Eco City',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          const SizedBox(height: 24),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: cards.map((c) => SizedBox(width: 260, child: c)).toList(),
          ),
          const SizedBox(height: 28),
          const Text('Transaksi Terbaru',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderCard, width: 0.5),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: DataTable(
                headingRowColor:
                    WidgetStateProperty.all(AppColors.primaryLight),
                columns: const [
                  DataColumn(label: Text('ID')),
                  DataColumn(label: Text('Produsen')),
                  DataColumn(label: Text('Mitra')),
                  DataColumn(label: Text('Produk')),
                  DataColumn(label: Text('Total')),
                  DataColumn(label: Text('Status')),
                ],
                rows: admin.transaksiTerbaru.map((t) {
                  return DataRow(cells: [
                    DataCell(Text(t.id)),
                    DataCell(Text(t.produsenNama)),
                    DataCell(Text(t.mitraNama)),
                    DataCell(Text(t.produk)),
                    DataCell(Text('Rp ${_fmt(t.totalHarga)}')),
                    DataCell(_StatusChip(t.status)),
                  ]);
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _fmt(double v) {
    final s = v.toStringAsFixed(0);
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return buf.toString();
  }
}

class _StatCard extends StatelessWidget {
  final String title, value;
  final IconData icon;
  final Color color;

  const _StatCard(this.title, this.value, this.icon, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderCard, width: 0.5),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                const SizedBox(height: 2),
                Text(value,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;
  const _StatusChip(this.status);

  @override
  Widget build(BuildContext context) {
    Color bg, fg;
    switch (status) {
      case 'Selesai':
        bg = AppColors.badgeGreenBg;
        fg = AppColors.badgeGreenText;
        break;
      case 'Ditolak':
        bg = AppColors.badgeRedBg;
        fg = AppColors.badgeRedText;
        break;
      default:
        bg = AppColors.badgeAmberBg;
        fg = AppColors.badgeAmberText;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(status,
          style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w500)),
    );
  }
}
