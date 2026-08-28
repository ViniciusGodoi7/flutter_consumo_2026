class Consumo {
  String data;
  double quantidadeEmMl;
  double pesoAtualKg;

  Consumo({
    required this.data,
    required this.quantidadeEmMl,
    required this.pesoAtualKg,
  });

  double get metaDiaria {
    return 35 * pesoAtualKg;
  }

  double get porcentagemMeta {
    if (metaDiaria == 0) {
      return 0;
    }

    return (quantidadeEmMl / metaDiaria) * 100;
  }

  Map<String, dynamic> toMap() {
    return {
      'data': data,
      'quantidadeEmMl': quantidadeEmMl,
      'pesoAtualKg': pesoAtualKg,
    };
  }

  factory Consumo.fromMap(Map<String, dynamic> mapa) {
    return Consumo(
      data: mapa['data']?.toString() ?? '',
      quantidadeEmMl:
          (mapa['quantidadeEmMl'] as num?)?.toDouble() ?? 0,
      pesoAtualKg:
          (mapa['pesoAtualKg'] as num?)?.toDouble() ?? 0,
    );
  }
}