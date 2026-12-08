import 'package:json_annotation/json_annotation.dart';

part 'usuario_model.g.dart';

@JsonSerializable()
class UsuarioModel {
  UsuarioModel({
    this.userId,
    required this.sexo,
    required this.ativo,
    required this.cpf,
    required this.funcao,
    required this.nome,
    this.nivelAcesso,
  });

  String? userId;
  String sexo;
  int ativo;
  int cpf;

  /// Texto ("administrador") ou, em documentos criados à mão pelo console,
  /// o próprio nível (1, 2, 3). Número vira texto para não derrubar o login.
  @JsonKey(fromJson: _funcaoDoJson)
  String funcao;
  String nome;

  /// 1, 2 ou 3. Usuários antigos não têm: ver `UsuarioNivelAcesso.nivel`.
  @JsonKey(name: 'nivel_acesso', fromJson: _nivelAcessoDoJson)
  int? nivelAcesso;

  UsuarioModel copyWithFromJson(Map<String, dynamic> json) =>
      this
        ..sexo = json['sexo'] as String
        ..sexo = json['userId'] as String
        ..ativo = json['ativo'] as int
        ..cpf = json['cpf'] as int
        ..funcao = json['funcao'] as String
        ..nome = json['nome'] as String;

  factory UsuarioModel.fromJson(Map<String, dynamic> json) =>
      _$UsuarioModelFromJson(json);

  Map<String, dynamic> toJson() => _$UsuarioModelToJson(this);
}

/// Aceita número ou texto ("1") para não derrubar o login se alguém gravar
/// o nível como string pelo console.
int? _nivelAcessoDoJson(Object? valor) =>
    valor is num ? valor.toInt() : int.tryParse('${valor ?? ''}');

String _funcaoDoJson(Object? valor) => '${valor ?? ''}';
