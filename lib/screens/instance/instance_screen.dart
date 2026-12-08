import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gestor_fire/core/ui/app_colors.dart';
import 'package:gestor_fire/core/ui/helpers/messages.dart';
import 'package:gestor_fire/core/ui/widgets/buttons/button/button.dart';
import 'package:gestor_fire/core/ui/widgets/fields/fields.dart';
import 'package:gestor_fire/core/ui/widgets/game/game_card.dart';
import 'package:gestor_fire/core/ui/widgets/game/game_scaffold.dart';
import 'package:gestor_fire/core/ui/widgets/loaders/app_loader/app_loader.dart';
import 'package:gestor_fire/screens/instance/instance_state.dart';
import 'package:gestor_fire/screens/instance/instance_vm.dart';

class InstanceScreen extends ConsumerStatefulWidget {
  const InstanceScreen({super.key});

  @override
  ConsumerState<InstanceScreen> createState() => _InstanceScreenState();
}

class _InstanceScreenState extends ConsumerState<InstanceScreen> {
  final formKey = GlobalKey<FormBuilderState>();

  /// Evita gravar (e comemorar) duas vezes com toques repetidos.
  bool _salvando = false;

  /// "Salvar" só libera depois de marcar que está ciente do termo, que fica
  /// no fim da tela (é preciso rolar até lá).
  bool _cienteDoTermo = false;

  final _rolagem = ScrollController();

  static const _corBloqueado = Color(0xFFB8C2D9);

  @override
  void dispose() {
    _rolagem.dispose();
    super.dispose();
  }

  void _mostrarTermo() {
    Messages.showInfo(
      'Leia o Termo de Responsabilidade e marque que está ciente para salvar.',
      context,
    );

    if (_rolagem.hasClients) {
      _rolagem.animateTo(
        _rolagem.position.maxScrollExtent,
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic>? arguments =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    final InstanceVm(:loadData, :salvar) = ref.read(
      instanceVmProvider.notifier,
    );

    final InstanceState(:status, :instancia) = ref.watch(instanceVmProvider);

    if (status == InstanceStatus.intial || arguments?['reload'] == true) {
      Future(() async {
        arguments!['reload'] = false;
        await loadData(arguments['instancia'], arguments['usuario']);
      });
    }

    return PopScope(
      canPop: true,
      child: GameScaffold(
        titulo: 'Editar Instância',
        cabecalho: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.edit_location_alt_rounded,
                color: AppColors.azul,
                size: 28,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                instancia?.nome.toUpperCase() ?? 'Nova Instância',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  height: 1.15,
                ),
              ),
            ),
          ],
        ),
        body: instancia == null
            ? const AppLoader()
            : SingleChildScrollView(
                controller: _rolagem,
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                child: FormBuilder(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const TituloSecao(
                        texto: 'Dados',
                        icone: Icons.tune_rounded,
                      ),
                      GameCard(
                        child: Column(
                          children: [
                            textField(
                              context,
                              name: 'nome',
                              label: 'Nome',
                              initialValue: instancia.nome,
                              isRequired: true,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Nome é obrigatório';
                                }
                                return null;
                              },
                            ),
                            textField(
                              context,
                              name: 'url',
                              label: 'URL',
                              initialValue: instancia.url,
                              keyboardType: TextInputType.url,
                              isRequired: true,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'URL é obrigatória';
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      const TituloSecao(
                        texto: 'Status e apps',
                        icone: Icons.extension_rounded,
                      ),
                      GameCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            switchField(
                              context,
                              name: 'ativo',
                              label: 'Ativo',
                              initialValue: instancia.ativo,
                              enabled: true,
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: switchField(
                                    context,
                                    name: 'ace',
                                    label: 'ACE',
                                    initialValue: instancia.ace,
                                    enabled: true,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: switchField(
                                    context,
                                    name: 'acs',
                                    label: 'ACS',
                                    initialValue: instancia.acs,
                                    enabled: true,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: switchField(
                                    context,
                                    name: 'motorista',
                                    label: 'Motorista',
                                    initialValue: instancia.motorista,
                                    enabled: true,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      const TituloSecao(
                        texto: 'Termo de Responsabilidade',
                        icone: Icons.shield_rounded,
                        cor: AppColors.laranja,
                      ),
                      GameCard(
                        destaque: AppColors.laranja,
                        child: DefaultTextStyle.merge(
                          style: TextStyle(
                            fontSize: 14.5,
                            height: 1.4,
                            color: AppColors.titulo(context),
                          ),
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Eu, usuário deste sistema, assumo total responsabilidade por todas as ações realizadas nesta aplicação, '
                                'ciente de que estou operando diretamente sobre dados e funcionalidades em ambiente de produção.',
                              ),
                              SizedBox(height: 12),
                              Text(
                                'Comprometo-me a:',
                                style: TextStyle(fontWeight: FontWeight.w900),
                              ),
                              SizedBox(height: 8),
                              Padding(
                                padding: EdgeInsets.only(left: 12.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '• Atuar com cautela e atenção redobrada em cada modificação;',
                                    ),
                                    Text(
                                      '• Registrar previamente uma demanda formal para qualquer alteração;',
                                    ),
                                    Text(
                                      '• Utilizar como senha apenas o número da demanda correspondente;',
                                    ),
                                    Text(
                                      '• Não compartilhar acessos ou credenciais com terceiros;',
                                    ),
                                    Text(
                                      '• Assumir integralmente as consequências por eventuais falhas ou prejuízos.',
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 12),
                              Text(
                                'Este sistema registra logs de todas as operações realizadas, incluindo o responsável por cada ação. '
                                'Em caso de uso indevido, medidas administrativas poderão ser aplicadas.',
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _CienteDoTermo(
                        ciente: _cienteDoTermo,
                        onChanged: (valor) =>
                            setState(() => _cienteDoTermo = valor),
                      ),
                    ],
                  ),
                ),
              ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: AppColors.card(context),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: AppColors.azul.withValues(alpha: 0.12),
                blurRadius: 16,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedSize(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOut,
                    child: _cienteDoTermo
                        ? const SizedBox(width: double.infinity)
                        : Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.lock_rounded,
                                  size: 16,
                                  color: AppColors.laranja,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'Role até o fim e marque que está ciente '
                                    'do termo para liberar o Salvar.',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.secundario(context),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),
                  _botaoSalvar(salvar),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _botaoSalvar(
    Future<void> Function(Map<String, dynamic>?, BuildContext) salvar,
  ) {
    return Button(
      textButton: _salvando ? 'Salvando...' : 'Salvar',
      fontSize: 17,
      textAlign: TextAlign.center,
      colorText: Colors.white,
      colorButton: _cienteDoTermo ? AppColors.verde : _corBloqueado,
      fontWeight: FontWeight.w900,
      leadingIcon: Icon(
        _cienteDoTermo ? Icons.save_rounded : Icons.lock_rounded,
        color: Colors.white,
      ),
      onPressed: () async {
        if (_salvando) return;

        if (!_cienteDoTermo) {
          _mostrarTermo();
          return;
        }

        switch (formKey.currentState?.saveAndValidate()) {
          case true:
            setState(() => _salvando = true);
            try {
              await salvar(formKey.currentState?.value, context);
            } finally {
              if (mounted) setState(() => _salvando = false);
            }
            break;
          case false || null:
            break;
        }
      },
    );
  }
}

/// Caixa "Li e estou ciente" no fim do Termo de Responsabilidade.
class _CienteDoTermo extends StatelessWidget {
  const _CienteDoTermo({required this.ciente, required this.onChanged});

  final bool ciente;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final cor = ciente ? AppColors.verde : AppColors.laranja;

    return Semantics(
      checked: ciente,
      label: 'Li e estou ciente do Termo de Responsabilidade',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onChanged(!ciente);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: ciente
                ? AppColors.verde.withValues(alpha: 0.12)
                : AppColors.card(context),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: ciente ? cor : cor.withValues(alpha: 0.6),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: cor.withValues(alpha: 0.35),
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: ciente ? cor : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: cor, width: 2.5),
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  transitionBuilder: (child, animacao) => ScaleTransition(
                    scale: CurvedAnimation(
                      parent: animacao,
                      curve: Curves.elasticOut,
                    ),
                    child: child,
                  ),
                  child: ciente
                      ? const Icon(
                          Icons.check_rounded,
                          key: ValueKey('marcado'),
                          color: Colors.white,
                          size: 22,
                        )
                      : const SizedBox.shrink(key: ValueKey('vazio')),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Li e estou ciente do Termo de Responsabilidade',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.titulo(context),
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
