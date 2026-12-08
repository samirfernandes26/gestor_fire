import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gestor_fire/core/ui/widgets/game/icones_3d.dart';

/// Abre a cena de criação com uma gravação controlada pelo teste e devolve
/// onde guardar o resultado que a função entregar.
Future<List<bool>> _abrirCena(
  WidgetTester tester,
  Future<bool> gravacao,
) async {
  final resultados = <bool>[];
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () async => resultados.add(
                await mostrarCriacaoInstancia(
                  context,
                  nome: 'Belo Horizonte - MG',
                  tarefa: gravacao,
                  sucesso: (ok) => ok,
                ),
              ),
              child: const Text('cadastrar'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('cadastrar'));
  return resultados;
}

/// Avança o relógio em passos pequenos (as animações andam quadro a quadro).
Future<void> _avancar(WidgetTester tester, int milissegundos) async {
  for (var passado = 0; passado < milissegundos; passado += 50) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// A pílula com o nome do município fica na cena do começo ao fim.
final _cena = find.text('BELO HORIZONTE - MG');

void main() {
  testWidgets('gravação rápida: a cena dura de 5 a 8 segundos', (tester) async {
    final gravacao = Completer<bool>();
    final resultados = await _abrirCena(tester, gravacao.future);

    await _avancar(tester, 1000);
    gravacao.complete(true);

    await _avancar(tester, 4000);
    expect(_cena, findsOneWidget, reason: 'aos 5 s ainda está criando');

    await _avancar(tester, 3000);
    expect(_cena, findsNothing, reason: 'aos 8 s já fechou');
    expect(resultados, [true]);
  });

  testWidgets('gravação lenta: espera terminar e depois comemora', (
    tester,
  ) async {
    final gravacao = Completer<bool>();
    final resultados = await _abrirCena(tester, gravacao.future);

    await _avancar(tester, 9000);
    expect(_cena, findsOneWidget);
    expect(find.text('Finalizando o cadastro...'), findsOneWidget);

    gravacao.complete(true);
    await _avancar(tester, 500);
    expect(find.text('Instância criada!'), findsOneWidget);
    expect(find.text('Parabéns!'), findsOneWidget);

    await _avancar(tester, 2500);
    expect(_cena, findsNothing);
    expect(resultados, [true]);
  });

  testWidgets('falha na gravação: fecha na hora, sem comemorar', (
    tester,
  ) async {
    final gravacao = Completer<bool>();
    final resultados = await _abrirCena(tester, gravacao.future);

    await _avancar(tester, 1000);
    gravacao.complete(false);
    await _avancar(tester, 500);

    expect(_cena, findsNothing);
    expect(find.text('Instância criada!'), findsNothing);
    expect(resultados, [false]);
  });

  testWidgets('o botão voltar não fecha a cena no meio', (tester) async {
    final gravacao = Completer<bool>();
    await _abrirCena(tester, gravacao.future);
    await _avancar(tester, 1000);

    await tester.binding.handlePopRoute();
    await _avancar(tester, 500);
    expect(_cena, findsOneWidget);

    gravacao.complete(false);
    await _avancar(tester, 500);
  });
}
