part of 'icones_3d.dart';

// Ícones 3D animados: cada um repete um ciclo curto sem parar. Quem pediu ao
// sistema para reduzir animações vê o ícone parado.

enum TipoIconeAnimado3D {
  /// Planeta girando, com anel e um satélite em órbita.
  globo,

  /// Botão verde com "check", pulsando e emitindo ondas (em funcionamento).
  ativo,

  /// Botão cinza com "pause", respirando e soltando "Zzz" (dormindo).
  inativo,

  /// Controle de videogame balançando, com os botões acendendo.
  controle,

  /// Troféu dourado com reflexo passando e cintilações.
  trofeu,

  /// Três pessoas pulando uma de cada vez.
  equipe,

  /// Botão de "play" empurrando para a frente (usa a [IconeAnimado3D.cor]).
  play,

  /// Pino de mapa com "+" caindo e quicando.
  pino,

  /// Olho olhando para os lados e piscando.
  olho,

  /// Pessoa com uma engrenagem girando.
  gerenciar,

  /// Cadeado que treme de tempos em tempos.
  cadeado,

  /// Placa de proibido com uma pessoa, balançando como quem diz "não".
  bloqueado,

  /// Pessoa com um "+" verde que salta.
  adicionarPessoa,

  /// Lápis escrevendo.
  lapis,

  /// Botão vermelho com "!", tremendo e emitindo ondas.
  erro,

  /// Setas girando em círculo.
  atualizar,
}

class IconeAnimado3D extends StatelessWidget {
  const IconeAnimado3D(
    this.tipo, {
    super.key,
    this.tamanho = 50,
    this.apagado = false,
    this.cor = AppColors.azul,
    this.fase = 0,
  });

  final TipoIconeAnimado3D tipo;
  final double tamanho;

  /// Ponto do ciclo onde a animação começa (0 a 1). Ícones repetidos numa
  /// lista ficam com fases diferentes para não piscarem juntos.
  final double fase;

  /// Parado e em tons de cinza (ex.: habilidade bloqueada).
  final bool apagado;

  /// Cor de destaque, usada pelo [TipoIconeAnimado3D.play].
  final Color cor;

  static Duration _duracao(TipoIconeAnimado3D tipo) => switch (tipo) {
    TipoIconeAnimado3D.globo => const Duration(seconds: 12),
    TipoIconeAnimado3D.ativo => const Duration(milliseconds: 2400),
    TipoIconeAnimado3D.inativo => const Duration(milliseconds: 3600),
    TipoIconeAnimado3D.controle => const Duration(milliseconds: 2400),
    TipoIconeAnimado3D.trofeu => const Duration(milliseconds: 2800),
    TipoIconeAnimado3D.equipe => const Duration(milliseconds: 2600),
    TipoIconeAnimado3D.play => const Duration(milliseconds: 1800),
    TipoIconeAnimado3D.pino => const Duration(milliseconds: 2600),
    TipoIconeAnimado3D.olho => const Duration(milliseconds: 4200),
    TipoIconeAnimado3D.gerenciar => const Duration(seconds: 5),
    TipoIconeAnimado3D.cadeado => const Duration(milliseconds: 3200),
    TipoIconeAnimado3D.bloqueado => const Duration(milliseconds: 3200),
    TipoIconeAnimado3D.adicionarPessoa => const Duration(milliseconds: 2400),
    TipoIconeAnimado3D.lapis => const Duration(milliseconds: 3600),
    TipoIconeAnimado3D.erro => const Duration(milliseconds: 2400),
    TipoIconeAnimado3D.atualizar => const Duration(milliseconds: 1600),
  };

  /// Quadro mostrado quando o ícone fica parado.
  static double _quadroParado(TipoIconeAnimado3D tipo) => switch (tipo) {
    TipoIconeAnimado3D.globo => 0.1,
    TipoIconeAnimado3D.ativo => 0.4,
    TipoIconeAnimado3D.inativo => 0.5,
    TipoIconeAnimado3D.olho => 0.72,
    TipoIconeAnimado3D.pino => 0.9,
    TipoIconeAnimado3D.lapis => 0.45,
    TipoIconeAnimado3D.adicionarPessoa => 0.6,
    TipoIconeAnimado3D.bloqueado || TipoIconeAnimado3D.erro => 0.6,
    _ => 0.5,
  };

  @override
  Widget build(BuildContext context) {
    final Widget icone = _EmLoop(
      duracao: _duracao(tipo),
      quadroParado: _quadroParado(tipo),
      parado: apagado,
      fase: fase,
      construir: (context, ciclo) {
        if (tipo == TipoIconeAnimado3D.trofeu) {
          return _trofeu(ciclo);
        }
        return CustomPaint(
          size: Size.square(tamanho),
          painter: switch (tipo) {
            TipoIconeAnimado3D.globo => _PintorGlobo(ciclo),
            TipoIconeAnimado3D.ativo => _PintorAtivo(ciclo),
            TipoIconeAnimado3D.inativo => _PintorInativo(ciclo),
            TipoIconeAnimado3D.controle => _PintorControle(ciclo),
            TipoIconeAnimado3D.equipe => _PintorEquipe(ciclo),
            TipoIconeAnimado3D.play => _PintorPlay(ciclo, cor),
            TipoIconeAnimado3D.pino => _PintorPino(ciclo),
            TipoIconeAnimado3D.olho => _PintorOlho(ciclo),
            TipoIconeAnimado3D.gerenciar => _PintorGerenciar(ciclo),
            TipoIconeAnimado3D.cadeado => _PintorCadeado(ciclo),
            TipoIconeAnimado3D.bloqueado => _PintorBloqueado(ciclo),
            TipoIconeAnimado3D.adicionarPessoa => _PintorAdicionarPessoa(ciclo),
            TipoIconeAnimado3D.lapis => _PintorLapis(ciclo),
            TipoIconeAnimado3D.erro => _PintorErro(ciclo),
            TipoIconeAnimado3D.atualizar => _PintorAtualizar(ciclo),
            TipoIconeAnimado3D.trofeu => throw StateError('desenhado à parte'),
          },
        );
      },
    );

    if (!apagado) return icone;
    return ColorFiltered(colorFilter: Icone3D._cinza, child: icone);
  }

  /// O troféu da conquista, em miniatura: reflexo e cintilações em loop.
  Widget _trofeu(Animation<double> ciclo) {
    return SizedBox.square(
      dimension: tamanho,
      child: Center(
        child: Trofeu3D(
          largura: tamanho / Trofeu3D.proporcao,
          reflexo: ciclo.drive(
            CurveTween(
              curve: const Interval(0.3, 0.75, curve: Curves.easeInOut),
            ),
          ),
          cintilo: ciclo.drive(
            TweenSequence([
              TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 1),
              TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 1),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Medalha em estrela, com o [texto] (número do nível) em relevo e um brilho
/// atravessando de tempos em tempos.
class Medalha3D extends StatelessWidget {
  const Medalha3D({
    super.key,
    required this.cor,
    required this.texto,
    this.tamanho = 40,
    this.fase = 0,
  });

  final Color cor;

  /// Número em relevo no centro; vazio para só a medalha.
  final String texto;
  final double tamanho;

  /// Ponto do ciclo onde o brilho começa (0 a 1).
  final double fase;

  @override
  Widget build(BuildContext context) {
    final escuro = Color.lerp(cor, Colors.black, 0.5)!;

    return _EmLoop(
      duracao: const Duration(milliseconds: 3400),
      quadroParado: 0.9,
      fase: fase,
      construir: (context, ciclo) => SizedBox.square(
        dimension: tamanho,
        child: CustomPaint(
          painter: _PintorMedalha(cor),
          foregroundPainter: _PintorBrilhoMedalha(ciclo),
          child: Center(
            child: Text(
              texto,
              textScaler: TextScaler.noScaling,
              style: TextStyle(
                fontFamily: AppTheme.fonte,
                color: Colors.white,
                fontSize: tamanho * 0.44,
                fontWeight: FontWeight.w900,
                height: 1,
                shadows: [
                  Shadow(color: escuro, offset: Offset(0, tamanho * 0.035)),
                  Shadow(
                    color: escuro.withValues(alpha: 0.5),
                    blurRadius: tamanho * 0.06,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Repete um ciclo de 0 a 1 e entrega a animação para [construir].
class _EmLoop extends StatefulWidget {
  const _EmLoop({
    required this.duracao,
    required this.quadroParado,
    required this.construir,
    this.parado = false,
    this.fase = 0,
  });

  final Duration duracao;
  final double quadroParado;
  final bool parado;
  final double fase;
  final Widget Function(BuildContext context, Animation<double> ciclo)
  construir;

  @override
  State<_EmLoop> createState() => _EmLoopState();
}

class _EmLoopState extends State<_EmLoop> with SingleTickerProviderStateMixin {
  late final AnimationController _ciclo = AnimationController(
    vsync: this,
    duration: widget.duracao,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ajustarMovimento();
  }

  @override
  void didUpdateWidget(_EmLoop antigo) {
    super.didUpdateWidget(antigo);
    if (antigo.duracao != widget.duracao) {
      _ciclo
        ..duration = widget.duracao
        ..stop();
    }
    _ajustarMovimento();
  }

  void _ajustarMovimento() {
    if (widget.parado || MediaQuery.disableAnimationsOf(context)) {
      _ciclo
        ..stop()
        ..value = widget.quadroParado;
    } else if (!_ciclo.isAnimating) {
      // O repeat continua a partir do valor atual: começa na fase pedida.
      if (_ciclo.value == 0) _ciclo.value = widget.fase % 1;
      _ciclo.repeat();
    }
  }

  @override
  void dispose() {
    _ciclo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Camada própria: a animação não redesenha o resto da tela.
    return RepaintBoundary(child: widget.construir(context, _ciclo));
  }
}

/// 0 fora da janela; sobe e desce (meia senoide) dentro de [0, largura].
double _pulso(double x, double largura) =>
    x >= 0 && x <= largura ? sin(pi * x / largura) : 0;

/// Base dos pintores animados: espaço de 100 x 100 e um ciclo de 0 a 1.
abstract class _PintorAnimado extends CustomPainter {
  _PintorAnimado(this.ciclo) : super(repaint: ciclo);

  final Animation<double> ciclo;

  void desenhar(Canvas canvas, double t);

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 100, size.height / 100);
    desenhar(canvas, ciclo.value);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PintorAnimado antigo) =>
      antigo.runtimeType != runtimeType || antigo.ciclo != ciclo;
}

/// Botão redondo com moldura chanfrada e verniz no alto.
void _orbe(
  Canvas canvas, {
  required Offset centro,
  required double raio,
  required List<Color> moldura,
  required List<Color> face,
}) {
  final area = Rect.fromCircle(center: centro, radius: raio);
  final interna = Rect.fromCircle(center: centro, radius: raio * 0.86);

  canvas
    ..drawCircle(
      centro + const Offset(0, 3),
      raio,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
    )
    ..drawCircle(
      centro,
      raio,
      _gradiente(
        LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: moldura,
        ),
        area,
      ),
    )
    ..drawCircle(
      centro,
      raio * 0.86,
      _gradiente(
        RadialGradient(center: const Alignment(-0.3, -0.4), colors: face),
        interna,
      ),
    )
    ..save()
    ..clipPath(Path()..addOval(interna))
    ..drawOval(
      Rect.fromLTRB(
        centro.dx - raio,
        centro.dy - raio * 1.5,
        centro.dx + raio,
        centro.dy + raio * 0.05,
      ),
      _gradiente(
        LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.55),
            Colors.white.withValues(alpha: 0.04),
          ],
        ),
        Rect.fromLTRB(
          centro.dx - raio,
          centro.dy - raio,
          centro.dx + raio,
          centro.dy,
        ),
      ),
    )
    ..restore();
}

/// Desenha [forma] com espessura (lateral escura para baixo e à direita) e a
/// face clara por cima.
void _emRelevo(
  Canvas canvas,
  Path forma, {
  required Paint face,
  required Color lateral,
  Paint Function(Color cor)? pincel,
}) {
  final pincelLateral = pincel?.call(lateral) ?? (Paint()..color = lateral);
  for (var passo = 4; passo >= 1; passo--) {
    canvas.drawPath(
      forma.shift(Offset(0.45 * passo, 0.6 * passo)),
      pincelLateral,
    );
  }
  canvas.drawPath(forma, face);
}

// ---------------------------------------------------------------------------
// Instâncias: planeta girando
// ---------------------------------------------------------------------------

class _PintorGlobo extends _PintorAnimado {
  _PintorGlobo(super.ciclo);

  static const _centro = Offset(50, 52);
  static const _raio = 29.0;
  static const _inclinacaoAnel = -0.32;

  /// Continentes em coordenadas do planeta: (longitude, latitude), radianos.
  static final List<List<(double, double)>> _continentes = [
    _continente(0.3, 0.55, 0.5, 1),
    _continente(1.5, -0.3, 0.55, 2),
    _continente(2.7, 0.5, 0.42, 3),
    _continente(3.7, -0.5, 0.5, 4),
    _continente(4.8, 0.2, 0.62, 5),
    _continente(5.8, -0.75, 0.32, 6),
  ];

  static List<(double, double)> _continente(
    double longitude,
    double latitude,
    double tamanho,
    int semente,
  ) => [
    for (var k = 0; k < 20; k++)
      () {
        final angulo = k * 2 * pi / 20;
        // Contorno ondulado, sempre o mesmo para cada continente.
        final raio =
            tamanho *
            (1 +
                0.22 * sin(2 * angulo + semente) +
                0.12 * sin(3 * angulo + 2 * semente));
        return (
          longitude + raio * cos(angulo) / cos(latitude),
          (latitude + raio * 0.75 * sin(angulo)).clamp(-1.45, 1.45),
        );
      }(),
  ];

  /// Curva suave passando pelo meio de cada lado do polígono.
  static Path _suave(List<Offset> pontos) {
    Offset meio(int i) => (pontos[i] + pontos[(i + 1) % pontos.length]) / 2;
    final path = Path()
      ..moveTo(meio(pontos.length - 1).dx, meio(pontos.length - 1).dy);
    for (var i = 0; i < pontos.length; i++) {
      path.quadraticBezierTo(
        pontos[i].dx,
        pontos[i].dy,
        meio(i).dx,
        meio(i).dy,
      );
    }
    return path..close();
  }

  @override
  void desenhar(Canvas canvas, double t) {
    final giro = 2 * pi * t;
    final orbita = 2 * pi * t * 4;
    final satelite = Offset(cos(orbita) * 46, sin(orbita) * 14);
    final sateliteNaFrente = sin(orbita) > 0;

    // Metade de trás do anel (e o satélite, se estiver atrás do planeta).
    _anel(canvas, frente: false);
    if (!sateliteNaFrente) _satelite(canvas, satelite, atras: true);

    _planeta(canvas, giro);

    _anel(canvas, frente: true);
    if (sateliteNaFrente) _satelite(canvas, satelite, atras: false);
  }

  void _planeta(Canvas canvas, double giro) {
    final area = Rect.fromCircle(center: _centro, radius: _raio);
    final esfera = Path()..addOval(area);

    canvas
      // Atmosfera.
      ..drawCircle(
        _centro,
        _raio + 1.5,
        Paint()
          ..color = AppColors.ciano.withValues(alpha: 0.55)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      )
      // Oceano.
      ..drawCircle(
        _centro,
        _raio,
        _gradiente(
          const RadialGradient(
            center: Alignment(-0.35, -0.4),
            colors: [Color(0xFF8BDCFF), Color(0xFF1F8BFF), Color(0xFF0B3FC4)],
            stops: [0, 0.55, 1],
          ),
          area,
        ),
      )
      ..save()
      ..clipPath(esfera)
      // Eixo levemente inclinado.
      ..translate(_centro.dx, _centro.dy)
      ..rotate(0.3)
      ..translate(-_centro.dx, -_centro.dy);

    final terra = Paint()..color = const Color(0xFF34D88F);
    final litoral = _traco(const Color(0xFF0E9A62), 0.9);
    for (final continente in _continentes) {
      // Projeção ortográfica: o que está atrás do planeta encosta na borda.
      var algumNaFrente = false;
      final pontos = [
        for (final (longitude, latitude) in continente)
          () {
            final angulo = longitude - giro;
            final profundidade = cos(latitude) * cos(angulo);
            if (profundidade > 0) algumNaFrente = true;
            final x = profundidade > 0
                ? cos(latitude) * sin(angulo)
                : cos(latitude) * (sin(angulo) >= 0 ? 1 : -1);
            return _centro + Offset(x, -sin(latitude)) * _raio;
          }(),
      ];
      if (!algumNaFrente) continue;
      final forma = _suave(pontos);
      canvas
        ..drawPath(forma, terra)
        ..drawPath(forma, litoral);
    }
    canvas.restore();

    canvas
      // Sombra do lado oposto à luz: dá a forma de esfera.
      ..drawCircle(
        _centro,
        _raio,
        _gradiente(
          RadialGradient(
            center: const Alignment(-0.45, -0.5),
            radius: 1.25,
            colors: [
              Colors.white.withValues(alpha: 0),
              Colors.white.withValues(alpha: 0),
              const Color(0xFF041452).withValues(alpha: 0.6),
            ],
            stops: const [0, 0.5, 1],
          ),
          area,
        ),
      )
      // Brilho de luz.
      ..drawOval(
        Rect.fromCenter(
          center: _centro + const Offset(-11, -13),
          width: 16,
          height: 10,
        ),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.55)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
      );
  }

  void _anel(Canvas canvas, {required bool frente}) {
    const anel = Rect.fromLTRB(-46, -14, 46, 14);
    canvas
      ..save()
      ..translate(_centro.dx, _centro.dy)
      ..rotate(_inclinacaoAnel)
      ..drawArc(
        anel,
        frente ? 0 : pi,
        pi,
        false,
        _traco(const Color(0xFFFFE27A).withValues(alpha: frente ? 1 : 0.7), 3),
      )
      ..drawArc(
        anel.deflate(2.6),
        frente ? 0 : pi,
        pi,
        false,
        _traco(AppColors.ouro.withValues(alpha: frente ? 0.85 : 0.5), 1.4),
      )
      ..restore();
  }

  void _satelite(Canvas canvas, Offset posicao, {required bool atras}) {
    canvas
      ..save()
      ..translate(_centro.dx, _centro.dy)
      ..rotate(_inclinacaoAnel)
      ..drawCircle(
        posicao,
        6,
        Paint()
          ..color = AppColors.ciano.withValues(alpha: atras ? 0.3 : 0.7)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      )
      ..drawCircle(
        posicao,
        atras ? 2.6 : 3.4,
        _gradiente(
          const RadialGradient(
            center: Alignment(-0.4, -0.4),
            colors: [Colors.white, Color(0xFF9BF1FF), AppColors.azul],
          ),
          Rect.fromCircle(center: posicao, radius: 3.4),
        ),
      )
      ..restore();
  }
}

// ---------------------------------------------------------------------------
// Ativas: botão verde pulsando, com ondas de sinal
// ---------------------------------------------------------------------------

class _PintorAtivo extends _PintorAnimado {
  _PintorAtivo(super.ciclo);

  static const _centro = Offset(50, 50);
  static const _raio = 30.0;

  @override
  void desenhar(Canvas canvas, double t) {
    // Duas ondas saindo do botão, uma atrás da outra.
    for (final fase in [t, (t + 0.5) % 1]) {
      canvas.drawCircle(
        _centro,
        _raio + 18 * fase,
        _traco(
          const Color(0xFF8BFFC9).withValues(alpha: 0.75 * (1 - fase)),
          1 + 2.5 * (1 - fase),
        ),
      );
    }

    // "Batida" no início de cada ciclo, junto com a onda.
    final batida = t < 0.22 ? sin(pi * t / 0.22) : 0.0;
    canvas
      ..save()
      ..translate(_centro.dx, _centro.dy)
      ..scale(1 + 0.07 * batida)
      ..translate(-_centro.dx, -_centro.dy);

    _orbe(
      canvas,
      centro: _centro,
      raio: _raio,
      moldura: const [Color(0xFFD2FFE8), Color(0xFF2ED68F), Color(0xFF087A4C)],
      face: const [Color(0xFF6EF0B4), AppColors.verde, Color(0xFF0B8F5B)],
    );

    final check = Path()
      ..moveTo(37, 51)
      ..lineTo(46, 60)
      ..lineTo(64, 40);
    Paint traco(Color cor) => _traco(cor, 9);
    _emRelevo(
      canvas,
      check,
      face: traco(Colors.white),
      lateral: const Color(0xFF0A6E45),
      pincel: traco,
    );
    canvas
      ..drawLine(
        const Offset(38.5, 50),
        const Offset(45, 56.5),
        _traco(const Color(0xFFE3FFF1), 2),
      )
      ..restore();
  }
}

// ---------------------------------------------------------------------------
// Inativas: botão de pausa dormindo
// ---------------------------------------------------------------------------

class _PintorInativo extends _PintorAnimado {
  _PintorInativo(super.ciclo);

  @override
  void desenhar(Canvas canvas, double t) {
    // Respiração lenta: sobe e desce um pouco.
    final respiro = sin(2 * pi * t);
    final centro = Offset(45, 56 + 1.6 * respiro);
    const raio = 29.0;

    _orbe(
      canvas,
      centro: centro,
      raio: raio,
      moldura: const [Color(0xFFF1F4FA), Color(0xFF9AA8C4), Color(0xFF4F5F80)],
      face: const [Color(0xFFCAD3E6), Color(0xFF8E9CBA), Color(0xFF66779B)],
    );

    for (final dx in [-7.0, 7.0]) {
      final barra = Path()
        ..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: centro + Offset(dx, 0),
              width: 8.5,
              height: 26,
            ),
            const Radius.circular(3),
          ),
        );
      _emRelevo(
        canvas,
        barra,
        face: Paint()..color = Colors.white,
        lateral: const Color(0xFF475674),
      );
    }

    // "Zzz" subindo, crescendo e sumindo.
    for (var k = 0; k < 3; k++) {
      final p = (t + k / 3) % 1;
      final alfa = p < 0.2 ? p / 0.2 : (1 - p) / 0.8;
      _letraZ(canvas, Offset(66 + 16 * p, 34 - 26 * p), 5 + 6 * p, alfa);
    }
  }

  void _letraZ(Canvas canvas, Offset centro, double tamanho, double alfa) {
    final meio = tamanho / 2;
    final z = Path()
      ..moveTo(centro.dx - meio, centro.dy - meio)
      ..lineTo(centro.dx + meio, centro.dy - meio)
      ..lineTo(centro.dx - meio, centro.dy + meio)
      ..lineTo(centro.dx + meio, centro.dy + meio);
    canvas
      ..drawPath(
        z.shift(const Offset(0.6, 0.9)),
        _traco(const Color(0xFF0B3FC4).withValues(alpha: 0.5 * alfa), 2.6),
      )
      ..drawPath(z, _traco(Colors.white.withValues(alpha: alfa), 2.4));
  }
}

// ---------------------------------------------------------------------------
// Controle de videogame
// ---------------------------------------------------------------------------

class _PintorControle extends _PintorAnimado {
  _PintorControle(super.ciclo);

  static const _botoes = [
    (posicao: Offset(70, 39), cor: AppColors.verde),
    (posicao: Offset(78, 47), cor: AppColors.vermelho),
    (posicao: Offset(70, 55), cor: AppColors.ciano),
    (posicao: Offset(62, 47), cor: AppColors.ouro),
  ];

  @override
  void desenhar(Canvas canvas, double t) {
    canvas
      ..save()
      ..translate(50, 52)
      ..rotate(sin(2 * pi * t) * 0.07)
      ..translate(-50, -52);

    var corpo = Path.combine(
      PathOperation.union,
      Path()
        ..addRRect(RRect.fromLTRBR(12, 30, 88, 64, const Radius.circular(17))),
      Path()
        ..addOval(Rect.fromCircle(center: const Offset(26, 62), radius: 16)),
    );
    corpo = Path.combine(
      PathOperation.union,
      corpo,
      Path()
        ..addOval(Rect.fromCircle(center: const Offset(74, 62), radius: 16)),
    );
    const area = Rect.fromLTRB(10, 30, 90, 78);

    _sombraNoChao(canvas, const Offset(50, 86), 70, 7);
    _emRelevo(
      canvas,
      corpo,
      face: _gradiente(
        const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFC3B6FF), AppColors.roxo, Color(0xFF4A2CC9)],
        ),
        area,
      ),
      lateral: const Color(0xFF33208F),
    );
    canvas
      ..save()
      ..clipPath(corpo)
      ..drawOval(
        const Rect.fromLTRB(8, 18, 92, 48),
        _gradiente(
          LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white.withValues(alpha: 0.45),
              Colors.white.withValues(alpha: 0),
            ],
          ),
          const Rect.fromLTRB(8, 30, 92, 48),
        ),
      )
      ..restore()
      ..drawPath(
        corpo,
        _traco(const Color(0xFF2A1878).withValues(alpha: 0.5), 1),
      );

    // Direcional.
    final direcional = Path.combine(
      PathOperation.union,
      Path()..addRRect(
        RRect.fromLTRBR(26.5, 37, 33.5, 57, const Radius.circular(2)),
      ),
      Path()..addRRect(
        RRect.fromLTRBR(20, 43.5, 40, 50.5, const Radius.circular(2)),
      ),
    );
    canvas
      ..drawPath(
        direcional.shift(const Offset(0, 1.6)),
        Paint()..color = const Color(0xFF1B1150),
      )
      ..drawPath(direcional, Paint()..color = const Color(0xFF3A2A8F))
      ..drawLine(
        const Offset(28, 38.2),
        const Offset(32, 38.2),
        _traco(Colors.white.withValues(alpha: 0.5), 0.8),
      );

    // Start / select.
    for (final x in [44.0, 56.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, 36.5), width: 7, height: 3),
          const Radius.circular(1.5),
        ),
        Paint()..color = const Color(0xFF2E1F7A),
      );
    }

    // Botões: um de cada vez "aperta" e acende.
    final vez = (t * 4).floor() % 4;
    final apertado = (t * 4) % 1 < 0.5;
    for (var i = 0; i < _botoes.length; i++) {
      final (:posicao, :cor) = _botoes[i];
      final aceso = i == vez && apertado;
      final centro = posicao + Offset(0, aceso ? 1.3 : 0);
      if (aceso) {
        canvas.drawCircle(
          centro,
          8,
          Paint()
            ..color = cor.withValues(alpha: 0.9)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
        );
      } else {
        canvas.drawCircle(
          centro + const Offset(0, 1.4),
          4.6,
          Paint()..color = Color.lerp(cor, Colors.black, 0.55)!,
        );
      }
      canvas
        ..drawCircle(
          centro,
          4.6,
          _gradiente(
            RadialGradient(
              center: const Alignment(-0.35, -0.4),
              colors: [
                Color.lerp(cor, Colors.white, aceso ? 0.75 : 0.45)!,
                cor,
                Color.lerp(cor, Colors.black, 0.3)!,
              ],
            ),
            Rect.fromCircle(center: centro, radius: 4.6),
          ),
        )
        ..drawCircle(
          centro + const Offset(-1.4, -1.6),
          1.2,
          Paint()..color = Colors.white.withValues(alpha: 0.85),
        );
    }

    canvas.restore();
  }
}

// ---------------------------------------------------------------------------
// Pessoas
// ---------------------------------------------------------------------------

/// Busto de uma pessoa: [cabeca] é o centro da cabeça e [escala] o tamanho.
void _pessoa(Canvas canvas, Offset cabeca, double escala, Color camisa) {
  final s = escala;
  final corpo = RRect.fromLTRBAndCorners(
    cabeca.dx - 21 * s,
    cabeca.dy + 13 * s,
    cabeca.dx + 21 * s,
    cabeca.dy + 44 * s,
    topLeft: Radius.circular(18 * s),
    topRight: Radius.circular(18 * s),
    bottomLeft: Radius.circular(6 * s),
    bottomRight: Radius.circular(6 * s),
  );
  final rosto = Rect.fromCircle(center: cabeca, radius: 12.5 * s);
  final contorno = _traco(Colors.black.withValues(alpha: 0.18), 0.9);

  canvas
    ..drawRRect(
      corpo,
      _gradiente(
        LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(camisa, Colors.white, 0.5)!,
            camisa,
            Color.lerp(camisa, Colors.black, 0.35)!,
          ],
        ),
        corpo.outerRect,
      ),
    )
    ..drawRRect(corpo, contorno)
    // Gola.
    ..drawArc(
      Rect.fromCenter(
        center: cabeca + Offset(0, 14 * s),
        width: 14 * s,
        height: 8 * s,
      ),
      0,
      pi,
      false,
      _traco(Colors.white.withValues(alpha: 0.75), 1.6 * s),
    )
    ..drawOval(
      rosto,
      _gradiente(
        const RadialGradient(
          center: Alignment(-0.35, -0.4),
          colors: [Color(0xFFFFE6CF), Color(0xFFF5B98F), Color(0xFFD8875A)],
        ),
        rosto,
      ),
    )
    // Cabelo.
    ..save()
    ..clipPath(Path()..addOval(rosto))
    ..drawRect(
      Rect.fromLTRB(
        cabeca.dx - 14 * s,
        cabeca.dy - 14 * s,
        cabeca.dx + 14 * s,
        cabeca.dy - 3.5 * s,
      ),
      _gradiente(
        const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF6B4630), Color(0xFF2E1E14)],
        ),
        rosto,
      ),
    )
    ..drawOval(
      Rect.fromLTRB(
        cabeca.dx - 13 * s,
        cabeca.dy - 8 * s,
        cabeca.dx + 1 * s,
        cabeca.dy - 1.5 * s,
      ),
      Paint()..color = const Color(0xFF3E2A1C),
    )
    ..restore()
    ..drawOval(rosto, contorno);

  // Olhos e sorriso.
  final traco = Paint()..color = const Color(0xFF2E1E14);
  canvas
    ..drawCircle(cabeca + Offset(-4.2 * s, 2.2 * s), 1.5 * s, traco)
    ..drawCircle(cabeca + Offset(4.2 * s, 2.2 * s), 1.5 * s, traco)
    ..drawArc(
      Rect.fromCenter(
        center: cabeca + Offset(0, 5.4 * s),
        width: 7 * s,
        height: 4 * s,
      ),
      0.15 * pi,
      0.7 * pi,
      false,
      _traco(const Color(0xFF8A4A2A), 1.3 * s),
    );
}

class _PintorEquipe extends _PintorAnimado {
  _PintorEquipe(super.ciclo);

  @override
  void desenhar(Canvas canvas, double t) {
    // Cada um dá um pulinho, um depois do outro.
    double pulo(int ordem) => 7 * _pulso((t - ordem * 0.18) % 1, 0.24);

    _sombraNoChao(canvas, const Offset(50, 88), 86, 7);
    _pessoa(canvas, Offset(25, 47 - pulo(0)), 0.78, AppColors.verde);
    _pessoa(canvas, Offset(75, 47 - pulo(2)), 0.78, AppColors.laranja);
    _pessoa(canvas, Offset(50, 41 - pulo(1)), 1, AppColors.azul);
  }
}

class _PintorGerenciar extends _PintorAnimado {
  _PintorGerenciar(super.ciclo);

  @override
  void desenhar(Canvas canvas, double t) {
    _sombraNoChao(canvas, const Offset(46, 88), 66, 7);
    _pessoa(canvas, const Offset(42, 34), 1.05, AppColors.roxo);

    // Engrenagem girando: os dentes giram, a luz continua vindo do alto.
    const centro = Offset(72, 70);
    final giro = 2 * pi * t;
    final pontos = [
      for (var k = 0; k < 40; k++)
        () {
          final angulo = giro + k * 2 * pi / 40;
          final raio = k % 4 < 2 ? 19.0 : 14.5;
          return centro + Offset(cos(angulo), sin(angulo)) * raio;
        }(),
    ];
    final engrenagem = Path.combine(
      PathOperation.difference,
      Path()..addPolygon(pontos, true),
      Path()..addOval(Rect.fromCircle(center: centro, radius: 5.5)),
    );

    _emRelevo(
      canvas,
      engrenagem,
      face: _gradiente(
        const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFEDB5), AppColors.ouro, Color(0xFFD08000)],
        ),
        Rect.fromCircle(center: centro, radius: 19),
      ),
      lateral: const Color(0xFF9A5600),
    );
    canvas
      ..drawCircle(
        centro,
        9.5,
        _traco(Colors.white.withValues(alpha: 0.6), 1.2),
      )
      ..drawPath(
        engrenagem,
        _traco(const Color(0xFF8A4A00).withValues(alpha: 0.5), 0.8),
      );
  }
}

// ---------------------------------------------------------------------------
// Botão de play
// ---------------------------------------------------------------------------

class _PintorPlay extends _PintorAnimado {
  _PintorPlay(super.ciclo, this.cor);

  final Color cor;

  @override
  void desenhar(Canvas canvas, double t) {
    final empurrao = _pulso(t, 0.3);

    _orbe(
      canvas,
      centro: const Offset(50, 48),
      raio: 40,
      moldura: const [Colors.white, Color(0xFFDCE4F5), Color(0xFF93A2C2)],
      face: const [Colors.white, Color(0xFFF1F4FA), Color(0xFFCAD4EA)],
    );

    final seta =
        (Path()
              ..moveTo(41, 31)
              ..lineTo(67, 48)
              ..lineTo(41, 65)
              ..close())
            .shift(Offset(5 * empurrao, 0));
    Paint arredondado(Paint pincel) => pincel
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeJoin = StrokeJoin.round;

    final lateral = Color.lerp(cor, Colors.black, 0.45)!;
    for (var passo = 3; passo >= 1; passo--) {
      final sombra = seta.shift(Offset(0.5 * passo, 0.7 * passo));
      canvas
        ..drawPath(sombra, Paint()..color = lateral)
        ..drawPath(sombra, arredondado(Paint()..color = lateral));
    }
    final face = _gradiente(
      LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color.lerp(cor, Colors.white, 0.35)!, cor],
      ),
      const Rect.fromLTRB(38, 28, 70, 68),
    );
    canvas
      ..drawPath(seta, face)
      ..drawPath(seta, arredondado(face));
  }

  @override
  bool shouldRepaint(_PintorPlay antigo) =>
      super.shouldRepaint(antigo) || antigo.cor != cor;
}

// ---------------------------------------------------------------------------
// Pino de mapa com "+"
// ---------------------------------------------------------------------------

class _PintorPino extends _PintorAnimado {
  _PintorPino(super.ciclo);

  @override
  void desenhar(Canvas canvas, double t) {
    // Cai e quica no começo do ciclo; depois fica parado.
    final queda = t < 0.4 ? Curves.bounceOut.transform(t / 0.4) : 1.0;
    final altura = (1 - queda) * 20;
    final perto = 1 - altura / 34;

    _sombraNoChao(canvas, const Offset(50, 91), 36 * perto, 7 * perto);

    // Onda no chão quando ele bate.
    final onda = (t - 0.14) / 0.4;
    if (onda > 0 && onda < 1) {
      canvas.drawOval(
        Rect.fromCenter(
          center: const Offset(50, 91),
          width: 20 + 54 * onda,
          height: 5 + 10 * onda,
        ),
        _traco(AppColors.vermelho.withValues(alpha: 0.7 * (1 - onda)), 2),
      );
    }

    canvas
      ..save()
      ..translate(0, -altura);

    final pino = Path()
      ..moveTo(50, 88)
      ..cubicTo(44, 76, 26, 62, 26, 40)
      ..arcToPoint(const Offset(74, 40), radius: const Radius.circular(24))
      ..cubicTo(74, 62, 56, 76, 50, 88)
      ..close();
    const area = Rect.fromLTRB(26, 16, 74, 88);

    _emRelevo(
      canvas,
      pino,
      face: _gradiente(
        const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFF9AA2), AppColors.vermelho, Color(0xFFC21F31)],
        ),
        area,
      ),
      lateral: const Color(0xFF8E1222),
    );
    canvas
      ..save()
      ..clipPath(pino)
      ..drawOval(
        const Rect.fromLTRB(22, 6, 66, 40),
        _gradiente(
          LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withValues(alpha: 0.5),
              Colors.white.withValues(alpha: 0),
            ],
          ),
          const Rect.fromLTRB(22, 10, 66, 40),
        ),
      )
      ..restore()
      ..drawPath(
        pino,
        _traco(const Color(0xFF8E1222).withValues(alpha: 0.5), 1),
      )
      // Furo branco com o "+" verde.
      ..drawCircle(
        const Offset(50, 41),
        14.5,
        Paint()..color = const Color(0xFFA3182A),
      )
      ..drawCircle(
        const Offset(50, 40),
        13.5,
        _gradiente(
          const RadialGradient(
            center: Alignment(-0.3, -0.4),
            colors: [Colors.white, Color(0xFFE4EBF8)],
          ),
          Rect.fromCircle(center: const Offset(50, 40), radius: 13.5),
        ),
      );

    final mais = Path.combine(
      PathOperation.union,
      Path()..addRRect(
        RRect.fromLTRBR(47.4, 32, 52.6, 48, const Radius.circular(1.5)),
      ),
      Path()..addRRect(
        RRect.fromLTRBR(42, 37.4, 58, 42.6, const Radius.circular(1.5)),
      ),
    );
    _emRelevo(
      canvas,
      mais,
      face: _gradiente(
        const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF6EF0B4), AppColors.verde],
        ),
        const Rect.fromLTRB(42, 32, 58, 48),
      ),
      lateral: const Color(0xFF0A6E45),
    );

    canvas.restore();
  }
}

// ---------------------------------------------------------------------------
// Olho
// ---------------------------------------------------------------------------

class _PintorOlho extends _PintorAnimado {
  _PintorOlho(super.ciclo);

  @override
  void desenhar(Canvas canvas, double t) {
    // Olha para um lado e para o outro; depois pisca.
    final olhar = t < 0.65 ? 10 * sin(2 * pi * t / 0.65) : 0.0;
    final piscada = _pulso(t - 0.78, 0.14);
    final abertura = 1 - 0.92 * piscada;

    final amendoa = Path()
      ..moveTo(6, 50)
      ..quadraticBezierTo(50, 6, 94, 50)
      ..quadraticBezierTo(50, 94, 6, 50)
      ..close();
    final iris = Offset(50 + olhar, 50);
    final contorno = _traco(AppColors.azulEscuro, 3.6);

    canvas
      ..save()
      ..translate(0, 50)
      ..scale(1, abertura)
      ..translate(0, -50)
      ..drawPath(
        amendoa.shift(const Offset(0, 3)),
        Paint()
          ..color = Colors.black.withValues(alpha: 0.25)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
      )
      ..drawPath(
        amendoa,
        _gradiente(
          const RadialGradient(
            center: Alignment(-0.2, -0.3),
            colors: [Colors.white, Color(0xFFF2F5FB), Color(0xFFC3CEE6)],
            stops: [0, 0.6, 1],
          ),
          const Rect.fromLTRB(6, 28, 94, 72),
        ),
      )
      ..save()
      ..clipPath(amendoa)
      ..drawCircle(
        iris,
        17,
        _gradiente(
          const RadialGradient(
            center: Alignment(-0.25, -0.3),
            colors: [
              Color(0xFFB5F3FF),
              Color(0xFF34B5FF),
              AppColors.azul,
              Color(0xFF0B3FC4),
            ],
            stops: [0, 0.35, 0.7, 1],
          ),
          Rect.fromCircle(center: iris, radius: 17),
        ),
      )
      ..drawCircle(iris, 17, _traco(const Color(0xFF0A2E99), 1.4))
      ..drawCircle(iris, 7.5, Paint()..color = const Color(0xFF0B1020))
      ..drawCircle(
        iris + const Offset(-6, -7),
        3.6,
        Paint()..color = Colors.white,
      )
      ..drawCircle(
        iris + const Offset(6, 6),
        1.6,
        Paint()..color = Colors.white.withValues(alpha: 0.8),
      )
      // Sombra da pálpebra de cima.
      ..drawRect(
        const Rect.fromLTRB(0, 20, 100, 44),
        _gradiente(
          LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.azulEscuro.withValues(alpha: 0.3),
              AppColors.azulEscuro.withValues(alpha: 0),
            ],
          ),
          const Rect.fromLTRB(0, 20, 100, 44),
        ),
      )
      ..restore()
      ..drawPath(amendoa, contorno);

    // Cílios.
    for (final (de, ate) in const [
      (Offset(50, 28), Offset(50, 18)),
      (Offset(31, 32.5), Offset(25.5, 24)),
      (Offset(69, 32.5), Offset(74.5, 24)),
    ]) {
      canvas.drawLine(de, ate, _traco(AppColors.azulEscuro, 3.2));
    }
    canvas.restore();
  }
}

// ---------------------------------------------------------------------------
// Cadeado
// ---------------------------------------------------------------------------

class _PintorCadeado extends _PintorAnimado {
  _PintorCadeado(super.ciclo);

  @override
  void desenhar(Canvas canvas, double t) {
    // Treme no começo do ciclo, como quem tenta abrir.
    final x = t / 0.3;
    final tremor = t < 0.3 ? 0.2 * sin(x * 6 * pi) * (1 - x) : 0.0;

    _sombraNoChao(canvas, const Offset(50, 93), 60, 6);
    canvas
      ..save()
      ..translate(50, 30)
      ..rotate(tremor)
      ..translate(-50, -30);

    final argola = Path()
      ..moveTo(34, 52)
      ..lineTo(34, 34)
      ..arcToPoint(const Offset(66, 34), radius: const Radius.circular(16))
      ..lineTo(66, 52);
    canvas
      ..drawPath(argola, _traco(const Color(0xFF4F5A70), 10.5))
      ..drawPath(
        argola,
        _traco(Colors.white, 7)
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF7F9FD), Color(0xFF9AA6BB)],
          ).createShader(const Rect.fromLTRB(28, 12, 72, 52)),
      )
      ..drawPath(
        argola.shift(const Offset(-1.3, -0.4)),
        _traco(Colors.white.withValues(alpha: 0.8), 1.4),
      );

    final corpo = Path()
      ..addRRect(RRect.fromLTRBR(22, 46, 78, 90, const Radius.circular(10)));
    _emRelevo(
      canvas,
      corpo,
      face: _gradiente(
        const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFE8A0), AppColors.ouro, Color(0xFFD08000)],
        ),
        const Rect.fromLTRB(22, 46, 78, 90),
      ),
      lateral: const Color(0xFF9A5600),
    );
    canvas
      ..save()
      ..clipPath(corpo)
      ..drawRect(
        const Rect.fromLTRB(22, 46, 78, 62),
        _gradiente(
          LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white.withValues(alpha: 0.5),
              Colors.white.withValues(alpha: 0),
            ],
          ),
          const Rect.fromLTRB(22, 46, 78, 62),
        ),
      )
      ..restore()
      ..drawPath(
        corpo,
        _traco(const Color(0xFF8A4A00).withValues(alpha: 0.5), 1),
      );

    // Fechadura.
    final fechadura = Path()
      ..addOval(Rect.fromCircle(center: const Offset(50, 63), radius: 6))
      ..addPolygon(const [
        Offset(47.4, 65),
        Offset(52.6, 65),
        Offset(54.2, 79),
        Offset(45.8, 79),
      ], true);
    canvas
      ..drawPath(
        fechadura.shift(const Offset(0, 1)),
        Paint()..color = const Color(0xFFFFF3C4),
      )
      ..drawPath(fechadura, Paint()..color = const Color(0xFF5A3200))
      ..restore();
  }
}

// ---------------------------------------------------------------------------
// Medalha do nível
// ---------------------------------------------------------------------------

/// Borda em estrela (selo) da medalha, no espaço de 100 x 100.
final Path _estrelaMedalha = Path()
  ..addPolygon([
    for (var k = 0; k < 24; k++)
      const Offset(50, 50) +
          Offset(cos(-pi / 2 + k * pi / 12), sin(-pi / 2 + k * pi / 12)) *
              (k.isEven ? 49 : 43.5),
  ], true);

class _PintorMedalha extends _Pintor100 {
  const _PintorMedalha(this.cor);

  final Color cor;

  @override
  void desenhar(Canvas canvas) {
    final claro = Color.lerp(cor, Colors.white, 0.65)!;
    final escuro = Color.lerp(cor, Colors.black, 0.45)!;
    const centro = Offset(50, 50);
    final disco = Rect.fromCircle(center: centro, radius: 37);

    canvas
      ..drawPath(
        _estrelaMedalha.shift(const Offset(0, 3)),
        Paint()
          ..color = Colors.black.withValues(alpha: 0.3)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      )
      ..drawPath(
        _estrelaMedalha,
        _gradiente(
          LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [claro, cor, escuro],
          ),
          const Rect.fromLTRB(0, 0, 100, 100),
        ),
      )
      ..drawPath(_estrelaMedalha, _traco(escuro.withValues(alpha: 0.6), 1.2))
      ..drawCircle(
        centro,
        37,
        _gradiente(
          RadialGradient(
            center: const Alignment(-0.3, -0.4),
            colors: [claro, cor, Color.lerp(cor, Colors.black, 0.22)!],
          ),
          disco,
        ),
      )
      // Aro chanfrado: claro em cima à esquerda, escuro embaixo.
      ..drawCircle(
        centro,
        37,
        _traco(Colors.white, 3)
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withValues(alpha: 0.95),
              Colors.white.withValues(alpha: 0),
              escuro.withValues(alpha: 0.7),
            ],
          ).createShader(disco),
      )
      ..drawCircle(centro, 31, _traco(escuro.withValues(alpha: 0.3), 1.4));
  }

  @override
  bool shouldRepaint(_PintorMedalha antigo) => antigo.cor != cor;
}

/// Faixa de brilho que atravessa a medalha no começo de cada ciclo.
class _PintorBrilhoMedalha extends _PintorAnimado {
  _PintorBrilhoMedalha(super.ciclo);

  @override
  void desenhar(Canvas canvas, double t) {
    if (t >= 0.45) return;
    final x = -30 + 160 * (t / 0.45);
    canvas
      ..save()
      ..clipPath(_estrelaMedalha)
      ..drawPath(
        Path()..addPolygon([
          Offset(x, 0),
          Offset(x + 14, 0),
          Offset(x - 16, 100),
          Offset(x - 30, 100),
        ], true),
        Paint()..color = Colors.white.withValues(alpha: 0.55),
      )
      ..restore();
  }
}

// ---------------------------------------------------------------------------
// Usuário bloqueado: placa de proibido com uma pessoa
// ---------------------------------------------------------------------------

class _PintorBloqueado extends _PintorAnimado {
  _PintorBloqueado(super.ciclo);

  static const _centro = Offset(50, 50);

  @override
  void desenhar(Canvas canvas, double t) {
    // Balança no começo do ciclo, como quem diz "não".
    final x = t / 0.32;
    final balanco = t < 0.32 ? 0.16 * sin(x * 6 * pi) * (1 - x) : 0.0;

    _sombraNoChao(canvas, const Offset(50, 96), 64, 6);
    canvas
      ..save()
      ..translate(_centro.dx, _centro.dy)
      ..rotate(balanco)
      ..translate(-_centro.dx, -_centro.dy);

    // Fundo claro da placa, com a pessoa (cinza) dentro.
    final dentro = Rect.fromCircle(center: _centro, radius: 38);
    canvas
      ..drawCircle(
        _centro,
        38,
        _gradiente(
          const RadialGradient(
            center: Alignment(-0.3, -0.4),
            colors: [Colors.white, Color(0xFFE3E9F5)],
          ),
          dentro,
        ),
      )
      ..save()
      ..clipPath(Path()..addOval(dentro));
    _pessoa(canvas, const Offset(50, 42), 1, const Color(0xFF8E9CBA));
    canvas.restore();

    // Aro e faixa diagonal, com espessura.
    final aro = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: _centro, radius: 47)),
      Path()..addOval(dentro),
    );
    // Faixa vertical girada 45°, recortada no círculo de dentro.
    final girar = Matrix4.identity()
      ..translateByDouble(_centro.dx, _centro.dy, 0, 1)
      ..rotateZ(-pi / 4)
      ..translateByDouble(-_centro.dx, -_centro.dy, 0, 1);
    final faixaInclinada = Path.combine(
      PathOperation.intersect,
      (Path()
            ..addRect(Rect.fromCenter(center: _centro, width: 11, height: 100)))
          .transform(girar.storage),
      Path()..addOval(dentro),
    );
    final placa = Path.combine(PathOperation.union, aro, faixaInclinada);

    _emRelevo(
      canvas,
      placa,
      face: _gradiente(
        const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFF8A94), AppColors.vermelho, Color(0xFFB81B2D)],
        ),
        const Rect.fromLTRB(3, 3, 97, 97),
      ),
      lateral: const Color(0xFF861020),
    );
    canvas
      // Reflexo no aro, em cima à esquerda.
      ..drawArc(
        Rect.fromCircle(center: _centro, radius: 43.5),
        pi * 1.05,
        pi * 0.45,
        false,
        _traco(Colors.white.withValues(alpha: 0.7), 2.2),
      )
      ..restore();
  }
}

// ---------------------------------------------------------------------------
// Adicionar pessoa
// ---------------------------------------------------------------------------

class _PintorAdicionarPessoa extends _PintorAnimado {
  _PintorAdicionarPessoa(super.ciclo);

  @override
  void desenhar(Canvas canvas, double t) {
    _sombraNoChao(canvas, const Offset(44, 90), 62, 6);
    _pessoa(canvas, const Offset(42, 36), 1.08, AppColors.ouro);

    // O "+" salta e solta uma onda.
    const centro = Offset(73, 70);
    final salto = _pulso(t, 0.3);
    final onda = t / 0.6;
    if (onda < 1) {
      canvas.drawCircle(
        centro,
        17 + 12 * onda,
        _traco(
          const Color(0xFF8BFFC9).withValues(alpha: 0.8 * (1 - onda)),
          1 + 2 * (1 - onda),
        ),
      );
    }

    canvas
      ..save()
      ..translate(centro.dx, centro.dy - 4 * salto)
      ..scale(1 + 0.18 * salto)
      ..translate(-centro.dx, -centro.dy);
    _orbe(
      canvas,
      centro: centro,
      raio: 17,
      moldura: const [Color(0xFFD2FFE8), Color(0xFF2ED68F), Color(0xFF087A4C)],
      face: const [Color(0xFF6EF0B4), AppColors.verde, Color(0xFF0B8F5B)],
    );
    final mais = Path.combine(
      PathOperation.union,
      Path()..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: centro, width: 5.6, height: 18),
          const Radius.circular(1.6),
        ),
      ),
      Path()..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: centro, width: 18, height: 5.6),
          const Radius.circular(1.6),
        ),
      ),
    );
    _emRelevo(
      canvas,
      mais,
      face: Paint()..color = Colors.white,
      lateral: const Color(0xFF0A6E45),
    );
    canvas.restore();
  }
}

// ---------------------------------------------------------------------------
// Lápis escrevendo
// ---------------------------------------------------------------------------

class _PintorLapis extends _PintorAnimado {
  _PintorLapis(super.ciclo);

  static const _inicio = 14.0;
  static const _fim = 40.0;
  static const _linhaY = 84.0;

  /// Ponto do rabisco em [p] (0 a 1): uma onda curta.
  static Offset _rabisco(double p) =>
      Offset(_inicio + (_fim - _inicio) * p, _linhaY + 3.2 * sin(p * 4 * pi));

  @override
  void desenhar(Canvas canvas, double t) {
    // Escreve na primeira metade; o traço some depois.
    final progresso = (t / 0.5).clamp(0.0, 1.0);
    final sumico = ((t - 0.6) / 0.25).clamp(0.0, 1.0);

    if (progresso > 0 && sumico < 1) {
      final linha = Path()..moveTo(_rabisco(0).dx, _rabisco(0).dy);
      for (var i = 1; i <= 30; i++) {
        final p = progresso * i / 30;
        final ponto = _rabisco(p);
        linha.lineTo(ponto.dx, ponto.dy);
      }
      canvas.drawPath(
        linha,
        _traco(AppColors.azul.withValues(alpha: 1 - sumico), 2.6),
      );
    }

    // A ponta acompanha o rabisco; depois volta ao começo.
    final volta = ((t - 0.5) / 0.3).clamp(0.0, 1.0);
    final ponta = Offset.lerp(
      _rabisco(progresso),
      _rabisco(0),
      Curves.easeInOut.transform(volta),
    )!;

    canvas
      ..save()
      ..translate(ponta.dx, ponta.dy)
      ..rotate(-pi / 4);
    _lapis(canvas);
    canvas.restore();
  }

  /// Lápis deitado no eixo x, com a ponta na origem.
  void _lapis(Canvas canvas) {
    const meia = 7.5;

    // Sombra do lápis no papel.
    canvas.drawRRect(
      RRect.fromLTRBR(4, -meia + 4, 70, meia + 4, const Radius.circular(4)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
    );

    // Madeira apontada e o grafite.
    final madeira = Path()
      ..moveTo(0, 0)
      ..lineTo(16, -meia)
      ..lineTo(16, meia)
      ..close();
    canvas
      ..drawPath(
        madeira,
        _gradiente(
          const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFBE3C0), Color(0xFFE0A96B)],
          ),
          const Rect.fromLTRB(0, -meia, 16, meia),
        ),
      )
      ..drawPath(
        Path()
          ..moveTo(0, 0)
          ..lineTo(5.5, -2.6)
          ..lineTo(5.5, 2.6)
          ..close(),
        Paint()..color = const Color(0xFF2B3042),
      );

    // Corpo em três faixas: parece um prisma de seis lados.
    const faixas = [
      (de: -meia, ate: -2.5, cor: Color(0xFFFFE38F)),
      (de: -2.5, ate: 2.5, cor: AppColors.ouro),
      (de: 2.5, ate: meia, cor: Color(0xFFD88300)),
    ];
    for (final faixa in faixas) {
      canvas.drawRect(
        Rect.fromLTRB(16, faixa.de, 56, faixa.ate),
        Paint()..color = faixa.cor,
      );
    }

    // Ponteira de metal e borracha.
    canvas
      ..drawRect(
        const Rect.fromLTRB(56, -meia, 63, meia),
        _gradiente(
          const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF4F7FC), Color(0xFF8A96AD)],
          ),
          const Rect.fromLTRB(56, -meia, 63, meia),
        ),
      )
      ..drawLine(
        const Offset(59.5, -meia),
        const Offset(59.5, meia),
        _traco(const Color(0xFF6B7890), 0.8),
      )
      ..drawRRect(
        RRect.fromLTRBAndCorners(
          63,
          -meia,
          71,
          meia,
          topRight: const Radius.circular(4),
          bottomRight: const Radius.circular(4),
        ),
        _gradiente(
          const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFB3C1), Color(0xFFE05470)],
          ),
          const Rect.fromLTRB(63, -meia, 71, meia),
        ),
      )
      ..drawLine(
        const Offset(17, -meia + 1),
        const Offset(70, -meia + 1),
        _traco(Colors.white.withValues(alpha: 0.6), 1),
      );
  }
}

// ---------------------------------------------------------------------------
// Erro
// ---------------------------------------------------------------------------

class _PintorErro extends _PintorAnimado {
  _PintorErro(super.ciclo);

  static const _centro = Offset(50, 50);

  @override
  void desenhar(Canvas canvas, double t) {
    for (final fase in [t, (t + 0.5) % 1]) {
      canvas.drawCircle(
        _centro,
        30 + 18 * fase,
        _traco(
          const Color(0xFFFF9AA2).withValues(alpha: 0.75 * (1 - fase)),
          1 + 2.5 * (1 - fase),
        ),
      );
    }

    final x = t / 0.25;
    final tremor = t < 0.25 ? 0.14 * sin(x * 6 * pi) * (1 - x) : 0.0;
    canvas
      ..save()
      ..translate(_centro.dx, _centro.dy)
      ..rotate(tremor)
      ..translate(-_centro.dx, -_centro.dy);

    _orbe(
      canvas,
      centro: _centro,
      raio: 30,
      moldura: const [Color(0xFFFFD0D5), Color(0xFFFF6B78), Color(0xFFA81A2A)],
      face: const [Color(0xFFFF9AA2), AppColors.vermelho, Color(0xFFC21F31)],
    );

    final exclamacao = Path()
      ..addRRect(RRect.fromLTRBR(45.5, 31, 54.5, 56, const Radius.circular(4)))
      ..addOval(Rect.fromCircle(center: const Offset(50, 65), radius: 5));
    _emRelevo(
      canvas,
      exclamacao,
      face: Paint()..color = Colors.white,
      lateral: const Color(0xFF861020),
    );
    canvas.restore();
  }
}

// ---------------------------------------------------------------------------
// Atualizar
// ---------------------------------------------------------------------------

class _PintorAtualizar extends _PintorAnimado {
  _PintorAtualizar(super.ciclo);

  static const _centro = Offset(50, 50);
  static const _raio = 30.0;

  @override
  void desenhar(Canvas canvas, double t) {
    final giro = 2 * pi * Curves.easeInOut.transform(t);

    // Primeiro a espessura (sempre para baixo), depois a face branca.
    _setas(canvas, giro, const Offset(1.4, 2), const Color(0xFF0B3FC4));
    _setas(canvas, giro, Offset.zero, Colors.white);
  }

  void _setas(Canvas canvas, double giro, Offset deslocamento, Color cor) {
    canvas
      ..save()
      ..translate(_centro.dx + deslocamento.dx, _centro.dy + deslocamento.dy)
      ..rotate(giro);
    final arco = Rect.fromCircle(center: Offset.zero, radius: _raio);
    final pincel = _traco(cor, 10)..strokeCap = StrokeCap.butt;

    for (final inicio in [0.0, pi]) {
      canvas.drawArc(arco, inicio + 0.25, pi * 0.62, false, pincel);

      // Ponta da seta no fim do arco.
      final fim = inicio + 0.25 + pi * 0.62;
      final base = Offset(cos(fim), sin(fim)) * _raio;
      final tangente = Offset(-sin(fim), cos(fim));
      final normal = Offset(cos(fim), sin(fim));
      canvas.drawPath(
        Path()..addPolygon([
          base + normal * 11,
          base - normal * 11,
          base + tangente * 13,
        ], true),
        Paint()..color = cor,
      );
    }
    canvas.restore();
  }
}
