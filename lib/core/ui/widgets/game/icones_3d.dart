import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gestor_fire/core/ui/app_colors.dart';
import 'package:gestor_fire/core/ui/app_theme.dart';
import 'package:gestor_fire/core/ui/widgets/game/confete.dart';
import 'package:gestor_fire/core/ui/widgets/game/game_card.dart';
import 'package:gestor_fire/core/ui/widgets/game/trofeu_3d.dart';

part 'criacao_instancia.dart';
part 'icones_animados_3d.dart';

/// Ícones com volume, no estilo do troféu: desenhados em código (nítidos em
/// qualquer tamanho), com luz vindo do alto à esquerda.
enum TipoIcone3D {
  /// Município: prédios sobre um terreno, com bandeira no alto.
  cidade,

  /// App ACS: escudo azul com a cruz da saúde.
  saude,

  /// App ACE: mosquito da dengue na mira.
  mosquito,

  /// App Motorista: carro visto de frente.
  carro,
}

class Icone3D extends StatelessWidget {
  const Icone3D(
    this.tipo, {
    super.key,
    this.tamanho = 48,
    this.apagado = false,
    this.corBandeira = AppColors.verde,
  });

  final TipoIcone3D tipo;
  final double tamanho;

  /// Desbotado e em tons de cinza (app desligado, por exemplo).
  final bool apagado;

  /// Cor da bandeira do ícone [TipoIcone3D.cidade].
  final Color corBandeira;

  static const _cinza = ColorFilter.matrix([
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 1, 0, //
  ]);

  @override
  Widget build(BuildContext context) {
    final pintor = switch (tipo) {
      TipoIcone3D.cidade => _PintorCidade(corBandeira),
      TipoIcone3D.saude => const _PintorSaude(),
      TipoIcone3D.mosquito => const _PintorMosquito(),
      TipoIcone3D.carro => const _PintorCarro(),
    };

    final Widget icone = RepaintBoundary(
      child: CustomPaint(size: Size.square(tamanho), painter: pintor),
    );
    if (!apagado) return icone;

    return Opacity(
      opacity: 0.55,
      child: ColorFiltered(colorFilter: _cinza, child: icone),
    );
  }
}

/// Base dos pintores: desenha num espaço de 100 x 100.
abstract class _Pintor100 extends CustomPainter {
  const _Pintor100();

  void desenhar(Canvas canvas);

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 100, size.height / 100);
    desenhar(canvas);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter antigo) =>
      antigo.runtimeType != runtimeType;
}

Paint _gradiente(Gradient gradiente, Rect area) =>
    Paint()..shader = gradiente.createShader(area);

Paint _traco(Color cor, double largura) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = largura
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round
  ..color = cor;

/// Sombra borrada no "chão", embaixo do objeto.
void _sombraNoChao(
  Canvas canvas,
  Offset centro,
  double largura,
  double altura,
) {
  canvas.drawOval(
    Rect.fromCenter(center: centro, width: largura, height: altura),
    Paint()
      ..color = Colors.black.withValues(alpha: 0.28)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
  );
}

// ---------------------------------------------------------------------------
// Município
// ---------------------------------------------------------------------------

class _PintorCidade extends _Pintor100 {
  const _PintorCidade(this.corBandeira);

  final Color corBandeira;

  @override
  void desenhar(Canvas canvas) => cena(canvas, corBandeira: corBandeira);

  /// Desenha a cidade (espaço de 100 x 100). Cada etapa vai de 0 (ainda não
  /// existe) a 1 (pronta): os prédios sobem do chão, as janelas acendem de
  /// cima para baixo e a bandeira é hasteada. Valores acima de 1 fazem o
  /// prédio passar um pouco do ponto (efeito de "quique").
  static void cena(
    Canvas canvas, {
    Color corBandeira = AppColors.verde,
    double terreno = 1,
    double torre = 1,
    double esquerda = 1,
    double direita = 1,
    double luzes = 1,
    double bandeira = 1,
  }) {
    if (terreno > 0) {
      canvas
        ..save()
        ..translate(50, 89)
        ..scale(terreno)
        ..translate(-50, -89);
      _terreno(canvas);
      canvas.restore();
    }

    // De trás para a frente: a torre fica atrás dos prédios menores.
    _subindo(canvas, torre, chao: 86, altura: 74, () {
      _predio(
        canvas,
        frente: const Rect.fromLTRB(36, 22, 60, 86),
        profundidade: 10,
        corFrente: const [
          Color(0xFF9CCBFF),
          Color(0xFF2F7BFF),
          Color(0xFF1952D6),
        ],
        corLado: const [Color(0xFF1B4FCC), Color(0xFF0C2C86)],
        corTopo: const Color(0xFFD5EAFF),
        corJanela: const Color(0xFF123FA8),
        corAcesa: const Color(0xFF9BF1FF),
        colunas: 3,
        linhas: 6,
        acesas: const {0, 4, 6, 8, 10, 13, 15},
        luzes: luzes,
        vidro: true,
      );
      if (bandeira > 0) _bandeira(canvas, corBandeira, bandeira);
    });
    _subindo(canvas, esquerda, chao: 88, altura: 46, () {
      _predio(
        canvas,
        frente: const Rect.fromLTRB(12, 50, 38, 88),
        profundidade: 8,
        corFrente: const [Colors.white, Color(0xFFE4EBF8), Color(0xFFC9D5EE)],
        corLado: const [Color(0xFFA3B4D8), Color(0xFF7489B8)],
        corTopo: Colors.white,
        corJanela: const Color(0xFF2D5BD3),
        corAcesa: const Color(0xFFFFD45A),
        colunas: 2,
        linhas: 4,
        acesas: const {1, 2, 7},
        luzes: luzes,
      );
    });
    _subindo(canvas, direita, chao: 89, altura: 40, () {
      _predio(
        canvas,
        frente: const Rect.fromLTRB(58, 58, 82, 89),
        profundidade: 8,
        corFrente: const [
          Color(0xFFFFE08A),
          Color(0xFFFFB800),
          Color(0xFFF29A00),
        ],
        corLado: const [Color(0xFFD88300), Color(0xFFA85E00)],
        corTopo: const Color(0xFFFFF0C2),
        corJanela: const Color(0xFF9A5200),
        corAcesa: const Color(0xFFFFF8DC),
        colunas: 2,
        linhas: 3,
        acesas: const {0, 3, 4},
        luzes: luzes,
      );
    });
  }

  /// Desenha um prédio "saindo do chão": [progresso] 0 = enterrado,
  /// 1 = no lugar.
  static void _subindo(
    Canvas canvas,
    double progresso,
    void Function() desenho, {
    required double chao,
    required double altura,
  }) {
    if (progresso <= 0) return;
    canvas
      ..save()
      ..clipRect(Rect.fromLTRB(-20, -40, 120, chao + 0.5))
      ..translate(0, (1 - progresso) * (altura + 12));
    desenho();
    canvas.restore();
  }

  static void _terreno(Canvas canvas) {
    // Placa de grama com espessura (frente mais escura).
    final lateral = RRect.fromLTRBR(5, 84, 95, 97, const Radius.circular(6));
    final topo = RRect.fromLTRBR(5, 81, 95, 93, const Radius.circular(6));
    _sombraNoChao(canvas, const Offset(50, 97), 88, 6);
    canvas
      ..drawRRect(lateral, Paint()..color = const Color(0xFF0B8F5B))
      ..drawRRect(
        topo,
        _gradiente(
          const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF6EF0B4), AppColors.verde],
          ),
          topo.outerRect,
        ),
      )
      ..drawLine(
        const Offset(10, 82.2),
        const Offset(90, 82.2),
        _traco(Colors.white.withValues(alpha: 0.6), 1),
      );
  }

  static void _predio(
    Canvas canvas, {
    required Rect frente,
    required double profundidade,
    required List<Color> corFrente,
    required List<Color> corLado,
    required Color corTopo,
    required Color corJanela,
    required Color corAcesa,
    required int colunas,
    required int linhas,
    required Set<int> acesas,
    double luzes = 1,
    bool vidro = false,
  }) {
    // Recuo da face lateral e do telhado (perspectiva isométrica).
    final fundo = Offset(profundidade, -profundidade * 0.6);
    final lado = Path()
      ..addPolygon([
        frente.topRight,
        frente.topRight + fundo,
        frente.bottomRight + fundo,
        frente.bottomRight,
      ], true);
    final topo = Path()
      ..addPolygon([
        frente.topLeft,
        frente.topRight,
        frente.topRight + fundo,
        frente.topLeft + fundo,
      ], true);
    final contorno = _traco(
      const Color(0xFF0B1F5C).withValues(alpha: 0.35),
      0.8,
    );

    canvas
      ..drawPath(
        lado,
        _gradiente(
          LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: corLado,
          ),
          lado.getBounds(),
        ),
      )
      ..drawPath(topo, Paint()..color = corTopo)
      ..drawRect(
        frente,
        _gradiente(
          LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: corFrente,
          ),
          frente,
        ),
      );

    // Janelas da frente.
    final celulaX = frente.width / colunas;
    final celulaY = (frente.height - 6) / linhas;
    for (var linha = 0; linha < linhas; linha++) {
      for (var coluna = 0; coluna < colunas; coluna++) {
        final janela = Rect.fromCenter(
          center: Offset(
            frente.left + celulaX * (coluna + 0.5),
            frente.top + 3 + celulaY * (linha + 0.5),
          ),
          width: celulaX * 0.52,
          height: celulaY * 0.5,
        );
        // As luzes acendem de cima para baixo conforme [luzes].
        final indice = linha * colunas + coluna;
        final acesa =
            acesas.contains(indice) && indice < luzes * linhas * colunas;
        canvas.drawRRect(
          RRect.fromRectAndRadius(janela, const Radius.circular(0.8)),
          Paint()..color = acesa ? corAcesa : corJanela,
        );
      }
    }

    // Reflexo diagonal na fachada de vidro.
    if (vidro) {
      canvas
        ..save()
        ..clipRect(frente)
        ..drawPath(
          Path()..addPolygon([
            Offset(frente.left + 4, frente.top),
            Offset(frente.left + 11, frente.top),
            Offset(frente.left - 6, frente.bottom),
            Offset(frente.left - 13, frente.bottom),
          ], true),
          Paint()..color = Colors.white.withValues(alpha: 0.3),
        )
        ..restore();
    }

    canvas
      ..drawPath(lado, contorno)
      ..drawPath(topo, contorno)
      ..drawRect(frente, contorno)
      // Quina iluminada entre o telhado e a fachada.
      ..drawLine(
        frente.topLeft,
        frente.topRight,
        _traco(Colors.white.withValues(alpha: 0.85), 0.9),
      );
  }

  /// Bandeira no telhado da torre; [hasteada] de 0 (no pé do mastro) a 1.
  static void _bandeira(Canvas canvas, Color corBandeira, double hasteada) {
    // Mastro no meio do telhado da torre.
    const base = Offset(53, 19);
    const alto = Offset(53, 3);
    canvas
      ..drawLine(base, alto, _traco(Colors.white, 1.6))
      ..save()
      ..translate(0, (1 - hasteada.clamp(0.0, 1.0)) * 8);

    final bandeira = Path()
      ..moveTo(53.6, 3.4)
      ..cubicTo(58, 1.6, 61, 5.6, 67, 3.6)
      ..lineTo(67, 11)
      ..cubicTo(61, 13, 58, 9, 53.6, 10.8)
      ..close();
    canvas
      ..drawPath(bandeira, Paint()..color = corBandeira)
      ..drawPath(
        bandeira,
        _gradiente(
          LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white.withValues(alpha: 0.45),
              Colors.white.withValues(alpha: 0),
            ],
          ),
          const Rect.fromLTRB(53, 2, 67, 12),
        ),
      )
      ..drawPath(bandeira, _traco(Colors.black.withValues(alpha: 0.25), 0.6))
      ..restore();
  }

  @override
  bool shouldRepaint(_PintorCidade antigo) => antigo.corBandeira != corBandeira;
}

// ---------------------------------------------------------------------------
// ACS: escudo da saúde
// ---------------------------------------------------------------------------

class _PintorSaude extends _Pintor100 {
  const _PintorSaude();

  static Path get _escudo => Path()
    ..moveTo(50, 5)
    ..cubicTo(62, 12, 75, 14, 87, 14)
    ..cubicTo(88, 52, 75, 78, 50, 95)
    ..cubicTo(25, 78, 12, 52, 13, 14)
    ..cubicTo(25, 14, 38, 12, 50, 5)
    ..close();

  /// O mesmo escudo, menor, em volta do mesmo centro.
  static Path _encolhido(Path path, double fator) {
    const centro = Offset(50, 48);
    final matriz = Matrix4.identity()
      ..translateByDouble(centro.dx, centro.dy, 0, 1)
      ..scaleByDouble(fator, fator, 1, 1)
      ..translateByDouble(-centro.dx, -centro.dy, 0, 1);
    return path.transform(matriz.storage);
  }

  @override
  void desenhar(Canvas canvas) {
    final escudo = _escudo;
    final face = _encolhido(escudo, 0.84);
    const area = Rect.fromLTRB(12, 4, 88, 96);

    canvas
      // Sombra projetada.
      ..drawPath(
        escudo.shift(const Offset(0, 3)),
        Paint()
          ..color = Colors.black.withValues(alpha: 0.3)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      )
      // Moldura chanfrada: clara no alto à esquerda, escura embaixo.
      ..drawPath(
        escudo,
        _gradiente(
          const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFE3EEFF), Color(0xFF4C88FF), Color(0xFF0A2E99)],
            stops: [0, 0.45, 1],
          ),
          area,
        ),
      )
      ..drawPath(
        face,
        _gradiente(
          const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1546C8), AppColors.azul, Color(0xFF5E9CFF)],
          ),
          area,
        ),
      );

    // Brilho de verniz na metade de cima.
    canvas
      ..save()
      ..clipPath(face)
      ..drawOval(
        const Rect.fromLTRB(4, -30, 96, 46),
        _gradiente(
          LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white.withValues(alpha: 0.5),
              Colors.white.withValues(alpha: 0.05),
            ],
          ),
          const Rect.fromLTRB(4, -30, 96, 46),
        ),
      )
      ..restore();

    _cruz(canvas);

    canvas.drawPath(
      escudo,
      _traco(const Color(0xFF08246F).withValues(alpha: 0.55), 1.2),
    );
  }

  void _cruz(Canvas canvas) {
    final cruz = Path.combine(
      PathOperation.union,
      Path()..addRRect(
        RRect.fromLTRBR(41.5, 25, 58.5, 71, const Radius.circular(3)),
      ),
      Path()..addRRect(
        RRect.fromLTRBR(27, 39.5, 73, 56.5, const Radius.circular(3)),
      ),
    );

    // Espessura: a cruz "sai" do escudo, com a lateral à direita e embaixo.
    for (var passo = 4; passo >= 1; passo--) {
      canvas.drawPath(
        cruz.shift(Offset(0.7 * passo, 0.9 * passo)),
        Paint()..color = const Color(0xFF9DB0D6),
      );
    }
    canvas
      ..drawPath(
        cruz,
        _gradiente(
          const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white, Color(0xFFE6EDFA)],
          ),
          const Rect.fromLTRB(27, 25, 73, 71),
        ),
      )
      ..drawLine(
        const Offset(43.5, 27.5),
        const Offset(43.5, 39),
        _traco(Colors.white, 1.2),
      );
  }
}

// ---------------------------------------------------------------------------
// ACE: mosquito na mira
// ---------------------------------------------------------------------------

class _PintorMosquito extends _Pintor100 {
  const _PintorMosquito();

  static const _corpo = Color(0xFF1C2030);

  @override
  void desenhar(Canvas canvas) {
    _mira(canvas);
    _pernas(canvas);
    _corpoDoMosquito(canvas);
    _asas(canvas);
  }

  void _mira(Canvas canvas) {
    const centro = Offset(50, 52);
    final aro = _traco(AppColors.vermelho, 3.2);
    canvas
      ..drawCircle(
        centro,
        40,
        _traco(AppColors.vermelho.withValues(alpha: 0.35), 7)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
      )
      ..drawCircle(centro, 40, aro);
    for (var i = 0; i < 4; i++) {
      final direcao = Offset(cos(i * pi / 2), sin(i * pi / 2));
      canvas.drawLine(centro + direcao * 33, centro + direcao * 47, aro);
    }
  }

  void _pernas(Canvas canvas) {
    final perna = _traco(const Color(0xFF2B3042), 2.2);
    for (final lado in [-1.0, 1.0]) {
      Offset p(double x, double y) => Offset(50 + lado * x, y);
      for (final pontos in [
        [p(4, 40), p(14, 31), p(19, 17)],
        [p(5, 46), p(19, 46), p(31, 57)],
        [p(4, 52), p(15, 63), p(23, 83)],
      ]) {
        canvas.drawPath(Path()..addPolygon(pontos, false), perna);
      }
    }
  }

  void _corpoDoMosquito(Canvas canvas) {
    // Abdômen, com as listras brancas do Aedes (curvas, para dar volume).
    const abdomen = Rect.fromLTRB(42.5, 50, 57.5, 86);
    canvas
      ..drawOval(
        abdomen,
        _gradiente(
          const RadialGradient(
            center: Alignment(-0.4, -0.5),
            radius: 0.9,
            colors: [Color(0xFF6A7290), _corpo],
          ),
          abdomen,
        ),
      )
      ..save()
      ..clipPath(Path()..addOval(abdomen));
    for (final y in [59.0, 67.0, 75.0]) {
      canvas.drawArc(
        Rect.fromCenter(center: Offset(50, y), width: 16, height: 5),
        0,
        pi,
        false,
        _traco(Colors.white.withValues(alpha: 0.92), 1.8),
      );
    }
    canvas.restore();

    // Tórax com a marca em "lira".
    const torax = Rect.fromLTRB(41, 37, 59, 54);
    canvas
      ..drawOval(
        torax,
        _gradiente(
          const RadialGradient(
            center: Alignment(-0.4, -0.5),
            radius: 0.9,
            colors: [Color(0xFF737C9A), _corpo],
          ),
          torax,
        ),
      )
      ..drawArc(
        const Rect.fromLTRB(44.5, 40, 50, 51),
        pi * 0.6,
        pi * 0.8,
        false,
        _traco(Colors.white.withValues(alpha: 0.9), 1.1),
      )
      ..drawArc(
        const Rect.fromLTRB(50, 40, 55.5, 51),
        -pi * 0.4,
        pi * 0.8,
        false,
        _traco(Colors.white.withValues(alpha: 0.9), 1.1),
      );

    // Ferrão e antenas.
    final fio = _traco(_corpo, 1.4);
    canvas
      ..drawLine(const Offset(50, 26), const Offset(50, 9), _traco(_corpo, 1.8))
      ..drawLine(const Offset(48, 28), const Offset(42, 16), fio)
      ..drawLine(const Offset(52, 28), const Offset(58, 16), fio);

    // Cabeça com olhos vermelhos brilhando.
    canvas.drawCircle(
      const Offset(50, 32),
      6.5,
      _gradiente(
        const RadialGradient(
          center: Alignment(-0.4, -0.5),
          colors: [Color(0xFF6A7290), _corpo],
        ),
        Rect.fromCircle(center: const Offset(50, 32), radius: 6.5),
      ),
    );
    for (final x in [46.6, 53.4]) {
      final olho = Offset(x, 31);
      canvas
        ..drawCircle(
          olho,
          3,
          _gradiente(
            const RadialGradient(
              center: Alignment(-0.3, -0.4),
              colors: [
                Color(0xFFFF9A9A),
                AppColors.vermelho,
                Color(0xFF8E0F1E),
              ],
            ),
            Rect.fromCircle(center: olho, radius: 3),
          ),
        )
        ..drawCircle(
          olho + const Offset(-0.9, -1),
          0.9,
          Paint()..color = Colors.white,
        );
    }
  }

  void _asas(Canvas canvas) {
    for (final lado in [-1.0, 1.0]) {
      canvas
        ..save()
        ..translate(50 + lado * 15, 60)
        ..rotate(lado * -0.62);
      const asa = Rect.fromLTRB(-6.5, -19, 6.5, 19);
      canvas
        ..drawOval(
          asa,
          _gradiente(
            LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withValues(alpha: 0.75),
                const Color(0xFF9BF1FF).withValues(alpha: 0.4),
              ],
            ),
            asa,
          ),
        )
        ..drawOval(asa, _traco(Colors.white, 1))
        ..drawLine(
          const Offset(0, -15),
          const Offset(0, 15),
          _traco(Colors.white.withValues(alpha: 0.8), 0.7),
        )
        ..restore();
    }
  }
}

// ---------------------------------------------------------------------------
// Motorista: carro de frente
// ---------------------------------------------------------------------------

class _PintorCarro extends _Pintor100 {
  const _PintorCarro();

  @override
  void desenhar(Canvas canvas) {
    _sombraNoChao(canvas, const Offset(50, 92), 88, 8);

    // Rodas aparecendo embaixo da carroceria.
    for (final x in [13.0, 71.0]) {
      final roda = RRect.fromLTRBR(x, 70, x + 16, 93, const Radius.circular(4));
      canvas.drawRRect(
        roda,
        _gradiente(
          const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF454B5E), Color(0xFF12141C)],
          ),
          roda.outerRect,
        ),
      );
    }

    // Retrovisores.
    for (final x in [6.0, 83.0]) {
      final espelho = RRect.fromLTRBR(
        x,
        41,
        x + 11,
        49,
        const Radius.circular(3),
      );
      canvas.drawRRect(espelho, Paint()..color = const Color(0xFFC8283A));
    }

    _cabine(canvas);
    _carroceria(canvas);
    _farois(canvas);
    _grade(canvas);
    _parachoque(canvas);
  }

  void _cabine(Canvas canvas) {
    final cabine = Path()
      ..moveTo(21, 50)
      ..lineTo(29.5, 24)
      ..quadraticBezierTo(31, 19, 37, 19)
      ..lineTo(63, 19)
      ..quadraticBezierTo(69, 19, 70.5, 24)
      ..lineTo(79, 50)
      ..close();
    canvas.drawPath(
      cabine,
      _gradiente(
        const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFF7A85), Color(0xFFD92B3D)],
        ),
        const Rect.fromLTRB(21, 19, 79, 50),
      ),
    );

    final vidro = Path()
      ..moveTo(27, 48)
      ..lineTo(33.5, 27)
      ..quadraticBezierTo(34.5, 24, 38, 24)
      ..lineTo(62, 24)
      ..quadraticBezierTo(65.5, 24, 66.5, 27)
      ..lineTo(73, 48)
      ..close();
    canvas
      ..drawPath(
        vidro,
        _gradiente(
          const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFDDF5FF), Color(0xFF63B7FF), Color(0xFF1F55D6)],
          ),
          const Rect.fromLTRB(27, 24, 73, 48),
        ),
      )
      ..save()
      ..clipPath(vidro)
      // Reflexos do para-brisa.
      ..drawPath(
        Path()..addPolygon(const [
          Offset(42, 24),
          Offset(51, 24),
          Offset(40, 48),
          Offset(31, 48),
        ], true),
        Paint()..color = Colors.white.withValues(alpha: 0.45),
      )
      ..drawPath(
        Path()..addPolygon(const [
          Offset(54, 24),
          Offset(57, 24),
          Offset(46, 48),
          Offset(43, 48),
        ], true),
        Paint()..color = Colors.white.withValues(alpha: 0.3),
      )
      ..restore();
  }

  void _carroceria(Canvas canvas) {
    final carroceria = RRect.fromLTRBAndCorners(
      8,
      46,
      92,
      80,
      topLeft: const Radius.circular(16),
      topRight: const Radius.circular(16),
      bottomLeft: const Radius.circular(9),
      bottomRight: const Radius.circular(9),
    );
    canvas
      ..drawRRect(
        carroceria,
        _gradiente(
          const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFF9AA2), AppColors.vermelho, Color(0xFFC21F31)],
            stops: [0, 0.45, 1],
          ),
          carroceria.outerRect,
        ),
      )
      // Laterais mais escuras: a carroceria é arredondada.
      ..drawRRect(
        carroceria,
        _gradiente(
          LinearGradient(
            colors: [
              Colors.black.withValues(alpha: 0.22),
              Colors.black.withValues(alpha: 0),
              Colors.black.withValues(alpha: 0),
              Colors.black.withValues(alpha: 0.28),
            ],
            stops: const [0, 0.18, 0.8, 1],
          ),
          carroceria.outerRect,
        ),
      )
      ..drawLine(
        const Offset(22, 48.2),
        const Offset(78, 48.2),
        _traco(Colors.white.withValues(alpha: 0.75), 1.4),
      )
      ..drawRRect(
        carroceria,
        _traco(const Color(0xFF8A1424).withValues(alpha: 0.5), 1),
      );
  }

  void _farois(Canvas canvas) {
    for (final x in [23.0, 77.0]) {
      final farol = Rect.fromCenter(
        center: Offset(x, 60),
        width: 17,
        height: 11,
      );
      canvas
        ..drawOval(
          farol.inflate(3),
          Paint()
            ..color = const Color(0xFFFFE27A).withValues(alpha: 0.75)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
        )
        ..drawOval(farol.inflate(1.2), Paint()..color = const Color(0xFFEEF2F8))
        ..drawOval(
          farol,
          _gradiente(
            const RadialGradient(
              center: Alignment(-0.3, -0.3),
              colors: [Colors.white, Color(0xFFFFF3B0), Color(0xFFFFC93D)],
            ),
            farol,
          ),
        );
    }
  }

  void _grade(Canvas canvas) {
    final grade = RRect.fromLTRBR(36, 56, 64, 68, const Radius.circular(4));
    canvas.drawRRect(grade, Paint()..color = const Color(0xFF2A2E3D));
    for (final y in [59.5, 62.0, 64.5]) {
      canvas.drawLine(
        Offset(39, y),
        Offset(61, y),
        _traco(const Color(0xFF5B6275), 1),
      );
    }
  }

  void _parachoque(Canvas canvas) {
    final parachoque = RRect.fromLTRBR(
      11,
      71,
      89,
      82,
      const Radius.circular(5),
    );
    canvas
      ..drawRRect(
        parachoque,
        _gradiente(
          const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF4F7FC), Color(0xFF97A3B9)],
          ),
          parachoque.outerRect,
        ),
      )
      // Placa no padrão Mercosul: faixa azul em cima.
      ..drawRRect(
        RRect.fromLTRBR(41, 73, 59, 80, const Radius.circular(1)),
        Paint()..color = Colors.white,
      )
      ..drawRect(
        const Rect.fromLTRB(41, 73, 59, 75),
        Paint()..color = AppColors.azulEscuro,
      )
      ..drawRRect(
        RRect.fromLTRBR(41, 73, 59, 80, const Radius.circular(1)),
        _traco(const Color(0xFF5B6275), 0.6),
      );
  }
}
