import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gestor_fire/core/ui/app_colors.dart';
import 'package:gestor_fire/core/ui/widgets/buttons/button/button.dart';
import 'package:gestor_fire/core/ui/widgets/game/trofeu_3d.dart';

/// Comemoração por cima da tela: troféu 3D que entra quicando e fica
/// flutuando, raios girando, estrelas piscando, chuva de confete e a
/// mensagem. Termina quando a pessoa toca em "Continuar" (ou volta).
Future<void> mostrarConquista(
  BuildContext context, {
  required String titulo,
  required String mensagem,
  String? destaque,
}) {
  HapticFeedback.heavyImpact();

  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierLabel: titulo,
    barrierColor: const Color(0xE60B1020),
    transitionDuration: const Duration(milliseconds: 250),
    pageBuilder: (context, animacao, animacaoSecundaria) =>
        _TelaConquista(titulo: titulo, mensagem: mensagem, destaque: destaque),
    transitionBuilder: (context, animacao, animacaoSecundaria, child) =>
        FadeTransition(opacity: animacao, child: child),
  );
}

class _TelaConquista extends StatefulWidget {
  const _TelaConquista({
    required this.titulo,
    required this.mensagem,
    this.destaque,
  });

  final String titulo;
  final String mensagem;
  final String? destaque;

  @override
  State<_TelaConquista> createState() => _TelaConquistaState();
}

class _TelaConquistaState extends State<_TelaConquista>
    with TickerProviderStateMixin {
  late final AnimationController _entrada;
  late final AnimationController _raios;
  late final AnimationController _brilho;
  late final AnimationController _confete;
  late final AnimationController _reflexo;
  late final List<_Confete> _confetes;

  // Trechos da entrada, um para cada elemento, em sequência.
  late final CurvedAnimation _trofeu;
  late final CurvedAnimation _estrelas;
  late final CurvedAnimation _tituloAnim;
  late final CurvedAnimation _mensagemAnim;
  late final CurvedAnimation _destaqueAnim;
  late final CurvedAnimation _botao;
  late final CurvedAnimation _faixaReflexo;

  bool _configurado = false;

  @override
  void initState() {
    super.initState();

    _entrada = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _raios = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    );
    _brilho = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _confete = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: (_PintorConfete.duracao * 1000).round()),
    );
    // Faixa de brilho que atravessa o troféu de tempos em tempos.
    _reflexo = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );
    _faixaReflexo = CurvedAnimation(
      parent: _reflexo,
      curve: const Interval(0.35, 0.8, curve: Curves.easeInOut),
    );
    _confetes = _gerarConfetes(Random());

    _trofeu = _trecho(0, 0.7, Curves.elasticOut);
    _estrelas = _trecho(0.35, 0.8);
    _tituloAnim = _trecho(0.35, 0.7);
    _mensagemAnim = _trecho(0.42, 0.77);
    _destaqueAnim = _trecho(0.5, 0.85);
    _botao = _trecho(0.6, 1);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_configurado) return;
    _configurado = true;

    // Quem pediu ao sistema para reduzir animações vê só a mensagem.
    if (MediaQuery.of(context).disableAnimations) {
      _entrada.value = 1;
      _confete.value = 1;
      return;
    }

    _entrada.forward();
    _raios.repeat();
    _brilho.repeat(reverse: true);
    _reflexo.repeat();
    _confete.forward();

    // Segunda vibração quando o troféu "pousa".
    Future.delayed(const Duration(milliseconds: 450), () {
      if (mounted) HapticFeedback.mediumImpact();
    });
  }

  @override
  void dispose() {
    for (final curva in [
      _trofeu,
      _estrelas,
      _tituloAnim,
      _mensagemAnim,
      _destaqueAnim,
      _botao,
      _faixaReflexo,
    ]) {
      curva.dispose();
    }
    _entrada.dispose();
    _raios.dispose();
    _brilho.dispose();
    _confete.dispose();
    _reflexo.dispose();
    super.dispose();
  }

  CurvedAnimation _trecho(double inicio, double fim, [Curve? curva]) =>
      CurvedAnimation(
        parent: _entrada,
        curve: Interval(inicio, fim, curve: curva ?? Curves.easeOutCubic),
      );

  Widget _surgir(Widget child, Animation<double> animacao) {
    return FadeTransition(
      opacity: animacao,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.4),
          end: Offset.zero,
        ).animate(animacao),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(
                    width: 340,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _Trofeu(
                          entrada: _trofeu,
                          estrelas: _estrelas,
                          raios: _raios,
                          brilho: _brilho,
                          reflexo: _faixaReflexo,
                        ),
                        _surgir(
                          ShaderMask(
                            shaderCallback: (area) => const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color(0xFFFFF3B0),
                                AppColors.ouro,
                                Color(0xFFFF9F1C),
                              ],
                            ).createShader(area),
                            child: Text(
                              widget.titulo,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 46,
                                fontWeight: FontWeight.w900,
                                height: 1.1,
                              ),
                            ),
                          ),
                          _tituloAnim,
                        ),
                        const SizedBox(height: 6),
                        _surgir(
                          Semantics(
                            liveRegion: true,
                            label: '${widget.titulo} ${widget.mensagem}',
                            excludeSemantics: true,
                            child: Text(
                              widget.mensagem,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          _mensagemAnim,
                        ),
                        if (widget.destaque case final destaque?) ...[
                          const SizedBox(height: 12),
                          _surgir(
                            _PilulaDestaque(texto: destaque),
                            _destaqueAnim,
                          ),
                        ],
                        const SizedBox(height: 28),
                        _surgir(
                          Button(
                            textButton: 'Continuar',
                            colorText: Colors.white,
                            colorButton: AppColors.azul,
                            fontWeight: FontWeight.w900,
                            widthButton: 260,
                            traillingIcon: const Icon(
                              Icons.play_arrow_rounded,
                              color: Colors.white,
                            ),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                          _botao,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          // O confete passa por cima de tudo, sem bloquear o toque.
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _PintorConfete(
                  confetes: _confetes,
                  animacao: _confete,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PilulaDestaque extends StatelessWidget {
  const _PilulaDestaque({required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.location_city_rounded,
            color: AppColors.ciano,
            size: 20,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              texto,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Troféu 3D flutuando sobre uma base neon, com raios girando atrás e
/// estrelas piscando em volta.
class _Trofeu extends StatelessWidget {
  const _Trofeu({
    required this.entrada,
    required this.estrelas,
    required this.raios,
    required this.brilho,
    required this.reflexo,
  });

  final Animation<double> entrada;
  final Animation<double> estrelas;
  final Animation<double> raios;
  final Animation<double> brilho;
  final Animation<double> reflexo;

  static const _tamanho = 280.0;
  static const _larguraTrofeu = 150.0;

  // Posição (em relação ao centro), tamanho e fase de cada estrela.
  static const _estrelas = [
    (dx: -112.0, dy: -64.0, tamanho: 26.0, fase: 0.0),
    (dx: 108.0, dy: -84.0, tamanho: 30.0, fase: 0.35),
    (dx: -122.0, dy: 42.0, tamanho: 20.0, fase: 0.7),
    (dx: 118.0, dy: 50.0, tamanho: 24.0, fase: 0.15),
    (dx: -60.0, dy: -118.0, tamanho: 18.0, fase: 0.55),
    (dx: 66.0, dy: -126.0, tamanho: 18.0, fase: 0.85),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _tamanho,
      height: _tamanho,
      child: Stack(
        alignment: Alignment.center,
        children: [
          FadeTransition(
            opacity: estrelas,
            child: CustomPaint(
              size: const Size.square(_tamanho),
              painter: _PintorRaios(giro: raios),
            ),
          ),
          for (final estrela in _estrelas)
            Transform.translate(
              offset: Offset(estrela.dx, estrela.dy),
              child: FadeTransition(
                opacity: estrelas,
                child: AnimatedBuilder(
                  animation: brilho,
                  builder: (context, child) {
                    final ciclo = (brilho.value + estrela.fase) % 1.0;
                    return Transform.scale(
                      scale: 0.6 + 0.5 * sin(pi * ciclo),
                      child: child,
                    );
                  },
                  child: Icon(
                    Icons.star_rounded,
                    size: estrela.tamanho,
                    color: estrela.fase < 0.5
                        ? const Color(0xFFFFE27A)
                        : Colors.white,
                  ),
                ),
              ),
            ),
          ScaleTransition(
            scale: entrada,
            child: AnimatedBuilder(
              animation: brilho,
              builder: (context, trofeu) {
                // 0 = no ponto mais baixo, 1 = no mais alto.
                final subida = Curves.easeInOut.transform(brilho.value);
                return Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    // Halo dourado atrás da taça, pulsando.
                    Transform.translate(
                      offset: const Offset(0, -18),
                      child: Container(
                        width: 210,
                        height: 210,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              AppColors.ouro.withValues(
                                alpha: 0.38 + 0.22 * subida,
                              ),
                              AppColors.ouro.withValues(alpha: 0),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Transform.translate(
                      offset: const Offset(0, 82),
                      child: CustomPaint(
                        size: const Size(176, 44),
                        painter: _PintorBase(subida: subida),
                      ),
                    ),
                    Transform.translate(
                      offset: Offset(0, -6 - 8 * subida),
                      child: trofeu,
                    ),
                  ],
                );
              },
              child: Trofeu3D(
                largura: _larguraTrofeu,
                reflexo: reflexo,
                cintilo: brilho,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Base de luz neon sob o troféu. A sombra encolhe e clareia quando ele
/// sobe, o que dá a sensação de que está flutuando.
class _PintorBase extends CustomPainter {
  const _PintorBase({required this.subida});

  final double subida;

  @override
  void paint(Canvas canvas, Size size) {
    final centro = size.center(Offset.zero);
    Rect oval(double largura, double altura) =>
        Rect.fromCenter(center: centro, width: largura, height: altura);

    final anel = oval(size.width - 24, size.height * 0.42);

    canvas
      // Luz que o anel joga no "chão".
      ..drawOval(
        oval(size.width, size.height * 0.8),
        Paint()
          ..color = AppColors.ciano.withValues(alpha: 0.22)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      )
      // Sombra do troféu.
      ..drawOval(
        oval(92 - 24 * subida, 12 - 3 * subida),
        Paint()
          ..color = Colors.black.withValues(alpha: 0.6 - 0.25 * subida)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      )
      // Anel neon: um brilho largo e um fio claro por cima.
      ..drawOval(
        anel,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..color = AppColors.ciano.withValues(alpha: 0.55)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      )
      ..drawOval(
        anel,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = const Color(0xFFC8F6FF),
      );
  }

  @override
  bool shouldRepaint(_PintorBase antigo) => antigo.subida != subida;
}

/// Raios de luz dourados saindo do centro, girando devagar.
class _PintorRaios extends CustomPainter {
  _PintorRaios({required this.giro}) : super(repaint: giro);

  final Animation<double> giro;

  static const _quantidade = 14;

  @override
  void paint(Canvas canvas, Size size) {
    final raio = size.shortestSide / 2;
    final passo = 2 * pi / _quantidade;

    final pincel = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.ouro.withValues(alpha: 0.6),
          AppColors.ouro.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: raio));

    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..rotate(giro.value * 2 * pi);

    for (var i = 0; i < _quantidade; i++) {
      final angulo = i * passo;
      final raioDeLuz = Path()
        ..moveTo(0, 0)
        ..lineTo(cos(angulo - passo / 4) * raio, sin(angulo - passo / 4) * raio)
        ..lineTo(cos(angulo + passo / 4) * raio, sin(angulo + passo / 4) * raio)
        ..close();
      canvas.drawPath(raioDeLuz, pincel);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(_PintorRaios antigo) => antigo.giro != giro;
}

class _Confete {
  const _Confete({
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
List<_Confete> _gerarConfetes(Random sorte) {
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

  _Confete novo(
    Offset origem,
    double angulo,
    double velocidade,
    double atraso,
  ) => _Confete(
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

class _PintorConfete extends CustomPainter {
  _PintorConfete({required this.confetes, required this.animacao})
    : super(repaint: animacao);

  final List<_Confete> confetes;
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
  bool shouldRepaint(_PintorConfete antigo) => antigo.confetes != confetes;
}
