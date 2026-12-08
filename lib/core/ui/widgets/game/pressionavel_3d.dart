import 'package:flutter/material.dart';
import 'package:gestor_fire/core/ui/app_colors.dart';

/// Superfície "3D" de jogo: borda inferior mais escura que afunda ao tocar.
///
/// O espaço da borda ([profundidade]) fica reservado embaixo, então afundar
/// não mexe no resto da tela. Sem [onTap], fica cinza (desabilitado).
class Pressionavel3D extends StatefulWidget {
  const Pressionavel3D({
    super.key,
    required this.cor,
    required this.onTap,
    required this.child,
    this.raio = 16,
    this.profundidade = 5,
    this.padding = EdgeInsets.zero,
    this.constraints,
    this.rotuloAcessivel,
  });

  final Color cor;
  final VoidCallback? onTap;
  final Widget child;
  final double raio;
  final double profundidade;
  final EdgeInsetsGeometry padding;
  final BoxConstraints? constraints;

  /// Lido pelo leitor de tela no lugar do conteúdo.
  final String? rotuloAcessivel;

  @override
  State<Pressionavel3D> createState() => _Pressionavel3DState();
}

class _Pressionavel3DState extends State<Pressionavel3D> {
  bool _pressionado = false;

  void _pressionar(bool valor) {
    if (_pressionado != valor) setState(() => _pressionado = valor);
  }

  @override
  Widget build(BuildContext context) {
    final habilitado = widget.onTap != null;
    final cor = habilitado ? widget.cor : Colors.grey.shade400;
    final afundado = _pressionado && habilitado;

    return Semantics(
      button: true,
      enabled: habilitado,
      label: widget.rotuloAcessivel,
      excludeSemantics: widget.rotuloAcessivel != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: habilitado ? (_) => _pressionar(true) : null,
        onTapUp: habilitado ? (_) => _pressionar(false) : null,
        onTapCancel: () => _pressionar(false),
        onTap: widget.onTap,
        child: Padding(
          padding: EdgeInsets.only(bottom: widget.profundidade),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 90),
            curve: Curves.easeOut,
            transform: Matrix4.translationValues(
              0,
              afundado ? widget.profundidade : 0,
              0,
            ),
            constraints: widget.constraints,
            padding: widget.padding,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.brilho(cor, 0.06), cor],
              ),
              borderRadius: BorderRadius.circular(widget.raio),
              boxShadow: [
                BoxShadow(
                  color: AppColors.sombra(cor),
                  offset: Offset(0, afundado ? 0 : widget.profundidade),
                ),
              ],
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
