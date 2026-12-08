import 'package:flutter/material.dart';
import 'package:gestor_fire/core/extensions/build_context_extention.dart';
import 'package:gestor_fire/core/ui/constants/images_constants.dart';
import 'package:gestor_fire/shared/model/nivel_acesso.dart';
import 'package:gestor_fire/shared/model/usuario_model.dart';

class TileUser extends StatelessWidget {
  const TileUser({super.key, this.onTap, this.trailing, required this.user});

  final VoidCallback? onTap;
  final Widget? trailing;
  final UsuarioModel user;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder:
          (context, constraints) => Card(
            clipBehavior: Clip.antiAlias,
            elevation: 5,
            surfaceTintColor:
                context.brightness == Brightness.light
                    ? Colors.white
                    : Colors.transparent,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListTile(
                  contentPadding: const EdgeInsets.all(8),
                  onTap: onTap,
                  trailing: trailing,
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          user.sexo == 'feminino'
                              ? Image.asset(
                                ImagesConstants.avatarFeminino,
                                semanticLabel: 'Avatar Feminino',
                                width: 64,
                              )
                              : Image.asset(
                                ImagesConstants.avatarMasculino,
                                semanticLabel: 'Avatar Masculino',
                                width: 64,
                              ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      'Nome:',
                                      style: TextStyle(
                                        color: Colors.blueAccent,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      user.nome,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Colors.blueAccent,
                                        fontSize: 16,
                                        fontWeight: FontWeight.normal,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Text(
                                      'Nível:',
                                      style: TextStyle(
                                        color: Colors.blueAccent,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      user.ativo == 1
                                          ? user.nivel.nome
                                          : '${user.nivel.nome} (inativo)',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Colors.blueAccent,
                                        fontSize: 16,
                                        fontWeight: FontWeight.normal,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
    );
  }
}
