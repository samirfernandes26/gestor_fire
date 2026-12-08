import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gestor_fire/core/extensions/build_context_extention.dart';
import 'package:gestor_fire/core/ui/app_colors.dart';
import 'package:gestor_fire/core/ui/helpers/messages.dart';
import 'package:gestor_fire/core/ui/widgets/buttons/button/button.dart';
import 'package:gestor_fire/core/ui/widgets/game/entrada_animada.dart';
import 'package:gestor_fire/core/ui/widgets/game/game_scaffold.dart';
import 'package:gestor_fire/core/ui/widgets/game/icones_3d.dart';
import 'package:gestor_fire/core/ui/widgets/game/medalha_nivel.dart';
import 'package:gestor_fire/core/ui/widgets/game/placar.dart';
import 'package:gestor_fire/core/ui/widgets/dialogs/cadastro_usuario_dialog/cadastro_usuario_dialog.dart';
import 'package:gestor_fire/core/ui/widgets/loaders/app_loader/app_loader.dart';
import 'package:gestor_fire/core/ui/widgets/tiles/confirmacao/confirmacao_dialog.dart';
import 'package:gestor_fire/core/ui/widgets/tiles/user_tile/user_tile.dart';
import 'package:gestor_fire/screens/usuarios/usuarios_state.dart';
import 'package:gestor_fire/screens/usuarios/usuarios_vm.dart';
import 'package:gestor_fire/shared/model/nivel_acesso.dart';
import 'package:gestor_fire/shared/model/usuario_model.dart';

/// Lista, cadastro e edição de usuários do gestor. Nível 1 cadastra e edita
/// (menos outros usuários de nível 1); nível 2 só vê a lista e recebe um aviso
/// ao tocar num usuário ou no "+"; nível 3 não entra.
///
/// Argumentos da rota: {'usuario': UsuarioModel} (quem está logado).
class UsuariosScreen extends ConsumerStatefulWidget {
  const UsuariosScreen({super.key});

  @override
  ConsumerState<UsuariosScreen> createState() => _UsuariosScreenState();
}

class _UsuariosScreenState extends ConsumerState<UsuariosScreen> {
  bool _salvando = false;

  UsuarioModel? get _usuarioLogado {
    final argumentos =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    return argumentos?['usuario'] as UsuarioModel?;
  }

  Future<void> _abrirCadastro() async {
    final vm = ref.read(usuariosVmProvider.notifier);
    final formKey = GlobalKey<FormBuilderState>();

    await showDialog<bool>(
      context: context,
      builder: (dialogContext) => CadastroUsuarioDialog(
        formKey: formKey,
        register: () async {
          if (_salvando) return;
          _salvando = true;

          try {
            final valores = formKey.currentState!.value;
            final nome = valores['nome'] as String;

            final erro = await vm.cadastrar(
              nome: nome,
              cpf: valores['cpf'] as String,
              sexo: valores['sexo'] as String,
              nivel: NivelAcesso.doValor(valores['nivel_acesso'])!,
            );

            if (!dialogContext.mounted) return;

            if (erro != null) {
              Messages.showErrors(erro, dialogContext);
              return;
            }

            dialogContext.navigator.pop(true);

            if (mounted) {
              Messages.showSuccess(
                'Usuário ${nome.trim()} cadastrado.',
                context,
              );
            }
          } finally {
            _salvando = false;
          }
        },
      ),
    );
  }

  Future<void> _abrirEdicao(UsuarioModel usuario) async {
    final vm = ref.read(usuariosVmProvider.notifier);
    final formKey = GlobalKey<FormBuilderState>();

    await showDialog<bool>(
      context: context,
      builder: (dialogContext) => CadastroUsuarioDialog(
        formKey: formKey,
        usuario: usuario,
        register: () async {
          if (_salvando) return;

          final valores = formKey.currentState!.value;
          final nome = (valores['nome'] as String).trim();
          final nivel = NivelAcesso.doValor(valores['nivel_acesso'])!;

          // Promover a nível 1 não tem volta pelo app.
          if (nivel == NivelAcesso.nivel1 && usuario.nivel != nivel) {
            final confirmou = await _confirmar(
              dialogContext,
              titulo: 'Promover a nível 1?',
              descricao:
                  '$nome terá acesso total. Depois disso, ninguém '
                  'consegue editar, desativar ou excluir este usuário '
                  'pelo app.',
            );
            if (!confirmou || !dialogContext.mounted) return;
          }

          _salvando = true;

          try {
            final erro = await vm.editar(
              usuario: usuario,
              nome: nome,
              cpf: valores['cpf'] as String,
              sexo: valores['sexo'] as String,
              nivel: nivel,
              ativo: valores['ativo'] as bool? ?? usuario.ativo == 1,
            );

            if (!dialogContext.mounted) return;

            if (erro != null) {
              Messages.showErrors(erro, dialogContext);
              return;
            }

            dialogContext.navigator.pop(true);

            if (mounted) {
              Messages.showSuccess('Usuário $nome salvo.', context);
            }
          } finally {
            _salvando = false;
          }
        },
        excluir: () async {
          if (_salvando) return;

          final confirmou = await _confirmar(
            dialogContext,
            titulo: 'Excluir ${usuario.nome}?',
            descricao:
                'O usuário perde o acesso e o cadastro é apagado. Esta '
                'ação não pode ser desfeita. Para só bloquear o acesso, '
                'desligue "Ativo".',
          );
          if (!confirmou || !dialogContext.mounted) return;

          _salvando = true;

          try {
            final erro = await vm.excluir(usuario);

            if (!dialogContext.mounted) return;

            if (erro != null) {
              Messages.showErrors(erro, dialogContext);
              return;
            }

            dialogContext.navigator.pop(true);

            if (mounted) {
              Messages.showSuccess(
                'Usuário ${usuario.nome} excluído.',
                context,
              );
            }
          } finally {
            _salvando = false;
          }
        },
      ),
    );
  }

  Future<bool> _confirmar(
    BuildContext context, {
    required String titulo,
    required String descricao,
  }) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (confirmacaoContext) => ConfirmacaoDialog(
        title: titulo,
        description: descricao,
        onPressedConfirmation: () => confirmacaoContext.navigator.pop(true),
        onPressedNegation: () => confirmacaoContext.navigator.pop(false),
      ),
    );

    return confirmou ?? false;
  }

  Widget _tile(UsuarioModel usuarioLogado, UsuarioModel usuario) {
    final editavel = usuarioLogado.nivel.podeEditar(usuario.nivel);

    if (!usuarioLogado.nivel.cadastraUsuario) {
      return TileUser(
        user: usuario,
        onTap: () => Messages.showInfo(
          'Apenas usuários de nível 1 podem atualizar e ver informações '
          'de outros usuários.',
          context,
        ),
      );
    }

    return TileUser(
      user: usuario,
      trailing: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: (editavel ? AppColors.azul : AppColors.textoSuave).withValues(
            alpha: 0.12,
          ),
          shape: BoxShape.circle,
        ),
        child: IconeAnimado3D(
          editavel ? TipoIconeAnimado3D.lapis : TipoIconeAnimado3D.cadeado,
          tamanho: 32,
          fase: (usuario.cpf % 89) / 89,
        ),
      ),
      onTap: editavel
          ? () => _abrirEdicao(usuario)
          : () => Messages.showInfo(
              'Usuários de nível 1 não podem ser alterados.',
              context,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = ref.read(usuariosVmProvider.notifier);
    final state = ref.watch(usuariosVmProvider);
    final usuarioLogado = _usuarioLogado;

    final temAcesso = usuarioLogado?.nivel.veUsuarios ?? false;
    final cadastra = usuarioLogado?.nivel.cadastraUsuario ?? false;

    if (temAcesso && state.status == UsuariosStatus.intial) {
      Future(() => vm.loadData(usuarioLogado: usuarioLogado!));
    }

    final usuarios = state.usuarios;
    final ativos = usuarios.where((u) => u.ativo == 1).length;

    return GameScaffold(
      titulo: 'Usuários',
      cabecalho: temAcesso
          ? Column(
              children: [
                Placar(
                  itens: [
                    PlacarItem(
                      figura: const IconeAnimado3D(TipoIconeAnimado3D.equipe),
                      valor: usuarios.length,
                      rotulo: 'Usuários',
                    ),
                    PlacarItem(
                      figura: const IconeAnimado3D(TipoIconeAnimado3D.ativo),
                      valor: ativos,
                      rotulo: 'Ativos',
                    ),
                    PlacarItem(
                      figura: const IconeAnimado3D(
                        TipoIconeAnimado3D.bloqueado,
                      ),
                      valor: usuarios.length - ativos,
                      rotulo: 'Inativos',
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _PlacarNiveis(usuarios: usuarios),
              ],
            )
          : null,
      floatingActionButton:
          temAcesso && state.status == UsuariosStatus.carregado
          ? FloatingActionButton(
              tooltip: 'Cadastrar usuário',
              onPressed: cadastra
                  ? _abrirCadastro
                  : () => Messages.showInfo(
                      'Apenas usuários de nível 1 podem cadastrar novos '
                      'usuários.',
                      context,
                    ),
              child: const IconeAnimado3D(
                TipoIconeAnimado3D.adicionarPessoa,
                tamanho: 44,
              ),
            )
          : null,
      body: !temAcesso
          ? const _Aviso(
              figura: TipoIconeAnimado3D.cadeado,
              texto: 'Acesso restrito a usuários de nível 1 e 2.',
            )
          : switch (state.status) {
              UsuariosStatus.intial ||
              UsuariosStatus.carregando => const AppLoader(),
              UsuariosStatus.erro => _Aviso(
                figura: TipoIconeAnimado3D.erro,
                cor: AppColors.vermelho,
                texto: state.mensagem ?? 'Erro ao listar usuários.',
                acao: Button(
                  textButton: 'Tentar de novo',
                  colorText: Colors.white,
                  colorButton: AppColors.azul,
                  leadingIcon: const IconeAnimado3D(
                    TipoIconeAnimado3D.atualizar,
                    tamanho: 26,
                  ),
                  onPressed: () => vm.loadData(usuarioLogado: usuarioLogado!),
                ),
              ),
              UsuariosStatus.carregado => RefreshIndicator(
                onRefresh: () => vm.loadData(usuarioLogado: usuarioLogado!),
                child: usuarios.isEmpty
                    ? ListView(
                        children: const [
                          _Aviso(
                            figura: TipoIconeAnimado3D.equipe,
                            texto: 'Nenhum usuário cadastrado.',
                          ),
                        ],
                      )
                    : ListView.builder(
                        // Espaço para o botão "+" não cobrir o último.
                        padding: const EdgeInsets.fromLTRB(16, 20, 16, 96),
                        itemCount: usuarios.length,
                        itemBuilder: (context, index) => Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: EntradaAnimada(
                            ordem: index,
                            child: _tile(usuarioLogado!, usuarios[index]),
                          ),
                        ),
                      ),
              ),
            },
    );
  }
}

/// Quantos usuários há em cada nível, com a medalha do nível.
class _PlacarNiveis extends StatelessWidget {
  const _PlacarNiveis({required this.usuarios});

  final List<UsuarioModel> usuarios;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          for (final nivel in NivelAcesso.values)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Medalha3D(
                  cor: nivel.corMedalha,
                  texto: '${nivel.valor}',
                  tamanho: 24,
                  fase: nivel.valor / 3,
                ),
                const SizedBox(width: 6),
                Text(
                  nivel.nomeMedalha,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 6),
                Contador(
                  valor: usuarios.where((u) => u.nivel == nivel).length,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Aviso extends StatelessWidget {
  const _Aviso({
    required this.figura,
    required this.texto,
    this.acao,
    this.cor = AppColors.azul,
  });

  final TipoIconeAnimado3D figura;
  final String texto;
  final Widget? acao;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 40),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: IconeAnimado3D(figura, tamanho: 72),
          ),
          const SizedBox(height: 16),
          Text(
            texto,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.titulo(context),
            ),
          ),
          if (acao != null) ...[const SizedBox(height: 24), acao!],
        ],
      ),
    );
  }
}
