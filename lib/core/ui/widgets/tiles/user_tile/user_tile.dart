import 'package:flutter/material.dart';
import 'package:gestor_fire/core/ui/app_colors.dart';
import 'package:gestor_fire/core/ui/constants/images_constants.dart';
import 'package:gestor_fire/core/ui/widgets/game/game_card.dart';
import 'package:gestor_fire/core/ui/widgets/game/icones_3d.dart';
import 'package:gestor_fire/core/ui/widgets/game/medalha_nivel.dart';
import 'package:gestor_fire/shared/model/nivel_acesso.dart';
import 'package:gestor_fire/shared/model/usuario_model.dart';

/// Cartão de usuário: avatar com a medalha do nível, nome e status.
class TileUser extends StatelessWidget {
  const TileUser({super.key, this.onTap, this.trailing, required this.user});

  final VoidCallback? onTap;
  final Widget? trailing;
  final UsuarioModel user;

  @override
  Widget build(BuildContext context) {
    final nivel = user.nivel;
    final ativo = user.ativo == 1;

    // Cada usuário anima num tempo diferente: a lista não pisca toda junta.
    final fase = (user.cpf % 97) / 97;

    return GameCard(
      destaque: ativo ? nivel.corMedalha : AppColors.textoSuave,
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Opacity(
            opacity: ativo ? 1 : 0.5,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    border: Border.all(color: nivel.corMedalha, width: 2.5),
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      user.sexo == 'feminino'
                          ? ImagesConstants.avatarFeminino
                          : ImagesConstants.avatarMasculino,
                      semanticLabel: user.sexo == 'feminino'
                          ? 'Avatar Feminino'
                          : 'Avatar Masculino',
                      width: 52,
                      height: 52,
                    ),
                  ),
                ),
                Positioned(
                  right: -4,
                  bottom: -4,
                  child: Medalha3D(
                    cor: nivel.corMedalha,
                    texto: '${nivel.valor}',
                    tamanho: 27,
                    fase: fase,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.nome,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w900,
                    color: AppColors.titulo(context),
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    Pilula(
                      texto: '${nivel.nome} · ${nivel.nomeMedalha}',
                      // Um pouco mais escura para o texto ter contraste.
                      cor: AppColors.sombra(nivel.corMedalha, 0.08),
                      figura: Medalha3D(
                        cor: nivel.corMedalha,
                        texto: '',
                        tamanho: 16,
                        fase: fase + 0.5,
                      ),
                    ),
                    if (!ativo)
                      Pilula(
                        texto: 'Inativo',
                        cor: AppColors.vermelho,
                        figura: IconeAnimado3D(
                          TipoIconeAnimado3D.bloqueado,
                          tamanho: 16,
                          fase: fase,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
  }
}
