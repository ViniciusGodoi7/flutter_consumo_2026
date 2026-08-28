import 'package:flutter/material.dart';

import '../models/consumo.dart';

class GraficoConsumo extends StatelessWidget {
  final List<Consumo> consumos;

  const GraficoConsumo({
    super.key,
    required this.consumos,
  });

  @override
  Widget build(BuildContext context) {
    if (consumos.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      height: 350,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          const Text(
            'Comparativo do consumo de água',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          Expanded(
            child: CustomPaint(
              painter: GraficoPainter(
                consumos: consumos,
                isDark: Theme.of(context).brightness ==
                    Brightness.dark,
              ),
              child: Container(),
            ),
          ),

          const SizedBox(height: 10),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _Legenda(
                cor: const Color(0xFF162660),
                texto: 'Consumo',
              ),
              const SizedBox(width: 20),
              _Legenda(
                cor: const Color(0xFFD0E6FD),
                texto: 'Meta diária',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Legenda extends StatelessWidget {
  final Color cor;
  final String texto;

  const _Legenda({
    required this.cor,
    required this.texto,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: cor,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 5),
        Text(texto),
      ],
    );
  }
}

class GraficoPainter extends CustomPainter {
  final List<Consumo> consumos;
  final bool isDark;

  GraficoPainter({
    required this.consumos,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paintConsumo = Paint()
      ..color = const Color(0xFF162660);

    final paintMeta = Paint()
      ..color = const Color(0xFFD0E6FD);

    final paintLinha = Paint()
      ..color = isDark ? Colors.white24 : Colors.black12
      ..strokeWidth = 1;

    final maxValor = consumos.fold<double>(
      0,
      (maior, consumo) {
        final maiorAtual = consumo.metaDiaria >
                consumo.quantidadeEmMl
            ? consumo.metaDiaria
            : consumo.quantidadeEmMl;

        return maiorAtual > maior ? maiorAtual : maior;
      },
    );

    if (maxValor <= 0) {
      return;
    }

    const espacoInferior = 35.0;
    final alturaGrafico = size.height - espacoInferior;

    final quantidade = consumos.length;

    final larguraGrupo =
        size.width / quantidade;

    for (int i = 0; i < quantidade; i++) {
      final consumo = consumos[i];

      final xCentro =
          (i * larguraGrupo) +
              (larguraGrupo / 2);

      final larguraBarra = larguraGrupo * 0.25;

      final alturaConsumo =
          (consumo.quantidadeEmMl / maxValor) *
              alturaGrafico;

      final alturaMeta =
          (consumo.metaDiaria / maxValor) *
              alturaGrafico;

      final yConsumo =
          alturaGrafico - alturaConsumo;

      final yMeta =
          alturaGrafico - alturaMeta;

      canvas.drawRect(
        Rect.fromLTWH(
          xCentro - larguraBarra - 2,
          yConsumo,
          larguraBarra,
          alturaConsumo,
        ),
        paintConsumo,
      );

      canvas.drawRect(
        Rect.fromLTWH(
          xCentro + 2,
          yMeta,
          larguraBarra,
          alturaMeta,
        ),
        paintMeta,
      );

      canvas.drawLine(
        Offset(
          i * larguraGrupo,
          alturaGrafico,
        ),
        Offset(
          (i + 1) * larguraGrupo,
          alturaGrafico,
        ),
        paintLinha,
      );

      final textoData = TextPainter(
        text: TextSpan(
          text: consumo.data,
          style: TextStyle(
            fontSize: 10,
            color: isDark
                ? Colors.white
                : Colors.black87,
          ),
        ),
        textDirection: TextDirection.ltr,
      );

      textoData.layout(
        maxWidth: larguraGrupo,
      );

      textoData.paint(
        canvas,
        Offset(
          xCentro - textoData.width / 2,
          alturaGrafico + 8,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant GraficoPainter oldDelegate) {
    return oldDelegate.consumos != consumos ||
        oldDelegate.isDark != isDark;
  }
}