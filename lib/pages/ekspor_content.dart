import 'package:flutter/material.dart';

class EksporContent extends StatefulWidget {
  const EksporContent({super.key});

  @override
  State<EksporContent> createState() => _EksporContentState();
}

class _EksporContentState extends State<EksporContent> {
  String _selectedFormat = 'Excel';
  String _selectedData = 'Semua Data';
  String _selectedPeriod = 'Bulan Ini';
  bool _includeHeader = true;
  bool _includeSummary = true;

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
                    Expanded(flex: 1, child: _buildExportOptions()),
                    const SizedBox(width: 24),
                    Expanded(flex: 1, child: _buildExportPreview()),
                  ],
                )
              else
                Column(
                  children: [
                    _buildExportOptions(),
                    const SizedBox(height: 24),
                    _buildExportPreview(),
                  ],
                ),
              const SizedBox(height: 24),
              _buildQuickExport(),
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
          'Ekspor Data',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, letterSpacing: -0.5),
        ),
        SizedBox(height: 4),
        Text(
          'Ekspor data PBB ke berbagai format untuk laporan dan dokumentasi.',
          style: TextStyle(color: Color(0xFF666985), fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildExportOptions() {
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
                Icon(Icons.settings, color: Color(0xFF1A227F), size: 20),
                SizedBox(width: 8),
                Text('Pengaturan Ekspor', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Format File', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildFormatOption('Excel', Icons.table_chart, Colors.green),
                    const SizedBox(width: 12),
                    _buildFormatOption('CSV', Icons.description, Colors.blue),
                    const SizedBox(width: 12),
                    _buildFormatOption('PDF', Icons.picture_as_pdf, Colors.red),
                  ],
                ),
                const SizedBox(height: 24),
                Text('Jenis Data', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _selectedData,
                  items: ['Semua Data', 'Input Hari Ini', 'Data Tunggakan', 'Riwayat Lunas'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (value) => setState(() => _selectedData = value!),
                  decoration: InputDecoration(),
                ),
                const SizedBox(height: 16),
                Text('Periode', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _selectedPeriod,
                  items: ['Bulan Ini', 'Bulan Lalu', 'Tahun Ini', 'Semua Periode'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (value) => setState(() => _selectedPeriod = value!),
                  decoration: InputDecoration(),
                ),
                const SizedBox(height: 24),
                Text('Opsi Tambahan', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 12),
                CheckboxListTile(
                  value: _includeHeader,
                  onChanged: (value) => setState(() => _includeHeader = value!),
                  title: Text('Sertakan Header Kolom', style: TextStyle(fontSize: 14)),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  dense: true,
                ),
                CheckboxListTile(
                  value: _includeSummary,
                  onChanged: (value) => setState(() => _includeSummary = value!),
                  title: Text('Sertakan Ringkasan Total', style: TextStyle(fontSize: 14)),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  dense: true,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Mengekspor data ke $_selectedFormat...'),
                          action: SnackBarAction(label: 'Lihat', onPressed: () {}),
                        ),
                      );
                    },
                    icon: Icon(Icons.download, size: 18),
                    label: Text('Ekspor Sekarang'),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormatOption(String format, IconData icon, Color color) {
    final isSelected = _selectedFormat == format;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedFormat = format),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected ? color.withOpacity(0.1) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? color : Color(0xFFE5E7EB),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: isSelected ? color : Colors.grey, size: 32),
              const SizedBox(height: 8),
              Text(
                format,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? color : Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExportPreview() {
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
                Icon(Icons.preview, color: Color(0xFF1A227F), size: 20),
                SizedBox(width: 8),
                Text('Preview Data', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Estimasi Data:', style: TextStyle(fontWeight: FontWeight.w600)),
                          Text('124 baris', style: TextStyle(color: Color(0xFF1A227F), fontWeight: FontWeight.bold)),
                        ],
                      ),
                      Divider(height: 24),
                      _buildPreviewRow('Kolom', '6 kolom'),
                      _buildPreviewRow('Format', _selectedFormat),
                      _buildPreviewRow('Periode', _selectedPeriod),
                      _buildPreviewRow('Jenis Data', _selectedData),
                      _buildPreviewRow('Ukuran Est.', '~45 KB'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text('Kolom yang akan diekspor:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: ['NOP', 'Nama WP', 'Tahun', 'Pokok', 'Denda', 'Total'].map((col) {
                    return Container(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Color(0xFFE0E7FF),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(col, style: TextStyle(color: Color(0xFF3730A3), fontSize: 12, fontWeight: FontWeight.w500)),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Color(0xFF666985), fontSize: 13)),
          Text(value, style: TextStyle(fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildQuickExport() {
    final isSmall = MediaQuery.of(context).size.width < 768;
    
    final cards = [
      _buildQuickExportCard('Laporan Harian', 'Ekspor data input hari ini', Icons.today, Colors.blue),
      _buildQuickExportCard('Laporan Tunggakan', 'Daftar semua tunggakan aktif', Icons.warning, Colors.orange),
      _buildQuickExportCard('Laporan Bulanan', 'Rekap lengkap bulan ini', Icons.calendar_month, Colors.green),
      _buildQuickExportCard('Laporan Tahunan', 'Rekap lengkap tahun 2024', Icons.assessment, Color(0xFF1A227F)),
    ];
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ekspor Cepat', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 16),
            isSmall
                ? Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: cards.map((card) => SizedBox(
                      width: (MediaQuery.of(context).size.width - 80) / 2,
                      child: card,
                    )).toList(),
                  )
                : Row(
                    children: [
                      Expanded(child: cards[0]),
                      const SizedBox(width: 16),
                      Expanded(child: cards[1]),
                      const SizedBox(width: 16),
                      Expanded(child: cards[2]),
                      const SizedBox(width: 16),
                      Expanded(child: cards[3]),
                    ],
                  ),
          ],
        ),
      ),
    );
  }


  Widget _buildQuickExportCard(String title, String subtitle, IconData icon, Color color) {
    return InkWell(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Mengekspor $title...')),
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Color(0xFFE5E7EB)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 12),
            Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 4),
            Text(subtitle, style: TextStyle(color: Color(0xFF666985), fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
