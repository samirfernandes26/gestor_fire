import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:gestor_fire/core/ui/app_colors.dart';

typedef InputOption<T> = ({T value, String description});

Widget radioGroup<T>(
  BuildContext context, {
  required String name,
  required String label,
  required List<InputOption<T>> options,
  bool? isRequired,
  String? Function(T?)? validator,
  bool enabled = true,
  void Function(T?)? onChanged,
  OptionsOrientation orientation = OptionsOrientation.vertical,
  T? initialValue,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 16.0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label ${isRequired == true ? '*' : ''}',
          style: const TextStyle(
            color: AppColors.azul,
            fontWeight: FontWeight.w800,
            fontSize: 15,
          ),
        ),
        FormBuilderRadioGroup<T>(
          enabled: enabled,
          name: name,
          decoration: const InputDecoration(border: InputBorder.none),
          orientation: orientation,
          onChanged: onChanged,
          options: options
              .map(
                (option) => FormBuilderFieldOption(
                  value: option.value,
                  child: Text(option.description),
                ),
              )
              .toList(),
          initialValue: initialValue,
          validator: validator,
        ),
      ],
    ),
  );
}

Widget checkSingle(
  BuildContext context, {
  required String name,
  required String label,
  required Widget title,
  bool? isRequired,
  String? Function(bool?)? validator,
  bool enabled = true,
  void Function(bool?)? onChanged,
  bool? initialValue,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 16.0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label ${isRequired == true ? '*' : ''}',
          style: const TextStyle(
            // color: Colors.blueAccent,
            fontWeight: FontWeight.w500,
            fontSize: 16,
          ),
        ),
        FormBuilderSwitch(
          title: title,
          activeColor: Colors.white,
          activeTrackColor: AppColors.verde,
          name: name,
          enabled: enabled,
          decoration: const InputDecoration(
            fillColor: Colors.transparent,
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
          ),
          initialValue: initialValue,
          onChanged: onChanged,
          validator: validator,
        ),
      ],
    ),
  );
}

Widget switchField(
  BuildContext context, {
  required String name,
  required String label,
  bool? isRequired,
  String? Function(bool?)? validator,
  bool enabled = true,
  void Function(bool?)? onChanged,
  bool initialValue = false,
  Widget? title,
  Widget? secondary,
  Color? activeColor,
  Color? activeTrackColor,
}) {
  return FormBuilderField<bool>(
    name: name,
    enabled: enabled,
    initialValue: initialValue,
    validator: validator,
    builder: (field) {
      final ligado = field.value ?? false;
      final escuro = AppColors.escuro(context);

      return Padding(
        padding: const EdgeInsets.only(bottom: 12.0),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.fromLTRB(12, 10, 8, 6),
          decoration: BoxDecoration(
            color: ligado
                ? AppColors.verde.withValues(alpha: escuro ? 0.2 : 0.1)
                : (escuro
                      ? Colors.white.withValues(alpha: 0.05)
                      : const Color(0xFFF3F6FD)),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: ligado
                  ? AppColors.verde.withValues(alpha: 0.5)
                  : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$label ${isRequired == true ? '*' : ''}',
                style: TextStyle(
                  color: ligado
                      ? AppColors.sombra(AppColors.verde, 0.08)
                      : AppColors.azul,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 2),
              Switch(
                value: ligado,
                onChanged: enabled
                    ? (value) {
                        field.didChange(value);
                        onChanged?.call(value);
                      }
                    : null,
                activeThumbColor: activeColor ?? Colors.white,
                activeTrackColor: activeTrackColor ?? AppColors.verde,
              ),
              if (secondary != null) secondary,
              if (field.errorText != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    field.errorText!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}

Widget selectField<T>(
  BuildContext context, {
  required String name,
  required String label,
  bool? isRequired,
  Widget? secondary,
  String? Function(T?)? validator,
  required List<InputOption<T>> options,
  T? initialValue,
  void Function(T?)? onChanged,
  bool enabled = true,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 16.0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label ${isRequired == true ? '*' : ''}',
          style: const TextStyle(
            color: AppColors.azul,
            fontWeight: FontWeight.w800,
            fontSize: 15,
          ),
        ),
        FormBuilderDropdown<T>(
          enabled: enabled,
          name: name,
          decoration: InputDecoration(hintText: label),
          initialValue: initialValue,
          items: [
            DropdownMenuItem<T>(value: null, child: const Text('Selecione')),
            ...options.map(
              (option) => DropdownMenuItem<T>(
                value: option.value,
                child: Text(option.description),
              ),
            ),
          ],
          onChanged: onChanged,
          validator: validator,
        ),
      ],
    ),
  );
}

Widget textField<T>(
  BuildContext context, {
  required String name,
  required String label,
  String? hintText,
  bool? isRequired,
  Widget? secondary,
  String? Function(String?)? validator,
  List<TextInputFormatter>? inputFormatters,
  T Function(String?)? valueTransformer,
  TextInputType? keyboardType,
  void Function(String?)? onChanged,
  int? maxLength,
  String? initialValue,
  bool? readOnly,
  bool enabled = true,
  int? minLines,
  int? maxLines,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 16.0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label ${isRequired == true ? '*' : ''}',
          style: const TextStyle(
            color: AppColors.azul,
            fontWeight: FontWeight.w800,
            fontSize: 15,
          ),
        ),
        FormBuilderTextField(
          name: name,
          enabled: enabled,
          readOnly: readOnly ?? false,
          keyboardType: keyboardType,
          // onTapOutside: (_) => context.unfocus(),
          onChanged: onChanged,
          initialValue: initialValue,
          valueTransformer: valueTransformer,
          decoration: InputDecoration(hintText: hintText ?? label),
          validator: validator,
          maxLength: maxLength,
          maxLengthEnforcement: MaxLengthEnforcement.enforced,
          minLines: minLines,
          maxLines: maxLines,
        ),
        if (secondary != null) secondary,
      ],
    ),
  );
}
