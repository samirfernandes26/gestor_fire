import 'package:flutter_test/flutter_test.dart';
import 'package:gestor_fire/core/helper/cpf.dart';
import 'package:gestor_fire/shared/model/nivel_acesso.dart';
import 'package:gestor_fire/shared/model/usuario_model.dart';

UsuarioModel _usuario({required Object funcao, Object? nivel}) =>
    UsuarioModel.fromJson({
      'userId': 'teste',
      'ativo': 1,
      'cpf': 52998224725,
      'funcao': funcao,
      'nome': 'Teste',
      'sexo': 'masculino',
      if (nivel != null) 'nivel_acesso': nivel,
    });

void main() {
  group('cpfValido', () {
    test('aceita CPF válido, com ou sem máscara', () {
      expect(cpfValido('52998224725'), isTrue);
      expect(cpfValido('529.982.247-25'), isTrue);
      expect(cpfValido('11144477735'), isTrue);
    });

    test('recusa dígito verificador errado, tamanho errado e repetidos', () {
      expect(cpfValido('52998224724'), isFalse);
      expect(cpfValido('5299822472'), isFalse);
      expect(cpfValido('529982247250'), isFalse);
      expect(cpfValido('11111111111'), isFalse);
      expect(cpfValido('00000000000'), isFalse);
      expect(cpfValido(''), isFalse);
    });
  });

  group('nível de acesso', () {
    test('usuário antigo: deduz pela função', () {
      expect(_usuario(funcao: 'administrador').nivel, NivelAcesso.nivel1);
      expect(_usuario(funcao: 'Adiministrador').nivel, NivelAcesso.nivel1);
      expect(_usuario(funcao: 'admin').nivel, NivelAcesso.nivel1);
      expect(_usuario(funcao: 'desenvolvedor').nivel, NivelAcesso.nivel3);
      expect(_usuario(funcao: 'suporte').nivel, NivelAcesso.nivel2);
    });

    test('função numérica (documento criado no console) vira o nível', () {
      final usuario = _usuario(funcao: 1);
      expect(usuario.funcao, '1');
      expect(usuario.nivel, NivelAcesso.nivel1);
      expect(_usuario(funcao: 3).nivel, NivelAcesso.nivel3);
      expect(_usuario(funcao: '2').nivel, NivelAcesso.nivel2);
    });

    test('nivel_acesso gravado tem prioridade sobre a função', () {
      expect(
        _usuario(funcao: 'desenvolvedor', nivel: 1).nivel,
        NivelAcesso.nivel1,
      );
      expect(
        _usuario(funcao: 'administrador', nivel: 3).nivel,
        NivelAcesso.nivel3,
      );
    });

    test('nivel_acesso como texto ou inválido não derruba o login', () {
      expect(_usuario(funcao: 'x', nivel: '1').nivel, NivelAcesso.nivel1);
      expect(_usuario(funcao: 'desenvolvedor', nivel: 9).nivel, NivelAcesso.nivel3);
      expect(_usuario(funcao: 'x', nivel: 'abc').nivel, NivelAcesso.nivel2);
    });

    test('permissões de cada nível', () {
      expect(NivelAcesso.nivel1.veUsuarios, isTrue);
      expect(NivelAcesso.nivel1.cadastraUsuario, isTrue);
      expect(NivelAcesso.nivel1.cadastraInstancia, isTrue);
      expect(NivelAcesso.nivel1.veTodasInstancias, isTrue);

      expect(NivelAcesso.nivel2.veUsuarios, isTrue);
      expect(NivelAcesso.nivel2.cadastraUsuario, isFalse);
      expect(NivelAcesso.nivel2.cadastraInstancia, isFalse);
      expect(NivelAcesso.nivel2.veTodasInstancias, isTrue);

      expect(NivelAcesso.nivel3.veUsuarios, isFalse);
      expect(NivelAcesso.nivel3.cadastraUsuario, isFalse);
      expect(NivelAcesso.nivel3.cadastraInstancia, isFalse);
      expect(NivelAcesso.nivel3.veTodasInstancias, isFalse);
    });

    test('só nível 1 edita, e nunca um usuário de nível 1', () {
      expect(NivelAcesso.nivel1.podeEditar(NivelAcesso.nivel1), isFalse);
      expect(NivelAcesso.nivel1.podeEditar(NivelAcesso.nivel2), isTrue);
      expect(NivelAcesso.nivel1.podeEditar(NivelAcesso.nivel3), isTrue);

      for (final alvo in NivelAcesso.values) {
        expect(NivelAcesso.nivel2.podeEditar(alvo), isFalse);
        expect(NivelAcesso.nivel3.podeEditar(alvo), isFalse);
      }
    });

    test('a função gravada para versões antigas do app dá o mesmo nível', () {
      for (final nivel in NivelAcesso.values) {
        expect(NivelAcesso.daFuncao(nivel.funcaoLegada), nivel);
      }
    });
  });
}
