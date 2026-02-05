class WajibPajak {
  final String noBlok;
  final String noSppt;
  final String namaWp;
  final String rtWp;
  final String rwWp;
  final String desaWp;
  final String kotaWp;
  final double luasBumi;
  final double luasBng;
  final double njopBumi;
  final double njopBng;
  final double pokokPbb;
  final bool isLunas;

  WajibPajak({
    this.noBlok = '',
    required this.noSppt,
    required this.namaWp,
    this.rtWp = '',
    this.rwWp = '',
    this.desaWp = '',
    this.kotaWp = '',
    this.luasBumi = 0,
    this.luasBng = 0,
    this.njopBumi = 0,
    this.njopBng = 0,
    required this.pokokPbb,
    this.isLunas = false,
  });

  double get totalNjop => njopBumi + njopBng;
}

class PbbCalculation {
  final WajibPajak wp;
  final int tahunPajak;
  final double persenDenda;
  final double denda;
  final double total;
  final DateTime calculationDate;

  PbbCalculation({
    required this.wp,
    required this.tahunPajak,
    required this.persenDenda,
    required this.denda,
    required this.total,
    required this.calculationDate,
  });

  // Getters helper for UI
  String get nop => wp.noSppt;
  String get namaWP => wp.namaWp;
  double get pokokPajak => wp.pokokPbb;
  double get totalBayar => total;
}
