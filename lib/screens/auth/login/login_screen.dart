import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:gestor_fire/core/extensions/build_context_extention.dart';
import 'package:gestor_fire/core/ui/app_colors.dart';
import 'package:gestor_fire/core/ui/widgets/game/entrada_animada.dart';
import 'package:gestor_fire/core/ui/widgets/buttons/button/button.dart';
import 'package:gestor_fire/screens/auth/login/login_state.dart';
import 'package:gestor_fire/screens/auth/login/login_vm.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final GlobalKey<FormBuilderState> _formKey = GlobalKey<FormBuilderState>();

  @override
  Widget build(BuildContext context) {
    final LoginVm(:login) = ref.read(loginVmProvider.notifier);
    final LoginState(:status) = ref.watch(loginVmProvider);

    final isLoading = status == LoginStatus.loading;

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: AppColors.gradienteAzul),
          child: Stack(
            children: [
              const Positioned(top: -60, right: -50, child: _Bolha(220)),
              const Positioned(bottom: -70, left: -60, child: _Bolha(240)),
              const Positioned(top: 140, left: 30, child: _Bolha(36)),
              const Positioned(bottom: 160, right: 40, child: _Bolha(22)),
              SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: Column(
                        children: [
                          const EntradaAnimada(child: _Logo()),
                          const SizedBox(height: 16),
                          const EntradaAnimada(
                            ordem: 1,
                            child: Text(
                              'Gestor Apps',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 34,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          EntradaAnimada(
                            ordem: 2,
                            child: _CartaoLogin(
                              child: FormBuilder(
                                key: _formKey,
                                autovalidateMode: AutovalidateMode.disabled,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      'Acesso ao sistema',
                                      textAlign: TextAlign.center,
                                      style: context.theme.textTheme.titleLarge
                                          ?.copyWith(
                                            color: AppColors.titulo(context),
                                            fontWeight: FontWeight.w900,
                                          ),
                                    ),
                                    const SizedBox(height: 20),
                                    FormBuilderTextField(
                                      name: 'cpf',
                                      enabled: !isLoading,
                                      keyboardType: TextInputType.number,
                                      maxLength: 11,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                      ],
                                      onTapOutside: (_) => context.unfocus(),
                                      decoration: const InputDecoration(
                                        labelText: 'CPF',
                                        hintText: 'Informe seu CPF',
                                        prefixIcon: Icon(Icons.badge_outlined),
                                      ),
                                      validator: FormBuilderValidators.compose([
                                        FormBuilderValidators.required(
                                          errorText: 'CPF é obrigatório',
                                        ),
                                        FormBuilderValidators.minLength(
                                          11,
                                          errorText:
                                              'CPF deve conter 11 dígitos',
                                        ),
                                        FormBuilderValidators.maxLength(
                                          11,
                                          errorText:
                                              'CPF deve conter 11 dígitos',
                                        ),
                                      ]),
                                    ),
                                    const SizedBox(height: 8),
                                    FormBuilderTextField(
                                      name: 'senha',
                                      enabled: !isLoading,
                                      keyboardType: TextInputType.number,
                                      obscureText: true,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                      ],
                                      onTapOutside: (_) => context.unfocus(),
                                      decoration: const InputDecoration(
                                        labelText: 'Senha',
                                        hintText: 'Informe sua senha',
                                        prefixIcon: Icon(
                                          Icons.lock_outline_rounded,
                                        ),
                                      ),
                                      validator: FormBuilderValidators.compose([
                                        FormBuilderValidators.required(
                                          errorText: 'Senha é obrigatória',
                                        ),
                                      ]),
                                    ),
                                    const SizedBox(height: 20),
                                    Button(
                                      textButton: isLoading
                                          ? 'Entrando...'
                                          : 'Entrar',
                                      colorText: Colors.white,
                                      colorButton: AppColors.azul,
                                      fontWeight: FontWeight.w900,
                                      traillingIcon: const Icon(
                                        Icons.play_arrow_rounded,
                                        color: Colors.white,
                                      ),
                                      onPressed: () async {
                                        if (isLoading) return;

                                        switch (_formKey.currentState
                                            ?.saveAndValidate()) {
                                          case true:
                                            final values =
                                                _formKey.currentState!.value;
                                            await login(
                                              cpf:
                                                  values['cpf'] as String? ??
                                                  '',
                                              senha:
                                                  values['senha'] as String? ??
                                                  '',
                                              context: context,
                                            );
                                            break;
                                          case false || null:
                                            break;
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 104,
      height: 104,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: AppColors.azulEscuro.withValues(alpha: 0.5),
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ShaderMask(
        shaderCallback: (area) => const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFC83D), AppColors.laranja, Color(0xFFFF4D2E)],
        ).createShader(area),
        child: const Icon(
          Icons.local_fire_department_rounded,
          size: 68,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _CartaoLogin extends StatelessWidget {
  const _CartaoLogin({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.azulEscuro.withValues(alpha: 0.55),
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 30,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _Bolha extends StatelessWidget {
  const _Bolha(this.tamanho);

  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: tamanho,
      height: tamanho,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.08),
      ),
    );
  }
}
