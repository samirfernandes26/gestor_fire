import 'package:flutter/material.dart';
import 'package:gestor_fire/core/ui/app_colors.dart';

/// Cartão do visual gamificado: cantos bem arredondados, borda inferior
/// "3D" e, opcionalmente, uma faixa colorida à esquerda ([destaque]).
class GameCard extends StatelessWidget {
  const GameCard({
    super.key,
    required this.child,
    this.destaque,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final Color? destaque;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  /// Altura da borda "3D" desenhada abaixo do cartão (fora do tamanho dele).
  static const profundidade = 4.0;

  @override
  Widget build(BuildContext context) {
    final escuro = AppColors.escuro(context);
    final corBorda = (destaque ?? AppColors.azul).withValues(
      alpha: escuro ? 0.35 : 0.18,
    );

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(color: corBorda, offset: const Offset(0, profundidade)),
          if (!escuro)
            BoxShadow(
              color: AppColors.azul.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
        ],
      ),
      child: Material(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (destaque != null) Container(width: 6, color: destaque),
                Expanded(
                  child: Padding(padding: padding, child: child),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Título de seção ("Habilidades", "Apps"...), com ícone colorido.
class TituloSecao extends StatelessWidget {
  const TituloSecao({
    super.key,
    required this.texto,
    this.icone,
    this.cor = AppColors.azul,
    this.figura,
  }) : assert(icone != null || figura != null, 'Informe o ícone ou a figura');

  final String texto;
  final IconData? icone;
  final Color cor;

  /// Substitui o ícone (ex.: um ícone 3D animado).
  final Widget? figura;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          figura ??
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: cor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icone, size: 18, color: cor),
              ),
          const SizedBox(width: 10),
          Text(
            texto,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: AppColors.titulo(context),
            ),
          ),
        ],
      ),
    );
  }
}

/// Etiqueta arredondada (status, apps, nível).
class Pilula extends StatelessWidget {
  const Pilula({
    super.key,
    required this.texto,
    required this.cor,
    this.icone,
    this.solida = false,
    this.figura,
  });

  final String texto;
  final Color cor;
  final IconData? icone;

  /// Substitui o ícone (ex.: um ícone 3D animado de ~16 px).
  final Widget? figura;

  /// true = fundo na cor e texto branco; false = fundo claro e texto na cor.
  final bool solida;

  @override
  Widget build(BuildContext context) {
    final escuro = AppColors.escuro(context);
    final corTexto = solida
        ? Colors.white
        : (escuro ? AppColors.brilho(cor, 0.2) : AppColors.sombra(cor, 0.1));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: solida ? cor : cor.withValues(alpha: escuro ? 0.22 : 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (figura != null) ...[
            figura!,
            const SizedBox(width: 4),
          ] else if (icone != null) ...[
            Icon(icone, size: 15, color: corTexto),
            const SizedBox(width: 4),
          ],
          Text(
            texto,
            style: TextStyle(
              color: corTexto,
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
