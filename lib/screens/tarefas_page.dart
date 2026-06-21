import 'package:flutter/material.dart';

import '../models/tarefa.dart';

class TarefasPage extends StatefulWidget {
  final DateTime dataSelecionada;
  final List<Tarefa> tarefas;
  final Future<void> Function() onTarefasAlteradas;

  const TarefasPage({
    super.key,
    required this.dataSelecionada,
    required this.tarefas,
    required this.onTarefasAlteradas,
  });

  @override
  State<TarefasPage> createState() => _TarefasPageState();
}

class _TarefasPageState extends State<TarefasPage> {
  String _formatarData(DateTime data) {
    final dia = data.day.toString().padLeft(2, '0');
    final mes = data.month.toString().padLeft(2, '0');

    return '$dia/$mes/${data.year}';
  }

  List<Tarefa> get _tarefasOrdenadas {
    final tarefasOrdenadas = [...widget.tarefas];

    tarefasOrdenadas.sort((tarefaA, tarefaB) {
      if (tarefaA.concluida != tarefaB.concluida) {
        return tarefaA.concluida ? 1 : -1;
      }

      return tarefaA.titulo.toLowerCase().compareTo(
        tarefaB.titulo.toLowerCase(),
      );
    });

    return tarefasOrdenadas;
  }

  int get _quantidadePendentes {
    return widget.tarefas.where((tarefa) => !tarefa.concluida).length;
  }

  Future<void> _adicionarTarefa() async {
    String tituloDigitado = '';
    final titulo = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.add_task_rounded, color: Color(0xFF6C3BFF)),
              SizedBox(width: 10),
              Text('Nova tarefa'),
            ],
          ),
          content: TextField(
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Descrição da tarefa',
              hintText: 'Ex.: Estudar Flutter',
              prefixIcon: Icon(Icons.edit_note_rounded),
            ),
            onChanged: (valor) {
              tituloDigitado = valor;
            },
            onSubmitted: (valor) {
              final texto = valor.trim();
              if (texto.isNotEmpty) {
                Navigator.of(dialogContext).pop(texto);
              }
            },
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                final texto = tituloDigitado.trim();
                if (texto.isEmpty) {
                  return;
                }
                Navigator.of(dialogContext).pop(texto);
              },
              child: const Text('Adicionar'),
            ),
          ],
        );
      },
    );
    if (!mounted || titulo == null || titulo.trim().isEmpty) {
      return;
    }
    setState(() {
      widget.tarefas.add(
        Tarefa(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          titulo: titulo.trim(),
        ),
      );
    });

    await widget.onTarefasAlteradas();

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Tarefa adicionada com sucesso!'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _alterarStatus(Tarefa tarefa, bool? concluida) async {
    setState(() {
      tarefa.concluida = concluida ?? false;
    });

    await widget.onTarefasAlteradas();
  }

  Future<void> _removerTarefa(Tarefa tarefa) async {
    setState(() {
      widget.tarefas.remove(tarefa);
    });

    await widget.onTarefasAlteradas();

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${tarefa.titulo}" foi removida.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tarefas = _tarefasOrdenadas;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        foregroundColor: Colors.white,
        title: const Text(
          'Tarefas do dia',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF351080), Color(0xFF8A2BE2), Color(0xFFFF4DB8)],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _adicionarTarefa,
        backgroundColor: const Color(0xFF32106F),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Nova tarefa',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(18, 20, 18, 12),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF6C3BFF), Color(0xFFB83BFF)],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x22000000),
                  blurRadius: 20,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(
                    Icons.today_rounded,
                    color: Colors.white,
                    size: 31,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _formatarData(widget.dataSelecionada),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$_quantidadePendentes tarefa(s) pendente(s)',
                        style: const TextStyle(
                          color: Color(0xFFEDE4FF),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: tarefas.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(30),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 100,
                            height: 100,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFFEDE5FF),
                            ),
                            child: const Icon(
                              Icons.task_alt_rounded,
                              color: Color(0xFF6C3BFF),
                              size: 52,
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'Nenhuma tarefa cadastrada',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFF281254),
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Toque em "Nova tarefa" para começar a organizar o seu dia.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFF756C86),
                              fontSize: 15,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 100),
                    itemCount: tarefas.length,
                    itemBuilder: (context, index) {
                      final tarefa = tarefas[index];

                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: tarefa.concluida
                              ? const Color(0xFFE9F8EF)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(21),
                          border: Border.all(
                            color: tarefa.concluida
                                ? const Color(0xFF74C69D)
                                : const Color(0xFFE8E0F4),
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x12000000),
                              blurRadius: 14,
                              offset: Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          leading: Checkbox(
                            value: tarefa.concluida,
                            activeColor: const Color(0xFF40916C),
                            onChanged: (valor) async {
                              _alterarStatus(tarefa, valor);
                            },
                          ),
                          title: Text(
                            tarefa.titulo,
                            style: TextStyle(
                              color: tarefa.concluida
                                  ? const Color(0xFF587065)
                                  : const Color(0xFF281254),
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              decoration: tarefa.concluida
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                            ),
                          ),
                          subtitle: Text(
                            tarefa.concluida
                                ? 'Tarefa concluída'
                                : 'Tarefa pendente',
                            style: TextStyle(
                              color: tarefa.concluida
                                  ? const Color(0xFF40916C)
                                  : const Color(0xFFFF7A59),
                            ),
                          ),
                          trailing: IconButton(
                            tooltip: 'Excluir tarefa',
                            onPressed: () async {
                              _removerTarefa(tarefa);
                            },
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: Color(0xFFE05263),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
