import 'dart:math';

import 'package:flutter/material.dart';
import 'package:gestor_fire/core/ui/app_colors.dart';

/// Chuva de confete das comemorações: uma explosão no meio da tela e dois
/// canhões nos cantos de baixo, com gravidade, resistência do ar e papel
/// virando no ar.

/// Solta a chuva de confete por cima de tudo (no [Overlay] raiz). Ela
/// continua caindo mesmo que a tela de onde saiu feche, não bloqueia o toque
/// e some sozinha no fim.
void soltarConfete(BuildContext context) {
  if (MediaQuery.disableAnimationsOf(context)) return;

  final overlay = Overlay.of(context, rootOverlay: true);
  late final OverlayEntry entrada;
  entrada = OverlayEntry(
    builder: (context) => _ConfeteSolto(aoTerminar: () => entrada.remove()),
  );
  overlay.insert(entrada);
}

class _ConfeteSolto extends StatefulWidget {
  const _ConfeteSolto({required this.aoTerminar});

  final VoidCallback aoTerminar;

  @override
  State<_ConfeteSolto> createState() => _ConfeteSoltoState();
}

class _ConfeteSoltoState extends State<_ConfeteSolto>
    with SingleTickerProviderStateMixin {
  late final AnimationController _queda = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: (PintorConfete.duracao * 1000).round()),
  );
  late final List<Confete> _confetes = gerarConfetes(Random());

  @override
  void initState() {
    super.initState();
    _queda.forward().whenComplete(widget.aoTerminar);
  }

  @override
  void dispose() {
    _queda.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: RepaintBoundary(
          child: CustomPaint(
            painter: PintorConfete(confetes: _confetes, animacao: _queda),
          ),
        ),
      ),
    );
  }
}

class Confete {
  const Confete({
    required this.origem,
    required this.velocidade,
    required this.cor,
    required this.tamanho,
    required this.giro,
    required this.fase,
    required this.atraso,
    required this.redondo,
  });

  /// Ponto de saída, em fração da tela (0 a 1).
  final Offset origem;

  /// Velocidade inicial, em pixels lógicos por segundo.
  final Offset velocidade;
  final Color cor;
  final Size tamanho;

  /// Rotação, em radianos por segundo.
  final double giro;
  final double fase;

  /// Segundos até sair.
  final double atraso;
  final bool redondo;
}

/// Explosão no centro (atrás do troféu) e dois canhões nos cantos de baixo.
List<Confete> gerarConfetes(Random sorte) {
  const cores = [
    AppColors.azul,
    AppColors.ciano,
    AppColors.verde,
    AppColors.ouro,
    AppColors.laranja,
    AppColors.roxo,
    AppColors.vermelho,
    Colors.white,
  ];

  Confete novo(
    Offset origem,
    double angulo,
    double velocidade,
    double atraso,
  ) => Confete(
    origem: origem,
    velocidade: Offset(cos(angulo), sin(angulo)) * velocidade,
    cor: cores[sorte.nextInt(cores.length)],
    tamanho: Size(6 + sorte.nextDouble() * 6, 10 + sorte.nextDouble() * 8),
    giro: (sorte.nextDouble() - 0.5) * 14,
    fase: sorte.nextDouble() * 2 * pi,
    atraso: atraso,
    redondo: sorte.nextDouble() < 0.25,
  );

  double variacao(double amplitude) => (sorte.nextDouble() - 0.5) * amplitude;

  return [
    for (var i = 0; i < 90; i++)
      novo(
        const Offset(0.5, 0.4),
        sorte.nextDouble() * 2 * pi,
        250 + sorte.nextDouble() * 650,
        0.2,
      ),
    for (var i = 0; i < 60; i++)
      novo(
        const Offset(0, 1),
        -pi / 3 + variacao(0.6),
        950 + sorte.nextDouble() * 650,
        0.35 + sorte.nextDouble() * 0.3,
      ),
    for (var i = 0; i < 60; i++)
      novo(
        const Offset(1, 1),
        -2 * pi / 3 + variacao(0.6),
        950 + sorte.nextDouble() * 650,
        0.35 + sorte.nextDouble() * 0.3,
      ),
  ];
}

class PintorConfete extends CustomPainter {
  PintorConfete({required this.confetes, required this.animacao})
    : super(repaint: animacao);

  final List<Confete> confetes;
  final Animation<double> animacao;

  /// Duração total da chuva, em segundos.
  static const duracao = 3.8;
  static const _gravidade = 1100.0;
  static const _arrasto = 1.3;

  @override
  void paint(Canvas canvas, Size size) {
    final tempo = animacao.value * duracao;
    if (tempo <= 0 || tempo >= duracao) return;

    // Some aos poucos no último 0,8 s.
    final opacidade = ((duracao - tempo) / 0.8).clamp(0.0, 1.0);
    final pincel = Paint();

    for (final confete in confetes) {
      final t = tempo - confete.atraso;
      if (t <= 0) continue;

      // O ar freia o impulso inicial; a gravidade puxa para baixo.
      final impulso = (1 - exp(-_arrasto * t)) / _arrasto;
      final x =
          confete.origem.dx * size.width +
          confete.velocidade.dx * impulso +
          sin(t * 5 + confete.fase) * 14;
      final y =
          confete.origem.dy * size.height +
          confete.velocidade.dy * impulso +
          0.5 * _gravidade * t * t * 0.5;

      if (y > size.height + 40) continue;

      pincel.color = confete.cor.withValues(alpha: opacidade);

      canvas
        ..save()
        ..translate(x, y)
        ..rotate(confete.fase + confete.giro * t)
        // Achata e desachata, como papel virando no ar.
        ..scale(max(cos(t * 9 + confete.fase).abs(), 0.2), 1);

      if (confete.redondo) {
        canvas.drawCircle(Offset.zero, confete.tamanho.width / 2, pincel);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: confete.tamanho.width,
              height: confete.tamanho.height,
            ),
            const Radius.circular(2),
          ),
          pincel,
        );
      }

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(PintorConfete antigo) => antigo.confetes != confetes;
}
