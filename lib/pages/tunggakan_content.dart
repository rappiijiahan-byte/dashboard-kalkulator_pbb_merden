import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TunggakanContent extends StatefulWidget {
  const TunggakanContent({super.key});

  @override
  State<TunggakanContent> createState() => _TunggakanContentState();
}

class _TunggakanContentState extends State<TunggakanContent> {
  final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
  String _selectedYear = '2024';

  // Mock data for tunggakan
  final List<Map<String, dynamic>> _tunggakanData = [
    {'nop': '33.04.120.005-0001.0', 'nama': 'Budi Santoso', 'rt': '01', 'rw': '02', 'dusun': 'Merden Tengah', 'tahun': [2022, 2023, 2024], 'total': 450000},
    {'nop': '33.04.120.005-0002.0', 'nama': 'Siti Aminah', 'rt': '03', 'rw': '01', 'dusun': 'Merden Wetan', 'tahun': [2023, 2024], 'total': 280000},
    {'nop': '33.04.120.005-0003.0', 'nama': 'Ahmad Ridwan', 'rt': '02', 'rw': '03', 'dusun': 'Rawawungu', 'tahun': [2024], 'total': 125000},
    {'nop': '33.04.120.005-0004.0', 'nama': 'Dewi Lestari', 'rt': '04', 'rw': '02', 'dusun': 'Pekunden', 'tahun': [2022, 2023], 'total': 320000},
    {'nop': '33.04.120.005-0005.0', 'nama': 'Hendra Wijaya', 'rt': '01', 'rw': '01', 'dusun': 'Karangkajen', 'tahun': [2023, 2024], 'total': 195000},
  ];

  @override
  Widget build(BuildContext context) {
    final isWeb = MediaQuery.of(context).size.width > 1024;
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1400),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTitleSection(),
              const SizedBox(height: 24),
              if (isWeb)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 1, child: _buildStatCard('Total WP Menunggak', '${_tunggakanData.length}', Icons.people, Colors.orange)),
                    const SizedBox(width: 16),
                    Expanded(flex: 1, child: _buildStatCard('Total Tahun Tunggakan', '12', Icons.calendar_month, Colors.red)),
                    const SizedBox(width: 16),
                    Expanded(flex: 1, child: _buildStatCard('Total Nilai Tunggakan', currencyFormat.format(1370000), Icons.money_off, const Color(0xFF1A227F), isPrimary: true)),
                  ],
                )
              else
                Column(
                  children: [
                    _buildStatCard('Total WP Menunggak', '${_tunggakanData.length}', Icons.people, Colors.orange),
                    const SizedBox(height: 16),
                    _buildStatCard('Total Tahun Tunggakan', '12', Icons.calendar_month, Colors.red),
                    const SizedBox(height: 16),
                    _buildStatCard('Total Nilai Tunggakan', currencyFormat.format(1370000), Icons.money_off, const Color(0xFF1A227F), isPrimary: true),
                  ],
                ),
              const SizedBox(height: 24),
              _buildTunggakanTable(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTitleSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Data Tunggakan PBB',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, letterSpacing: -0.5),
        ),
        SizedBox(height: 4),
        Text(
          'Daftar wajib pajak yang memiliki tunggakan pembayaran PBB.',
          style: TextStyle(color: Color(0xFF666985), fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color, {bool isPrimary = false}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isPrimary ? color : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: isPrimary ? null : Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: isPrimary
            ? [BoxShadow(color: color.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 4))]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isPrimary ? Colors.white24 : color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: isPrimary ? Colors.white : color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  style: TextStyle(
                    color: isPrimary ? Colors.white70 : const Color(0xFF666985),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                color: isPrimary ? Colors.white : const Color(0xFF121217),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildTunggakanTable() {
    final isSmall = MediaQuery.of(context).size.width < 768;
    
    return Card(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: isSmall
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Daftar Tunggakan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _selectedYear,
                              items: ['Semua', '2024', '2023', '2022'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                              onChanged: (value) => setState(() => _selectedYear = value!),
                              decoration: InputDecoration(
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton.icon(
                            onPressed: () {},
                            icon: Icon(Icons.download, size: 18),
                            label: Text('Export'),
                          ),
                        ],
                      ),
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Daftar Tunggakan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      Row(
                        children: [
                          SizedBox(
                            width: 120,
                            child: DropdownButtonFormField<String>(
                              value: _selectedYear,
                              items: ['Semua', '2024', '2023', '2022'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                              onChanged: (value) => setState(() => _selectedYear = value!),
                              decoration: InputDecoration(
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton.icon(
                            onPressed: () {},
                            icon: Icon(Icons.download, size: 18),
                            label: Text('Export'),
                          ),
                        ],
                      ),
                    ],
                  ),
          ),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(const Color(0xFFF9FAFB)),
              columns: const [
                DataColumn(label: Text('NOP', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                DataColumn(label: Text('NAMA WP', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                DataColumn(label: Text('RT', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                DataColumn(label: Text('RW', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                DataColumn(label: Text('DUSUN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                DataColumn(label: Text('TAHUN TUNGGAKAN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                DataColumn(label: Text('TOTAL TUNGGAKAN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)), numeric: true),
                DataColumn(label: Text('AKSI', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
              ],
              rows: _tunggakanData.map((item) {
                return DataRow(cells: [
                  DataCell(Text(item['nop'], style: TextStyle(fontFamily: 'monospace', fontSize: 12))),
                  DataCell(Text(item['nama'])),
                  DataCell(Text(item['rt'], style: TextStyle(fontSize: 12))),
                  DataCell(Text(item['rw'], style: TextStyle(fontSize: 12))),
                  DataCell(Text(item['dusun'], style: TextStyle(fontSize: 12))),
                  DataCell(
                    Wrap(
                      spacing: 4,
                      children: (item['tahun'] as List<int>).map((year) => Container(
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Color(0xFFFEE2E2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text('$year', style: TextStyle(color: Color(0xFFDC2626), fontSize: 11, fontWeight: FontWeight.bold)),
                      )).toList(),
                    ),
                  ),
                  DataCell(Text(currencyFormat.format(item['total']), style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red, fontFamily: 'monospace'))),
                  DataCell(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.visibility, size: 18, color: Color(0xFF1A227F)),
                          onPressed: () {},
                          tooltip: 'Lihat Detail',
                        ),
                        IconButton(
                          icon: Icon(Icons.notifications, size: 18, color: Colors.orange),
                          onPressed: () {},
                          tooltip: 'Kirim Notifikasi',
                        ),
                      ],
                    ),
                  ),
                ]);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
