import 'package:flutter/material.dart';

import '../models/consumo.dart';
import '../services/gerenciar_arquivo.dart';
import 'grafico_consumo.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Consumo> consumos = [];

  @override
  void initState() {
    super.initState();
    carregarConsumos();
  }

  Future<void> carregarConsumos() async {
    final lista = await GerenciarArquivo.abrir();

    if (!mounted) {
      return;
    }

    setState(() {
      consumos = lista;
    });
  }

  Future<void> salvarConsumos() async {
    await GerenciarArquivo.salvar(consumos);
  }

  void adicionarConsumo() {
    mostrarFormulario();
  }

  void editarConsumo(int indice) {
    mostrarFormulario(
      consumo: consumos[indice],
      indice: indice,
    );
  }

  Future<void> excluirConsumo(int indice) async {
    setState(() {
      consumos.removeAt(indice);
    });

    await salvarConsumos();
  }

  double get totalConsumido {
    double total = 0;

    for (final consumo in consumos) {
      total += consumo.quantidadeEmMl;
    }

    return total;
  }

  double get pesoAtual {
    if (consumos.isEmpty) {
      return 0;
    }

    return consumos.last.pesoAtualKg;
  }

  double get metaDiaria {
    return pesoAtual * 35;
  }

  double get porcentagemMeta {
    if (metaDiaria == 0) {
      return 0;
    }

    return (totalConsumido / metaDiaria) * 100;
  }

  void mostrarFormulario({
    Consumo? consumo,
    int? indice,
  }) {
    final dataController = TextEditingController(
      text: consumo?.data ?? '',
    );

    final quantidadeController =
        TextEditingController(
      text: consumo?.quantidadeEmMl
              .toString() ??
          '',
    );

    final pesoController =
        TextEditingController(
      text: consumo?.pesoAtualKg
              .toString() ??
          '',
    );

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            consumo == null
                ? 'Novo consumo'
                : 'Editar consumo',
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: dataController,
                  decoration:
                      const InputDecoration(
                    labelText: 'Data',
                    hintText: 'Ex: 19/08/2026',
                    border:
                        OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 12),

                TextField(
                  controller:
                      quantidadeController,
                  keyboardType:
                      const TextInputType
                          .numberWithOptions(
                    decimal: true,
                  ),
                  decoration:
                      const InputDecoration(
                    labelText:
                        'Quantidade (ml)',
                    border:
                        OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 12),

                TextField(
                  controller: pesoController,
                  keyboardType:
                      const TextInputType
                          .numberWithOptions(
                    decimal: true,
                  ),
                  decoration:
                      const InputDecoration(
                    labelText:
                        'Peso atual (kg)',
                    border:
                        OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child:
                  const Text('Cancelar'),
            ),

            ElevatedButton(
              onPressed: () async {
                final data =
                    dataController.text.trim();

                final quantidade =
                    double.tryParse(
                  quantidadeController
                      .text
                      .replaceAll(',', '.'),
                );

                final peso =
                    double.tryParse(
                  pesoController.text
                      .replaceAll(',', '.'),
                );

                if (data.isEmpty ||
                    quantidade == null ||
                    peso == null ||
                    quantidade <= 0 ||
                    peso <= 0) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Preencha todos os campos corretamente.',
                      ),
                    ),
                  );

                  return;
                }

                final novoConsumo =
                    Consumo(
                  data: data,
                  quantidadeEmMl:
                      quantidade,
                  pesoAtualKg: peso,
                );

                setState(() {
                  if (indice == null) {
                    consumos.add(
                      novoConsumo,
                    );
                  } else {
                    consumos[indice] =
                        novoConsumo;
                  }
                });

                await salvarConsumos();

                if (dialogContext.mounted) {
                  Navigator.pop(
                    dialogContext,
                  );
                }
              },
              child: Text(
                consumo == null
                    ? 'Adicionar'
                    : 'Salvar',
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor:
            const Color(0xFF162660),
        foregroundColor: Colors.white,
        title: const Text(
          'Consumo de Água',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            iconSize: 32,
            onPressed: adicionarConsumo,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),

            _buildResumo(),

            const SizedBox(height: 20),

            if (consumos.isEmpty)
              const Padding(
                padding: EdgeInsets.all(30),
                child: Text(
                  'Nenhum consumo cadastrado.',
                  style: TextStyle(
                    fontSize: 16,
                  ),
                ),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics:
                    const NeverScrollableScrollPhysics(),
                padding:
                    const EdgeInsets.all(16),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1,
                ),
                itemCount: consumos.length,
                itemBuilder:
                    (context, index) {
                  return _buildCard(
                    consumos[index],
                    index,
                  );
                },
              ),

            if (consumos.isNotEmpty) ...[
              const SizedBox(height: 10),

              const Text(
                'Comparativo do consumo',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight:
                      FontWeight.bold,
                  color:
                      Color(0xFF162660),
                ),
              ),

              GraficoConsumo(
                consumos: consumos,
              ),
            ],

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildResumo() {
    final porcentagem =
        porcentagemMeta > 100
            ? 100.0
            : porcentagemMeta;

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
      ),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFD0E6FD),
        borderRadius:
            BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Text(
            'Consumo total',
            style: TextStyle(
              fontSize: 18,
              color: Color(0xFF162660),
            ),
          ),

          const SizedBox(height: 8),

          Text(
            '${totalConsumido.toStringAsFixed(0)} ml',
            style: const TextStyle(
              fontSize: 32,
              fontWeight:
                  FontWeight.bold,
              color: Color(0xFF162660),
            ),
          ),

          const SizedBox(height: 5),

          Text(
            'Meta: ${metaDiaria.toStringAsFixed(0)} ml',
            style: const TextStyle(
              fontSize: 15,
              color: Color(0xFF162660),
            ),
          ),

          const SizedBox(height: 15),

          LinearProgressIndicator(
            value: porcentagem / 100,
            minHeight: 10,
            backgroundColor:
                Colors.white,
            valueColor:
                const AlwaysStoppedAnimation<
                    Color>(
              Color(0xFF162660),
            ),
          ),

          const SizedBox(height: 8),

          Text(
            '${porcentagem.toStringAsFixed(1)}% da meta diária',
            style: const TextStyle(
              fontWeight:
                  FontWeight.bold,
              color: Color(0xFF162660),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(
    Consumo consumo,
    int index,
  ) {
    return GestureDetector(
      onTap: () {
        editarConsumo(index);
      },
      child: Container(
        padding:
            const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color:
              const Color(0xFFF1E4D1),
          borderRadius:
              BorderRadius.circular(18),
          border: Border.all(
            color:
                const Color(0xFFD0E6FD),
            width: 2,
          ),
        ),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment:
                  MainAxisAlignment
                      .spaceBetween,
              children: [
                const Icon(
                  Icons.water_drop,
                  color:
                      Color(0xFF162660),
                  size: 28,
                ),

                IconButton(
                  icon: const Icon(
                    Icons.delete,
                    color:
                        Color(0xFF162660),
                  ),
                  onPressed: () {
                    excluirConsumo(
                      index,
                    );
                  },
                  padding:
                      EdgeInsets.zero,
                  constraints:
                      const BoxConstraints(),
                ),
              ],
            ),

            const Spacer(),

            Text(
              consumo.data,
              style: const TextStyle(
                fontSize: 14,
                color:
                    Color(0xFF162660),
              ),
            ),

            const SizedBox(height: 5),

            Text(
              '${consumo.quantidadeEmMl.toStringAsFixed(0)} ml',
              style: const TextStyle(
                fontSize: 21,
                fontWeight:
                    FontWeight.bold,
                color:
                    Color(0xFF162660),
              ),
            ),

            const SizedBox(height: 5),

            Text(
              '${consumo.porcentagemMeta.toStringAsFixed(1)}% da meta',
              style: const TextStyle(
                fontSize: 13,
                color:
                    Color(0xFF162660),
              ),
            ),
          ],
        ),
      ),
    );
  }
}