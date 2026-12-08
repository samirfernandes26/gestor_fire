import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:gestor_fire/core/extensions/build_context_extention.dart';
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

    return Slidable(
      enabled: enableSlide,
      closeOnScroll: true,
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            onPressed: (context) async {
              final idDocumento = instancia.documentoId;

              await Clipboard.setData(ClipboardData(text: idDocumento));

              if (!context.mounted) return;

              context.scaffoldMessenger
                ..clearSnackBars()
                ..showSnackBar(
                  SnackBar(
                    content: Text('ID do documento copiado: $idDocumento'),
                  ),
                );
            },
            backgroundColor: Colors.blue.shade100,
            foregroundColor: Colors.blueAccent.shade700,
            borderRadius: const BorderRadius.all(Radius.circular(16.0)),
            label: 'Copiar ID',
            icon: Icons.copy,
          ),
        ],
      ),
      child: Card(
        clipBehavior: Clip.antiAlias,
        elevation: 4,
        child: InkWell(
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
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              instancia.nome.toUpperCase(),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 2,
                              style: context.theme.textTheme.titleLarge
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color:
                                        context.brightness == Brightness.light
                                            ? Colors.blueAccent
                                            : Colors.white,
                                  ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            instancia.url.toString(),
                            overflow: TextOverflow.ellipsis,
                            style: context.theme.textTheme.titleSmall?.copyWith(
                              color:
                                  context.brightness == Brightness.light
                                      ? Colors.blueGrey
                                      : Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _AppsAtivos(instancia: instancia),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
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
      if (instancia.acs) (icone: Icons.health_and_safety, nome: 'ACS'),
      if (instancia.ace) (icone: Icons.pest_control, nome: 'ACE'),
      if (instancia.motorista) (icone: Icons.directions_car, nome: 'Motorista'),
    ];

    if (apps.isEmpty) {
      return Text(
        'Nenhum app ativo',
        style: context.theme.textTheme.bodySmall?.copyWith(color: Colors.grey),
      );
    }

    final claro = context.brightness == Brightness.light;
    final base = instancia.ativo ? Colors.green : Colors.blue;
    final cor = claro ? base.shade800 : Colors.white;

    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final app in apps)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: claro ? base.shade50 : base.shade900,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(app.icone, size: 16, color: cor),
                const SizedBox(width: 4),
                Text(
                  app.nome,
                  style: context.theme.textTheme.labelMedium?.copyWith(
                    color: cor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
