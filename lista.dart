import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'armazenamento.dart';
import 'tarefa.dart';
import 'visual.dart';

class ListaDiaria extends StatefulWidget {
  const ListaDiaria({super.key, required this.dia, required this.iniciais, required this.aoSalvar});
  final DateTime dia;
  final List<Tarefa> iniciais;
  final Future<void> Function(List<Tarefa>) aoSalvar;

  @override
  State<ListaDiaria> createState() => _ListaDiariaState();
}

class _ListaDiariaState extends State<ListaDiaria> {
  late List<Tarefa> _tarefas = widget.iniciais;
  bool _gravando = false;
  String? _falha;

  Future<void> _aplicar(List<Tarefa> novaLista) async {
    if (_gravando) return;
    setState(() { _gravando = true; _falha = null; });
    try {
      await widget.aoSalvar(novaLista);
      if (mounted) setState(() => _tarefas = novaLista);
    } catch (_) {
      if (mounted) setState(() => _falha = 'A alteração não foi salva. Tente novamente.');
    } finally {
      if (mounted) setState(() => _gravando = false);
    }
  }

  Future<void> _adicionar() async {
    final titulo = await showDialog<String>(
      context: context, builder: (_) => const _DialogoTarefa(),
    );
    if (!mounted || titulo == null) return;
    await _aplicar([..._tarefas, Tarefa(id: novoId(), dia: chaveDia(widget.dia), titulo: titulo)]);
  }

  Future<void> _remover(Tarefa tarefa) async {
    final confirmado = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Remover tarefa?'),
      content: Text('“${tarefa.titulo}” será removida deste dia.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Remover')),
      ],
    ));
    if (!mounted || confirmado != true) return;
    await _aplicar(_tarefas.where((t) => t.id != tarefa.id).toList());
  }

  void _alternar(Tarefa tarefa) => _aplicar([
    for (final t in _tarefas) t.id == tarefa.id ? t.alternada() : t,
  ]);

  @override
  Widget build(BuildContext context) {
    final dia = tarefasDoDia(_tarefas, widget.dia);
    final pendentes = dia.where((t) => !t.concluida).toList();
    final concluidas = dia.where((t) => t.concluida).toList();
    final semana = DateFormat.EEEE('pt_BR').format(widget.dia);
    final data = DateFormat("d 'de' MMMM", 'pt_BR').format(widget.dia);
    return PopScope(canPop: !_gravando, child: Pagina(child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          IconButton(key: const Key('voltar-calendario'), tooltip: 'Voltar ao calendário',
            onPressed: _gravando ? null : () => Navigator.pop(context), icon: const Icon(Icons.arrow_back)),
          const SizedBox(width: 6),
          const Text('Calendário', style: TextStyle(fontWeight: FontWeight.w700, color: secundario)),
          const Spacer(), const Marca(),
        ]),
        const SizedBox(height: 12),
        Faixa(rotulo: '$semana • ${widget.dia.year}', titulo: data),
        const SizedBox(height: 12),
        Painel(cor: lavanda, padding: 14, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            const Icon(Icons.donut_large, size: 18, color: uva), const SizedBox(width: 8),
            const Expanded(child: Text('Progresso do dia', style: TextStyle(fontWeight: FontWeight.w700, color: tinta))),
            Text('${concluidas.length} / ${dia.length}', style: const TextStyle(fontWeight: FontWeight.w800, color: uva)),
          ]),
          const SizedBox(height: 10),
          LinearProgressIndicator(value: dia.isEmpty ? 0 : concluidas.length / dia.length,
            minHeight: 6, borderRadius: BorderRadius.circular(4), color: uva,
            backgroundColor: Colors.white, semanticsLabel: 'Proporção de tarefas concluídas'),
        ])),
        const SizedBox(height: 14),
        FilledButton.icon(key: const Key('nova-tarefa'), onPressed: _gravando ? null : _adicionar,
          icon: const Icon(Icons.add), label: const Text('Adicionar tarefa')),
        if (_falha != null) ...[
          const SizedBox(height: 8),
          Semantics(liveRegion: true, child: Text(_falha!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
        ],
        if (dia.isEmpty) ...[
          const SizedBox(height: 18),
          const Painel(child: Column(children: [
            Icon(Icons.event_note_outlined, color: uva, size: 34), SizedBox(height: 8),
            Text('Seu dia está livre', style: tituloSecao),
            SizedBox(height: 4), Text('Adicione a primeira tarefa desta data.', textAlign: TextAlign.center),
          ])),
        ],
        for (final grupo in [pendentes, concluidas])
          if (grupo.isNotEmpty) ...[
            const SizedBox(height: 18),
            Row(children: [
              DecoratedBox(decoration: BoxDecoration(color: grupo.first.concluida ? lima : coral,
                shape: BoxShape.circle), child: const SizedBox.square(dimension: 12)),
              const SizedBox(width: 8),
              Text(grupo.first.concluida ? 'Concluídas' : 'Pendentes', style: tituloSecao),
              const SizedBox(width: 8),
              Text('${grupo.length}', style: const TextStyle(color: secundario)),
            ]),
            const SizedBox(height: 6),
            Material(color: Colors.white, shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(17), side: const BorderSide(color: linha)),
              clipBehavior: Clip.antiAlias,
              child: Column(children: [
                for (final t in grupo) ...[
                  if (t != grupo.first) const Divider(height: 1, indent: 14, endIndent: 14, color: linha),
                  _LinhaTarefa(tarefa: t, aoAlternar: _gravando ? null : () => _alternar(t),
                    aoRemover: _gravando ? null : () => _remover(t)),
                ],
              ]),
            ),
          ],
      ],
    )));
  }
}

class _LinhaTarefa extends StatelessWidget {
  const _LinhaTarefa({required this.tarefa, required this.aoAlternar, required this.aoRemover});
  final Tarefa tarefa;
  final VoidCallback? aoAlternar, aoRemover;

  @override
  Widget build(BuildContext context) => Row(children: [
    Expanded(child: Semantics(
      checked: tarefa.concluida, label: tarefa.titulo, button: true,
      child: InkWell(onTap: aoAlternar, child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: ExcludeSemantics(child: Row(children: [
          Icon(tarefa.concluida ? Icons.check_circle : Icons.radio_button_unchecked,
            color: tarefa.concluida ? uva : secundario),
          const SizedBox(width: 10),
          Expanded(child: Text(tarefa.titulo, style: TextStyle(fontSize: 16,
            color: tarefa.concluida ? secundario : tinta,
            decoration: tarefa.concluida ? TextDecoration.lineThrough : null))),
        ])),
      )),
    )),
    IconButton(tooltip: 'Remover ${tarefa.titulo}', onPressed: aoRemover,
      icon: const Icon(Icons.delete_outline, size: 20, color: secundario)),
    const SizedBox(width: 4),
  ]);
}

class _DialogoTarefa extends StatefulWidget {
  const _DialogoTarefa();
  @override
  State<_DialogoTarefa> createState() => _DialogoTarefaState();
}

class _DialogoTarefaState extends State<_DialogoTarefa> {
  final _campo = TextEditingController();
  final _form = GlobalKey<FormState>();

  @override
  void dispose() { _campo.dispose(); super.dispose(); }

  void _confirmar() {
    if (_form.currentState!.validate()) Navigator.pop(context, _campo.text.trim());
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: const Text('Nova tarefa'),
    content: Form(key: _form, child: TextFormField(
      key: const Key('titulo-tarefa'), controller: _campo, autofocus: true,
      maxLength: 100, textCapitalization: TextCapitalization.sentences,
      decoration: const InputDecoration(labelText: 'Título da tarefa', hintText: 'Ex.: Revisar o projeto'),
      onFieldSubmitted: (_) => _confirmar(),
      validator: (v) => (v ?? '').trim().isEmpty ? 'Escreva o título da tarefa.' : null,
    )),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
      FilledButton(key: const Key('salvar-tarefa'), onPressed: _confirmar, child: const Text('Adicionar')),
    ],
  );
}

