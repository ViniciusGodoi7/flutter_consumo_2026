import 'dart:convert';
import 'dart:html' as html;
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';

import '../models/consumo.dart';

class GraficoConsumo extends StatefulWidget {
  final List<Consumo> consumos;

  const GraficoConsumo({
    super.key,
    required this.consumos,
  });

  @override
  State<GraficoConsumo> createState() =>
      _GraficoConsumoState();
}

class _GraficoConsumoState
    extends State<GraficoConsumo> {
  late String _viewId;

  @override
  void initState() {
    super.initState();

    _viewId =
        'grafico-consumo-${identityHashCode(this)}';

    ui_web.platformViewRegistry
        .registerViewFactory(
      _viewId,
      (int viewId) {
        final iframe = html.IFrameElement()
          ..style.border = 'none'
          ..style.width = '100%'
          ..style.height = '100%'
          ..style.pointerEvents = 'none'
          ..srcdoc = _gerarHtml();

        return iframe;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.consumos.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      height: 400,

      margin: const EdgeInsets.all(16),

      child: HtmlElementView(
        viewType: _viewId,
      ),
    );
  }

  String _gerarHtml() {
    final labels = widget.consumos.map((consumo) {
      return consumo.data;
    }).toList();

    final quantidades =
        widget.consumos.map((consumo) {
      return consumo.quantidadeEmMl;
    }).toList();

    final metas =
        widget.consumos.map((consumo) {
      return consumo.metaDiaria;
    }).toList();

    final labelsJson = jsonEncode(labels);

    final quantidadesJson =
        jsonEncode(quantidades);

    final metasJson =
        jsonEncode(metas);

    return '''
<!DOCTYPE html>

<html lang="pt-BR">

<head>

<meta charset="UTF-8">

<meta
  name="viewport"
  content="width=device-width, initial-scale=1.0"
>

<script
  src="https://cdn.jsdelivr.net/npm/chart.js">
</script>

<style>

html,
body {
  margin: 0;
  padding: 0;
  width: 100%;
  height: 100%;
  overflow: hidden;
  font-family: Arial, sans-serif;
}

.container {
  width: 100%;
  height: 100%;
  padding: 10px;
  box-sizing: border-box;
}

canvas {
  width: 100% !important;
  height: 100% !important;
}

</style>

</head>

<body>

<div class="container">

<canvas id="grafico"></canvas>

</div>

<script>

const labels = $labelsJson;

const quantidades = $quantidadesJson;

const metas = $metasJson;

const ctx = document
  .getElementById('grafico')
  .getContext('2d');

new Chart(ctx, {

  type: 'bar',

  data: {

    labels: labels,

    datasets: [

      {
        label: 'Consumo (ml)',
        data: quantidades,
        backgroundColor: '#162660',
        borderWidth: 1
      },

      {
        label: 'Meta diária (ml)',
        data: metas,
        backgroundColor: '#D0E6FD',
        borderWidth: 1
      }

    ]

  },

  options: {

    responsive: true,

    maintainAspectRatio: false,

    plugins: {

      title: {
        display: true,
        text: 'Comparativo do consumo de água'
      },

      legend: {
        display: true
      }

    },

    scales: {

      y: {
        beginAtZero: true
      }

    }

  }

});

</script>

</body>

</html>
''';
  }
}