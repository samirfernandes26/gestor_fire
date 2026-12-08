import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gestor_fire/core/ui/app_colors.dart';

sealed class AppTheme {
  static const fonte = 'Nunito';

  static final _bordaArredondada = BorderRadius.circular(16);

  static InputDecorationTheme _inputs({required bool escuro}) {
    final borda = OutlineInputBorder(
      borderRadius: _bordaArredondada,
      borderSide: BorderSide(
        color: escuro ? Colors.transparent : const Color(0xFFD6E2FF),
        width: 1.5,
      ),
    );

    const rotulo = TextStyle(
      color: AppColors.azul,
      fontWeight: FontWeight.w700,
      fontSize: 16,
    );

    return InputDecorationTheme(
      border: borda,
      enabledBorder: borda,
      disabledBorder: borda,
      focusedBorder: borda.copyWith(
        borderSide: const BorderSide(color: AppColors.azul, width: 2),
      ),
      errorBorder: borda.copyWith(
        borderSide: const BorderSide(color: AppColors.vermelho, width: 2),
      ),
      focusedErrorBorder: borda.copyWith(
        borderSide: const BorderSide(color: AppColors.vermelho, width: 2),
      ),
      filled: true,
      fillColor: escuro ? const Color(0xFF1F2847) : const Color(0xFFF5F8FF),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      labelStyle: rotulo.copyWith(
        color: escuro ? const Color(0xFFA9B4CF) : AppColors.textoSuave,
        fontWeight: FontWeight.w600,
      ),
      floatingLabelStyle: rotulo,
      hintStyle: TextStyle(
        fontSize: 16,
        color: escuro ? const Color(0xFF6F7A96) : const Color(0xFF9AA6C2),
      ),
      errorStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      floatingLabelBehavior: FloatingLabelBehavior.auto,
      prefixIconColor: AppColors.azul,
      suffixIconColor: AppColors.azul,
    );
  }

  static ThemeData _tema(Brightness brilho) {
    final escuro = brilho == Brightness.dark;

    final esquema = ColorScheme.fromSeed(
      seedColor: AppColors.azul,
      brightness: brilho,
      primary: AppColors.azul,
      secondary: AppColors.roxo,
      tertiary: AppColors.verde,
      error: AppColors.vermelho,
      surface: escuro ? AppColors.cardEscuro : Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brilho,
      fontFamily: fonte,
      colorScheme: esquema,
      scaffoldBackgroundColor:
          escuro ? AppColors.fundoEscuro : AppColors.fundoClaro,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        titleTextStyle: TextStyle(
          fontFamily: fonte,
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w900,
        ),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      inputDecorationTheme: _inputs(escuro: escuro),
      cardTheme: CardThemeData(
        color: escuro ? AppColors.cardEscuro : Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: escuro ? AppColors.cardEscuro : Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        titleTextStyle: TextStyle(
          fontFamily: fonte,
          fontSize: 20,
          fontWeight: FontWeight.w900,
          color: escuro ? Colors.white : AppColors.texto,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.azul,
        foregroundColor: Colors.white,
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          backgroundColor: AppColors.azul,
          foregroundColor: Colors.white,
          textStyle: const TextStyle(
            fontFamily: fonte,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
          shape: RoundedRectangleBorder(borderRadius: _bordaArredondada),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.azul,
          textStyle: const TextStyle(
            fontFamily: fonte,
            fontWeight: FontWeight.w800,
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: const TextStyle(
            fontFamily: fonte,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (estados) =>
              estados.contains(WidgetState.selected)
                  ? Colors.white
                  : (escuro ? const Color(0xFF6F7A96) : Colors.white),
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (estados) =>
              estados.contains(WidgetState.selected)
                  ? AppColors.verde
                  : (escuro ? const Color(0xFF2A3456) : const Color(0xFFD6E0F5)),
        ),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (estados) =>
              estados.contains(WidgetState.selected)
                  ? AppColors.azul
                  : AppColors.textoSuave,
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.azul,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: escuro ? AppColors.cardEscuro : Colors.white,
        dragHandleColor: Colors.grey.shade500,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.texto,
        contentTextStyle: const TextStyle(
          fontFamily: fonte,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      datePickerTheme:
          escuro
              ? DatePickerThemeData(
                backgroundColor: AppColors.fundoEscuro,
                surfaceTintColor: AppColors.fundoEscuro,
                headerForegroundColor: Colors.white,
                weekdayStyle: const TextStyle(color: Colors.white),
                dayStyle: const TextStyle(color: Colors.white),
                headerHelpStyle: const TextStyle(color: Colors.white),
                headerHeadlineStyle: const TextStyle(color: Colors.white),
                dayForegroundColor: WidgetStateProperty.all<Color>(
                  Colors.white,
                ),
                todayForegroundColor: WidgetStateProperty.all<Color>(
                  Colors.white,
                ),
                todayBackgroundColor: WidgetStateProperty.all<Color>(
                  AppColors.azul,
                ),
                yearStyle: const TextStyle(color: Colors.white),
                yearForegroundColor: WidgetStateProperty.all<Color>(
                  Colors.white,
                ),
                yearBackgroundColor: WidgetStateProperty.all<Color>(
                  Colors.transparent,
                ),
                dividerColor: Colors.white,
              )
              : const DatePickerThemeData(),
    );
  }

  static ThemeData light = _tema(Brightness.light);

  static ThemeData dark = _tema(Brightness.dark);
}
