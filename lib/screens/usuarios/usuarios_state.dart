import 'package:gestor_fire/shared/model/usuario_model.dart';

enum UsuariosStatus { intial, carregando, carregado, erro }

class UsuariosState {
  UsuariosState({
    required this.status,
    this.usuarios = const [],
    this.usuarioLogado,
    this.mensagem,
  });

  UsuariosState.initial() : this(status: UsuariosStatus.intial);

  final UsuariosStatus status;
  final List<UsuarioModel> usuarios;

  /// Quem está usando o gestor (dono do log de cadastro).
  final UsuarioModel? usuarioLogado;

  /// Erro de carregamento exibido na tela.
  final String? mensagem;

  UsuariosState copyWith({
    UsuariosStatus? status,
    List<UsuarioModel>? usuarios,
    UsuarioModel? usuarioLogado,
    String? mensagem,
  }) {
    return UsuariosState(
      status: status ?? this.status,
      usuarios: usuarios ?? this.usuarios,
      usuarioLogado: usuarioLogado ?? this.usuarioLogado,
      mensagem: mensagem,
    );
  }
}
