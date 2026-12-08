import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:gestor_fire/core/extensions/build_context_extention.dart';
import 'package:gestor_fire/core/helper/cpf.dart';
import 'package:gestor_fire/core/ui/widgets/buttons/button/button.dart';
import 'package:gestor_fire/core/ui/widgets/fields/fields.dart';
import 'package:gestor_fire/shared/model/nivel_acesso.dart';
import 'package:gestor_fire/shared/model/usuario_model.dart';

/// Formulário de cadastro e edição de usuário. Campos: nome, cpf, sexo,
/// nivel_acesso (int) e, na edição, ativo (bool). Não há senha: a senha de
/// acesso é sempre o CPF.
class CadastroUsuarioDialog extends StatelessWidget {
  const CadastroUsuarioDialog({
    super.key,
    required this.formKey,
    required this.register,
    this.usuario,
    this.excluir,
  });

  final GlobalKey<FormBuilderState> formKey;
  final Future<void> Function() register;

  /// Preenchido = edição desse usuário.
  final UsuarioModel? usuario;

  /// Na edição, mostra o botão "Excluir usuário".
  final Future<void> Function()? excluir;

  bool get _editando => usuario != null;

  static const _bordaCampo = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(4)),
  );

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      child: Scaffold(
        appBar: AppBar(
          leading: const CloseButton(),
          title: Text(_editando ? 'Editar Usuário' : 'Cadastro de Usuário'),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: FormBuilder(
                autovalidateMode: AutovalidateMode.disabled,
                key: formKey,
                initialValue: {
                  if (usuario case final usuario?) ...{
                    'nome': usuario.nome,
                    // O CPF é gravado como número e perde o zero à esquerda.
                    'cpf': usuario.cpf.toString().padLeft(11, '0'),
                    'sexo': usuario.sexo,
                    'nivel_acesso': usuario.nivel.valor,
                  },
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FormBuilderTextField(
                      name: 'nome',
                      onTapOutside: (_) => context.unfocus(),
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        border: _bordaCampo,
                        labelText: 'Nome completo',
                      ),
                      validator: FormBuilderValidators.compose([
                        FormBuilderValidators.required(
                          errorText: 'Nome é obrigatório',
                        ),
                        (valor) => (valor ?? '').trim().length < 3
                            ? 'Informe o nome completo'
                            : null,
                      ]),
                    ),
                    const SizedBox(height: 16),
                    FormBuilderTextField(
                      name: 'cpf',
                      onTapOutside: (_) => context.unfocus(),
                      keyboardType: TextInputType.number,
                      maxLength: 11,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        border: _bordaCampo,
                        labelText: 'CPF',
                        hintText: 'Somente números',
                        helperText: 'O CPF também é a senha de acesso',
                      ),
                      validator: FormBuilderValidators.compose([
                        FormBuilderValidators.required(
                          errorText: 'CPF é obrigatório',
                        ),
                        (valor) =>
                            cpfValido(valor ?? '') ? null : 'CPF inválido',
                      ]),
                    ),
                    const SizedBox(height: 8),
                    radioGroup<String>(
                      context,
                      name: 'sexo',
                      label: 'Sexo',
                      isRequired: true,
                      orientation: OptionsOrientation.horizontal,
                      options: const [
                        (value: 'masculino', description: 'Masculino'),
                        (value: 'feminino', description: 'Feminino'),
                      ],
                      validator: FormBuilderValidators.required(
                        errorText: 'Sexo é obrigatório',
                      ),
                    ),
                    radioGroup<int>(
                      context,
                      name: 'nivel_acesso',
                      label: 'Nível de acesso',
                      isRequired: true,
                      options: [
                        for (final nivel in NivelAcesso.values)
                          (
                            value: nivel.valor,
                            description: '${nivel.nome}: ${nivel.descricao}',
                          ),
                      ],
                      validator: FormBuilderValidators.required(
                        errorText: 'Nível de acesso é obrigatório',
                      ),
                    ),
                    if (_editando)
                      switchField(
                        context,
                        name: 'ativo',
                        label: 'Ativo (desligado = não consegue entrar)',
                        initialValue: usuario!.ativo == 1,
                      ),
                    const SizedBox(height: 16),
                    Button(
                      textButton: _editando ? 'Salvar' : 'Cadastrar',
                      colorText: Colors.white,
                      colorButton: Colors.blueAccent,
                      fontWeight: FontWeight.w700,
                      onPressed: () async {
                        if (formKey.currentState?.saveAndValidate() == true) {
                          await register();
                        }
                      },
                    ),
                    if (excluir case final excluir?) ...[
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: excluir,
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        label: const Text(
                          'Excluir usuário',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
