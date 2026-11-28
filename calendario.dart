import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'armazenamento.dart';
import 'lista.dart';
import 'tarefa.dart';
import 'visual.dart';

String inicialMaiuscula(String texto) => texto.isEmpty ? texto : texto[0].toUpperCase() + texto.substring(1);

class Calendario extends StatefulWidget {
  const Calendario({super.key, required this.perfil, required this.tarefas, required this.aoSalvar, required this.aoSair});
  final Perfil perfil;
  final List<Tarefa> tarefas;
  final Future<void> Function(List<Tarefa>) aoSalvar;
  final VoidCallback aoSair;

  @override
  State<Calendario> createState() => _CalendarioState();
}

class _CalendarioState extends State<Calendario> {
  DateTime _dia = DateUtils.dateOnly(DateTime.now());

  void _mudarMes(int salto) {
    final inicio = DateTime(_dia.year, _dia.month + salto);
    final ultimo = DateUtils.getDaysInMonth(inicio.year, inicio.month);
    setState(() => _dia = DateTime(inicio.year, inicio.month, math.min(_dia.day, ultimo)));
  }

  void _abrirDia() {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ListaDiaria(
      dia: _dia, iniciais: widget.tarefas, aoSalvar: widget.aoSalvar,
    )));
  }

  @override
  Widget build(BuildContext context) {
    final mes = inicialMaiuscula(DateFormat.MMMM('pt_BR').format(_dia));
    final primeiro = DateTime(_dia.year, _dia.month, 1);
    final inicio = primeiro.weekday % 7; // Coluna zero é domingo.
    final totalDias = DateUtils.getDaysInMonth(_dia.year, _dia.month);
    final linhas = (inicio + totalDias + 6) ~/ 7;
    final hoje = DateUtils.dateOnly(DateTime.now());
    final ocupados = widget.tarefas.map((t) => t.dia).toSet();
    final lista = tarefasDoDia(widget.tarefas, _dia);
    final pendentes = lista.where((t) => !t.concluida).length;
    final nome = widget.perfil.nome.split(RegExp(r'\s+')).first;

    return Pagina(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        const Marca(), const Spacer(),
        Flexible(child: Text(nome, maxLines: 1, overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: secundario, fontWeight: FontWeight.w700))),
        IconButton(tooltip: 'Sair da conta', onPressed: widget.aoSair, icon: const Icon(Icons.logout_rounded)),
      ]),
      const SizedBox(height: 12),
      Faixa(rotulo: 'Calendário • ${_dia.year}', titulo: mes),
      const SizedBox(height: 12),
      Painel(padding: 12, child: Column(children: [
        Row(children: [
          IconButton(tooltip: 'Mês anterior', onPressed: _dia.year == 1 && _dia.month == 1 ? null : () => _mudarMes(-1),
            icon: const Icon(Icons.chevron_left)),
          Expanded(child: Center(child: TextButton.icon(onPressed: () => setState(() => _dia = hoje),
            icon: const Icon(Icons.today_outlined, size: 17), label: const Text('Hoje')))),
          IconButton(tooltip: 'Próximo mês', onPressed: _dia.year == 9999 && _dia.month == 12 ? null : () => _mudarMes(1),
            icon: const Icon(Icons.chevron_right)),
        ]),
        Row(children: [
          for (final s in const ['dom', 'seg', 'ter', 'qua', 'qui', 'sex', 'sáb'])
            Expanded(child: Center(child: Text(s, style: const TextStyle(color: secundario, fontSize: 12, fontWeight: FontWeight.w700)))),
        ]),
        const SizedBox(height: 6),
        for (var semana = 0; semana < linhas; semana++)
          Row(children: [
            for (var coluna = 0; coluna < 7; coluna++)
              Expanded(child: Builder(builder: (_) {
                final numero = 1 + semana * 7 + coluna - inicio;
                if (numero < 1 || numero > totalDias) return const SizedBox.shrink();
                final data = DateTime(_dia.year, _dia.month, numero);
                final temTarefa = ocupados.contains(chaveDia(data));
                return _CelulaDia(data: data, selecionado: numero == _dia.day,
                  hoje: data == hoje, temTarefa: temTarefa, aoTocar: () => setState(() => _dia = data));
              })),
          ]),
        const SizedBox(height: 7),
        const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.circle, color: uva, size: 7), SizedBox(width: 5),
          Text('Dia com tarefas', style: TextStyle(color: secundario, fontSize: 12)),
        ]),
      ])),
      const SizedBox(height: 12),
      Painel(cor: lima, padding: 16, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(inicialMaiuscula(DateFormat("EEEE, d 'de' MMMM", 'pt_BR').format(_dia)), style: tituloSecao),
        const SizedBox(height: 3),
        Text(lista.isEmpty ? 'Nenhuma tarefa para este dia.' :
          '$pendentes pendente${pendentes == 1 ? '' : 's'} de ${lista.length} no total.',
          style: const TextStyle(color: tinta)),
        const SizedBox(height: 12),
        FilledButton.icon(key: const Key('abrir-dia'), onPressed: _abrirDia,
          icon: const Icon(Icons.arrow_forward), label: const Text('Ver tarefas do dia')),
      ])),
    ]));
  }
}

class _CelulaDia extends StatelessWidget {
  const _CelulaDia({required this.data, required this.selecionado, required this.hoje,
    required this.temTarefa, required this.aoTocar});
  final DateTime data;
  final bool selecionado, hoje, temTarefa;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final rotulo = MaterialLocalizations.of(context).formatFullDate(data);
    final raio = BorderRadius.circular(12);
    return Semantics(
      label: '$rotulo${hoje ? ', hoje' : ''}${temTarefa ? ', com tarefas' : ''}',
      selected: selecionado, button: true,
      child: Padding(padding: const EdgeInsets.all(1), child: Material(
        color: selecionado ? uva : Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: raio, side: BorderSide(color: hoje ? uva : Colors.transparent)),
        child: InkWell(borderRadius: raio, onTap: aoTocar, child: SizedBox(height: 40, child: Stack(
          alignment: Alignment.center, children: [
            ExcludeSemantics(child: Text('${data.day}', style: TextStyle(fontWeight: FontWeight.w700,
              color: selecionado ? Colors.white : tinta))),
            if (temTarefa) Positioned(bottom: 3, child: Icon(Icons.circle, size: 5, color: selecionado ? lima : uva)),
          ],
        ))),
      )),
    );
  }
}

