import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/pbb_model.dart';
import '../services/calculation_service.dart';
import '../data/pbb_data.dart';
// import 'cek_tagihan_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _noBlokController = TextEditingController();
  final _noSpptController = TextEditingController();
  WajibPajak? _foundWp;
  final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  void _searchWp() {
    final noBlok = _noBlokController.text;
    final noSppt = _noSpptController.text;

    if (noBlok.isEmpty || noSppt.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mohon masukkan No Blok dan No SPPT')),
      );
      return;
    }

    try {
      final wp = mockWpData.firstWhere(
        (element) => element.noBlok == noBlok && element.noSppt == noSppt,
      );
      setState(() {
        _foundWp = wp;
      });
    } catch (e) {
      setState(() {
        _foundWp = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data tidak ditemukan')),
      );
    }
  }

  void _addCalculation() {
    if (_foundWp != null) {
      context.read<CalculationService>().addCalculation(_foundWp!);
      setState(() {
        _foundWp = null;
        _noBlokController.clear();
        _noSpptController.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data berhasil ditambahkan ke daftar')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWeb = MediaQuery.of(context).size.width > 1024;

    return Scaffold(
      body: Row(
        children: [
          if (isWeb) _buildSidebar(),
          Expanded(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24.0),
                    child: Center(
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 1400),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTitleSection(),
                            const SizedBox(height: 32),
                            if (isWeb)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    flex: 4,
                                    child: Column(
                                      children: [
                                        _buildInputCard(),
                                        const SizedBox(height: 24),
                                        _buildHelpCard(),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 24),
                                  Expanded(
                                    flex: 8,
                                    child: Column(
                                      children: [
                                        _buildSummaryStats(),
                                        const SizedBox(height: 24),
                                        _buildCalculationTable(),
                                      ],
                                    ),
                                  ),
                                ],
                              )
                            else
                              Column(
                                children: [
                                  _buildSummaryStats(),
                                  const SizedBox(height: 24),
                                  _buildInputCard(),
                                  const SizedBox(height: 24),
                                  _buildCalculationTable(),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      drawer: !isWeb ? Drawer(child: _buildSidebar(isDrawer: true)) : null,
    );
  }

  Widget _buildSidebar({bool isDrawer = false}) {
    return Container(
      width: 260,
      color: const Color(0xFF1A227F),
      child: Column(
        children: [
          _buildSidebarBrand(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
              children: [
                _buildSidebarItem(Icons.dashboard, 'Dashboard', isActive: true),
                _buildSidebarItem(Icons.history, 'Riwayat Input'),
                _buildSidebarItem(Icons.payments, 'Data Tunggakan'),
                const Divider(color: Colors.white10, height: 32),
                _buildSidebarItem(Icons.settings, 'Pengaturan'),
                _buildSidebarItem(Icons.download, 'Ekspor Data'),
              ],
            ),
          ),
          _buildSidebarUser(),
        ],
      ),
    );
  }

  Widget _buildSidebarBrand() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.white10)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(Icons.shield, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sistem PBB',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
              ),
              Text(
                'Desa Merden',
                style: TextStyle(color: Colors.white60, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarItem(IconData icon, String label, {bool isActive = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: isActive ? Colors.white10 : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        onTap: () {},
        leading: Icon(icon, color: isActive ? Colors.white : Colors.white70, size: 22),
        title: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.white70,
            fontSize: 14,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        dense: true,
      ),
    );
  }

  Widget _buildSidebarUser() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Colors.white10)),
      ),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.black26,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.white24,
              child: Icon(Icons.person, color: Colors.white, size: 20),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Admin Desa',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'admin@merden.id',
                    style: TextStyle(color: Colors.white54, fontSize: 11),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 32),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
      ),
      child: Row(
        children: [
          if (MediaQuery.of(context).size.width <= 1024)
            IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          const Text('Aplikasi', style: TextStyle(color: Color(0xFF666985), fontSize: 14)),
          const Icon(Icons.chevron_right, size: 18, color: Color(0xFF666985)),
          const Text(
            'Kalkulator PBB',
            style: TextStyle(color: Color(0xFF1A227F), fontWeight: FontWeight.w600, fontSize: 14),
          ),
          const Spacer(),
          Stack(
            children: [
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.notifications_none, color: Color(0xFF666985)),
              ),
              Positioned(
                right: 12,
                top: 12,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTitleSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Kalkulator PBB & Denda Otomatis',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, letterSpacing: -0.5),
        ),
        SizedBox(height: 4),
        Text(
          'Kelola data SPPT dan hitung denda berjalan (Okt 1%, Nov 2%, Des 3%) secara real-time.',
          style: TextStyle(color: Color(0xFF666985), fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildSummaryStats() {
    return Consumer<CalculationService>(
      builder: (context, service, child) {
        return Row(
          children: [
            Expanded(child: _buildStatCard('Total Entri', '${service.calculations.length}', Icons.receipt_long, Colors.green)),
            const SizedBox(width: 16),
            Expanded(child: _buildStatCard('Akumulasi Denda', currencyFormat.format(service.totalDenda), Icons.trending_up, Colors.red)),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                'Total Tagihan (Real-time)',
                currencyFormat.format(service.totalKeseluruhan),
                Icons.account_balance_wallet,
                const Color(0xFF1A227F),
                isPrimary: true,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color, {bool isPrimary = false}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isPrimary ? color : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: isPrimary ? null : Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: isPrimary
            ? [BoxShadow(color: color.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 4))]
            : null,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isPrimary ? Colors.white24 : color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: isPrimary ? Colors.white : color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.toUpperCase(),
                  style: TextStyle(
                    color: isPrimary ? Colors.white70 : const Color(0xFF666985),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    color: isPrimary ? Colors.white : const Color(0xFF121217),
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputCard() {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: const BoxDecoration(
              color: Color(0xFFF9FAFB),
              border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              children: [
                Icon(Icons.edit_document, color: Color(0xFF1A227F), size: 20),
                SizedBox(width: 8),
                Text(
                  'Input Data SPPT',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Nomor Objek Pajak (NOP)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 8),
                TextField(
                  controller: _noSpptController, // Using this for simplicity in mock
                  decoration: const InputDecoration(
                    hintText: '33.04.xxx.xxx.xxx-xxxx.x',
                    suffixIcon: Icon(Icons.qr_code_scanner, size: 20, color: Colors.grey),
                  ),
                ),
                const SizedBox(height: 20),
                const Text('Nama Wajib Pajak', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 8),
                TextField(
                  decoration: InputDecoration(hintText: 'Masukkan nama sesuai SPPT'),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Tahun', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String>(
                            initialValue: '2024',
                            items: ['2024', '2023', '2022'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                            onChanged: (_) {},
                            decoration: const InputDecoration(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Pokok Pajak (Rp)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          const SizedBox(height: 8),
                          TextField(
                            textAlign: TextAlign.right,
                            decoration: InputDecoration(
                              prefixIcon: Padding(
                                padding: EdgeInsets.all(12),
                                child: Text('Rp', style: TextStyle(fontWeight: FontWeight.w600)),
                              ),
                              hintText: '0',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEFCE8),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFFEF08A)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.info, color: Color(0xFFA16207), size: 18),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Bulan Berjalan: ${_getCurrentMonth()}',
                              style: const TextStyle(color: Color(0xFF854D0E), fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                            const Text(
                              'Otomatis dikenakan denda sesuai ketentuan bulan berjalan.',
                              style: TextStyle(color: Color(0xFF854D0E), fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          _noSpptController.clear();
                          setState(() => _foundWp = null);
                        },
                        icon: const Icon(Icons.restart_alt, size: 18),
                        label: const Text('Reset'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: const BorderSide(color: Color(0xFFDCDDE4)),
                          foregroundColor: const Color(0xFF666985),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        onPressed: _searchWp,
                        icon: const Icon(Icons.calculate, size: 18),
                        label: const Text('Hitung & Simpan'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: const Color(0xFF1A227F),
                          shadowColor: const Color(0xFF1A227F).withOpacity(0.3),
                          elevation: 8,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHelpCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A227F).withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF1A227F).withOpacity(0.1)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.white,
            radius: 20,
            child: Icon(Icons.help_outline, color: Color(0xFF1A227F)),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Butuh Bantuan?', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1A227F), fontSize: 13)),
                Text('Hubungi admin kecamatan jika NOP tidak ditemukan.', style: TextStyle(fontSize: 11, color: Color(0xFF666985))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalculationTable() {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Rekapitulasi Input Hari Ini', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                Row(
                  children: [
                    SizedBox(
                      width: 200,
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Cari NOP / Nama...',
                          prefixIcon: const Icon(Icons.search, size: 18),
                          contentPadding: const EdgeInsets.symmetric(vertical: 0),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.filter_list),
                      onPressed: () {},
                      style: IconButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: const BorderSide(color: Color(0xFFDCDDE4)),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Consumer<CalculationService>(
            builder: (context, service, child) {
              if (service.calculations.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(48.0),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.inventory_2_outlined, size: 48, color: Colors.grey),
                        SizedBox(height: 16),
                        Text('Belum ada data input hari ini', style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  ),
                );
              }
              return Column(
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(const Color(0xFFF9FAFB)),
                      dataRowMinHeight: 48,
                      dataRowMaxHeight: 80,
                      columns: const [
                        DataColumn(label: Text('NOP & NAMA', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                        DataColumn(label: Text('POKOK PAJAK', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)), numeric: true),
                        DataColumn(label: Text('STATUS DENDA', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                        DataColumn(label: Text('NOMINAL DENDA', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)), numeric: true),
                        DataColumn(label: Text('TOTAL BAYAR', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)), numeric: true),
                        DataColumn(label: Text('AKSI', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                      ],
                      rows: service.calculations.asMap().entries.map((entry) {
                        final index = entry.key;
                        final item = entry.value;
                        final dendaPercent = _getCurrentDendaPercent();
                        return DataRow(
                          cells: [
                            DataCell(
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text('33.04.120.005-${item.wp.noSppt}.0', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                  Text(item.wp.namaWp, style: const TextStyle(color: Color(0xFF666985), fontSize: 11)),
                                ],
                              ),
                            ),
                            DataCell(Text(currencyFormat.format(item.wp.pokokPbb), style: const TextStyle(fontFamily: 'monospace'))),
                            DataCell(
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFF7ED),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: const Color(0xFFFFEDD5)),
                                ),
                                child: Text(
                                  '$dendaPercent% (${_getCurrentMonth().substring(0, 3)})',
                                  style: const TextStyle(color: Color(0xFFC2410C), fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                            DataCell(Text('+ ${currencyFormat.format(item.denda)}', style: const TextStyle(color: Colors.red, fontFamily: 'monospace'))),
                            DataCell(Text(currencyFormat.format(item.total), style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1A227F), fontFamily: 'monospace'))),
                            DataCell(
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.grey, size: 20),
                                onPressed: () => service.removeCalculation(index),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      color: Color(0xFFF9FAFB),
                      border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        const Text('Total Halaman Ini:', style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(width: 8),
                        Text(
                          currencyFormat.format(service.totalKeseluruhan),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const SizedBox(width: 48),
                      ],
                    ),
                  ),
                  _buildPagination(),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPagination() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('Showing 1-4 of 124 entries', style: TextStyle(color: Colors.grey, fontSize: 12)),
          Row(
            children: [
              OutlinedButton(
                onPressed: null,
                style: OutlinedButton.styleFrom(minimumSize: const Size(40, 40), padding: EdgeInsets.zero),
                child: const Icon(Icons.chevron_left),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(40, 40),
                  padding: EdgeInsets.zero,
                  foregroundColor: const Color(0xFF1A227F),
                  side: const BorderSide(color: Color(0xFF1A227F)),
                ),
                child: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ],
      ),
    );
  }

  int _getCurrentDendaPercent() {
    final month = DateTime.now().month;
    if (month == 10) return 1;
    if (month == 11) return 2;
    if (month >= 12) return 3;
    return 0;
  }

  String _getCurrentMonth() {
    final month = DateTime.now().month;
    final months = [
      '', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return months[month];
  }
}
