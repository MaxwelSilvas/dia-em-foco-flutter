import 'package:flutter/material.dart';

import '../models/tarefa.dart';
import '../services/tarefa_storage.dart';
import 'tarefas_page.dart';

class CalendarioPage extends StatefulWidget {
  final String emailUsuario;

  const CalendarioPage({super.key, required this.emailUsuario});

  @override
  State<CalendarioPage> createState() => _CalendarioPageState();
}

class _CalendarioPageState extends State<CalendarioPage> {
  DateTime _dataSelecionada = DateTime.now();
  final TarefaStorage _storage = TarefaStorage();

  Map<String, List<Tarefa>> _tarefasPorData = {};
  bool _carregandoTarefas = true;

  @override
  void initState() {
    super.initState();
    _carregarTarefas();
  }

  Future<void> _carregarTarefas() async {
    final tarefasSalvas = await _storage.carregarTarefas();

    if (!mounted) {
      return;
    }

    setState(() {
      _tarefasPorData = tarefasSalvas;
      _carregandoTarefas = false;
    });
  }

  Future<void> _salvarTarefas() async {
    await _storage.salvarTarefas(_tarefasPorData);
  }

  String _criarChaveData(DateTime data) {
    final mes = data.month.toString().padLeft(2, '0');
    final dia = data.day.toString().padLeft(2, '0');

    return '${data.year}-$mes-$dia';
  }

  String _obterDiaDaSemana(DateTime data) {
    const diasDaSemana = [
      'Segunda-feira',
      'Terça-feira',
      'Quarta-feira',
      'Quinta-feira',
      'Sexta-feira',
      'Sábado',
      'Domingo',
    ];

    return diasDaSemana[data.weekday - 1];
  }

  String _obterNomeMes(DateTime data) {
    const meses = [
      'Janeiro',
      'Fevereiro',
      'Março',
      'Abril',
      'Maio',
      'Junho',
      'Julho',
      'Agosto',
      'Setembro',
      'Outubro',
      'Novembro',
      'Dezembro',
    ];

    return meses[data.month - 1];
  }

  void _abrirTarefas() {
    final chaveData = _criarChaveData(_dataSelecionada);

    final tarefasDaData = _tarefasPorData.putIfAbsent(
      chaveData,
      () => <Tarefa>[],
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TarefasPage(
          dataSelecionada: _dataSelecionada,
          tarefas: tarefasDaData,
          onTarefasAlteradas: _salvarTarefas,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nomeUsuario = widget.emailUsuario.split('@').first;

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF24105C), Color(0xFF6B20CF), Color(0xFFFF4DB8)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 18, 14, 18),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [Color(0xFFFFD166), Color(0xFFFF7A59)],
                        ),
                      ),
                      child: const Icon(
                        Icons.calendar_month_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Minha agenda',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'Olá, $nomeUsuario!',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFFE7DDFD),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Sair',
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: const Icon(
                        Icons.logout_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF8F5FF),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(36),
                      topRight: Radius.circular(36),
                    ),
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 26, 20, 30),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Escolha o seu dia',
                          style: TextStyle(
                            color: Color(0xFF281254),
                            fontSize: 25,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Selecione uma data para visualizar ou adicionar tarefas.',
                          style: TextStyle(
                            color: Color(0xFF756C86),
                            fontSize: 15,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 22),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x18000000),
                                blurRadius: 24,
                                offset: Offset(0, 10),
                              ),
                            ],
                          ),
                          child: CalendarDatePicker(
                            initialDate: _dataSelecionada,
                            currentDate: DateTime.now(),
                            firstDate: DateTime(2024),
                            lastDate: DateTime(2035, 12, 31),
                            onDateChanged: (novaData) {
                              setState(() {
                                _dataSelecionada = novaData;
                              });
                            },
                          ),
                        ),
                        const SizedBox(height: 22),
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF6C3BFF), Color(0xFFB83BFF)],
                            ),
                            borderRadius: BorderRadius.circular(24),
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
                                  Icons.event_available_rounded,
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
                                      _obterDiaDaSemana(_dataSelecionada),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${_dataSelecionada.day} de '
                                      '${_obterNomeMes(_dataSelecionada)} de '
                                      '${_dataSelecionada.year}',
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
                        const SizedBox(height: 22),
                        SizedBox(
                          height: 58,
                          child: FilledButton.icon(
                            onPressed: _carregandoTarefas
                                ? null
                                : _abrirTarefas,
                            icon: const Icon(Icons.checklist_rounded),
                            label: const Text(
                              'Ver tarefas do dia',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF32106F),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(19),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
