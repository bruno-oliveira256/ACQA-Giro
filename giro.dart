import 'dart:convert';
import 'dart:io';

Future<void> flutter(List<String> argumentos) async {
  final processo = await Process.start('flutter', argumentos,
      mode: ProcessStartMode.inheritStdio, runInShell: Platform.isWindows);
  final codigo = await processo.exitCode;
  if (codigo != 0) throw StateError('O Flutter encerrou com o código $codigo.');
}

Future<void> preparar() async {
  const plataformas = ['android', 'windows', 'linux'];
  final faltantes = plataformas.where((p) => !Directory(p).existsSync()).toList();
  if (faltantes.isNotEmpty) {
    // Gera os projetos nativos compatíveis com o SDK instalado sem tocar nos fontes.
    final temporaria = await Directory.current.createTemp('.giro-');
    try {
      final modelo = Directory('${temporaria.path}/giro');
      await flutter(['create', '--empty', '--no-pub', '--project-name=giro',
        '--platforms=${faltantes.join(',')}', modelo.path]);
      for (final nome in faltantes) {
        await Directory('${modelo.path}/$nome').rename(Directory(nome).absolute.path);
      }
      final meta = File('${modelo.path}/.metadata');
      if (await meta.exists() && !await File('.metadata').exists()) {
        await meta.copy('.metadata');
      }
    } finally {
      if (await temporaria.exists()) await temporaria.delete(recursive: true);
    }
  }
  await flutter(['pub', 'get']);
}

Future<String> escolherDispositivo() async {
  final resultado = await Process.run('flutter', ['devices', '--machine'], runInShell: Platform.isWindows);
  if (resultado.exitCode != 0) throw StateError(resultado.stderr.toString());
  final lista = (jsonDecode(resultado.stdout as String) as List).cast<Map<String, dynamic>>();
  final opcoes = lista.where((d) {
    final plataforma = d['targetPlatform'] as String? ?? '';
    return d['isSupported'] != false && (plataforma.startsWith('android') ||
      plataforma.startsWith('windows') || plataforma.startsWith('linux'));
  }).toList();
  if (opcoes.isEmpty) {
    throw StateError('Inicie o emulador pelo Device Manager do Android Studio e tente de novo.');
  }
  if (opcoes.length == 1) return opcoes.single['id'] as String;
  stdout.writeln('Em qual dispositivo deseja executar o Giro?');
  for (var i = 0; i < opcoes.length; i++) {
    stdout.writeln('${i + 1}. ${opcoes[i]['name']} (${opcoes[i]['id']})');
  }
  stdout.write('Digite o número: ');
  final escolha = int.tryParse(stdin.readLineSync()?.trim() ?? '');
  if (escolha == null || escolha < 1 || escolha > opcoes.length) {
    throw StateError('Escolha um dos números exibidos.');
  }
  return opcoes[escolha - 1]['id'] as String;
}

Future<void> main(List<String> argumentos) async {
  final acao = argumentos.isEmpty ? 'abrir' : argumentos.first;
  if (argumentos.length > 1 || !{'abrir', 'prints', 'testar', 'preparar'}.contains(acao)) {
    stderr.writeln('Uso: dart tool/giro.dart [abrir|prints|testar|preparar]');
    exitCode = 2;
    return;
  }
  // Resolve o projeto pela localização deste arquivo, inclusive a partir de outro diretório.
  Directory.current = File.fromUri(Platform.script).parent.parent;
  try {
    await preparar();
    if (acao == 'preparar') return;
    if (acao == 'testar') {
      await flutter(['analyze']);
      await flutter(['test', 'test/agenda_test.dart']);
      return;
    }
    final aparelho = await escolherDispositivo();
    if (acao == 'abrir') {
      await flutter(['run', '-d', aparelho, '-t', 'lib/main.dart']);
    } else {
      await flutter(['drive', '-d', aparelho, '--driver=test_driver/capturas.dart',
        '--target=integration_test/capturas_test.dart']);
    }
  } on ProcessException catch (erro) {
    stderr.writeln('Confira se o Flutter está instalado e disponível no PATH. ${erro.message}');
    exitCode = 1;
  } catch (erro) {
    stderr.writeln(erro);
    exitCode = 1;
  }
}

