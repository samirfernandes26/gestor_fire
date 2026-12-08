import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:gestor_fire/core/extensions/build_context_extention.dart';
import 'package:gestor_fire/core/ui/app_colors.dart';
import 'package:gestor_fire/core/ui/helpers/messages.dart';
import 'package:gestor_fire/core/ui/widgets/game/game_card.dart';
import 'package:gestor_fire/core/ui/widgets/game/pressionavel_3d.dart';
import 'package:gestor_fire/screens/lista_instances/lista_instances_vm.dart';
import 'package:gestor_fire/shared/infra/routes/route_generator.dart';
import 'package:gestor_fire/shared/model/instancia_model.dart';
import 'package:gestor_fire/shared/model/usuario_model.dart';

class InstanciaCard extends ConsumerWidget {
  const InstanciaCard({
    super.key,
    required this.instancia,
    required this.usuario,
    required this.enableSlide,
  });

  final InstanciaModel instancia;
  final UsuarioModel usuario;
  final bool enableSlide;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ListaInstancesVm() = ref.read(listaInstancesVmProvider.notifier);

    final corStatus = instancia.ativo ? AppColors.verde : AppColors.azul;

    return Slidable(
      enabled: enableSlide,
      closeOnScroll: true,
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        extentRatio: 0.3,
        children: [_AcaoCopiarId(idDocumento: instancia.documentoId)],
      ),
      // A borda 3D do cartão fica dentro do Slidable: assim o botão revelado
      // ao deslizar tem a mesma altura e a mesma borda do cartão.
      child: Padding(
        padding: const EdgeInsets.only(bottom: GameCard.profundidade),
        child: GameCard(
          destaque: corStatus,
          onTap: () {
            context.navigator.pushNamed(
              RouteGeneratorKeys.visualizarInstance,
              arguments: {
                'instancia': instancia,
                'usuario': usuario,
                'reload': true,
              },
            );
          },
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: corStatus.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.location_city_rounded,
                  color: corStatus,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            instancia.nome.toUpperCase(),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 2,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: AppColors.escuro(context)
                                  ? Colors.white
                                  : AppColors.azulEscuro,
                              height: 1.2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Pilula(
                          texto: instancia.ativo ? 'ATIVA' : 'INATIVA',
                          cor: corStatus,
                          solida: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.link_rounded,
                          size: 16,
                          color: AppColors.secundario(context),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            instancia.url.toString(),
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.secundario(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _AppsAtivos(instancia: instancia),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Botão revelado ao deslizar o card: copia o ID do documento da instância.
class _AcaoCopiarId extends StatelessWidget {
  const _AcaoCopiarId({required this.idDocumento});

  final String idDocumento;

  Future<void> _copiar(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: idDocumento));
    await HapticFeedback.lightImpact();

    if (!context.mounted) return;

    Messages.showSuccess('ID do documento copiado: $idDocumento', context);
    await Slidable.of(context)?.close();
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(left: 10),
        child: SizedBox.expand(
          child: Pressionavel3D(
            cor: AppColors.azul,
            raio: 22,
            profundidade: GameCard.profundidade,
            rotuloAcessivel: 'Copiar ID da instância',
            onTap: () => _copiar(context),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.copy_rounded, color: Colors.white, size: 28),
                SizedBox(height: 6),
                Text(
                  'Copiar ID',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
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

/// Apps liberados para o município (flags acs, ace e motorista), com os
/// mesmos ícones da tela de detalhes da instância. Verde com a instância
/// ativa; azul com ela desativada.
class _AppsAtivos extends StatelessWidget {
  const _AppsAtivos({required this.instancia});

  final InstanciaModel instancia;

  @override
  Widget build(BuildContext context) {
    final apps = [
      if (instancia.acs) (icone: Icons.health_and_safety_rounded, nome: 'ACS'),
      if (instancia.ace) (icone: Icons.pest_control_rounded, nome: 'ACE'),
      if (instancia.motorista)
        (icone: Icons.directions_car_rounded, nome: 'Motorista'),
    ];

    if (apps.isEmpty) {
      return Text(
        'Nenhum app ativo',
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AppColors.secundario(context),
        ),
      );
    }

    final cor = instancia.ativo ? AppColors.verde : AppColors.azul;

    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        for (final app in apps)
          Pilula(texto: app.nome, icone: app.icone, cor: cor),
      ],
    );
  }
}
