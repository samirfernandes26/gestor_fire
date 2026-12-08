import 'package:asyncstate/asyncstate.dart';
import 'package:diacritic/diacritic.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gestor_fire/core/ui/widgets/cards/instancia/instancia_card.dart';
import 'package:gestor_fire/core/ui/widgets/game/entrada_animada.dart';
import 'package:gestor_fire/core/ui/widgets/game/game_scaffold.dart';
import 'package:gestor_fire/core/ui/widgets/game/icones_3d.dart';
import 'package:gestor_fire/core/ui/widgets/game/placar.dart';
import 'package:gestor_fire/screens/lista_instances/lista_instances_state.dart';
import 'package:gestor_fire/screens/lista_instances/lista_instances_vm.dart';
import 'package:gestor_fire/shared/model/nivel_acesso.dart';
import 'package:gestor_fire/shared/model/usuario_model.dart';

class ListaInstancesScreen extends ConsumerStatefulWidget {
  const ListaInstancesScreen({super.key});

  @override
  ConsumerState<ListaInstancesScreen> createState() =>
      _ListaInstancesScreenState();
}

class _ListaInstancesScreenState extends ConsumerState<ListaInstancesScreen> {
  final formKey = GlobalKey<FormBuilderState>();

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic>? arguments =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    final ListaInstancesVm(:loadData, :newInstance) = ref.read(
      listaInstancesVmProvider.notifier,
    );

    final ListaInstancesState(:instancias, :usuario, :status) = ref.watch(
      listaInstancesVmProvider,
    );

    final instanciasOrdenadas = [...?instancias]
      ..sort((a, b) {
        final nomeA = removeDiacritics(a.nome.toLowerCase().trim());
        final nomeB = removeDiacritics(b.nome.toLowerCase().trim());
        return nomeA.compareTo(nomeB);
      });

    final UsuarioModel? usuarioAtual =
        usuario ?? arguments?['usuario'] as UsuarioModel?;

    final bool usuarioEhAdministrador =
        usuarioAtual?.nivel.cadastraInstancia ?? false;

    if (status == ListaInstancesStatus.intial && arguments?['reload'] == true) {
      arguments!['reload'] = false;
      Future(() async {
        await loadData(usuario: arguments['usuario']).asyncLoader();
      });
    }

    final ativas = instanciasOrdenadas.where((i) => i.ativo).length;

    return PopScope(
      canPop: status != ListaInstancesStatus.intial,
      child: GameScaffold(
        titulo: 'Instâncias',
        cabecalho: Column(
          children: [
            Placar(
              itens: [
                PlacarItem(
                  figura: const IconeAnimado3D(TipoIconeAnimado3D.globo),
                  valor: instanciasOrdenadas.length,
                  rotulo: 'Instâncias',
                ),
                PlacarItem(
                  figura: const IconeAnimado3D(TipoIconeAnimado3D.ativo),
                  valor: ativas,
                  rotulo: 'Ativas',
                ),
                PlacarItem(
                  figura: const IconeAnimado3D(TipoIconeAnimado3D.inativo),
                  valor: instanciasOrdenadas.length - ativas,
                  rotulo: 'Inativas',
                ),
              ],
            ),
            const SizedBox(height: 10),
            _PlacarApps(
              acs: instanciasOrdenadas.where((i) => i.acs).length,
              ace: instanciasOrdenadas.where((i) => i.ace).length,
              motorista: instanciasOrdenadas.where((i) => i.motorista).length,
            ),
          ],
        ),
        floatingActionButton: usuarioEhAdministrador
            ? FloatingActionButton(
                tooltip: 'Cadastrar instância',
                onPressed: () async {
                  await newInstance(context: context, formKey: formKey);
                },
                child: const Icon(Icons.add_location_alt_rounded, size: 30),
              )
            : null,
        body: ListView.builder(
          // Espaço para o botão "+" não cobrir o último cartão.
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 96),
          itemCount: instanciasOrdenadas.length,
          itemBuilder: (context, index) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: EntradaAnimada(
              ordem: index,
              child: InstanciaCard(
                enableSlide: true,
                instancia: instanciasOrdenadas[index],
                usuario: usuario!,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Quantas instâncias têm cada app ligado.
class _PlacarApps extends StatelessWidget {
  const _PlacarApps({
    required this.acs,
    required this.ace,
    required this.motorista,
  });

  final int acs;
  final int ace;
  final int motorista;

  @override
  Widget build(BuildContext context) {
    final apps = [
      (icone: Icons.health_and_safety_rounded, nome: 'ACS', valor: acs),
      (icone: Icons.pest_control_rounded, nome: 'ACE', valor: ace),
      (
        icone: Icons.directions_car_rounded,
        nome: 'Motorista',
        valor: motorista,
      ),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          for (final app in apps)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(app.icone, color: Colors.white, size: 18),
                const SizedBox(width: 4),
                Text(
                  app.nome,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 6),
                Contador(
                  valor: app.valor,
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
