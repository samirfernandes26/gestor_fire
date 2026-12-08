import 'package:flutter/material.dart';

/// Placar do cabeçalho azul: itens lado a lado, cada um com ícone,
/// número (animado ao mudar) e rótulo.
class Placar extends StatelessWidget {
  const Placar({super.key, required this.itens});

  final List<PlacarItem> itens;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < itens.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(child: itens[i]),
        ],
      ],
    );
  }
}

class PlacarItem extends StatelessWidget {
  const PlacarItem({
    super.key,
    this.icone,
    required this.valor,
    required this.rotulo,
    this.corIcone = Colors.white,
    this.figura,
  }) : assert(icone != null || figura != null, 'Informe o ícone ou a figura');

  final IconData? icone;
  final int valor;
  final String rotulo;
  final Color corIcone;

  /// Substitui o ícone (ex.: um ícone 3D animado).
  final Widget? figura;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
      ),
      child: Column(
        children: [
          figura ??
              Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Icon(icone, size: 18, color: corIcone),
              ),
          const SizedBox(height: 6),
          Contador(
            valor: valor,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w900,
              height: 1.1,
            ),
          ),
          Text(
            rotulo,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Número que "sobe" até o valor, como placar de jogo.
class Contador extends StatelessWidget {
  const Contador({super.key, required this.valor, this.style});

  final int valor;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: valor.toDouble()),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, atual, _) => Text('${atual.round()}', style: style),
    );
  }
}
