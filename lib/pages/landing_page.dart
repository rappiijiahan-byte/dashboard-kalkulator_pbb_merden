import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:printing/printing.dart'; // For PDF preview/print
import 'package:share_plus/share_plus.dart'; // For sharing
import '../services/calculation_service.dart';
import '../services/pdf_service.dart';
import '../models/pbb_model.dart';
import 'package:flutter/rendering.dart';

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  // --- Tab 1 State: Calculator ---
  final _nopInputController = TextEditingController();
  final List<PbbCalculation> _addedBills = [];
  int _selectedTahun = DateTime.now().year; // Default to current real-time year
  int _selectedBulan = DateTime.now().month; // Default to current real-time month
  String? _calcErrorMessage;

  // --- Tab 2 State: Search ---
  final _searchController = TextEditingController();
  List<WajibPajak> _searchResults = [];
  bool _hasSearched = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nopInputController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  // --- Logic Tab 1: Calculator ---

  void _addNop() {
    final nop = _nopInputController.text.trim();
    if (nop.isEmpty) return;

    final service = Provider.of<CalculationService>(context, listen: false);
    final wp = service.findWpByNop(nop);

    if (wp != null) {
      // Check if already added
      final exists = _addedBills.any((bill) => bill.nop == nop);
      if (exists) {
        setState(() => _calcErrorMessage = 'NOP $nop sudah ada dalam daftar.');
        return;
      }

      // Calculate logic with current denda settings
      final bill = service.calculateForWp(wp, _selectedTahun, _selectedBulan);
      
      setState(() {
        _addedBills.add(bill);
        _nopInputController.clear();
        _calcErrorMessage = null;
      });
    } else {
      setState(() => _calcErrorMessage = 'NOP $nop tidak ditemukan.');
    }
  }

  void _removeBill(int index) {
    setState(() {
      _addedBills.removeAt(index);
    });
  }

  void _resetCalculator() {
    setState(() {
      _addedBills.clear();
      _nopInputController.clear();
      _selectedTahun = DateTime.now().year;
      _selectedBulan = DateTime.now().month;
      _calcErrorMessage = null;
    });
  }

  Future<void> _printPdf() async {
    if (_addedBills.isEmpty) return;
    
    final pdfBytes = await PdfService().generateReceipt(
      items: _addedBills,
      totalBayar: _addedBills.fold(0, (sum, item) => sum + item.total),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdfBytes,
      name: 'Kwitansi_PBB_${DateTime.now().millisecondsSinceEpoch}',
    );
  }

  void _shareBills() {
    if (_addedBills.isEmpty) return;

    // Create a text summary
    final sb = StringBuffer();
    sb.writeln('*TAGIHAN PBB DESA MERDEN*');
    sb.writeln('Tanggal: ${DateFormat('dd MMM yyyy').format(DateTime.now())}\n');
    
    double total = 0;
    for (var item in _addedBills) {
      sb.writeln('${item.namaWP} (${item.nop})');
      sb.writeln('Tagihan: ${currencyFormat.format(item.total)}');
      sb.writeln('--------------------------------');
      total += item.total;
    }
    sb.writeln('\n*TOTAL BAYAR: ${currencyFormat.format(total)}*');
    sb.writeln('\n_Terima kasih telah membayar pajak tepat waktu._');

    Share.share(sb.toString());
  }


  // --- Logic Tab 2: Search ---
  
  void _searchByName() {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    final service = Provider.of<CalculationService>(context, listen: false);
    final results = service.findWpByName(query);

    setState(() {
      _searchResults = results;
      _hasSearched = true;
    });
  }

  // --- UI Build ---

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 768;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1A227F), Color(0xFF3B4FC4)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(isMobile),
              Expanded(
                child: Container(
                  margin: EdgeInsets.only(top: 16),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF6F6F8),
                    borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                  ),
                  child: Column(
                    children: [
                      _buildTabBar(),
                      Expanded(
                        child: TabBarView(
                          controller: _tabController,
                          children: [
                            _buildCalculatorTab(isMobile),
                            _buildSearchTab(isMobile),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
      ),
      child: TabBar(
        controller: _tabController,
        labelColor: const Color(0xFF1A227F),
        unselectedLabelColor: const Color(0xFF9CA3AF),
        indicatorColor: const Color(0xFF1A227F),
        indicatorWeight: 3,
        labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        tabs: const [
          Tab(text: 'KALKULATOR & BAYAR', icon: Icon(Icons.calculate_outlined)),
          Tab(text: 'CARI TAGIHAN', icon: Icon(Icons.search_outlined)),
        ],
      ),
    );
  }

  // --- Tab 1 UI ---

  Widget _buildCalculatorTab(bool isMobile) {
    double totalBayar = _addedBills.fold(0, (sum, item) => sum + item.total);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Input Data Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Masukkan NOP', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.grey[700])),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: _nopInputController,
                                  decoration: InputDecoration(
                                    hintText: 'Contoh: 0001 (Mock Data)',
                                    prefixIcon: const Icon(Icons.numbers),
                                    errorText: _calcErrorMessage,
                                  ),
                                  onSubmitted: (_) => _addNop(),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          ElevatedButton.icon(
                            onPressed: _addNop,
                            icon: const Icon(Icons.add),
                            label: const Text('Tambah'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Year & Month Selectors (Global for this calculation session)
                      Row(
                        children: [
                           Expanded(
                            child: DropdownButtonFormField<int>(
                              value: _selectedTahun,
                              decoration: const InputDecoration(labelText: 'Tahun Pajak', isDense: true),
                              items: List.generate(5, (i) => DateTime.now().year - i)
                                  .map((y) => DropdownMenuItem(value: y, child: Text('$y')))
                                  .toList(),
                              onChanged: (v) => setState(() {
                                _selectedTahun = v!;
                                // Recalculate existing if needed? For now just affects new adds or could refresh list
                              }),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: DropdownButtonFormField<int>(
                              value: _selectedBulan,
                              decoration: const InputDecoration(labelText: 'Bulan Bayar', isDense: true),
                              items: List.generate(12, (i) => i + 1)
                                  .map((m) => DropdownMenuItem(
                                        value: m,
                                        child: Text(DateFormat('MMMM', 'id_ID').format(DateTime(2024, m))),
                                      ))
                                  .toList(),
                              onChanged: (v) => setState(() => _selectedBulan = v!),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              if (_addedBills.isNotEmpty) ...[
                // Bill List
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _addedBills.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = _addedBills[index];
                    return Card(
                      color: Colors.white,
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFF1A227F).withOpacity(0.1),
                          child: const Icon(Icons.receipt_long, color: Color(0xFF1A227F), size: 20),
                        ),
                        title: Text(item.namaWP, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('NOP: ${item.nop}\nPokok: ${currencyFormat.format(item.pokokPajak)} + Denda: ${currencyFormat.format(item.denda)}', style: const TextStyle(fontSize: 12)),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              currencyFormat.format(item.total),
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF1A227F)),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.red),
                              onPressed: () => _removeBill(index),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                
                const SizedBox(height: 24),

                // Summary & Actions
                Card(
                  color: const Color(0xFF1A227F),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('TOTAL TAGIHAN', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
                            Text(
                              currencyFormat.format(totalBayar),
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 24),
                            ),
                          ],
                        ),
                        const Divider(color: Colors.white24, height: 32),
                        Row(
                          children: [
                             Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _printPdf,
                                icon: const Icon(Icons.print),
                                label: const Text('Cetak Kwitansi (PDF)'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: const BorderSide(color: Colors.white),
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: _shareBills,
                                icon: const Icon(Icons.share, color: Color(0xFF1A227F)),
                                label: const Text('Bagikan Tagihan', style: TextStyle(color: Color(0xFF1A227F))),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ] else 
                Container(
                  height: 200,
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.notes, size: 64, color: Colors.grey[300]),
                      const SizedBox(height: 16),
                      Text('Belum ada NOP ditambahkan', style: TextStyle(color: Colors.grey[500])),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Tab 2 UI ---

  Widget _buildSearchTab(bool isMobile) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Cari berdasarkan Nama WP...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.send),
                            onPressed: _searchByName,
                          ),
                        ),
                        onSubmitted: (_) => _searchByName(),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              if (_hasSearched)
                if (_searchResults.isEmpty)
                  Column(
                    children: [
                      Icon(Icons.search_off, size: 64, color: Colors.grey[300]),
                      const SizedBox(height: 16),
                      Text('Wajib Pajak tidak ditemukan', style: TextStyle(color: Colors.grey[500])),
                    ],
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _searchResults.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final wp = _searchResults[index];
                      // Simple status logic: if isLunas true, "LUNAS", else "TERHUTANG"
                      // In real app, check against year logic. Assuming pbb_data has status.
                      final statusColor = wp.isLunas ? Colors.green : Colors.red;
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: statusColor.withOpacity(0.1),
                                child: Icon(
                                  wp.isLunas ? Icons.check : Icons.priority_high,
                                  color: statusColor,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(wp.namaWp, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                    const SizedBox(height: 4),
                                    Text('NOP: ${wp.noSppt}', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                                    Text(wp.desaWp, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    currencyFormat.format(wp.pokokPbb),
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: statusColor.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      wp.isLunas ? 'LUNAS' : 'TERHUTANG',
                                      style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isMobile) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 32,
        vertical: 16,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.shield, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'Sistem PBB',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
              ),
              Text(
                'Desa Merden',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
          const Spacer(),
          OutlinedButton.icon(
            onPressed: () => Navigator.pushNamed(context, '/login'),
            icon: const Icon(Icons.login, size: 18, color: Colors.white),
            label: Text(isMobile ? 'Login' : 'Login Admin', style: const TextStyle(color: Colors.white)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.white54),
              padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 20, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }
}
