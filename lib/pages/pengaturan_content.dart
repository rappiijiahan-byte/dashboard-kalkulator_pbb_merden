import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/calculation_service.dart';

class PengaturanContent extends StatefulWidget {
  const PengaturanContent({super.key});

  @override
  State<PengaturanContent> createState() => _PengaturanContentState();
}

class _PengaturanContentState extends State<PengaturanContent> {
  // Pengaturan Denda
  int _selectedConfigYear = DateTime.now().year;
  final _dendaOktController = TextEditingController();
  final _dendaNovController = TextEditingController();
  final _dendaDesController = TextEditingController();

  // Informasi Desa
  final _namaDesaController = TextEditingController(text: 'Merden');
  final _kecamatanController = TextEditingController(text: 'Purwanegara');
  final _kabupatenController = TextEditingController(text: 'Banjarnegara');
  final _provinsiController = TextEditingController(text: 'Jawa Tengah');
  final _kodeDesaController = TextEditingController(text: '33.04.120.005');

  // Admin Info
  final _namaAdminController = TextEditingController(text: 'Admin Desa');
  final _emailAdminController = TextEditingController(text: 'admin@merden.id');

  @override
  void initState() {
    super.initState();
    _loadYearConfig(_selectedConfigYear);
  }

  void _loadYearConfig(int year) {
    final service = Provider.of<CalculationService>(context, listen: false);
    final config = service.getConfig(year);
    _dendaOktController.text = config.dendaOkt.toStringAsFixed(0);
    _dendaNovController.text = config.dendaNov.toStringAsFixed(0);
    _dendaDesController.text = config.dendaDes.toStringAsFixed(0);
  }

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
                    Expanded(flex: 1, child: _buildDendaSettings()),
                    const SizedBox(width: 24),
                    Expanded(flex: 1, child: _buildDesaInfo()),
                  ],
                )
              else
                Column(
                  children: [
                    _buildDendaSettings(),
                    const SizedBox(height: 24),
                    _buildDesaInfo(),
                  ],
                ),
              const SizedBox(height: 24),
              _buildAdminSettings(),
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
          'Pengaturan Sistem',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, letterSpacing: -0.5),
        ),
        SizedBox(height: 4),
        Text(
          'Konfigurasi pengaturan denda, informasi desa, dan akun administrator.',
          style: TextStyle(color: Color(0xFF666985), fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildDendaSettings() {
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
                Icon(Icons.percent, color: Color(0xFF1A227F), size: 20),
                SizedBox(width: 8),
                Text('Pengaturan Denda', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Color(0xFFFDE68A)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info, color: Color(0xFFD97706), size: 18),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Persentase denda dihitung dari pokok pajak untuk pembayaran setelah jatuh tempo.',
                          style: TextStyle(color: Color(0xFF92400E), fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                
                // Year Selector
                DropdownButtonFormField<int>(
                  value: _selectedConfigYear,
                  decoration: InputDecoration(
                    labelText: 'Konfigurasi Tahun Pajak',
                    prefixIcon: Icon(Icons.calendar_today, size: 20),
                  ),
                  items: List.generate(5, (i) => DateTime.now().year + 1 - i) // Current + 1 down to past
                      .map((year) => DropdownMenuItem(value: year, child: Text(year.toString())))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedConfigYear = value);
                      _loadYearConfig(value);
                    }
                  },
                ),
                const SizedBox(height: 20),

                _buildDendaField('Denda Bulan Oktober', _dendaOktController, 'Okt'),
                const SizedBox(height: 16),
                _buildDendaField('Denda Bulan November', _dendaNovController, 'Nov'),
                const SizedBox(height: 16),
                _buildDendaField('Denda Bulan Desember', _dendaDesController, 'Des'),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _saveDendaSettings,
                    icon: Icon(Icons.save, size: 18),
                    label: Text('Simpan Pengaturan Denda'),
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

  void _saveDendaSettings() {
    final service = Provider.of<CalculationService>(context, listen: false);
    final okt = double.tryParse(_dendaOktController.text) ?? 1.0;
    final nov = double.tryParse(_dendaNovController.text) ?? 2.0;
    final des = double.tryParse(_dendaDesController.text) ?? 3.0;

    service.updateConfig(
      _selectedConfigYear,
      okt: okt,
      nov: nov,
      des: des,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Pengaturan denda untuk tahun $_selectedConfigYear berhasil disimpan')),
    );
  }

  Widget _buildDendaField(String label, TextEditingController controller, String month) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Color(0xFF1A227F).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(month, style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1A227F))),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 4),
            ],
          ),
        ),
        SizedBox(
          width: 80,
          child: TextField(
            controller: controller,
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              suffixText: '%',
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDesaInfo() {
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
                Icon(Icons.location_city, color: Color(0xFF1A227F), size: 20),
                SizedBox(width: 8),
                Text('Informasi Desa', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTextField('Nama Desa', _namaDesaController),
                const SizedBox(height: 16),
                _buildTextField('Kecamatan', _kecamatanController),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _buildTextField('Kabupaten', _kabupatenController)),
                    const SizedBox(width: 16),
                    Expanded(child: _buildTextField('Provinsi', _provinsiController)),
                  ],
                ),
                const SizedBox(height: 16),
                _buildTextField('Kode Desa (NOP Prefix)', _kodeDesaController),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Informasi desa berhasil disimpan')),
                      );
                    },
                    icon: Icon(Icons.save, size: 18),
                    label: Text('Simpan Informasi Desa'),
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

  Widget _buildTextField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          decoration: InputDecoration(),
        ),
      ],
    );
  }

  Widget _buildAdminSettings() {
    final isSmall = MediaQuery.of(context).size.width < 768;
    
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: const BoxDecoration(
              color: Color(0xFFF9FAFB),
              border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              children: [
                Icon(Icons.admin_panel_settings, color: Color(0xFF1A227F), size: 20),
                SizedBox(width: 8),
                Text('Akun Administrator', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: isSmall
                ? Column(
                    children: [
                      CircleAvatar(
                        radius: 36,
                        backgroundColor: Color(0xFF1A227F).withOpacity(0.1),
                        child: Icon(Icons.person, size: 36, color: Color(0xFF1A227F)),
                      ),
                      const SizedBox(height: 16),
                      _buildTextField('Nama Admin', _namaAdminController),
                      const SizedBox(height: 12),
                      _buildTextField('Email', _emailAdminController),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () {},
                          icon: Icon(Icons.lock, size: 18),
                          label: Text('Ubah Password'),
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Profil admin berhasil disimpan')),
                            );
                          },
                          icon: Icon(Icons.save, size: 18),
                          label: Text('Simpan Profil'),
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: Color(0xFF1A227F).withOpacity(0.1),
                        child: Icon(Icons.person, size: 40, color: Color(0xFF1A227F)),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(child: _buildTextField('Nama Admin', _namaAdminController)),
                                const SizedBox(width: 16),
                                Expanded(child: _buildTextField('Email', _emailAdminController)),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () {},
                                    icon: Icon(Icons.lock, size: 18),
                                    label: Text('Ubah Password'),
                                    style: OutlinedButton.styleFrom(
                                      padding: EdgeInsets.symmetric(vertical: 16),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text('Profil admin berhasil disimpan')),
                                      );
                                    },
                                    icon: Icon(Icons.save, size: 18),
                                    label: Text('Simpan Profil'),
                                    style: ElevatedButton.styleFrom(
                                      padding: EdgeInsets.symmetric(vertical: 16),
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
          ),
        ],
      ),
    );
  }
}
