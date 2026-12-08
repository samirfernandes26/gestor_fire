import 'package:flutter/material.dart';
import 'package:gestor_fire/core/ui/widgets/game/pressionavel_3d.dart';

abstract class BaseButton extends StatelessWidget {
  const BaseButton({
    super.key,
    required this.textButton,
    required this.colorText,
    required this.colorButton,
    required this.onPressed,
    this.traillingIcon,
    this.leadingIcon,
    this.textAlign,
    this.fontWeight,
    this.fontSize,
    this.useFlexible = false,
    this.minimumSize,
    this.widthButton,
  });

  Widget body();

  final Widget? leadingIcon, traillingIcon;
  final String textButton;
  final TextAlign? textAlign;
  final double? fontSize;
  final Color colorText, colorButton;
  final FontWeight? fontWeight;
  final bool useFlexible;
  final Size? minimumSize;
  final double? widthButton;
  final void Function()? onPressed;

  @override
  Widget build(BuildContext context) {
    return body();
  }
}

/// Botão "3D" de jogo: borda inferior mais escura que afunda ao tocar.
class Button extends BaseButton {
  const Button({
    super.key,
    required super.textButton,
    required super.colorText,
    required super.colorButton,
    required Function() super.onPressed,
    super.traillingIcon,
    super.leadingIcon,
    super.textAlign,
    super.fontWeight,
    super.fontSize,
    super.useFlexible,
    super.minimumSize,
    super.widthButton,
  });

  @override
  Widget body() {
    final button = _Botao3D(
      texto: textButton,
      corTexto: colorText,
      cor: colorButton,
      onPressed: onPressed,
      iconeInicio: leadingIcon,
      iconeFim: traillingIcon,
      alinhamento: textAlign ?? TextAlign.center,
      pesoFonte: fontWeight ?? FontWeight.w800,
      tamanhoFonte: fontSize ?? 16,
      alturaMinima: minimumSize?.height ?? 52,
    );

    if (widthButton != null) {
      return SizedBox(width: widthButton, child: button);
    }

    if (useFlexible) {
      return Flexible(child: button);
    }

    return button;
  }
}

class _Botao3D extends StatelessWidget {
  const _Botao3D({
    required this.texto,
    required this.corTexto,
    required this.cor,
    required this.onPressed,
    required this.alinhamento,
    required this.pesoFonte,
    required this.tamanhoFonte,
    required this.alturaMinima,
    this.iconeInicio,
    this.iconeFim,
  });

  final String texto;
  final Color corTexto, cor;
  final void Function()? onPressed;
  final Widget? iconeInicio, iconeFim;
  final TextAlign alinhamento;
  final FontWeight pesoFonte;
  final double tamanhoFonte;
  final double alturaMinima;

  @override
  Widget build(BuildContext context) {
    return Pressionavel3D(
      cor: cor,
      onTap: onPressed,
      rotuloAcessivel: texto,
      constraints: BoxConstraints(minHeight: alturaMinima),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (iconeInicio != null) ...[iconeInicio!, const SizedBox(width: 8)],
          Expanded(
            child: Text(
              texto,
              textAlign: alinhamento,
              style: TextStyle(
                fontSize: tamanhoFonte,
                color: corTexto,
                fontWeight: pesoFonte,
                letterSpacing: 0.3,
              ),
            ),
          ),
          if (iconeFim != null) ...[const SizedBox(width: 8), iconeFim!],
        ],
      ),
    );
  }
}
