import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/consumo.dart';

abstract class GerenciarArquivo {
  static Future<String> get _caminhoLocal async {
    final diretorio = await getApplicationDocumentsDirectory();
    return diretorio.path;
  }

  static Future<File> get _arquivoLocal async {
    final caminho = await _caminhoLocal;
    return File('$caminho/consumo_agua.json');
  }

  static Future<void> salvar(List<Consumo> consumos) async {
    final arquivo = await _arquivoLocal;

    final lista = consumos.map((consumo) {
      return consumo.toMap();
    }).toList();

    final texto = jsonEncode(lista);

    await arquivo.writeAsString(texto);
  }

  static Future<List<Consumo>> abrir() async {
    try {
      final arquivo = await _arquivoLocal;

      if (!await arquivo.exists()) {
        return [];
      }

      final texto = await arquivo.readAsString();

      if (texto.isEmpty) {
        return [];
      }

      final lista = jsonDecode(texto);

      if (lista is! List) {
        return [];
      }

      return lista.map<Consumo>((item) {
        return Consumo.fromMap(
          Map<String, dynamic>.from(item),
        );
      }).toList();
    } catch (e) {
      return [];
    }
  }
}