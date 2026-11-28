import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'tarefa.dart';

class Perfil {
  const Perfil(this.nome, this.email);
  final String nome;
  final String email;
}

class AvisoConta implements Exception {
  const AvisoConta(this.mensagem);
  final String mensagem;
}

String _aleatorio(int quantidade) {
  final random = Random.secure();
  return base64UrlEncode(List.generate(quantidade, (_) => random.nextInt(256)));
}

String novoId() => _aleatorio(16);

Future<String> _derivarSenha(Map<String, String> dados) async {
  final algoritmo = Pbkdf2(macAlgorithm: Hmac.sha256(), iterations: 120000, bits: 256);
  final chave = await algoritmo.deriveKeyFromPassword(
    password: dados['senha']!,
    nonce: base64Url.decode(dados['sal']!),
  );
  return base64Encode(await chave.extractBytes());
}

class Armazenamento {
  Armazenamento({this.prefixo = 'giro.v1'});

  final String prefixo;
  final _prefs = SharedPreferencesAsync();

  String _chave(String tipo, String email) =>
      '$prefixo.$tipo.${base64UrlEncode(utf8.encode(email.trim().toLowerCase()))}';

  Future<Perfil> cadastrar(String nome, String email, String senha) async {
    email = email.trim().toLowerCase();
    final chave = _chave('perfil', email);
    if (await _prefs.getString(chave) != null) {
      throw const AvisoConta('Já existe uma conta com esse e-mail neste dispositivo.');
    }
    final sal = _aleatorio(16);
    final hash = await compute(_derivarSenha, {'senha': senha, 'sal': sal});
    await _prefs.setString(chave, jsonEncode({'nome': nome.trim(), 'sal': sal, 'hash': hash}));
    return Perfil(nome.trim(), email);
  }

  Future<Perfil> entrar(String email, String senha) async {
    email = email.trim().toLowerCase();
    const erro = AvisoConta('Confira o e-mail e a senha e tente novamente.');
    final texto = await _prefs.getString(_chave('perfil', email));
    if (texto == null) throw erro;
    final dados = jsonDecode(texto) as Map<String, dynamic>;
    final verificador = await compute(_derivarSenha, {'senha': senha, 'sal': dados['sal'] as String});
    if (verificador != dados['hash']) throw erro;
    return Perfil(dados['nome'] as String, email);
  }

  Future<List<Tarefa>> lerTarefas(String email) async {
    final texto = await _prefs.getString(_chave('tarefas', email));
    if (texto == null) return [];
    final lista = jsonDecode(texto) as List<dynamic>;
    return lista.map((item) => Tarefa.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<void> salvarTarefas(String email, List<Tarefa> tarefas) =>
      _prefs.setString(_chave('tarefas', email), jsonEncode(tarefas.map((t) => t.toJson()).toList()));

}

