import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gestor_fire/core/extensions/build_context_extention.dart';
import 'package:gestor_fire/core/ui/app_colors.dart';
import 'package:gestor_fire/core/ui/widgets/game/entrada_animada.dart';
import 'package:gestor_fire/core/ui/widgets/game/game_card.dart';
import 'package:gestor_fire/core/ui/widgets/game/game_scaffold.dart';
import 'package:gestor_fire/core/ui/widgets/game/icones_3d.dart';
import 'package:gestor_fire/screens/visualizar_instance/visualizar_instance_state.dart';
import 'package:gestor_fire/screens/visualizar_instance/visualizar_instance_vm.dart';
import 'package:gestor_fire/shared/infra/routes/route_generator.dart';

class VisualizarInstanceScreen extends ConsumerStatefulWidget {
  const VisualizarInstanceScreen({super.key});

  @override
  ConsumerState<VisualizarInstanceScreen> createState() =>
      _VisualizarInstanceScreenState();
}

class _VisualizarInstanceScreenState
    extends ConsumerState<VisualizarInstanceScreen> {
  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic>? arguments =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    final VisualizarInstanceVm(:loadData) = ref.read(
      visualizarInstanceVmProvider.notifier,
    );

    final VisualizarInstanceState(:instancia, :status, :usuario) = ref.watch(
      visualizarInstanceVmProvider,
    );

    if (status == VisualizarInstanceStatus.initial ||
        arguments?['reload'] == true) {
      Future(() async {
        arguments!['reload'] = false;
        await loadData(arguments['instancia'], arguments['usuario']);
      });
    }

    final ativa = instancia?.ativo == true;

    final apps = [
      (
        icone: TipoIcone3D.saude,
        nome: 'ACS',
        rotulo: 'Versa Saúde ACS',
        ligado: instancia?.acs == true,
      ),
      (
        icone: TipoIcone3D.mosquito,
        nome: 'ACE',
        rotulo: 'Versa Saúde ACE',
        ligado: instancia?.ace == true,
      ),
      (
        icone: TipoIcone3D.carro,
        nome: 'Motorista',
        rotulo: 'Versa Saúde Motorista',
        ligado: instancia?.motorista == true,
      ),
    ];

    return PopScope(
      canPop: true,
      child: GameScaffold(
        titulo: 'Visualizar Instância',
        cabecalho: EntradaAnimada(
          child: Row(
            children: [
              // Bandeira verde com a instância ativa, azul com ela inativa.
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.white, Color(0xFFDCE8FF)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.azulEscuro.withValues(alpha: 0.55),
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icone3D(
                  TipoIcone3D.cidade,
                  tamanho: 58,
                  corBandeira: ativa ? AppColors.verde : AppColors.azul,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      instancia?.nome.toUpperCase() ?? 'Nova Instância',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Pilula(
                      texto: ativa ? 'INSTÂNCIA ATIVA' : 'INSTÂNCIA INATIVA',
                      icone: ativa
                          ? Icons.check_circle_rounded
                          : Icons.pause_circle_rounded,
                      cor: ativa ? AppColors.verde : AppColors.azulEscuro,
                      solida: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          tooltip: 'Editar instância',
          onPressed: () async {
            final result = await context.navigator.pushNamed(
              RouteGeneratorKeys.instanceScreen,
              arguments: {
                'instancia': instancia,
                'reload': true,
                'usuario': usuario,
              },
            );

            if (result is Map<String, dynamic> &&
                result['instancia'] != null &&
                result['usuario'] != null &&
                context.mounted) {
              await loadData(result['instancia'], result['usuario']);
            }
          },
          child: const Icon(Icons.edit_rounded, size: 28),
        ),
        body: Scrollbar(
          thickness: 5,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 96),
            children: [
              const TituloSecao(
                texto: 'Apps do município',
                icone: Icons.extension_rounded,
              ),
              EntradaAnimada(
                ordem: 1,
                child: Row(
                  children: [
                    for (var i = 0; i < apps.length; i++) ...[
                      if (i > 0) const SizedBox(width: 10),
                      Expanded(
                        child: _AppPoder(
                          icone: apps[i].icone,
                          nome: apps[i].nome,
                          rotulo: apps[i].rotulo,
                          ligado: apps[i].ligado,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const TituloSecao(
                texto: 'Dados da instância',
                icone: Icons.info_rounded,
              ),
              EntradaAnimada(
                ordem: 2,
                child: GameCard(
                  child: Column(
                    children: [
                      _rowInfo(
                        context,
                        icon: Icons.badge_rounded,
                        label: 'Nome da instância exibido',
                        description: instancia?.nome.toUpperCase(),
                      ),
                      _rowInfo(
                        context,
                        icon: Icons.place_rounded,
                        label: 'Localidade ID',
                        description: instancia?.localidadeId.toString(),
                      ),
                      _rowInfo(
                        context,
                        icon: Icons.power_settings_new_rounded,
                        label: 'Instância ativa',
                        description: ativa ? 'Sim' : 'Não',
                        color: ativa ? AppColors.verde : AppColors.azul,
                      ),
                      _rowInfo(
                        context,
                        icon: Icons.link_rounded,
                        label: 'URL de acesso',
                        description: instancia?.url,
                        ultimo: true,
                      ),
                    ],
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

/// Cartão de um app (ACS, ACE, Motorista): verde quando em funcionamento.
class _AppPoder extends StatelessWidget {
  const _AppPoder({
    required this.icone,
    required this.nome,
    required this.rotulo,
    required this.ligado,
  });

  final TipoIcone3D icone;
  final String nome;
  final String rotulo;
  final bool ligado;

  @override
  Widget build(BuildContext context) {
    final escuro = AppColors.escuro(context);

    return Semantics(
      label: '$rotulo: ${ligado ? 'Em funcionamento' : 'Desativado'}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        decoration: BoxDecoration(
          gradient: ligado ? AppColors.gradienteVerde : null,
          color: ligado
              ? null
              : (escuro ? AppColors.cardEscuro : const Color(0xFFE3E9F7)),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: ligado
                  ? AppColors.sombra(AppColors.verde)
                  : (escuro ? Colors.black26 : const Color(0xFFC5D0EA)),
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            // "Encaixe" redondo onde o ícone fica; desligado, ele desbota.
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                gradient: ligado
                    ? const RadialGradient(
                        center: Alignment(-0.3, -0.4),
                        colors: [Colors.white, Color(0xFFE2EAFA)],
                      )
                    : null,
                color: ligado
                    ? null
                    : (escuro ? Colors.white10 : Colors.white70),
                shape: BoxShape.circle,
                boxShadow: ligado
                    ? [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.18),
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : null,
              ),
              child: Icone3D(icone, tamanho: 44, apagado: !ligado),
            ),
            const SizedBox(height: 8),
            Text(
              nome,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w900,
                color: ligado ? Colors.white : AppColors.secundario(context),
              ),
            ),
            Text(
              ligado ? 'Em funcionamento' : 'Desativado',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: ligado
                    ? Colors.white.withValues(alpha: 0.9)
                    : AppColors.secundario(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _rowInfo(
  BuildContext context, {
  required String label,
  String? description,
  IconData? icon,
  Color? color,
  bool ultimo = false,
}) {
  final cor = color ?? AppColors.azul;

  return Padding(
    padding: EdgeInsets.only(bottom: ultimo ? 0 : 14),
    child: Row(
      children: [
        if (icon != null)
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: cor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: cor, size: 22),
          ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.secundario(context),
                ),
              ),
              Text(
                description ?? 'Não informado',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.titulo(context),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
