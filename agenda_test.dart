import 'package:flutter_test/flutter_test.dart';
import 'package:giro/tarefa.dart';

void main() {
  final dia = DateTime(2026, 11, 24);
  final chave = chaveDia(dia);
  Tarefa item(String titulo, {bool feita = false}) =>
      Tarefa(id: titulo, dia: chave, titulo: titulo, concluida: feita);

  test('cria pendente, preserva os campos em JSON e permite reabrir', () {
    final nova = Tarefa(id: 'x', dia: chave, titulo: 'Organizar o caderno');
    expect(nova.concluida, isFalse);
    final reaberta = Tarefa.fromJson(nova.alternada().toJson()).alternada();
    expect(reaberta.toJson(), nova.toJson());
  });

  test('filtra por dia e ordena os dois grupos, ignorando caixa e acentos', () {
    final entrada = [
      item('Zelar pelas plantas', feita: true), item('Comprar pão'),
      item('álgebra'), item('Anotar dúvidas', feita: true),
      item('acertar horário'), item('C\u0327a', feita: true),
      const Tarefa(id: 'outro', dia: '2025-11-24', titulo: 'Ano anterior'),
      const Tarefa(id: 'ontem', dia: '2026-11-23', titulo: 'Ontem'),
    ];
    final saida = tarefasDoDia(entrada, dia);
    expect(saida.map((t) => t.titulo), [
      'acertar horário', 'álgebra', 'Comprar pão',
      'Anotar dúvidas', 'C\u0327a', 'Zelar pelas plantas',
    ]);
    expect(entrada.first.titulo, 'Zelar pelas plantas');
    expect(tarefasDoDia(entrada, DateTime(2026, 10, 24)), isEmpty);
  });

  test('mantém títulos iguais como itens independentes', () {
    final a = Tarefa(id: '1', dia: chave, titulo: 'Estudar');
    final b = Tarefa(id: '2', dia: chave, titulo: 'Estudar');
    expect(tarefasDoDia([b, a.alternada()], dia).map((t) => t.id), ['2', '1']);
  });

  test('a chave representa a data civil inclusive em ano bissexto', () {
    expect(chaveDia(DateTime(2028, 2, 29, 23, 59)), '2028-02-29');
    expect(chaveDia(DateTime(2027, 1, 1)), '2027-01-01');
  });
}

