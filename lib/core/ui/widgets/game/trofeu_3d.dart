import 'dart:math';

import 'package:flutter/material.dart';
import 'package:gestor_fire/core/ui/app_colors.dart';

/// Troféu dourado com volume (desenhado em código, nítido em qualquer
/// tamanho): taça metálica com reflexos, alças em tubo, estrela-gema azul
/// lapidada e pedestal azul com friso neon.
///
/// [reflexo] (0 a 1) passa uma faixa de brilho pela peça e [cintilo] (0 a 1)
/// acende duas cintilações no metal; sem eles, o troféu fica parado.
class Trofeu3D extends StatelessWidget {
  const Trofeu3D({super.key, this.largura = 160, this.reflexo, this.cintilo});

  final double largura;
  final Animation<double>? reflexo;
  final Animation<double>? cintilo;

  /// Proporção altura / largura do desenho.
  static const proporcao = 1.12;

  @override
  Widget build(BuildContext context) {
    final tamanho = Size(largura, largura * proporcao);

    // Guardado em camada própria: flutuar e passar o reflexo não redesenham.
    Widget desenho = RepaintBoundary(
      child: CustomPaint(size: tamanho, painter: const _PintorTrofeu()),
    );

    final reflexo = this.reflexo;
    if (reflexo != null) desenho = _comReflexo(desenho, reflexo);

    final cintilo = this.cintilo;
    if (cintilo == null) return desenho;

    return CustomPaint(
      foregroundPainter: _PintorCintilo(cintilo),
      child: desenho,
    );
  }

  Widget _comReflexo(Widget desenho, Animation<double> reflexo) {
    return AnimatedBuilder(
      animation: reflexo,
      builder: (context, child) => ShaderMask(
        blendMode: BlendMode.srcATop,
        shaderCallback: (area) => LinearGradient(
          begin: const Alignment(-1, -0.7),
          end: const Alignment(1, 0.7),
          colors: [
            Colors.white.withValues(alpha: 0),
            Colors.white.withValues(alpha: 0.75),
            Colors.white.withValues(alpha: 0),
          ],
          stops: const [0.42, 0.5, 0.58],
          transform: _Deslocamento(-1.2 + 2.4 * reflexo.value),
        ).createShader(area),
        child: child,
      ),
      child: desenho,
    );
  }
}

/// Duas cintilações (estrelinhas de quatro pontas) que acendem e apagam
/// alternadas: uma na borda da taça e outra no bojo.
class _PintorCintilo extends CustomPainter {
  _PintorCintilo(this.animacao) : super(repaint: animacao);

  final Animation<double> animacao;

  @override
  void paint(Canvas canvas, Size size) {
    final escala = size.width / 100;
    final valor = Curves.easeIn.transform(animacao.value);

    _cintilo(canvas, Offset(27, 15) * escala, 9 * escala * valor);
    _cintilo(canvas, Offset(67, 46) * escala, 6 * escala * (1 - valor));
  }

  void _cintilo(Canvas canvas, Offset centro, double raio) {
    if (raio < 0.5) return;

    final pontas = Path()
      ..moveTo(centro.dx, centro.dy - raio)
      ..quadraticBezierTo(centro.dx, centro.dy, centro.dx + raio, centro.dy)
      ..quadraticBezierTo(centro.dx, centro.dy, centro.dx, centro.dy + raio)
      ..quadraticBezierTo(centro.dx, centro.dy, centro.dx - raio, centro.dy)
      ..quadraticBezierTo(centro.dx, centro.dy, centro.dx, centro.dy - raio)
      ..close();

    canvas
      ..drawCircle(
        centro,
        raio * 0.55,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.7)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, raio * 0.35),
      )
      ..drawPath(pontas, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_PintorCintilo antigo) => antigo.animacao != animacao;
}

/// Move o gradiente na horizontal, em frações da largura.
class _Deslocamento extends GradientTransform {
  const _Deslocamento(this.fracao);

  final double fracao;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(fracao * bounds.width, 0, 0);
}

/// Desenha num espaço de 100 x 112 e escala para o tamanho pedido.
class _PintorTrofeu extends CustomPainter {
  const _PintorTrofeu();

  // Ouro metálico "cilíndrico": bordas escuras, faixa de luz à esquerda.
  static const _ouro = LinearGradient(
    colors: [
      Color(0xFF7A4100),
      Color(0xFFCF8200),
      Color(0xFFFFCC4D),
      Color(0xFFFFF7CF),
      Color(0xFFFFC63A),
      Color(0xFFE39400),
      Color(0xFF8A4A00),
    ],
    stops: [0, 0.1, 0.26, 0.34, 0.52, 0.8, 1],
  );

  static const _ouroClaro = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFFF2B8), Color(0xFFF5B623), Color(0xFFB86E00)],
  );

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 100, size.height / 112);

    _alcas(canvas);
    _taca(canvas);
    _borda(canvas);
    _estrela(canvas);
    _haste(canvas);
    _pedestal(canvas);

    canvas.restore();
  }

  Paint _preenchimento(Gradient gradiente, Rect area) =>
      Paint()..shader = gradiente.createShader(area);

  void _alcas(Canvas canvas) {
    for (final lado in [-1.0, 1.0]) {
      double x(double valor) => 50 + lado * (50 - valor);

      final alca = Path()
        ..moveTo(x(27), 24)
        ..cubicTo(x(6), 20, x(5), 48, x(33), 52);

      // Tubo: contorno escuro, corpo dourado e um fio de luz por cima.
      canvas
        ..drawPath(
          alca,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = 8.5
            ..color = const Color(0xFF8A4A00),
        )
        ..drawPath(
          alca,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = 5.5
            ..shader = _ouroClaro.createShader(
              const Rect.fromLTRB(0, 18, 100, 54),
            ),
        )
        ..drawPath(
          alca.shift(Offset(-0.9 * lado, -1)),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = 1.4
            ..color = Colors.white.withValues(alpha: 0.7),
        );
    }
  }

  Path get _corpoTaca => Path()
    ..moveTo(25, 17)
    ..lineTo(75, 17)
    ..cubicTo(75, 46, 65, 61, 55, 65)
    ..lineTo(45, 65)
    ..cubicTo(35, 61, 25, 46, 25, 17)
    ..close();

  void _taca(Canvas canvas) {
    final corpo = _corpoTaca;
    const area = Rect.fromLTRB(25, 17, 75, 65);

    canvas
      ..drawPath(corpo, _preenchimento(_ouro, area))
      // Mais escuro embaixo: a luz vem de cima.
      ..drawPath(
        corpo,
        _preenchimento(
          LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withValues(alpha: 0),
              Colors.black.withValues(alpha: 0.28),
            ],
            stops: const [0.45, 1],
          ),
          area,
        ),
      );

    // Reflexos verticais (o que dá o ar de metal polido).
    final reflexoForte = Path()
      ..moveTo(33, 22)
      ..cubicTo(32, 34, 34, 46, 39, 54)
      ..cubicTo(37, 45, 36, 34, 37.5, 22)
      ..close();
    canvas.drawPath(
      reflexoForte,
      _preenchimento(
        LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.95),
            Colors.white.withValues(alpha: 0),
          ],
        ),
        const Rect.fromLTRB(32, 22, 40, 54),
      ),
    );

    final reflexoFraco = Path()
      ..moveTo(66.5, 23)
      ..cubicTo(67.5, 33, 66.5, 41, 63, 49)
      ..cubicTo(64.5, 40, 65, 32, 64.5, 23)
      ..close();
    canvas.drawPath(
      reflexoFraco,
      Paint()..color = Colors.white.withValues(alpha: 0.35),
    );
  }

  void _borda(Canvas canvas) {
    // Aro de cima (elipse) e a "boca" escura da taça: dá profundidade.
    canvas
      ..drawOval(
        Rect.fromCenter(center: const Offset(50, 17), width: 52, height: 10),
        _preenchimento(
          _ouroClaro,
          Rect.fromCenter(center: const Offset(50, 17), width: 52, height: 10),
        ),
      )
      ..drawOval(
        Rect.fromCenter(center: const Offset(50, 17.6), width: 44, height: 6.4),
        _preenchimento(
          const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF5A2F00), Color(0xFFB06A00)],
          ),
          Rect.fromCenter(
            center: const Offset(50, 17.6),
            width: 44,
            height: 6.4,
          ),
        ),
      )
      ..drawArc(
        Rect.fromCenter(center: const Offset(50, 17), width: 52, height: 10),
        0.15 * pi,
        0.7 * pi,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9
          ..color = Colors.white.withValues(alpha: 0.8),
      );
  }

  void _estrela(Canvas canvas) {
    const centro = Offset(50, 37);
    final pontos = [
      for (var i = 0; i < 10; i++)
        centro +
            Offset(cos(-pi / 2 + i * pi / 5), sin(-pi / 2 + i * pi / 5)) *
                (i.isEven ? 10.5 : 4.6),
    ];
    final estrela = Path()..addPolygon(pontos, true);

    canvas
      // Brilho neon em volta.
      ..drawPath(
        estrela,
        Paint()
          ..color = AppColors.ciano.withValues(alpha: 0.9)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      )
      ..drawPath(
        estrela,
        _preenchimento(
          const RadialGradient(
            center: Alignment(-0.3, -0.4),
            colors: [
              Colors.white,
              Color(0xFF9BF1FF),
              AppColors.ciano,
              AppColors.azul,
            ],
            stops: [0, 0.25, 0.6, 1],
          ),
          Rect.fromCircle(center: centro, radius: 10.5),
        ),
      );

    // Facetas: cada ponta tem duas faces, iluminadas conforme estejam
    // viradas para a luz (que vem do alto, à esquerda). É o que dá o ar de
    // pedra lapidada.
    const luz = Offset(-0.6, -0.8);
    for (var i = 0; i < 10; i++) {
      final a = pontos[i];
      final b = pontos[(i + 1) % 10];
      final (ponta, vale) = i.isEven ? (a, b) : (b, a);

      final crista = (ponta - centro) / (ponta - centro).distance;
      final lado = vale - centro;
      final normal =
          lado - crista * (lado.dx * crista.dx + lado.dy * crista.dy);
      final n = normal / normal.distance;
      final incidencia = n.dx * luz.dx + n.dy * luz.dy;

      final faceta = Path()..addPolygon([centro, a, b], true);
      canvas.drawPath(
        faceta,
        Paint()
          ..color = incidencia > 0
              ? Colors.white.withValues(alpha: 0.5 * incidencia)
              : AppColors.azulEscuro.withValues(alpha: 0.55 * -incidencia),
      );
    }

    canvas
      ..drawPath(
        estrela,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 0.9
          ..color = AppColors.azulEscuro,
      )
      ..drawCircle(
        centro + const Offset(-2.2, -3.4),
        1.3,
        Paint()..color = Colors.white.withValues(alpha: 0.95),
      );
  }

  void _haste(Canvas canvas) {
    final haste = Path()
      ..moveTo(44.5, 64)
      ..cubicTo(46.5, 70, 47, 74, 44, 81)
      ..lineTo(56, 81)
      ..cubicTo(53, 74, 53.5, 70, 55.5, 64)
      ..close();

    canvas
      ..drawPath(
        haste,
        _preenchimento(_ouro, const Rect.fromLTRB(44, 64, 56, 81)),
      )
      // Anel no meio da haste.
      ..drawOval(
        Rect.fromCenter(center: const Offset(50, 70), width: 14, height: 5),
        _preenchimento(
          _ouroClaro,
          Rect.fromCenter(center: const Offset(50, 70), width: 14, height: 5),
        ),
      )
      // Base da haste.
      ..drawOval(
        Rect.fromCenter(center: const Offset(50, 81.5), width: 24, height: 5.5),
        _preenchimento(
          _ouroClaro,
          Rect.fromCenter(
            center: const Offset(50, 81.5),
            width: 24,
            height: 5.5,
          ),
        ),
      );
  }

  void _pedestal(Canvas canvas) {
    // Degrau de cima.
    final degrau = Path()
      ..moveTo(34, 83)
      ..lineTo(66, 83)
      ..lineTo(70, 93)
      ..lineTo(30, 93)
      ..close();
    canvas
      ..drawPath(
        degrau,
        _preenchimento(
          const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF6E93FF), Color(0xFF2747C9)],
          ),
          const Rect.fromLTRB(30, 83, 70, 93),
        ),
      )
      ..drawLine(
        const Offset(34.5, 83.4),
        const Offset(65.5, 83.4),
        Paint()
          ..strokeWidth = 0.9
          ..color = const Color(0xFFD2E0FF),
      );

    // Bloco de baixo, com sombra nas laterais.
    final bloco = RRect.fromLTRBR(22, 93, 78, 110, const Radius.circular(3.5));
    const areaBloco = Rect.fromLTRB(22, 93, 78, 110);
    canvas
      ..drawRRect(
        bloco,
        _preenchimento(
          const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF2E5AF0), Color(0xFF102378)],
          ),
          areaBloco,
        ),
      )
      ..drawRRect(
        bloco,
        _preenchimento(
          LinearGradient(
            colors: [
              Colors.black.withValues(alpha: 0.35),
              Colors.black.withValues(alpha: 0),
              Colors.black.withValues(alpha: 0),
              Colors.black.withValues(alpha: 0.4),
            ],
            stops: const [0, 0.2, 0.75, 1],
          ),
          areaBloco,
        ),
      )
      // Contorno claro que some para baixo: destaca o bloco do fundo escuro.
      ..drawRRect(
        bloco.deflate(0.4),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFFA9C2FF),
              const Color(0xFFA9C2FF).withValues(alpha: 0),
            ],
          ).createShader(areaBloco),
      );

    // Friso neon no topo do bloco.
    final friso = Paint()
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round
      ..color = AppColors.ciano;
    canvas
      ..drawLine(
        const Offset(24, 93.8),
        const Offset(76, 93.8),
        Paint()
          ..strokeWidth = 2.6
          ..color = AppColors.ciano.withValues(alpha: 0.7)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      )
      ..drawLine(const Offset(24, 93.8), const Offset(76, 93.8), friso);

    // Plaqueta dourada.
    final plaqueta = RRect.fromLTRBR(
      37,
      98,
      63,
      105.5,
      const Radius.circular(1.8),
    );
    canvas
      ..drawRRect(
        plaqueta,
        _preenchimento(_ouroClaro, const Rect.fromLTRB(37, 98, 63, 105.5)),
      )
      ..drawRRect(
        plaqueta,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.6
          ..color = const Color(0xFF8A4A00),
      )
      ..drawLine(
        const Offset(38.5, 99),
        const Offset(61.5, 99),
        Paint()
          ..strokeWidth = 0.7
          ..color = Colors.white.withValues(alpha: 0.8),
      );
  }

  @override
  bool shouldRepaint(_PintorTrofeu antigo) => false;
}
