import 'dart:convert';
import 'dart:io';
import 'package:integration_test/integration_test_driver.dart';

Future<void> main() => integrationDriver(responseDataCallback: (dados) async {
  final imagens = dados?['imagens'] as Map<String, dynamic>?;
  const nomes = ['01-login', '02-calendario', '03-lista'];
  if (imagens == null || !nomes.every(imagens.containsKey)) {
    throw StateError('O aplicativo não devolveu as três capturas.');
  }
  final pasta = await Directory('prints').create(recursive: true);
  for (final nome in nomes) {
    final bytes = base64Decode(imagens[nome] as String);
    final arquivo = File('${pasta.path}/$nome.png');
    await arquivo.writeAsBytes(bytes, flush: true);
    stdout.writeln('Captura salva em ${arquivo.absolute.path}');
  }
});

