import 'package:diacritic/diacritic.dart';
import 'package:gestor_fire/shared/model/usuario_model.dart';

/// Nível de acesso do usuário do gestor. O nível 1 é o mais completo.
///
/// Gravado no Firestore em `usuarios/{id}.nivel_acesso` (1, 2 ou 3). Usuários
/// antigos só têm `funcao` em texto; para eles o nível é deduzido da função
/// (ver [NivelAcesso.daFuncao]), sem precisar migrar o banco.
enum NivelAcesso {
  nivel1(
    valor: 1,
    descricao: 'Acesso total: todas as instâncias, cadastra instâncias e usuários',
    funcaoLegada: 'administrador',
  ),
  nivel2(
    valor: 2,
    descricao:
        'Todas as instâncias (edita, mas não cadastra); vê os usuários, '
        'sem alterar',
    funcaoLegada: 'usuario',
  ),
  nivel3(
    valor: 3,
    descricao: 'Somente instâncias de homologação, teste e desenvolvimento',
    funcaoLegada: 'desenvolvedor',
  );

  const NivelAcesso({
    required this.valor,
    required this.descricao,
    required this.funcaoLegada,
  });

  final int valor;
  final String descricao;

  /// Gravado também em `funcao` nos usuários novos, para que versões antigas
  /// do app (que só leem `funcao`) deem a mesma permissão.
  final String funcaoLegada;

  String get nome => 'Nível $valor';

  bool get veTodasInstancias => this != nivel3;
  bool get cadastraInstancia => this == nivel1;
  bool get cadastraUsuario => this == nivel1;

  /// Nível 1 e 2 abrem a tela de usuários; o 2 só consulta.
  bool get veUsuarios => this != nivel3;

  /// Só o nível 1 edita, desativa ou exclui usuários, e nunca um usuário de
  /// nível 1 (inclusive ele mesmo): assim ninguém tira o acesso de quem
  /// administra.
  bool podeEditar(NivelAcesso alvo) => this == nivel1 && alvo != nivel1;

  static NivelAcesso? doValor(Object? valor) {
    final numero = valor is num ? valor.toInt() : int.tryParse('$valor');

    for (final nivel in values) {
      if (nivel.valor == numero) return nivel;
    }

    return null;
  }

  /// Regra antiga por texto: administrador → 1, desenvolvedor → 3,
  /// qualquer outra função → 2. Se a função for o próprio número do nível
  /// ("1", "2", "3"), usa esse nível.
  static NivelAcesso daFuncao(String funcao) {
    final pelaNumeracao = doValor(funcao.trim());
    if (pelaNumeracao != null) return pelaNumeracao;

    final normalizada = removeDiacritics(funcao.toLowerCase().trim());

    switch (normalizada) {
      case 'administrador' || 'adiministrador' || 'admin':
        return nivel1;
      case 'desenvolvedor':
        return nivel3;
      default:
        return nivel2;
    }
  }
}

extension UsuarioNivelAcesso on UsuarioModel {
  /// `nivel_acesso` gravado tem prioridade; senão, deduz pela `funcao`.
  NivelAcesso get nivel =>
      NivelAcesso.doValor(nivelAcesso) ?? NivelAcesso.daFuncao(funcao);
}
