import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/tarefa.dart';

class TarefaStorage {
  static const String _chaveTarefas = 'dia_em_foco_tarefas';

  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  Future<Map<String, List<Tarefa>>> carregarTarefas() async {
    final dadosSalvos = await _preferences.getString(_chaveTarefas);

    if (dadosSalvos == null || dadosSalvos.isEmpty) {
      return {};
    }

    try {
      final dadosDecodificados =
          jsonDecode(dadosSalvos) as Map<String, dynamic>;

      return dadosDecodificados.map((data, lista) {
        final tarefas = (lista as List<dynamic>).map((item) {
          return Tarefa.fromMap(Map<String, dynamic>.from(item as Map));
        }).toList();

        return MapEntry(data, tarefas);
      });
    } catch (_) {
      return {};
    }
  }

  Future<void> salvarTarefas(Map<String, List<Tarefa>> tarefasPorData) async {
    final dadosParaSalvar = tarefasPorData.map((data, tarefas) {
      return MapEntry(data, tarefas.map((tarefa) => tarefa.toMap()).toList());
    });

    await _preferences.setString(_chaveTarefas, jsonEncode(dadosParaSalvar));
  }
}
