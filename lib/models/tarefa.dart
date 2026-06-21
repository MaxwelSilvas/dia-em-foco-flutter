class Tarefa {
  final String id;
  final String titulo;
  bool concluida;

  Tarefa({required this.id, required this.titulo, this.concluida = false});

  Map<String, dynamic> toMap() {
    return {'id': id, 'titulo': titulo, 'concluida': concluida};
  }

  factory Tarefa.fromMap(Map<String, dynamic> map) {
    return Tarefa(
      id: map['id']?.toString() ?? '',
      titulo: map['titulo']?.toString() ?? '',
      concluida: map['concluida'] == true,
    );
  }
}
