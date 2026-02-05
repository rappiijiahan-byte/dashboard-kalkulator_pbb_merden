import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../services/calculation_service.dart';

class RiwayatContent extends StatefulWidget {
  const RiwayatContent({super.key});

  @override
  State<RiwayatContent> createState() => _RiwayatContentState();
}

class _RiwayatContentState extends State<RiwayatContent> {
  final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
  String _selectedFilter = 'Semua';
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  Widget build(BuildContext context) {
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
              _buildFilterSection(),
              const SizedBox(height: 24),
              _buildHistoryTable(),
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
          'Riwayat Input PBB',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, letterSpacing: -0.5),
        ),
        SizedBox(height: 4),
        Text(
          'Lihat semua riwayat input data SPPT dan perhitungan denda yang telah dilakukan.',
          style: TextStyle(color: Color(0xFF666985), fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildFilterSection() {
    final isSmall = MediaQuery.of(context).size.width < 768;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: isSmall
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Filter Status', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: _selectedFilter,
                        items: ['Semua', 'Lunas', 'Belum Lunas', 'Dengan Denda'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                        onChanged: (value) => setState(() => _selectedFilter = value!),
                        decoration: const InputDecoration(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Tanggal Mulai', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                            const SizedBox(height: 8),
                            TextField(
                              readOnly: true,
                              decoration: InputDecoration(
                                hintText: 'Pilih',
                                suffixIcon: Icon(Icons.calendar_today, size: 16),
                              ),
                              onTap: () async {
                                final date = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now(),
                                  firstDate: DateTime(2020),
                                  lastDate: DateTime.now(),
                                );
                                if (date != null) setState(() => _startDate = date);
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Tanggal Akhir', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                            const SizedBox(height: 8),
                            TextField(
                              readOnly: true,
                              decoration: InputDecoration(
                                hintText: 'Pilih',
                                suffixIcon: Icon(Icons.calendar_today, size: 16),
                              ),
                              onTap: () async {
                                final date = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now(),
                                  firstDate: DateTime(2020),
                                  lastDate: DateTime.now(),
                                );
                                if (date != null) setState(() => _endDate = date);
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () {},
                    icon: Icon(Icons.search, size: 18),
                    label: Text('Cari'),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ],
              )
            : Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Filter Status', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          value: _selectedFilter,
                          items: ['Semua', 'Lunas', 'Belum Lunas', 'Dengan Denda'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                          onChanged: (value) => setState(() => _selectedFilter = value!),
                          decoration: const InputDecoration(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Tanggal Mulai', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        const SizedBox(height: 8),
                        TextField(
                          readOnly: true,
                          decoration: InputDecoration(
                            hintText: 'Pilih tanggal',
                            suffixIcon: Icon(Icons.calendar_today, size: 18),
                          ),
                          onTap: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(2020),
                              lastDate: DateTime.now(),
                            );
                            if (date != null) setState(() => _startDate = date);
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Tanggal Akhir', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        const SizedBox(height: 8),
                        TextField(
                          readOnly: true,
                          decoration: InputDecoration(
                            hintText: 'Pilih tanggal',
                            suffixIcon: Icon(Icons.calendar_today, size: 18),
                          ),
                          onTap: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(2020),
                              lastDate: DateTime.now(),
                            );
                            if (date != null) setState(() => _endDate = date);
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Padding(
                    padding: const EdgeInsets.only(top: 24),
                    child: ElevatedButton.icon(
                      onPressed: () {},
                      icon: Icon(Icons.search, size: 18),
                      label: Text('Cari'),
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }


  Widget _buildHistoryTable() {
    return Card(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Data Riwayat', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: () {},
                      icon: Icon(Icons.print, size: 18),
                      label: Text('Cetak'),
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
          Consumer<CalculationService>(
            builder: (context, service, child) {
              if (service.calculations.isEmpty) {
                return Padding(
                  padding: EdgeInsets.all(48),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.history, size: 64, color: Colors.grey.shade300),
                        SizedBox(height: 16),
                        Text('Belum ada riwayat input', style: TextStyle(color: Colors.grey, fontSize: 16)),
                        SizedBox(height: 8),
                        Text('Data yang Anda input akan muncul di sini', style: TextStyle(color: Colors.grey.shade400, fontSize: 13)),
                      ],
                    ),
                  ),
                );
              }
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(const Color(0xFFF9FAFB)),
                  columns: const [
                    DataColumn(label: Text('TANGGAL', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                    DataColumn(label: Text('NOP', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                    DataColumn(label: Text('NAMA WP', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                    DataColumn(label: Text('TAHUN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                    DataColumn(label: Text('POKOK', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)), numeric: true),
                    DataColumn(label: Text('DENDA', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)), numeric: true),
                    DataColumn(label: Text('TOTAL', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)), numeric: true),
                    DataColumn(label: Text('STATUS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                  ],
                  rows: service.calculations.map((item) {
                    return DataRow(cells: [
                      DataCell(Text(DateFormat('dd/MM/yyyy').format(DateTime.now()))),
                      DataCell(Text('33.04.120.005-${item.wp.noSppt}.0', style: TextStyle(fontFamily: 'monospace', fontSize: 12))),
                      DataCell(Text(item.wp.namaWp)),
                      DataCell(Text('2024')),
                      DataCell(Text(currencyFormat.format(item.wp.pokokPbb), style: TextStyle(fontFamily: 'monospace'))),
                      DataCell(Text(currencyFormat.format(item.denda), style: TextStyle(color: Colors.red, fontFamily: 'monospace'))),
                      DataCell(Text(currencyFormat.format(item.total), style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'monospace'))),
                      DataCell(
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Color(0xFFDCFCE7),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text('Tercatat', style: TextStyle(color: Color(0xFF166534), fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ]);
                  }).toList(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
