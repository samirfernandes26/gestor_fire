import 'package:flutter/material.dart';
import 'package:gestor_fire/core/ui/app_colors.dart';

/// Tela padrão do visual gamificado: cabeçalho azul em gradiente, com
/// bolhas decorativas e cantos arredondados, e o conteúdo abaixo.
///
/// [cabecalho] fica dentro da área azul (placar, cartão do jogador...).
class GameScaffold extends StatelessWidget {
  const GameScaffold({
    super.key,
    required this.titulo,
    required this.body,
    this.cabecalho,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.automaticallyImplyLeading = true,
    this.gradiente = AppColors.gradienteAzul,
  });

  final String titulo;
  final Widget body;
  final Widget? cabecalho;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final bool automaticallyImplyLeading;
  final Gradient gradiente;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
      body: Column(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(32),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(gradient: gradiente),
              child: Stack(
                children: [
                  const Positioned(
                    right: -40,
                    top: -30,
                    child: _Bolha(tamanho: 160),
                  ),
                  const Positioned(
                    left: -30,
                    bottom: -50,
                    child: _Bolha(tamanho: 120),
                  ),
                  const Positioned(
                    right: 70,
                    bottom: 18,
                    child: _Bolha(tamanho: 28),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppBar(
                        title: Text(titulo),
                        automaticallyImplyLeading: automaticallyImplyLeading,
                      ),
                      if (cabecalho != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                          child: cabecalho,
                        )
                      else
                        const SizedBox(height: 12),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}

class _Bolha extends StatelessWidget {
  const _Bolha({required this.tamanho});

  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: tamanho,
      height: tamanho,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.08),
      ),
    );
  }
}
