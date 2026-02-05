import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/pbb_data.dart';
import '../models/pbb_model.dart';

class CekTagihanPage extends StatefulWidget {
  const CekTagihanPage({super.key});

  @override
  State<CekTagihanPage> createState() => _CekTagihanPageState();
}

class _CekTagihanPageState extends State<CekTagihanPage> {
  final _noBlokController = TextEditingController();
  final _noSpptController = TextEditingController();
  WajibPajak? _searchResult;
  bool _hasSearched = false;
  final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  void _search() {
    setState(() {
      _hasSearched = true;
      try {
        _searchResult = mockWpData.firstWhere(
          (element) => element.noBlok == _noBlokController.text && element.noSppt == _noSpptController.text,
        );
      } catch (e) {
        _searchResult = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Cek Tagihan PBB', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              children: [
                _buildSearchForm(),
                const SizedBox(height: 24),
                if (_hasSearched) _buildResultDisplay(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchForm() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const Icon(Icons.search_rounded, size: 48, color: Color(0xFF1A237E)),
            const SizedBox(height: 16),
            const Text(
              'Masukkan Detail SPPT',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 8),
            const Text(
              'Silakan masukkan Nomor Blok dan Nomor SPPT untuk cek status pembayaran.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _noBlokController,
              decoration: const InputDecoration(
                labelText: 'No Blok',
                prefixIcon: Icon(Icons.grid_view_rounded, size: 20),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _noSpptController,
              decoration: const InputDecoration(
                labelText: 'No SPPT',
                prefixIcon: Icon(Icons.pin_outlined, size: 20),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _search,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1A237E),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('CEK STATUS TAGIHAN'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultDisplay() {
    if (_searchResult == null) {
      return const Column(
        children: [
          Icon(Icons.error_outline, size: 48, color: Colors.amber),
          SizedBox(height: 12),
          Text('Data Tidak Ditemukan', style: TextStyle(fontWeight: FontWeight.bold)),
          Text('Pastikan No Blok dan No SPPT sudah benar.', style: TextStyle(color: Colors.grey, fontSize: 13)),
        ],
      );
    }

    return Card(
      elevation: 4,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _searchResult!.isLunas ? Colors.green.shade600 : Colors.red.shade600,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _searchResult!.isLunas ? Icons.check_circle : Icons.warning_rounded,
                  color: Colors.white,
                ),
                const SizedBox(width: 8),
                Text(
                  _searchResult!.isLunas ? 'STATUS: LUNAS' : 'STATUS: TERHUTANG',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoRow('Nama WP', _searchResult!.namaWp),
                _buildInfoRow('No Blok / SPPT', '${_searchResult!.noBlok} / ${_searchResult!.noSppt}'),
                _buildInfoRow('Alamat', '${_searchResult!.desaWp}, ${_searchResult!.kotaWp}'),
                const Divider(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Besar Tagihan', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text(
                      currencyFormat.format(_searchResult!.pokokPbb),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                        color: _searchResult!.isLunas ? Colors.green : Colors.red,
                      ),
                    ),
                  ],
                ),
                if (!_searchResult!.isLunas) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.amber.shade200),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.amber, size: 18),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Segera lakukan pembayaran sebelum jatuh tempo untuk menghindari denda.',
                            style: TextStyle(fontSize: 11, color: Colors.brown),
                          ),
                        ),
                      ],
                    ),
                  )
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        ],
      ),
    );
  }
}
