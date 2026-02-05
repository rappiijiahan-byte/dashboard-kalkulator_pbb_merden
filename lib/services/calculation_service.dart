import 'package:flutter/foundation.dart';
import '../models/pbb_model.dart';
import '../data/pbb_data.dart'; // Import data source

class YearConfiguration {
  final int year;
  double dendaOkt;
  double dendaNov;
  double dendaDes;
  
  YearConfiguration({
    required this.year,
    this.dendaOkt = 1.0, 
    this.dendaNov = 2.0, 
    this.dendaDes = 3.0
  });

  Map<String, double> toMap() => {
    'okt': dendaOkt,
    'nov': dendaNov,
    'des': dendaDes,
  };
}

class CalculationService extends ChangeNotifier {
  List<PbbCalculation> _calculations = [];
  
  // Storage for year configurations (Year -> Config)
  final Map<int, YearConfiguration> _yearConfigs = {};
  
  // Default config for new years
  final YearConfiguration _defaultConfig = YearConfiguration(year: 0);

  CalculationService() {
    // Initialize with current and prev year default
    final currentYear = DateTime.now().year;
    _yearConfigs[currentYear] = YearConfiguration(year: currentYear);
  }
  
  List<PbbCalculation> get calculations => _calculations;
  
  // Get config for specific year, or create default if not exists
  YearConfiguration getConfig(int year) {
    if (!_yearConfigs.containsKey(year)) {
      _yearConfigs[year] = YearConfiguration(year: year);
    }
    return _yearConfigs[year]!;
  }

  // Update configuration for a specific year
  void updateConfig(int year, {double? okt, double? nov, double? des}) {
    final config = getConfig(year);
    if (okt != null) config.dendaOkt = okt;
    if (nov != null) config.dendaNov = nov;
    if (des != null) config.dendaDes = des;
    notifyListeners();
  }

  double get totalPokok => _calculations.fold(0, (sum, item) => sum + item.wp.pokokPbb);
  double get totalDenda => _calculations.fold(0, (sum, item) => sum + item.denda);
  double get totalKeseluruhan => totalPokok + totalDenda;

  // --- Landing Page Logic ---

  // Find WP by NOP from mock data
  WajibPajak? findWpByNop(String nop) {
    // Normalize NOP (remove dashes/dots for comparison if needed) but for now direct match
    try {
      return mockWpData.firstWhere((wp) => wp.noSppt == nop);
    } catch (e) {
      return null;
    }
  }

  // Find WP by Name from mock data
  List<WajibPajak> findWpByName(String name) {
    if (name.isEmpty) return [];
    return mockWpData.where((wp) => wp.namaWp.toLowerCase().contains(name.toLowerCase())).toList();
  }

  // Calculate generic PBB for a specific WP object (used when adding to list)
  PbbCalculation calculateForWp(WajibPajak wp, int tahunPajak, int bulanBayar) {
    double persenDenda = _calculatePenaltyPercent(tahunPajak, bulanBayar);
    double nilaiDenda = wp.pokokPbb * persenDenda;
    
    return PbbCalculation(
      wp: wp,
      tahunPajak: tahunPajak,
      persenDenda: persenDenda,
      denda: nilaiDenda,
      total: wp.pokokPbb + nilaiDenda,
      calculationDate: DateTime.now(),
    );
  }

  // --- End Landing Page Logic ---

  // Method for Landing Page Calculator (Single manual input simulation - legacy support if needed)
  PbbCalculation calculatePBB({
    required String nop,
    required String namaWP,
    required double njop,
    required int tahunPajak,
    required int bulanBayar,
  }) {
    // 1. Calculate Pokok
    // Rumus PBB P2 (Banyumas/Default): 
    // Jika NJOP < 1 Milyar = 0.1% * NJOP (simplified example)
    // Adjust rate based on real logic if needed. 
    // Assuming simple calculation for demo: 0.1% of NJOP
    double rate = 0.001; 
    double pokok = njop * rate;
    
    // 2. Calculate Denda based on config
    double persenDenda = _calculatePenaltyPercent(tahunPajak, bulanBayar);
    double nilaiDenda = pokok * persenDenda;
    
    // 3. Create Result
    return PbbCalculation(
      wp: WajibPajak(
        noSppt: nop,
        namaWp: namaWP,
        pokokPbb: pokok,
        njopBumi: njop, // Assigning all to bumi for simplicity
      ),
      tahunPajak: tahunPajak,
      persenDenda: persenDenda,
      denda: nilaiDenda,
      total: pokok + nilaiDenda,
      calculationDate: DateTime.now(),
    );
  }

  // Helper to calculate penalty percent
  double _calculatePenaltyPercent(int tahunPajak, int bulanBayar) {
    // Get config for the tax year
    final config = getConfig(tahunPajak);
    
    // Logic: Denda applies if pagar (bayar) in Okt/Nov/Des of that year OR implies late payment?
    // Usually PBB falls due (jatuh tempo) around Sept 30.
    // So paying in Okt = denda 1, Nov = denda 2, etc.
    
    // If paying in current year > tax year, it's definitely late (max denda usually applies or calculated per month delay)
    // For simplicity, let's just match the month logic requested: 
    // "Denda Bulan Oktober", "Denda Bulan November", "Denda Bulan Desember"
    
    if (bulanBayar == 10) return config.dendaOkt / 100;
    if (bulanBayar == 11) return config.dendaNov / 100;
    if (bulanBayar == 12) return config.dendaDes / 100;
    
    return 0.0;
  }

  void addCalculation(WajibPajak wp) {
    // Legacy method for testing
    final year = DateTime.now().year;
    final month = DateTime.now().month;
    
    final dendaPersen = _calculatePenaltyPercent(year, month);
    final denda = wp.pokokPbb * dendaPersen;
    final total = wp.pokokPbb + denda;
    
    _calculations.add(PbbCalculation(
      wp: wp,
      tahunPajak: year,
      persenDenda: dendaPersen,
      denda: denda,
      total: total,
      calculationDate: DateTime.now(),
    ));
    
    notifyListeners();
  }

  void removeCalculation(int index) {
    _calculations.removeAt(index);
    notifyListeners();
  }

  void clearCalculations() {
    _calculations.clear();
    notifyListeners();
  }
}
