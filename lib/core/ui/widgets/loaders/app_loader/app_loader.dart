import 'package:flutter/material.dart';
import 'package:gestor_fire/core/ui/app_colors.dart';

import 'package:loading_animation_widget/loading_animation_widget.dart';

class AppLoader extends StatelessWidget {
  const AppLoader({super.key, this.size, this.color});

  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: LoadingAnimationWidget.threeArchedCircle(
        color: color ?? AppColors.azul,
        size: size ?? 60,
      ),
    );
  }
}
