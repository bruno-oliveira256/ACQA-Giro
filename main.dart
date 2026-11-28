import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'acesso.dart';
import 'armazenamento.dart';
import 'calendario.dart';
import 'tarefa.dart';
import 'visual.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(GiroApp(armazenamento: Armazenamento()));
}

class GiroApp extends StatelessWidget {
  const GiroApp({super.key, required this.armazenamento});
  final Armazenamento armazenamento;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Giro • Agenda diária',
    debugShowCheckedModeBanner: false,
    theme: temaGiro(),
    locale: const Locale('pt', 'BR'),
    supportedLocales: const [Locale('pt', 'BR')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: _Inicio(armazenamento: armazenamento),
  );
}

class _Inicio extends StatefulWidget {
  const _Inicio({required this.armazenamento});
  final Armazenamento armazenamento;

  @override
  State<_Inicio> createState() => _InicioState();
}

class _InicioState extends State<_Inicio> {
  Perfil? _perfil;
  List<Tarefa> _tarefas = [];

  Future<void> _abrir(Perfil perfil) async {
    final lista = await widget.armazenamento.lerTarefas(perfil.email);
    if (!mounted) return;
    setState(() { _perfil = perfil; _tarefas = lista; });
  }

  Future<void> _salvar(List<Tarefa> novaLista) async {
    final perfil = _perfil!;
    await widget.armazenamento.salvarTarefas(perfil.email, novaLista);
    if (mounted && _perfil == perfil) setState(() => _tarefas = novaLista);
  }

  @override
  Widget build(BuildContext context) {
    final perfil = _perfil;
    if (perfil == null) return Acesso(armazenamento: widget.armazenamento, aoEntrar: _abrir);
    return Calendario(
      perfil: perfil, tarefas: _tarefas, aoSalvar: _salvar,
      aoSair: () => setState(() { _perfil = null; _tarefas = []; }),
    );
  }
}

