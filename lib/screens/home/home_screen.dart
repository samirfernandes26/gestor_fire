import 'package:flutter/material.dart';
import 'package:gestor_fire/core/extensions/build_context_extention.dart';
import 'package:gestor_fire/core/ui/widgets/buttons/button/button.dart';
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Início'),
        automaticallyImplyLeading: false,
      ),
      body: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color:
              context.brightness == Brightness.dark
                  ? Colors.transparent
                  : context.theme.colorScheme.surface,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: ListView(
          children: [
            Text(
              'Olá, ${usuario.nome}',
              style: context.theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            Button(
              textButton: 'Instâncias',
              colorText: Colors.white,
              colorButton: Colors.blueAccent,
              fontWeight: FontWeight.w700,
              leadingIcon: const Icon(Icons.dns_outlined, color: Colors.white),
              onPressed:
                  () => context.navigator.pushNamed(
                    RouteGeneratorKeys.listaInstances,
                    arguments: {'reload': true, 'usuario': usuario},
                  ),
            ),
            if (usuario.nivel.veUsuarios) ...[
              const SizedBox(height: 12),
              Button(
                textButton: 'Usuários',
                colorText: Colors.white,
                colorButton: Colors.blueAccent,
                fontWeight: FontWeight.w700,
                leadingIcon: const Icon(
                  Icons.manage_accounts_outlined,
                  color: Colors.white,
                ),
                onPressed:
                    () => context.navigator.pushNamed(
                      RouteGeneratorKeys.usuarios,
                      arguments: {'usuario': usuario},
                    ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
