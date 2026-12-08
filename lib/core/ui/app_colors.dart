import 'package:flutter/material.dart';

/// Paleta do visual gamificado. O azul é a cor principal; as demais
/// destacam estados (verde = ativo, vermelho = perigo) e medalhas.
sealed class AppColors {
  static const azul = Color(0xFF1F6BFF);
  static const azulEscuro = Color(0xFF0B3FC4);
  static const azulClaro = Color(0xFF5B9BFF);
  static const ciano = Color(0xFF00C2FF);

  static const verde = Color(0xFF16C47F);
  static const vermelho = Color(0xFFFF4D5E);
  static const laranja = Color(0xFFFF8A00);
  static const roxo = Color(0xFF7B5CFF);

  static const ouro = Color(0xFFFFB800);
  static const prata = Color(0xFF9AA8BF);
  static const bronze = Color(0xFFD9824B);

  static const fundoClaro = Color(0xFFEEF3FF);
  static const fundoEscuro = Color(0xFF0B1020);
  static const cardEscuro = Color(0xFF161E36);
  static const texto = Color(0xFF14213D);
  static const textoSuave = Color(0xFF6B7A99);

  static const gradienteAzul = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF3D8BFF), Color(0xFF1747E0)],
  );

  static const gradienteRoxo = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF9B7BFF), Color(0xFF5B3FE0)],
  );

  static const gradienteVerde = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF34D399), Color(0xFF0E9A62)],
  );

  /// Tom mais escuro da cor, usado na "borda 3D" de botões e cartões.
  static Color sombra(Color cor, [double quanto = 0.16]) {
    final hsl = HSLColor.fromColor(cor);
    return hsl.withLightness((hsl.lightness - quanto).clamp(0.0, 1.0)).toColor();
  }

  /// Tom mais claro da cor, usado em brilhos e gradientes.
  static Color brilho(Color cor, [double quanto = 0.16]) {
    final hsl = HSLColor.fromColor(cor);
    return hsl.withLightness((hsl.lightness + quanto).clamp(0.0, 1.0)).toColor();
  }

  static bool escuro(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  /// Fundo de cartões conforme o tema.
  static Color card(BuildContext context) =>
      escuro(context) ? cardEscuro : Colors.white;

  /// Cor de títulos conforme o tema.
  static Color titulo(BuildContext context) =>
      escuro(context) ? Colors.white : texto;

  /// Cor de textos secundários conforme o tema.
  static Color secundario(BuildContext context) =>
      escuro(context) ? const Color(0xFFA9B4CF) : textoSuave;
}
