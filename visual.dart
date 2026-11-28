import 'dart:math' as math;
import 'package:flutter/material.dart';

const tinta = Color(0xFF291D40);
const papel = Color(0xFFF9F6F1);
const uva = Color(0xFF503098);
const lima = Color(0xFFDEFA79);
const coral = Color(0xFFFF956D);
const lavanda = Color(0xFFECE5F7);
const secundario = Color(0xFF685D74);
const linha = Color(0xFFDED8E3);

ThemeData temaGiro() {
  final cores = ColorScheme.fromSeed(seedColor: uva).copyWith(
    primary: uva, onPrimary: Colors.white, surface: papel, onSurface: tinta,
  );
  final borda = OutlineInputBorder(borderRadius: BorderRadius.circular(14));
  return ThemeData(
    useMaterial3: true,
    colorScheme: cores,
    scaffoldBackgroundColor: papel,
    inputDecorationTheme: InputDecorationTheme(
      filled: true, fillColor: Colors.white,
      border: borda,
      enabledBorder: borda.copyWith(borderSide: const BorderSide(color: linha)),
      focusedBorder: borda.copyWith(borderSide: const BorderSide(color: uva, width: 2)),
    ),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
      backgroundColor: uva, foregroundColor: Colors.white,
      minimumSize: const Size(0, 50),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
    )),
  );
}

class Painel extends StatelessWidget {
  const Painel({super.key, required this.child, this.cor = Colors.white, this.padding = 18});
  final Widget child;
  final Color cor;
  final double padding;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: EdgeInsets.all(padding),
    decoration: BoxDecoration(
      color: cor, borderRadius: BorderRadius.circular(24),
      border: Border.all(color: cor == Colors.white ? linha : cor),
    ),
    child: child,
  );
}

class Pagina extends StatelessWidget {
  const Pagina({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          child: child,
        ),
      ),
    )),
  );
}

class Marca extends StatelessWidget {
  const Marca({super.key});
  @override
  Widget build(BuildContext context) => const Row(mainAxisSize: MainAxisSize.min, children: [
    SizedBox(width: 34, height: 34, child: CustomPaint(painter: SinalGiro())),
    SizedBox(width: 8),
    Text('Giro', style: TextStyle(fontSize: 27, letterSpacing: -1.5, fontWeight: FontWeight.w900, color: tinta)),
  ]);
}

// Formas vetoriais desenhadas pelo próprio app, inclusive sem conexão.
class SinalGiro extends CustomPainter {
  const SinalGiro();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 40, size.height / 40);
    final p = Paint()..isAntiAlias = true;
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, 40, 40), const Radius.circular(13)), p..color = uva);
    canvas.translate(20, 20);
    canvas.rotate(-.52);
    canvas.drawOval(const Rect.fromLTWH(-15, -7, 30, 14),
      p..color = lima..style = PaintingStyle.stroke..strokeWidth = 2.7);
    canvas.drawCircle(Offset.zero, 4.7, p..style = PaintingStyle.fill..color = coral);
  }
  @override
  bool shouldRepaint(SinalGiro oldDelegate) => false;
}

class Orbita extends CustomPainter {
  const Orbita();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.scale(size.width / 160, size.height / 128);
    canvas.translate(87, 64);
    canvas.rotate(-.4);
    final p = Paint()..isAntiAlias = true..style = PaintingStyle.stroke..strokeWidth = 1.4;
    for (final largura in [66.0, 104.0, 142.0, 180.0]) {
      canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: largura, height: largura * .56),
        p..color = const Color(0xFFAB96DB));
    }
    p.style = PaintingStyle.fill;
    canvas.drawCircle(const Offset(5, -2), 20, p..color = lima);
    canvas.drawCircle(const Offset(-49, 7), 7, p..color = coral);
    final estrela = Path();
    for (var i = 0; i < 8; i++) {
      final a = math.pi * i / 4;
      final raio = i.isEven ? 8.0 : 2.5;
      final x = 48 + math.cos(a) * raio;
      final y = -25 + math.sin(a) * raio;
      if (i == 0) { estrela.moveTo(x, y); } else { estrela.lineTo(x, y); }
    }
    canvas.drawPath(estrela..close(), p..color = Colors.white);
    canvas.restore();
  }
  @override
  bool shouldRepaint(Orbita oldDelegate) => false;
}

class Faixa extends StatelessWidget {
  const Faixa({super.key, required this.rotulo, required this.titulo});
  final String rotulo;
  final String titulo;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: ColoredBox(color: uva, child: LayoutBuilder(builder: (context, box) {
      final figura = math.min(160.0, box.maxWidth * .31);
      return Stack(alignment: Alignment.centerRight, children: [
        Positioned(right: 0, top: 0, bottom: 0, width: figura,
          child: const IgnorePointer(child: CustomPaint(painter: Orbita()))),
        Padding(
          padding: EdgeInsets.fromLTRB(20, 20, figura + 4, 20),
          child: SizedBox(width: double.infinity, child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(rotulo, style: const TextStyle(color: lima, fontSize: 13, fontWeight: FontWeight.w700)),
              const SizedBox(height: 5),
              Text(titulo, style: const TextStyle(color: Colors.white, fontSize: 31,
                fontWeight: FontWeight.w800, letterSpacing: -1.3, height: 1.04)),
            ],
          )),
        ),
      ]);
    })),
  );
}

const tituloSecao = TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: tinta, letterSpacing: -.45);

