part of 'icones_3d.dart';

/// Mostra um boneco de capacete "mentalizando" a criação da instância
/// enquanto [tarefa] (a gravação) roda, e devolve o resultado dela.
///
/// A cena leva cerca de 5 s (o boneco se concentra e a instância vai sendo
/// erguida num balão de pensamento) e termina com 2,3 s de comemoração
/// (clarão, fogos de artifício, confete, o boneco pulando), somando de 5 a 8
/// segundos. O confete continua caindo por cima da tela de baixo depois que
/// a cena fecha. Se a gravação demorar mais, o boneco continua
/// concentrado até ela acabar; se ela falhar ([sucesso] devolve false ou dá
/// erro), a cena fecha na hora, sem comemorar.
Future<T> mostrarCriacaoInstancia<T>(
  BuildContext context, {
  required String nome,
  required Future<T> tarefa,
  required bool Function(T resultado) sucesso,
}) async {
  HapticFeedback.selectionClick();

  await showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierLabel: 'Criando a instância $nome',
    barrierColor: const Color(0xE60B1020),
    transitionDuration: const Duration(milliseconds: 250),
    pageBuilder: (context, animacao, animacaoSecundaria) => _TelaCriacao(
      nome: nome,
      tarefa: tarefa,
      sucesso: (resultado) => sucesso(resultado as T),
    ),
    transitionBuilder: (context, animacao, animacaoSecundaria, child) =>
        FadeTransition(opacity: animacao, child: child),
  );

  return tarefa;
}

class _TelaCriacao extends StatefulWidget {
  const _TelaCriacao({
    required this.nome,
    required this.tarefa,
    required this.sucesso,
  });

  final String nome;
  final Future<Object?> tarefa;
  final bool Function(Object? resultado) sucesso;

  @override
  State<_TelaCriacao> createState() => _TelaCriacaoState();
}

class _TelaCriacaoState extends State<_TelaCriacao>
    with TickerProviderStateMixin {
  /// Duração da construção no balão, em segundos.
  static const _segundosConstrucao = 5.0;

  /// Duração da comemoração, em segundos.
  static const _segundosComemoracao = 2.3;

  /// Prédios "pousando" (segundos): uma vibração leve em cada um.
  static const _pousos = [2.9, 3.4, 3.9];

  late final AnimationController _construcao = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: (_segundosConstrucao * 1000).round()),
  );
  late final AnimationController _comemoracao = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: (_segundosComemoracao * 1000).round()),
  );

  /// Efeitos contínuos: luzes do capacete, ondas mentais, balão flutuando.
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  late final Listenable _tudo = Listenable.merge([
    _construcao,
    _comemoracao,
    _loop,
  ]);

  bool _configurado = false;
  bool _reduzirAnimacoes = false;
  bool _gravou = false;
  bool _fechou = false;
  var _proximoPouso = 0;
  var _proximoEstouro = 0;

  @override
  void initState() {
    super.initState();
    _comemoracao.addListener(_vibrarNosEstouros);
    _construcao
      ..addListener(_vibrarNosPousos)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) _talvezComemorar();
      });

    widget.tarefa.then(
      (resultado) {
        if (!mounted) return;
        if (widget.sucesso(resultado)) {
          _gravou = true;
          _talvezComemorar();
        } else {
          _fechar();
        }
      },
      // O erro chega a quem chamou pelo próprio Future; aqui só fecha.
      onError: (Object _) => _fechar(),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_configurado) return;
    _configurado = true;

    _reduzirAnimacoes = MediaQuery.disableAnimationsOf(context);
    if (_reduzirAnimacoes) {
      // Sem a cena longa: mostra a instância pronta e espera a gravação.
      _construcao.value = 1;
      return;
    }
    _construcao.forward();
    _loop.repeat();
  }

  void _vibrarNosPousos() {
    final segundos = _construcao.value * _segundosConstrucao;
    if (_proximoPouso < _pousos.length && segundos >= _pousos[_proximoPouso]) {
      _proximoPouso++;
      HapticFeedback.lightImpact();
    }
  }

  void _vibrarNosEstouros() {
    final segundos = _comemoracao.value * _segundosComemoracao;
    final estouros = _PintorFogos.estouros;
    if (_proximoEstouro < estouros.length &&
        segundos >= estouros[_proximoEstouro]) {
      _proximoEstouro++;
      HapticFeedback.lightImpact();
    }
  }

  /// Comemora só quando a construção terminou E a gravação deu certo.
  Future<void> _talvezComemorar() async {
    if (!_gravou || !_construcao.isCompleted || _comemoracao.value > 0) {
      return;
    }

    HapticFeedback.heavyImpact();
    if (_reduzirAnimacoes) {
      _comemoracao.value = 1;
      await Future<void>.delayed(const Duration(milliseconds: 1200));
    } else {
      // Fica por cima de tudo e continua caindo depois que a cena fecha.
      soltarConfete(context);
      await _comemoracao.forward();
      await Future<void>.delayed(const Duration(milliseconds: 150));
    }
    _fechar();
  }

  void _fechar() {
    if (_fechou || !mounted) return;
    _fechou = true;
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _construcao.dispose();
    _comemoracao.dispose();
    _loop.dispose();
    super.dispose();
  }

  String get _etapaAtual {
    if (_comemoracao.value > 0) return 'Instância criada!';
    final segundos = _construcao.value * _segundosConstrucao;
    if (_construcao.isCompleted) return 'Finalizando o cadastro...';
    if (segundos < 1.2) return 'Colocando o capacete da criação...';
    if (segundos < 1.9) return 'Mentalizando o município...';
    if (segundos < 3.9) return 'Erguendo a instância...';
    return 'Acendendo as luzes...';
  }

  /// Barra de XP: vai até 90% na construção e completa logo no início da
  /// comemoração, junto com o "Instância criada!".
  double get _progresso => _comemoracao.value > 0
      ? 0.9 +
            0.1 * (_comemoracao.value * _segundosComemoracao / 0.4).clamp(0, 1)
      : 0.9 * _construcao.value;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Não dá para sair no meio da gravação.
      canPop: false,
      child: Material(
        type: MaterialType.transparency,
        child: Stack(
          children: [
            // Fundo opaco: a cena ocupa a tela inteira.
            Positioned.fill(
              child: CustomPaint(
                painter: _PintorFundo(comemoracao: _comemoracao, loop: _loop),
              ),
            ),
            _cena(),
            // Clarão e fogos de artifício pela tela toda.
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _PintorFogos(comemoracao: _comemoracao),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cena() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 28),
        child: AnimatedBuilder(
          animation: _tudo,
          builder: (context, cena) => Column(
            children: [
              // O boneco e o balão crescem até ocupar o espaço livre.
              Expanded(
                child: FittedBox(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      cena!,
                      _MaisUm(
                        segundos: _comemoracao.value * _segundosComemoracao,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: 320,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _Titulo(comemorando: _comemoracao.value > 0),
                      const SizedBox(height: 8),
                      Pilula(
                        texto: widget.nome.toUpperCase(),
                        cor: AppColors.azul,
                        solida: true,
                      ),
                      const SizedBox(height: 18),
                      Semantics(
                        liveRegion: true,
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          child: Text(
                            _etapaAtual,
                            key: ValueKey(_etapaAtual),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: _comemoracao.value > 0
                                  ? const Color(0xFF6EF0B4)
                                  : Colors.white.withValues(alpha: 0.9),
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _BarraXp(progresso: _progresso),
                    ],
                  ),
                ),
              ),
            ],
          ),
          child: ExcludeSemantics(
            child: CustomPaint(
              size: const Size(300, 300 * 290 / 200),
              painter: _PintorCriacao(
                construcao: _construcao,
                comemoracao: _comemoracao,
                loop: _loop,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Criando a instância" que vira um "Parabéns!" dourado, saltando.
class _Titulo extends StatelessWidget {
  const _Titulo({required this.comemorando});

  final bool comemorando;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 450),
      // O título antigo some rápido para não encavalar com o novo.
      reverseDuration: const Duration(milliseconds: 120),
      switchInCurve: Curves.elasticOut,
      transitionBuilder: (child, animacao) =>
          ScaleTransition(scale: animacao, child: child),
      child: comemorando
          ? ShaderMask(
              key: const ValueKey('parabens'),
              shaderCallback: (area) => const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFFF3B0), AppColors.ouro, Color(0xFFFF9F1C)],
              ).createShader(area),
              child: const Text(
                'Parabéns!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  height: 1.1,
                ),
              ),
            )
          : const Text(
              'Criando a instância',
              key: ValueKey('criando'),
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w900,
                height: 1.4,
              ),
            ),
    );
  }
}

/// Selo "+1 INSTÂNCIA" que salta do balão e sobe, como pontos num jogo.
class _MaisUm extends StatelessWidget {
  const _MaisUm({required this.segundos});

  final double segundos;

  @override
  Widget build(BuildContext context) {
    final aparece = _etapa(segundos, 0.3, 0.7);
    if (aparece <= 0) return const SizedBox.shrink();
    final some = 1 - _etapa(segundos, 1.8, 2.3, Curves.easeIn);
    final subida = _etapa(segundos, 0.3, 2.3, Curves.easeOut);

    return Positioned(
      right: 6,
      top: 46 - 40 * subida,
      child: Opacity(
        opacity: some.clamp(0.0, 1.0),
        child: Transform.scale(
          scale: aparece,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFE27A), AppColors.ouro],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(
                  color: AppColors.ouro.withValues(alpha: 0.7),
                  blurRadius: 14,
                ),
              ],
            ),
            child: const Text(
              '+1 INSTÂNCIA',
              style: TextStyle(
                color: AppColors.texto,
                fontSize: 13,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.6,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Barra de progresso no estilo "XP" de jogo, com a porcentagem.
class _BarraXp extends StatelessWidget {
  const _BarraXp({required this.progresso});

  final double progresso;

  @override
  Widget build(BuildContext context) {
    final completa = progresso >= 1;

    return Row(
      children: [
        Expanded(
          child: Container(
            height: 16,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: progresso.clamp(0.02, 1.0),
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: completa
                        ? AppColors.gradienteVerde
                        : const LinearGradient(
                            colors: [AppColors.ciano, AppColors.azul],
                          ),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: (completa ? AppColors.verde : AppColors.ciano)
                            .withValues(alpha: 0.6),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 44,
          child: Text(
            '${(progresso * 100).round()}%',
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }
}

/// Valor de 0 a 1 de uma etapa que vai de [inicio] a [fim] (em segundos).
double _etapa(
  double agora,
  double inicio,
  double fim, [
  Curve curva = Curves.easeOutBack,
]) {
  if (agora <= inicio) return 0;
  if (agora >= fim) return 1;
  return curva.transform((agora - inicio) / (fim - inicio));
}

/// A cena inteira, num espaço de 200 x 290: o boneco embaixo à esquerda e o
/// balão de pensamento em cima à direita.
class _PintorCriacao extends CustomPainter {
  _PintorCriacao({
    required this.construcao,
    required this.comemoracao,
    required this.loop,
  }) : super(repaint: Listenable.merge([construcao, comemoracao, loop]));

  final Animation<double> construcao;
  final Animation<double> comemoracao;
  final Animation<double> loop;

  static const _cabeca = Offset(76, 222);
  static const _antena = Offset(76, 150);
  static const _centroBalao = Offset(118, 78);

  static final Path _balao =
      [
        (const Offset(70, 86), 30.0),
        (const Offset(100, 58), 38.0),
        (const Offset(146, 62), 34.0),
        (const Offset(166, 92), 24.0),
        (const Offset(128, 104), 28.0),
        (const Offset(88, 108), 22.0),
      ].fold(
        Path(),
        (balao, circulo) => Path.combine(
          PathOperation.union,
          balao,
          Path()
            ..addOval(Rect.fromCircle(center: circulo.$1, radius: circulo.$2)),
        ),
      );

  @override
  void paint(Canvas canvas, Size size) {
    final s = construcao.value * _TelaCriacaoState._segundosConstrucao;
    // Comemoração em segundos (0 = ainda não começou).
    final festa = comemoracao.value * _TelaCriacaoState._segundosComemoracao;
    final l = loop.value;

    canvas
      ..save()
      ..scale(size.width / 200, size.height / 290);

    // A comemoração vaza do desenho e se espalha pela tela toda...
    _brilhoDeFundo(canvas, festa);
    _raios(canvas, festa);
    _ondaDeChoque(canvas, festa);

    // ...mas o boneco é cortado na altura do peito.
    canvas.clipRect(const Rect.fromLTRB(-20, -20, 220, 290));
    _ondasMentais(canvas, s, festa, l);
    _bolinhas(canvas, s);
    _balaoComCidade(canvas, s, festa, l);

    // Pulos de alegria, cada vez mais baixos.
    final pulo = festa > 0 && festa < 1.6
        ? 16 * sin(pi * festa / 0.4).abs() * (1 - festa / 1.6)
        : 0.0;
    canvas
      ..save()
      ..translate(0, -pulo);
    _boneco(canvas, s, festa, l);
    canvas.restore();

    _vitoria(canvas, festa);

    canvas.restore();
  }

  // -------------------------------------------------------------------------
  // Pensamento
  // -------------------------------------------------------------------------

  void _ondasMentais(Canvas canvas, double s, double festa, double l) {
    final forca =
        _etapa(s, 0.9, 1.3, Curves.easeOut) *
        (1 - _etapa(festa, 0, 0.3, Curves.linear));
    if (forca <= 0) return;

    for (var i = 0; i < 3; i++) {
      final fase = (l + i / 3) % 1;
      canvas.drawArc(
        Rect.fromCircle(center: _antena, radius: 10 + 34 * fase),
        -pi * 0.62,
        pi * 0.5,
        false,
        _traco(
          AppColors.ciano.withValues(alpha: 0.85 * (1 - fase) * forca),
          2.6,
        ),
      );
    }
  }

  void _bolinhas(Canvas canvas, double s) {
    for (final (centro, raio, inicio) in const [
      (Offset(90, 142), 5.0, 0.9),
      (Offset(101, 131), 8.0, 1.0),
    ]) {
      final aparece = _etapa(s, inicio, inicio + 0.3);
      if (aparece <= 0) continue;
      canvas
        ..drawCircle(centro, raio * aparece, Paint()..color = Colors.white)
        ..drawCircle(
          centro,
          raio * aparece,
          _traco(const Color(0xFFBFD3FF), 1.6),
        );
    }
  }

  void _balaoComCidade(Canvas canvas, double s, double festa, double l) {
    final aparece = _etapa(s, 1.15, 1.7);
    if (aparece <= 0) return;

    canvas
      ..save()
      ..translate(0, 2 * sin(2 * pi * l))
      ..translate(_centroBalao.dx, _centroBalao.dy)
      ..scale(aparece)
      ..translate(-_centroBalao.dx, -_centroBalao.dy)
      ..drawPath(
        _balao.shift(const Offset(0, 4)),
        Paint()
          ..color = Colors.black.withValues(alpha: 0.3)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      )
      ..drawPath(
        _balao,
        _gradiente(
          const RadialGradient(
            center: Alignment(-0.3, -0.4),
            colors: [Colors.white, Color(0xFFE6EEFF)],
          ),
          const Rect.fromLTRB(40, 20, 190, 132),
        ),
      )
      ..save()
      ..clipPath(_balao)
      // A instância sendo erguida dentro do pensamento.
      ..translate(_centroBalao.dx - 43, _centroBalao.dy - 46)
      ..scale(0.86);
    _PintorCidade.cena(
      canvas,
      terreno: _etapa(s, 1.7, 2.1),
      torre: _etapa(s, 2.1, 2.9),
      esquerda: _etapa(s, 2.7, 3.4),
      direita: _etapa(s, 3.2, 3.9),
      luzes: _etapa(s, 3.8, 4.5, Curves.linear),
      bandeira: _etapa(s, 4.3, 4.8, Curves.easeOutCubic),
    );
    if (festa > 0) {
      canvas.drawPath(
        _balao,
        _traco(
          AppColors.verde.withValues(
            alpha: 0.6 * _etapa(festa, 0, 0.3, Curves.easeOut),
          ),
          9,
        )..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
    }
    canvas
      ..restore()
      ..drawPath(
        _balao,
        _traco(
          Color.lerp(
            const Color(0xFFBFD3FF),
            AppColors.verde,
            _etapa(festa, 0, 0.3, Curves.easeOut),
          )!,
          2.2 + 1.2 * _etapa(festa, 0, 0.3, Curves.easeOut),
        ),
      )
      ..restore();
  }

  // -------------------------------------------------------------------------
  // Boneco
  // -------------------------------------------------------------------------

  void _boneco(Canvas canvas, double s, double festa, double l) {
    _corpo(canvas);
    _rosto(canvas, festa);
    _capacete(canvas, s, festa, l);
    _bracos(canvas, s, festa);
  }

  void _corpo(Canvas canvas) {
    final camisa = RRect.fromLTRBAndCorners(
      26,
      256,
      126,
      330,
      topLeft: const Radius.circular(34),
      topRight: const Radius.circular(34),
    );
    canvas
      ..drawRect(
        const Rect.fromLTRB(66, 246, 86, 262),
        Paint()..color = const Color(0xFFE9A77E),
      )
      ..drawRRect(
        camisa,
        _gradiente(
          const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF7FB2FF), AppColors.azul, AppColors.azulEscuro],
          ),
          camisa.outerRect,
        ),
      )
      ..drawArc(
        Rect.fromCenter(center: const Offset(76, 258), width: 26, height: 14),
        0,
        pi,
        false,
        _traco(Colors.white.withValues(alpha: 0.85), 2.4),
      );

    // Emblema de estrela no peito.
    final estrela = Path()
      ..addPolygon([
        for (var i = 0; i < 10; i++)
          const Offset(100, 280) +
              Offset(cos(-pi / 2 + i * pi / 5), sin(-pi / 2 + i * pi / 5)) *
                  (i.isEven ? 7 : 3),
      ], true);
    canvas
      ..drawCircle(const Offset(100, 280), 9.5, Paint()..color = Colors.white)
      ..drawPath(estrela, Paint()..color = AppColors.ouro);
  }

  void _rosto(Canvas canvas, double festa) {
    final rosto = Rect.fromCircle(center: _cabeca, radius: 34);
    final escuro = Paint()..color = const Color(0xFF2E1E14);

    canvas
      ..drawOval(
        rosto,
        _gradiente(
          const RadialGradient(
            center: Alignment(-0.3, -0.35),
            colors: [Color(0xFFFFE6CF), Color(0xFFF5B98F), Color(0xFFD8875A)],
          ),
          rosto,
        ),
      )
      // Bochechas.
      ..drawCircle(
        const Offset(56, 236),
        5.5,
        Paint()..color = const Color(0xFFFF8A94).withValues(alpha: 0.4),
      )
      ..drawCircle(
        const Offset(96, 236),
        5.5,
        Paint()..color = const Color(0xFFFF8A94).withValues(alpha: 0.4),
      );

    if (festa <= 0) {
      // Concentrado: olhos fechados, sobrancelhas franzidas e a pontinha
      // da língua de fora.
      final traco = _traco(const Color(0xFF2E1E14), 2.4);
      canvas
        ..drawArc(
          Rect.fromCenter(center: const Offset(64, 226), width: 12, height: 8),
          0,
          pi,
          false,
          traco,
        )
        ..drawArc(
          Rect.fromCenter(center: const Offset(88, 226), width: 12, height: 8),
          0,
          pi,
          false,
          traco,
        )
        ..drawLine(const Offset(57, 216), const Offset(69, 219), traco)
        ..drawLine(const Offset(95, 216), const Offset(83, 219), traco)
        ..drawOval(
          Rect.fromCenter(center: const Offset(81, 244), width: 7, height: 6),
          Paint()..color = const Color(0xFFFF6F8A),
        )
        ..drawLine(const Offset(70, 242), const Offset(83, 242), traco);
    } else {
      // Conseguiu: olhos abertos e sorrisão.
      for (final x in [64.0, 88.0]) {
        canvas
          ..drawCircle(Offset(x, 225), 4, escuro)
          ..drawCircle(
            Offset(x - 1.3, 223.6),
            1.4,
            Paint()..color = Colors.white,
          );
      }
      final boca = Path()
        ..moveTo(64, 236)
        ..quadraticBezierTo(76, 254, 88, 236)
        ..close();
      canvas
        ..drawPath(boca, Paint()..color = const Color(0xFF8A2A2A))
        ..save()
        ..clipPath(boca)
        ..drawOval(
          Rect.fromCenter(center: const Offset(76, 248), width: 14, height: 9),
          Paint()..color = const Color(0xFFFF6F8A),
        )
        ..restore();
    }
  }

  void _capacete(Canvas canvas, double s, double festa, double l) {
    final cupula = Path()
      ..addArc(
        Rect.fromCenter(center: const Offset(76, 208), width: 86, height: 80),
        pi,
        pi,
      )
      ..close();
    const area = Rect.fromLTRB(33, 168, 119, 208);

    canvas
      ..drawPath(
        cupula,
        _gradiente(
          const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white, Color(0xFFDCE4F5), Color(0xFF8E9CBA)],
          ),
          area,
        ),
      )
      ..save()
      ..clipPath(cupula)
      ..drawOval(
        const Rect.fromLTRB(42, 172, 82, 194),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.75)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      )
      ..restore()
      ..drawPath(
        cupula,
        _traco(const Color(0xFF5B6B8C).withValues(alpha: 0.5), 1),
      );

    // Faixa com luzes de "scanner" (liga no começo e corre de um lado ao
    // outro; na comemoração, todas verdes).
    final faixa = RRect.fromLTRBR(31, 200, 121, 215, const Radius.circular(7));
    canvas
      ..drawRRect(
        faixa.shift(const Offset(0, 2)),
        Paint()..color = const Color(0xFF0A2A80),
      )
      ..drawRRect(
        faixa,
        _gradiente(
          const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF6E9BFF), AppColors.azul, AppColors.azulEscuro],
          ),
          faixa.outerRect,
        ),
      );
    final ligado = _etapa(s, 0.3, 0.8, Curves.easeOut);
    final vez = (l * 5).floor() % 5;
    for (var i = 0; i < 5; i++) {
      final centro = Offset(48 + i * 14.0, 207.5);
      final aceso = festa > 0 || i == vez;
      final cor = festa > 0
          ? const Color(0xFF6EF0B4)
          : (aceso ? AppColors.ciano : const Color(0xFF7FA6FF));
      if (aceso && ligado > 0) {
        canvas.drawCircle(
          centro,
          6,
          Paint()
            ..color = cor.withValues(alpha: 0.8 * ligado)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
        );
      }
      canvas.drawCircle(
        centro,
        3,
        Paint()..color = Color.lerp(const Color(0xFF0B2E8F), cor, ligado)!,
      );
    }

    // Eletrodos nas laterais.
    for (final x in [31.0, 121.0]) {
      final eletrodo = Rect.fromCircle(center: Offset(x, 208), radius: 8.5);
      canvas
        ..drawOval(
          eletrodo,
          _gradiente(
            const RadialGradient(
              center: Alignment(-0.3, -0.4),
              colors: [Colors.white, Color(0xFFB8C4DA), Color(0xFF6B7890)],
            ),
            eletrodo,
          ),
        )
        ..drawCircle(
          Offset(x, 208),
          3.2,
          Paint()
            ..color = Color.lerp(
              AppColors.azulEscuro,
              AppColors.ciano,
              ligado,
            )!,
        );
    }

    // Antena com a bolinha brilhando no ritmo do pensamento.
    final pulso = 0.5 + 0.5 * sin(2 * pi * l);
    final corBolinha = festa > 0 ? AppColors.verde : AppColors.ouro;
    canvas
      ..drawLine(
        const Offset(76, 169),
        _antena + const Offset(0, 4),
        _traco(const Color(0xFF8E9CBA), 3),
      )
      ..drawCircle(
        _antena,
        10 + 3 * pulso,
        Paint()
          ..color = corBolinha.withValues(alpha: ligado * (0.35 + 0.35 * pulso))
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      )
      ..drawCircle(
        _antena,
        6.5,
        _gradiente(
          RadialGradient(
            center: const Alignment(-0.35, -0.4),
            colors: [
              Colors.white,
              Color.lerp(corBolinha, Colors.white, 0.3)!,
              Color.lerp(corBolinha, Colors.black, 0.25)!,
            ],
          ),
          Rect.fromCircle(center: _antena, radius: 6.5),
        ),
      );
  }

  void _bracos(Canvas canvas, double s, double festa) {
    // Poses do braço esquerdo (o direito é o espelho): parado, com as mãos
    // no capacete (pensando) e com os braços para cima (comemorando).
    const parado = (cotovelo: Offset(30, 300), mao: Offset(40, 320));
    const pensando = (cotovelo: Offset(14, 248), mao: Offset(33, 208));
    const comemorando = (cotovelo: Offset(8, 226), mao: Offset(20, 176));

    final subir = _etapa(s, 0.5, 1.1, Curves.easeOutCubic);
    final vibrar = _etapa(festa, 0, 0.45);
    // Na comemoração, as mãos acenam.
    final aceno = festa > 0 ? 5 * sin(2 * pi * festa / 0.5) : 0.0;

    Offset pose(Offset a, Offset b, Offset c) =>
        Offset.lerp(Offset.lerp(a, b, subir)!, c, vibrar)!;

    final cotovelo = pose(
      parado.cotovelo,
      pensando.cotovelo,
      comemorando.cotovelo,
    );
    final mao =
        pose(parado.mao, pensando.mao, comemorando.mao) + Offset(aceno, 0);

    for (final lado in [1.0, -1.0]) {
      Offset espelho(Offset p) => lado > 0 ? p : Offset(152 - p.dx, p.dy);
      final ombro = espelho(const Offset(42, 272));
      final braco = Path()
        ..moveTo(ombro.dx, ombro.dy)
        ..quadraticBezierTo(
          espelho(cotovelo).dx,
          espelho(cotovelo).dy,
          espelho(mao).dx,
          espelho(mao).dy,
        );
      canvas
        ..drawPath(braco, _traco(AppColors.azulEscuro, 17))
        ..drawPath(braco, _traco(AppColors.azul, 13))
        ..drawCircle(
          espelho(mao),
          9.5,
          _gradiente(
            const RadialGradient(
              center: Alignment(-0.3, -0.4),
              colors: [Color(0xFFFFE6CF), Color(0xFFF0AE84)],
            ),
            Rect.fromCircle(center: espelho(mao), radius: 9.5),
          ),
        )
        ..drawCircle(
          espelho(mao),
          9.5,
          _traco(const Color(0xFFC77A50).withValues(alpha: 0.6), 1),
        );
    }
  }

  // -------------------------------------------------------------------------
  // Comemoração
  // -------------------------------------------------------------------------

  void _vitoria(Canvas canvas, double festa) {
    if (festa <= 0) return;

    // Estrelinhas saindo do balão, em duas ondas.
    for (final (inicio, quantidade, giro, distancia) in const [
      (0.0, 10, 0.3, 64.0),
      (0.55, 12, 0.0, 74.0),
    ]) {
      final p = (festa - inicio) / 1.3;
      if (p <= 0 || p >= 1) continue;
      for (var i = 0; i < quantidade; i++) {
        final angulo = i * 2 * pi / quantidade + giro;
        final centro =
            _centroBalao +
            Offset(cos(angulo), sin(angulo) * 0.75) *
                (distancia + 46 * Curves.easeOut.transform(p));
        final tamanho = (i.isEven ? 8.0 : 5.5) * _pulso(p, 1);
        if (tamanho <= 0.3) continue;
        final cor = [
          AppColors.ouro,
          Colors.white,
          AppColors.ciano,
          const Color(0xFFFF6FD8),
        ][i % 4];
        _brilhinho(canvas, centro, tamanho, cor);
      }
    }

    // Selo verde de "pronto".
    final selo = _etapa(festa, 0.1, 0.6);
    if (selo <= 0) return;
    const centro = Offset(168, 120);
    canvas
      ..save()
      ..translate(centro.dx, centro.dy)
      ..scale(selo)
      ..translate(-centro.dx, -centro.dy);
    _orbe(
      canvas,
      centro: centro,
      raio: 17,
      moldura: const [Color(0xFFD2FFE8), Color(0xFF2ED68F), Color(0xFF087A4C)],
      face: const [Color(0xFF6EF0B4), AppColors.verde, Color(0xFF0B8F5B)],
    );
    final check = Path()
      ..moveTo(160, 120)
      ..lineTo(166, 126)
      ..lineTo(177, 114);
    Paint traco(Color cor) => _traco(cor, 4.6);
    _emRelevo(
      canvas,
      check,
      face: traco(Colors.white),
      lateral: const Color(0xFF0A6E45),
      pincel: traco,
    );
    canvas.restore();
  }

  /// Clarão colorido em volta do balão, do tamanho da tela.
  void _brilhoDeFundo(Canvas canvas, double festa) {
    final forca = _etapa(festa, 0, 0.4, Curves.easeOut);
    if (forca <= 0) return;

    const raio = 460.0;
    canvas.drawCircle(
      _centroBalao,
      raio,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.ouro.withValues(alpha: 0.32 * forca),
            AppColors.roxo.withValues(alpha: 0.26 * forca),
            AppColors.roxo.withValues(alpha: 0),
          ],
          stops: const [0, 0.35, 1],
        ).createShader(Rect.fromCircle(center: _centroBalao, radius: raio)),
    );
  }

  /// Raios de luz dourados girando atrás do balão, até as bordas da tela.
  void _raios(Canvas canvas, double festa) {
    final forca = _etapa(festa, 0, 0.35, Curves.easeOut);
    if (forca <= 0) return;

    const quantidade = 16;
    const raio = 700.0;
    final passo = 2 * pi / quantidade;
    // Já com o canvas no centro do balão: o gradiente é em volta da origem.
    final pincel = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.ouro.withValues(alpha: 0.55 * forca),
          AppColors.ouro.withValues(alpha: 0.2 * forca),
          AppColors.ouro.withValues(alpha: 0),
        ],
        stops: const [0, 0.4, 1],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: raio));

    canvas
      ..save()
      ..translate(_centroBalao.dx, _centroBalao.dy)
      ..rotate(festa * 0.7);
    for (var i = 0; i < quantidade; i++) {
      final angulo = i * passo;
      canvas.drawPath(
        Path()
          ..moveTo(0, 0)
          ..lineTo(
            cos(angulo - passo / 4) * raio,
            sin(angulo - passo / 4) * raio,
          )
          ..lineTo(
            cos(angulo + passo / 4) * raio,
            sin(angulo + passo / 4) * raio,
          )
          ..close(),
        pincel,
      );
    }
    canvas.restore();
  }

  /// Duas ondas de choque saindo do balão e varrendo a tela toda.
  void _ondaDeChoque(Canvas canvas, double festa) {
    for (final inicio in const [0.0, 0.18]) {
      final p = (festa - inicio) / 0.9;
      if (p <= 0 || p >= 1) continue;
      canvas.drawCircle(
        _centroBalao,
        30 + 520 * Curves.easeOut.transform(p),
        _traco(
          Color.lerp(
            Colors.white,
            AppColors.ouro,
            p,
          )!.withValues(alpha: 0.85 * (1 - p)),
          7 * (1 - p) + 1,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(_PintorCriacao antigo) =>
      antigo.construcao != construcao ||
      antigo.comemoracao != comemoracao ||
      antigo.loop != loop;
}

/// Estrelinha de quatro pontas com um halo, para os brilhos da comemoração.
void _brilhinho(Canvas canvas, Offset centro, double tamanho, Color cor) {
  final estrela = Path()
    ..moveTo(centro.dx, centro.dy - tamanho)
    ..quadraticBezierTo(centro.dx, centro.dy, centro.dx + tamanho, centro.dy)
    ..quadraticBezierTo(centro.dx, centro.dy, centro.dx, centro.dy + tamanho)
    ..quadraticBezierTo(centro.dx, centro.dy, centro.dx - tamanho, centro.dy)
    ..quadraticBezierTo(centro.dx, centro.dy, centro.dx, centro.dy - tamanho)
    ..close();
  canvas
    ..drawCircle(
      centro,
      tamanho * 0.7,
      Paint()
        ..color = cor.withValues(alpha: 0.6)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, tamanho * 0.5),
    )
    ..drawPath(estrela, Paint()..color = cor);
}

/// Fundo da cena, em tela cheia: céu escuro com estrelinhas piscando que
/// esquenta na comemoração, com brilhos coloridos espalhados pela tela.
class _PintorFundo extends CustomPainter {
  _PintorFundo({required this.comemoracao, required this.loop})
    : super(repaint: Listenable.merge([comemoracao, loop]));

  final Animation<double> comemoracao;
  final Animation<double> loop;

  /// Estrelas do céu: posição (fração da tela), fase do pisca e raio.
  static final _estrelas = () {
    final sorteio = Random(7);
    return [
      for (var i = 0; i < 48; i++)
        (
          x: sorteio.nextDouble(),
          y: sorteio.nextDouble(),
          fase: sorteio.nextDouble(),
          raio: 0.7 + sorteio.nextDouble() * 1.3,
        ),
    ];
  }();

  /// Brilhos da comemoração: posição, quando acendem (s), tamanho e cor.
  static final _brilhos = () {
    final sorteio = Random(11);
    const cores = [
      AppColors.ouro,
      Colors.white,
      AppColors.ciano,
      Color(0xFFFF6FD8),
    ];
    return [
      for (var i = 0; i < 28; i++)
        (
          x: 0.04 + sorteio.nextDouble() * 0.92,
          y: 0.03 + sorteio.nextDouble() * 0.94,
          inicio: 0.15 + sorteio.nextDouble() * 1.4,
          tamanho: 6 + sorteio.nextDouble() * 8,
          cor: cores[i % cores.length],
        ),
    ];
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final festa = comemoracao.value * _TelaCriacaoState._segundosComemoracao;
    final calor = _etapa(festa, 0, 0.5, Curves.easeOut);

    final tela = Offset.zero & size;
    canvas.drawRect(
      tela,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -0.3),
          radius: 1.2,
          colors: [
            Color.lerp(
              const Color(0xFF1F2C66),
              const Color(0xFF3B2470),
              calor,
            )!,
            const Color(0xFF0B1020),
          ],
        ).createShader(tela),
    );

    final l = loop.value;
    for (final estrela in _estrelas) {
      final pisca = 0.5 + 0.5 * sin(2 * pi * (l + estrela.fase));
      canvas.drawCircle(
        Offset(estrela.x * size.width, estrela.y * size.height),
        estrela.raio,
        Paint()..color = Colors.white.withValues(alpha: 0.12 + 0.38 * pisca),
      );
    }

    if (festa <= 0) return;
    for (final brilho in _brilhos) {
      final p = (festa - brilho.inicio) / 0.6;
      if (p <= 0 || p >= 1) continue;
      _brilhinho(
        canvas,
        Offset(brilho.x * size.width, brilho.y * size.height),
        brilho.tamanho * sin(pi * p),
        brilho.cor,
      );
    }
  }

  @override
  bool shouldRepaint(_PintorFundo antigo) =>
      antigo.comemoracao != comemoracao || antigo.loop != loop;
}

/// Clarão e fogos de artifício pela tela toda, na comemoração.
class _PintorFogos extends CustomPainter {
  _PintorFogos({required this.comemoracao}) : super(repaint: comemoracao);

  final Animation<double> comemoracao;

  /// Cada fogo: posição do estouro (fração da tela), quando sobe (s) e cor.
  static const _fogos = [
    (x: 0.22, y: 0.16, sobe: 0.05, cor: AppColors.ouro),
    (x: 0.80, y: 0.13, sobe: 0.3, cor: AppColors.ciano),
    (x: 0.50, y: 0.07, sobe: 0.6, cor: Color(0xFFFF6FD8)),
    (x: 0.14, y: 0.40, sobe: 0.85, cor: AppColors.verde),
    (x: 0.86, y: 0.36, sobe: 1.05, cor: AppColors.roxo),
  ];

  static const _subida = 0.35;
  static const _vida = 1.1;
  static const _faiscas = 26;

  /// Momentos dos estouros (s), para a vibração.
  static final estouros = [for (final fogo in _fogos) fogo.sobe + _subida];

  @override
  void paint(Canvas canvas, Size size) {
    final festa = comemoracao.value * _TelaCriacaoState._segundosComemoracao;
    if (festa <= 0 || comemoracao.value >= 1) return;

    // Clarão branco no instante em que fica pronto.
    if (festa < 0.3) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.5 * (1 - festa / 0.3)),
      );
    }

    for (final fogo in _fogos) {
      final estouro = Offset(fogo.x * size.width, fogo.y * size.height);
      final tempo = festa - fogo.sobe;
      if (tempo <= 0) continue;

      if (tempo < _subida) {
        _foguete(canvas, size, estouro, tempo / _subida, fogo.cor);
      } else if (tempo < _subida + _vida) {
        _explosao(canvas, estouro, (tempo - _subida) / _vida, fogo.cor);
      }
    }
  }

  void _foguete(Canvas canvas, Size size, Offset alvo, double p, Color cor) {
    final saida = Offset(alvo.dx, size.height + 10);
    final ponta = Offset.lerp(saida, alvo, Curves.easeOut.transform(p))!;
    final cauda = Offset.lerp(saida, ponta, 0.75)!;

    canvas
      ..drawLine(
        cauda,
        ponta,
        Paint()
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..shader = LinearGradient(
            colors: [cor.withValues(alpha: 0), cor],
          ).createShader(Rect.fromPoints(cauda, ponta)),
      )
      ..drawCircle(
        ponta,
        6,
        Paint()
          ..color = cor.withValues(alpha: 0.7)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      )
      ..drawCircle(ponta, 2.6, Paint()..color = Colors.white);
  }

  void _explosao(Canvas canvas, Offset centro, double p, Color cor) {
    // Clarão no centro do estouro.
    if (p < 0.2) {
      canvas.drawCircle(
        centro,
        26 * (0.5 + p / 0.2),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.8 * (1 - p / 0.2))
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
    }

    final alcance = 70 + 30 * (centro.dx % 3);
    final abertura = 1 - pow(1 - p, 3).toDouble();
    final queda = 46 * p * p;
    final alfa = (1 - p).clamp(0.0, 1.0);

    for (var i = 0; i < _faiscas; i++) {
      final angulo = i * 2 * pi / _faiscas + (i.isEven ? 0.06 : -0.04);
      final direcao = Offset(cos(angulo), sin(angulo));
      final distancia = alcance * (i % 3 == 0 ? 1.0 : 0.82) * abertura;
      final ponto = centro + direcao * distancia + Offset(0, queda);
      final rastro =
          centro + direcao * distancia * 0.8 + Offset(0, queda * 0.8);
      final corFaisca = i % 4 == 0 ? Colors.white : cor;

      canvas
        ..drawLine(
          rastro,
          ponto,
          Paint()
            ..strokeWidth = 2.4 * alfa + 0.6
            ..strokeCap = StrokeCap.round
            ..color = corFaisca.withValues(alpha: 0.55 * alfa),
        )
        ..drawCircle(
          ponto,
          3.2 * alfa + 0.8,
          Paint()..color = corFaisca.withValues(alpha: alfa),
        );
    }
  }

  @override
  bool shouldRepaint(_PintorFogos antigo) => antigo.comemoracao != comemoracao;
}
