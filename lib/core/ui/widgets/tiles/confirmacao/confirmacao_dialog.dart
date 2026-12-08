import 'package:flutter/material.dart';
import 'package:gestor_fire/core/ui/app_colors.dart';

class ConfirmacaoDialog extends StatelessWidget {
  const ConfirmacaoDialog({
    super.key,
    required this.onPressedConfirmation,
    required this.onPressedNegation,
    required this.title,
    required this.description,
  });
  final void Function() onPressedConfirmation;
  final void Function() onPressedNegation;
  final String title;
  final String description;
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      icon: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.laranja.withValues(alpha: 0.14),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.help_rounded,
          color: AppColors.laranja,
          size: 36,
        ),
      ),
      title: Text(title, textAlign: TextAlign.center),
      content: Text(
        description,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 15,
          height: 1.35,
          color: AppColors.secundario(context),
          fontWeight: FontWeight.w600,
        ),
      ),
      actionsAlignment: MainAxisAlignment.spaceEvenly,
      actions: [
        TextButton(
          onPressed: () {
            onPressedNegation();
          },
          child: const Text(
            'Cancelar',
            style: TextStyle(color: AppColors.vermelho),
          ),
        ),
        FilledButton(
          onPressed: () {
            onPressedConfirmation();
          },
          child: const Text('Confirmar'),
        ),
      ],
    );
  }
}
