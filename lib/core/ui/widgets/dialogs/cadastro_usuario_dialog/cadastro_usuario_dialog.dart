import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:gestor_fire/core/extensions/build_context_extention.dart';
import 'package:gestor_fire/core/helper/cpf.dart';
import 'package:gestor_fire/core/ui/app_colors.dart';
import 'package:gestor_fire/core/ui/constants/images_constants.dart';
import 'package:gestor_fire/core/ui/widgets/buttons/button/button.dart';
import 'package:gestor_fire/core/ui/widgets/fields/fields.dart';
import 'package:gestor_fire/core/ui/widgets/game/game_card.dart';
import 'package:gestor_fire/core/ui/widgets/game/medalha_nivel.dart';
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

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      child: Scaffold(
        appBar: AppBar(
          leading: const CloseButton(),
          title: Text(_editando ? 'Editar Usuário' : 'Cadastro de Usuário'),
          flexibleSpace: const DecoratedBox(
            decoration: BoxDecoration(gradient: AppColors.gradienteAzul),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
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
                  const TituloSecao(
                    texto: 'Identificação',
                    icone: Icons.badge_rounded,
                  ),
                  FormBuilderTextField(
                    name: 'nome',
                    onTapOutside: (_) => context.unfocus(),
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Nome completo',
                      prefixIcon: Icon(Icons.person_rounded),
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
                      labelText: 'CPF',
                      hintText: 'Somente números',
                      helperText: 'O CPF também é a senha de acesso',
                      prefixIcon: Icon(Icons.pin_rounded),
                    ),
                    validator: FormBuilderValidators.compose([
                      FormBuilderValidators.required(
                        errorText: 'CPF é obrigatório',
                      ),
                      (valor) => cpfValido(valor ?? '') ? null : 'CPF inválido',
                    ]),
                  ),
                  const SizedBox(height: 20),
                  const TituloSecao(
                    texto: 'Escolha o avatar',
                    icone: Icons.face_rounded,
                  ),
                  FormBuilderField<String>(
                    name: 'sexo',
                    validator: FormBuilderValidators.required(
                      errorText: 'Sexo é obrigatório',
                    ),
                    builder: (campo) => _ComErro(
                      erro: campo.errorText,
                      child: Row(
                        children: [
                          for (final opcao in const [
                            (
                              valor: 'masculino',
                              texto: 'Masculino',
                              imagem: ImagesConstants.avatarMasculino,
                            ),
                            (
                              valor: 'feminino',
                              texto: 'Feminino',
                              imagem: ImagesConstants.avatarFeminino,
                            ),
                          ]) ...[
                            if (opcao.valor == 'feminino')
                              const SizedBox(width: 12),
                            Expanded(
                              child: _CartaoEscolha(
                                selecionado: campo.value == opcao.valor,
                                onTap: () => campo.didChange(opcao.valor),
                                child: Column(
                                  children: [
                                    Image.asset(
                                      opcao.imagem,
                                      width: 64,
                                      height: 64,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      opcao.texto,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.titulo(context),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const TituloSecao(
                    texto: 'Nível de acesso',
                    icone: Icons.emoji_events_rounded,
                    cor: AppColors.ouro,
                  ),
                  FormBuilderField<int>(
                    name: 'nivel_acesso',
                    validator: FormBuilderValidators.required(
                      errorText: 'Nível de acesso é obrigatório',
                    ),
                    builder: (campo) => _ComErro(
                      erro: campo.errorText,
                      child: Column(
                        children: [
                          for (final nivel in NivelAcesso.values)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _CartaoEscolha(
                                selecionado: campo.value == nivel.valor,
                                onTap: () => campo.didChange(nivel.valor),
                                child: Row(
                                  children: [
                                    MedalhaNivel(nivel: nivel, tamanho: 44),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${nivel.nome} · '
                                            '${nivel.nomeMedalha}',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w900,
                                              color: AppColors.titulo(context),
                                            ),
                                          ),
                                          Text(
                                            nivel.descricao,
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.secundario(
                                                context,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (_editando) ...[
                    const SizedBox(height: 10),
                    switchField(
                      context,
                      name: 'ativo',
                      label: 'Ativo (desligado = não consegue entrar)',
                      initialValue: usuario!.ativo == 1,
                    ),
                  ],
                  const SizedBox(height: 16),
                  Button(
                    textButton: _editando ? 'Salvar' : 'Cadastrar',
                    colorText: Colors.white,
                    colorButton: AppColors.azul,
                    fontWeight: FontWeight.w900,
                    leadingIcon: Icon(
                      _editando
                          ? Icons.save_rounded
                          : Icons.person_add_alt_1_rounded,
                      color: Colors.white,
                    ),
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
                        Icons.delete_rounded,
                        color: AppColors.vermelho,
                      ),
                      label: const Text(
                        'Excluir usuário',
                        style: TextStyle(color: AppColors.vermelho),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Cartão selecionável (avatar, nível): borda azul e selo de check quando
/// escolhido.
class _CartaoEscolha extends StatelessWidget {
  const _CartaoEscolha({
    required this.selecionado,
    required this.onTap,
    required this.child,
  });

  final bool selecionado;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final escuro = AppColors.escuro(context);

    return Semantics(
      selected: selecionado,
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: selecionado
                ? AppColors.azul.withValues(alpha: escuro ? 0.25 : 0.08)
                : AppColors.card(context),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selecionado
                  ? AppColors.azul
                  : (escuro ? Colors.white12 : const Color(0xFFD6E2FF)),
              width: selecionado ? 2.5 : 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: selecionado
                    ? AppColors.sombra(AppColors.azul)
                    : (escuro ? Colors.black26 : const Color(0xFFD6E2FF)),
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              SizedBox(width: double.infinity, child: child),
              if (selecionado)
                const Positioned(
                  right: -4,
                  top: -4,
                  child: Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.azul,
                    size: 22,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Mostra a mensagem de validação embaixo de um campo customizado.
class _ComErro extends StatelessWidget {
  const _ComErro({required this.erro, required this.child});

  final String? erro;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        child,
        if (erro != null)
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 4),
            child: Text(
              erro!,
              style: const TextStyle(
                color: AppColors.vermelho,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }
}
