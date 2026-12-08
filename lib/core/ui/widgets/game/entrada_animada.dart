import 'dart:math';

import 'package:flutter/material.dart';

/// Faz o item "subir" e aparecer, um pouco depois do anterior ([ordem]),
/// como as cartas de um jogo sendo distribuídas.
class EntradaAnimada extends StatelessWidget {
  const EntradaAnimada({super.key, required this.child, this.ordem = 0});

  final Widget child;
  final int ordem;

  static const _passo = 60;
  static const _duracao = 420;

  @override
  Widget build(BuildContext context) {
    // Depois do 8º item não espera mais: listas longas aparecem rápido.
    final atraso = min(ordem, 8) * _passo;
    final total = atraso + _duracao;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(atraso / total, 1, curve: Curves.easeOutBack),
      builder: (context, valor, child) => Opacity(
        opacity: valor.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, 28 * (1 - valor)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
