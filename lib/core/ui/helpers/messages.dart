import 'package:flutter/material.dart';
import 'package:gestor_fire/core/ui/app_colors.dart';
import 'package:gestor_fire/core/ui/app_theme.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';

/// Classe utilitária para exibição de mensagens usando o pacote top_snackbar_flutter.
class Messages {
  static const _texto = TextStyle(
    fontFamily: AppTheme.fonte,
    fontWeight: FontWeight.w800,
    fontSize: 15,
    color: Colors.white,
  );

  static const _borda = BorderRadius.all(Radius.circular(18));

  /// Exibe uma mensagem de erro.
  ///
  /// - Parâmetros:
  ///   - `message`: Mensagem a ser exibida.
  ///   - `context`: Contexto de construção do widget.
  static void showErrors(String message, BuildContext context) {
    showTopSnackBar(
      Overlay.of(context),
      CustomSnackBar.error(
        message: message,
        backgroundColor: AppColors.vermelho,
        textStyle: _texto,
        borderRadius: _borda,
      ),
    );
  }

  /// Exibe uma mensagem de informação.
  ///
  /// - Parâmetros:
  ///   - `message`: Mensagem a ser exibida.
  ///   - `context`: Contexto de construção do widget.
  static void showInfo(String message, BuildContext context) {
    showTopSnackBar(
      Overlay.of(context),
      CustomSnackBar.info(
        message: message,
        backgroundColor: AppColors.azul,
        textStyle: _texto,
        borderRadius: _borda,
      ),
    );
  }

  /// Exibe uma mensagem de sucesso.
  ///
  /// - Parâmetros:
  ///   - `message`: Mensagem a ser exibida.
  ///   - `context`: Contexto de construção do widget.
  static void showSuccess(String message, BuildContext context) {
    showTopSnackBar(
      Overlay.of(context),
      CustomSnackBar.success(
        message: message,
        backgroundColor: AppColors.verde,
        textStyle: _texto,
        borderRadius: _borda,
      ),
    );
  }
}
