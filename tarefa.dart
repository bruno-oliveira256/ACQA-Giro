class Tarefa {
  const Tarefa({
    required this.id,
    required this.dia,
    required this.titulo,
    this.concluida = false,
  });

  final String id;
  final String dia;
  final String titulo;
  final bool concluida;

  Tarefa alternada() =>
      Tarefa(id: id, dia: dia, titulo: titulo, concluida: !concluida);

  Map<String, Object> toJson() => {
        'id': id, 'dia': dia, 'titulo': titulo, 'concluida': concluida,
      };

  factory Tarefa.fromJson(Map<String, dynamic> json) => Tarefa(
        id: json['id'] as String,
        dia: json['dia'] as String,
        titulo: json['titulo'] as String,
        concluida: json['concluida'] as bool,
      );
}

// A data civil identifica o dia mesmo em meses e anos diferentes.
String chaveDia(DateTime data) =>
    '${data.year.toString().padLeft(4, '0')}-'
    '${data.month.toString().padLeft(2, '0')}-'
    '${data.day.toString().padLeft(2, '0')}';

String _chaveAlfabetica(String texto) {
  const grupos = {
    'a': 'áàâãä', 'c': 'ç', 'e': 'éèêë', 'i': 'íìîï',
    'n': 'ñ', 'o': 'óòôõö', 'u': 'úùûü', 'y': 'ýÿ',
  };
  var chave = texto.toLowerCase().trim().replaceAll(RegExp(r'[\u0300-\u036f]'), '');
  for (final grupo in grupos.entries) {
    chave = chave.replaceAll(RegExp('[${grupo.value}]'), grupo.key);
  }
  return chave;
}

int compararTarefas(Tarefa a, Tarefa b) {
  if (a.concluida != b.concluida) return a.concluida ? 1 : -1;
  final ordem = _chaveAlfabetica(a.titulo).compareTo(_chaveAlfabetica(b.titulo));
  if (ordem != 0) return ordem;
  final desempate = a.titulo.compareTo(b.titulo);
  return desempate != 0 ? desempate : a.id.compareTo(b.id);
}

List<Tarefa> tarefasDoDia(Iterable<Tarefa> tarefas, DateTime data) {
  final dia = chaveDia(data);
  return tarefas.where((tarefa) => tarefa.dia == dia).toList()..sort(compararTarefas);
}

