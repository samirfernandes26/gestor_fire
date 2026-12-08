import 'package:flutter/material.dart';
import 'package:gestor_fire/core/ui/app_colors.dart';
import 'package:gestor_fire/core/ui/widgets/game/icones_3d.dart';
import 'package:gestor_fire/shared/model/nivel_acesso.dart';

/// Visual de cada nível de acesso: nível 1 ouro, 2 prata, 3 bronze.
extension NivelAcessoVisual on NivelAcesso {
  Color get corMedalha => switch (this) {
    NivelAcesso.nivel1 => AppColors.ouro,
    NivelAcesso.nivel2 => AppColors.prata,
    NivelAcesso.nivel3 => AppColors.bronze,
  };

  String get nomeMedalha => switch (this) {
    NivelAcesso.nivel1 => 'Ouro',
    NivelAcesso.nivel2 => 'Prata',
    NivelAcesso.nivel3 => 'Bronze',
  };
}

/// Medalha redonda com o número do nível.
class MedalhaNivel extends StatelessWidget {
  const MedalhaNivel({super.key, required this.nivel, this.tamanho = 40});

  final NivelAcesso nivel;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    final cor = nivel.corMedalha;

    return Container(
      width: tamanho,
      height: tamanho,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.brilho(cor, 0.18), cor, AppColors.sombra(cor)],
        ),
        border: Border.all(color: Colors.white, width: tamanho * 0.07),
        boxShadow: [
          BoxShadow(
            color: AppColors.sombra(cor).withValues(alpha: 0.45),
            blurRadius: tamanho * 0.2,
            offset: Offset(0, tamanho * 0.06),
          ),
        ],
      ),
      child: Text(
        '${nivel.valor}',
        style: TextStyle(
          color: Colors.white,
          fontSize: tamanho * 0.46,
          fontWeight: FontWeight.w900,
          height: 1,
          shadows: [
            Shadow(
              color: AppColors.sombra(cor, 0.3).withValues(alpha: 0.6),
              offset: const Offset(0, 1),
              blurRadius: 2,
            ),
          ],
        ),
      ),
    );
  }
}

/// Medalha do nível em 3D (selo em estrela), com um brilho passando.
class MedalhaNivelAnimada extends StatelessWidget {
  const MedalhaNivelAnimada({
    super.key,
    required this.nivel,
    this.tamanho = 40,
  });

  final NivelAcesso nivel;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return Medalha3D(
      cor: nivel.corMedalha,
      texto: '${nivel.valor}',
      tamanho: tamanho,
    );
  }
}

/// Medalha + "Nível N · Ouro" numa pílula.
class SeloNivel extends StatelessWidget {
  const SeloNivel({
    super.key,
    required this.nivel,
    this.sobreAzul = false,
    this.animada = false,
  });

  final NivelAcesso nivel;

  /// Usa a medalha 3D animada ([MedalhaNivelAnimada]).
  final bool animada;

  /// true quando fica sobre o cabeçalho azul (fundo branco translúcido).
  final bool sobreAzul;

  @override
  Widget build(BuildContext context) {
    final cor = nivel.corMedalha;
    final escuro = AppColors.escuro(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
      decoration: BoxDecoration(
        color: sobreAzul
            ? Colors.white.withValues(alpha: 0.2)
            : cor.withValues(alpha: escuro ? 0.22 : 0.16),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (animada)
            MedalhaNivelAnimada(nivel: nivel, tamanho: 26)
          else
            MedalhaNivel(nivel: nivel, tamanho: 24),
          const SizedBox(width: 6),
          Text(
            '${nivel.nome} · ${nivel.nomeMedalha}',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: sobreAzul
                  ? Colors.white
                  : (escuro
                        ? AppColors.brilho(cor, 0.1)
                        : AppColors.sombra(cor, 0.22)),
            ),
          ),
        ],
      ),
    );
  }
}
