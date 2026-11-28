import 'package:flutter/material.dart';
import 'armazenamento.dart';
import 'visual.dart';

class Acesso extends StatefulWidget {
  const Acesso({super.key, required this.armazenamento, required this.aoEntrar});
  final Armazenamento armazenamento;
  final Future<void> Function(Perfil perfil) aoEntrar;

  @override
  State<Acesso> createState() => _AcessoState();
}

class _AcessoState extends State<Acesso> {
  final _form = GlobalKey<FormState>();
  final _nome = TextEditingController();
  final _email = TextEditingController();
  final _senha = TextEditingController();
  bool _cadastro = false;
  bool _ocultar = true;
  bool _ocupado = false;
  String? _aviso;

  @override
  void dispose() {
    _nome.dispose();
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  void _modo(bool cadastro) {
    if (_ocupado || _cadastro == cadastro) return;
    _form.currentState?.reset();
    _senha.clear();
    setState(() { _cadastro = cadastro; _ocultar = true; _aviso = null; });
  }

  Future<void> _enviar() async {
    if (_ocupado || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() { _ocupado = true; _aviso = null; });
    try {
      final perfil = _cadastro
          ? await widget.armazenamento.cadastrar(_nome.text, _email.text, _senha.text)
          : await widget.armazenamento.entrar(_email.text, _senha.text);
      if (mounted) await widget.aoEntrar(perfil);
    } on AvisoConta catch (erro) {
      if (mounted) setState(() => _aviso = erro.mensagem);
    } catch (_) {
      if (mounted) setState(() => _aviso = 'Não foi possível acessar seus dados locais. Tente novamente.');
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  @override
  Widget build(BuildContext context) => Pagina(child: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Marca(), Text('Agenda diária', style: TextStyle(color: secundario, fontWeight: FontWeight.w600)),
      ]),
      const SizedBox(height: 18),
      Faixa(rotulo: 'Agenda pessoal', titulo: _cadastro ? 'Crie sua conta' : 'Entre na sua agenda'),
      const SizedBox(height: 16),
      Painel(child: Form(key: _form, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: false, label: Text('Login')),
            ButtonSegment(value: true, label: Text('Cadastro')),
          ],
          selected: {_cadastro},
          onSelectionChanged: _ocupado ? null : (valor) => _modo(valor.first),
        ),
        const SizedBox(height: 20),
        if (_cadastro) ...[
          TextFormField(key: const Key('nome'), controller: _nome, enabled: !_ocupado,
            textCapitalization: TextCapitalization.words, textInputAction: TextInputAction.next,
            maxLength: 60,
            decoration: const InputDecoration(labelText: 'Nome', counterText: '', prefixIcon: Icon(Icons.person_outline)),
            validator: (v) => (v ?? '').trim().isEmpty ? 'Digite seu nome.' : null),
          const SizedBox(height: 12),
        ],
        TextFormField(key: const Key('email'), controller: _email, enabled: !_ocupado,
          keyboardType: TextInputType.emailAddress, autocorrect: false, textInputAction: TextInputAction.next,
          decoration: const InputDecoration(labelText: 'E-mail', prefixIcon: Icon(Icons.alternate_email)),
          validator: (v) => RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch((v ?? '').trim())
            ? null : 'Digite um e-mail válido.'),
        const SizedBox(height: 12),
        TextFormField(key: const Key('senha'), controller: _senha, enabled: !_ocupado,
          obscureText: _ocultar, autocorrect: false, enableSuggestions: false,
          onFieldSubmitted: (_) => _enviar(),
          decoration: InputDecoration(labelText: 'Senha', prefixIcon: const Icon(Icons.lock_outline),
            helperText: _cadastro ? 'Use pelo menos 8 caracteres.' : null,
            suffixIcon: IconButton(
              tooltip: _ocultar ? 'Mostrar senha' : 'Ocultar senha',
              icon: Icon(_ocultar ? Icons.visibility_outlined : Icons.visibility_off_outlined),
              onPressed: () => setState(() => _ocultar = !_ocultar),
            )),
          validator: (v) {
            if ((v ?? '').isEmpty) return 'Digite sua senha.';
            if (_cadastro && v!.length < 8) return 'Use pelo menos 8 caracteres.';
            return null;
          }),
        if (_aviso != null) ...[
          const SizedBox(height: 10),
          Semantics(liveRegion: true, child: Text(_aviso!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
        ],
        const SizedBox(height: 18),
        FilledButton.icon(key: const Key('enviar-conta'), onPressed: _ocupado ? null : _enviar,
          icon: const Icon(Icons.arrow_forward_rounded),
          label: Text(_ocupado ? 'Aguarde…' : (_cadastro ? 'Criar conta' : 'Entrar'))),
      ]))),
      const SizedBox(height: 14),
      const Text('Sua conta e suas tarefas ficam salvas neste dispositivo.', textAlign: TextAlign.center,
        style: TextStyle(fontSize: 13, color: secundario)),
    ],
  ));
}

