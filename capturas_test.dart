import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:giro/armazenamento.dart';
import 'package:giro/main.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
  testWidgets('cadastro, calendário, ordenação, persistência, remoção e três capturas', (tester) async {
    const email = 'agenda@example.test';
    const senha = 'Giro-demo-24';
    const prefixo = 'giro.captura';
    final dados = Armazenamento(prefixo: prefixo);
    final prefs = SharedPreferencesAsync();
    Future<void> limparCenario() async {
      final chaves = await prefs.getKeys();
      for (final chave in chaves.where((c) => c.startsWith('$prefixo.'))) {
        await prefs.remove(chave);
      }
    }
    await limparCenario();
    addTearDown(limparCenario);
    final tela = GlobalKey();
    final imagens = <String, String>{};

    Finder id(String nome) => find.byKey(Key(nome));
    Future<void> esperar(Finder alvo) async {
      final limite = DateTime.now().add(const Duration(minutes: 3));
      while (alvo.evaluate().isEmpty && DateTime.now().isBefore(limite)) {
        await tester.pump(const Duration(milliseconds: 120));
      }
      expect(alvo, findsOneWidget);
      await tester.pumpAndSettle();
    }

    Future<void> tocar(Finder alvo) async {
      await tester.ensureVisible(alvo);
      await tester.tap(alvo);
      await tester.pumpAndSettle();
    }

    Future<void> registrar(String nome) async {
      await tester.pumpAndSettle();
      final limite = tela.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final imagem = await limite.toImage(pixelRatio: math.min(2.0, tester.view.devicePixelRatio));
      try {
        final bytes = (await imagem.toByteData(format: ui.ImageByteFormat.png))!;
        imagens[nome] = base64Encode(bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes));
      } finally {
        imagem.dispose();
      }
    }

    Future<void> adicionar(String titulo) async {
      await tocar(id('nova-tarefa'));
      await tester.enterText(id('titulo-tarefa'), titulo);
      await tocar(id('salvar-tarefa'));
      await esperar(find.text(titulo));
    }

    await tester.pumpWidget(RepaintBoundary(key: tela, child: GiroApp(armazenamento: dados)));
    await esperar(find.text('Entrar'));
    await registrar('01-login');
    await tocar(find.text('Cadastro'));
    await tester.enterText(id('nome'), 'Alex');
    await tester.enterText(id('email'), email);
    await tester.enterText(id('senha'), senha);
    await tocar(id('enviar-conta'));
    await esperar(id('abrir-dia'));
    await tocar(id('abrir-dia'));

    for (final titulo in ['Revisar o projeto', 'Ler o capítulo', 'Álgebra linear', 'Anotar ideias']) {
      await adicionar(titulo);
    }
    await tocar(find.text('Ler o capítulo'));
    await esperar(find.text('Concluídas'));
    await tocar(find.text('Anotar ideias'));
    await esperar(find.text('2 / 4'));

    final lista = await dados.lerTarefas(email);
    expect(lista.where((t) => t.concluida).length, 2);
    expect(lista.length, 4);
    final titulos = ['Álgebra linear', 'Revisar o projeto', 'Anotar ideias', 'Ler o capítulo'];
    final alturas = titulos.map((t) => tester.getTopLeft(find.text(t)).dy).toList();
    expect(alturas, orderedEquals([...alturas]..sort()));

    await tester.ensureVisible(id('voltar-calendario'));
    await registrar('03-lista');
    await tocar(id('voltar-calendario'));
    await esperar(id('abrir-dia'));
    expect(find.text('2 pendentes de 4 no total.'), findsOneWidget);
    await tester.ensureVisible(find.byTooltip('Sair da conta'));
    await registrar('02-calendario');

    await tocar(find.byTooltip('Sair da conta'));
    await tester.enterText(id('email'), email);
    await tester.enterText(id('senha'), senha);
    await tocar(id('enviar-conta'));
    await esperar(id('abrir-dia'));
    await tocar(id('abrir-dia'));
    expect(find.text('Anotar ideias'), findsOneWidget);
    await tocar(find.byTooltip('Remover Revisar o projeto'));
    await tocar(find.widgetWithText(FilledButton, 'Remover'));
    await esperar(find.text('2 / 3'));
    expect(find.text('Revisar o projeto'), findsNothing);
    expect((await dados.lerTarefas(email)).length, 3);
    binding.reportData = {'imagens': imagens};
  });
}

