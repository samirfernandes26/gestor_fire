import 'package:flutter/material.dart';
import 'package:gestor_fire/core/extensions/build_context_extention.dart';
import 'package:gestor_fire/core/ui/app_colors.dart';
import 'package:gestor_fire/core/ui/constants/images_constants.dart';
import 'package:gestor_fire/core/ui/widgets/game/entrada_animada.dart';
import 'package:gestor_fire/core/ui/widgets/game/game_card.dart';
import 'package:gestor_fire/core/ui/widgets/game/game_scaffold.dart';
import 'package:gestor_fire/core/ui/widgets/game/icones_3d.dart';
import 'package:gestor_fire/core/ui/widgets/game/medalha_nivel.dart';
import 'package:gestor_fire/shared/infra/routes/route_generator.dart';
import 'package:gestor_fire/shared/model/nivel_acesso.dart';
import 'package:gestor_fire/shared/model/usuario_model.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic>? arguments =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    final UsuarioModel usuario = arguments?['usuario'] as UsuarioModel;
    final nivel = usuario.nivel;

    final missoes = [
      _Missao(
        titulo: 'Instâncias',
        descricao: 'Municípios, URLs e apps ativos',
        figura: TipoIconeAnimado3D.globo,
        gradiente: AppColors.gradienteAzul,
        onTap: () => context.navigator.pushNamed(
          RouteGeneratorKeys.listaInstances,
          arguments: {'reload': true, 'usuario': usuario},
        ),
      ),
      if (nivel.veUsuarios)
        _Missao(
          titulo: 'Usuários',
          descricao: 'Equipe e níveis de acesso',
          figura: TipoIconeAnimado3D.equipe,
          gradiente: AppColors.gradienteRoxo,
          onTap: () => context.navigator.pushNamed(
            RouteGeneratorKeys.usuarios,
            arguments: {'usuario': usuario},
          ),
        ),
    ];

    // O que o nível libera, mostrado como conquistas.
    final habilidades = [
      (
        figura: TipoIconeAnimado3D.globo,
        texto: nivel.veTodasInstancias
            ? 'Ver todas as instâncias'
            : 'Ver instâncias de teste',
        liberada: true,
      ),
      (
        figura: TipoIconeAnimado3D.pino,
        texto: 'Cadastrar instâncias',
        liberada: nivel.cadastraInstancia,
      ),
      (
        figura: TipoIconeAnimado3D.olho,
        texto: 'Ver usuários',
        liberada: nivel.veUsuarios,
      ),
      (
        figura: TipoIconeAnimado3D.gerenciar,
        texto: 'Gerenciar usuários',
        liberada: nivel.cadastraUsuario,
      ),
    ];

    return GameScaffold(
      titulo: 'Início',
      automaticallyImplyLeading: false,
      cabecalho: EntradaAnimada(child: _CartaoJogador(usuario: usuario)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        children: [
          const TituloSecao(
            texto: 'Escolha sua missão',
            figura: IconeAnimado3D(TipoIconeAnimado3D.controle, tamanho: 34),
          ),
          for (var i = 0; i < missoes.length; i++)
            EntradaAnimada(
              ordem: i + 1,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: missoes[i],
              ),
            ),
          const SizedBox(height: 8),
          const TituloSecao(
            texto: 'Habilidades do seu nível',
            figura: IconeAnimado3D(TipoIconeAnimado3D.trofeu, tamanho: 34),
          ),
          EntradaAnimada(
            ordem: missoes.length + 1,
            child: GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.55,
              children: [
                for (final habilidade in habilidades)
                  _Habilidade(
                    figura: habilidade.figura,
                    texto: habilidade.texto,
                    liberada: habilidade.liberada,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CartaoJogador extends StatelessWidget {
  const _CartaoJogador({required this.usuario});

  final UsuarioModel usuario;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(color: usuario.nivel.corMedalha, width: 3),
              ),
              child: ClipOval(
                child: Image.asset(
                  usuario.sexo == 'feminino'
                      ? ImagesConstants.avatarFeminino
                      : ImagesConstants.avatarMasculino,
                  width: 68,
                  height: 68,
                  semanticLabel: 'Avatar',
                ),
              ),
            ),
            Positioned(
              right: -4,
              bottom: -4,
              child: MedalhaNivelAnimada(nivel: usuario.nivel, tamanho: 34),
            ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Olá,',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                usuario.nome,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 8),
              SeloNivel(nivel: usuario.nivel, sobreAzul: true, animada: true),
            ],
          ),
        ),
      ],
    );
  }
}

/// Pinta de branco, com opacidade pela claridade de cada ponto.
const _vidroBranco = ColorFilter.matrix([
  0, 0, 0, 0, 255, //
  0, 0, 0, 0, 255, //
  0, 0, 0, 0, 255, //
  0.13, 0.43, 0.04, 0.4, 0, //
]);

/// Botão grande de menu, como a seleção de fase de um jogo.
class _Missao extends StatelessWidget {
  const _Missao({
    required this.titulo,
    required this.descricao,
    required this.figura,
    required this.gradiente,
    required this.onTap,
  });

  final String titulo;
  final String descricao;
  final TipoIconeAnimado3D figura;
  final LinearGradient gradiente;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final corBase = gradiente.colors.last;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.sombra(corBase),
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: corBase.withValues(alpha: 0.3),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(gradient: gradiente),
          child: InkWell(
            onTap: onTap,
            child: Stack(
              children: [
                // Marca d'água: o mesmo ícone, grande, em "vidro branco"
                // (as partes claras ficam mais visíveis, o volume aparece).
                Positioned(
                  right: -24,
                  top: -24,
                  child: Opacity(
                    opacity: 0.22,
                    child: ColorFiltered(
                      colorFilter: _vidroBranco,
                      child: IconeAnimado3D(figura, tamanho: 120),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.white, Color(0xFFDCE8FF)],
                          ),
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.sombra(corBase),
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: IconeAnimado3D(figura, tamanho: 50),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              titulo,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              descricao,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconeAnimado3D(
                        TipoIconeAnimado3D.play,
                        tamanho: 42,
                        cor: corBase,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Habilidade extends StatelessWidget {
  const _Habilidade({
    required this.figura,
    required this.texto,
    required this.liberada,
  });

  final TipoIconeAnimado3D figura;
  final String texto;
  final bool liberada;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: liberada ? 1 : 0.55,
      child: GameCard(
        destaque: liberada ? AppColors.verde : null,
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                // Bloqueada: ícone parado e cinza, com o cadeado tremendo.
                IconeAnimado3D(figura, tamanho: 36, apagado: !liberada),
                const Spacer(),
                IconeAnimado3D(
                  liberada
                      ? TipoIconeAnimado3D.ativo
                      : TipoIconeAnimado3D.cadeado,
                  tamanho: 26,
                ),
              ],
            ),
            Text(
              texto,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: AppColors.titulo(context),
                height: 1.15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
