import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:diacritic/diacritic.dart';
import 'package:gestor_fire/core/helper/cpf.dart';
import 'package:gestor_fire/screens/usuarios/usuarios_state.dart';
import 'package:gestor_fire/shared/model/nivel_acesso.dart';
import 'package:gestor_fire/shared/model/usuario_model.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'usuarios_vm.g.dart';

@Riverpod()
class UsuariosVm extends _$UsuariosVm {
  @override
  UsuariosState build() => UsuariosState.initial();

  CollectionReference<Map<String, dynamic>> get _usuariosRef =>
      FirebaseFirestore.instance.collection('usuarios');

  Future<void> loadData({required UsuarioModel usuarioLogado}) async {
    state = state.copyWith(
      status: UsuariosStatus.carregando,
      usuarioLogado: usuarioLogado,
    );

    try {
      final snapshot = await _usuariosRef.get();
      final usuarios = <UsuarioModel>[];

      for (final doc in snapshot.docs) {
        try {
          usuarios.add(UsuarioModel.fromJson({'userId': doc.id, ...doc.data()}));
        } catch (erro, stackTrace) {
          // Um documento fora do padrão não pode esconder a lista inteira.
          log(
            'Usuário ${doc.id} ignorado: formato inválido',
            error: erro,
            stackTrace: stackTrace,
          );
        }
      }

      usuarios.sort(
        (a, b) => removeDiacritics(
          a.nome.toLowerCase(),
        ).compareTo(removeDiacritics(b.nome.toLowerCase())),
      );

      state = state.copyWith(
        status: UsuariosStatus.carregado,
        usuarios: usuarios,
      );
    } on FirebaseException catch (erro, stackTrace) {
      log('Erro ao listar usuários', error: erro, stackTrace: stackTrace);
      state = state.copyWith(
        status: UsuariosStatus.erro,
        mensagem: 'Erro Firebase [${erro.code}]: ${erro.message ?? 'sem detalhes'}',
      );
    } catch (erro, stackTrace) {
      log('Erro ao listar usuários', error: erro, stackTrace: stackTrace);
      state = state.copyWith(
        status: UsuariosStatus.erro,
        mensagem: 'Erro ao listar usuários: $erro',
      );
    }
  }

  /// Cadastra o usuário. Retorna a mensagem de erro, ou null se cadastrou.
  Future<String?> cadastrar({
    required String nome,
    required String cpf,
    required String sexo,
    required NivelAcesso nivel,
  }) async {
    final usuarioLogado = state.usuarioLogado;

    if (usuarioLogado == null || !usuarioLogado.nivel.cadastraUsuario) {
      return 'Só usuários de nível 1 podem cadastrar usuários.';
    }

    final cpfDigitos = somenteDigitos(cpf);
    if (!cpfValido(cpfDigitos)) return 'CPF inválido.';

    final nomeLimpo = nome.trim().replaceAll(RegExp(r'\s+'), ' ');
    final cpfNumero = int.parse(cpfDigitos);

    try {
      // O login procura pelo campo cpf: dois usuários com o mesmo CPF
      // deixariam o login imprevisível.
      final existente =
          await _usuariosRef.where('cpf', isEqualTo: cpfNumero).limit(1).get();

      if (existente.docs.isNotEmpty) {
        final outro = existente.docs.first;
        return 'Já existe um usuário com este CPF: '
            '${outro.data()['nome'] ?? outro.id}.';
      }

      // ID automático do Firestore. Sem campo "senha": o login usa o CPF.
      await _usuariosRef.add({
        'ativo': 1,
        'cpf': cpfNumero,
        'nome': nomeLimpo,
        'sexo': sexo,
        'nivel_acesso': nivel.valor,
        'funcao': nivel.funcaoLegada,
      });

      await _registrarLog(
        usuarioLogado,
        'Cadastrou o usuário $nomeLimpo (${nivel.nome})',
      );

      await loadData(usuarioLogado: usuarioLogado);

      return null;
    } on FirebaseException catch (erro, stackTrace) {
      log('Erro ao cadastrar usuário', error: erro, stackTrace: stackTrace);
      return 'Erro Firebase [${erro.code}]: ${erro.message ?? 'sem detalhes'}';
    } catch (erro, stackTrace) {
      log('Erro ao cadastrar usuário', error: erro, stackTrace: stackTrace);
      return 'Erro ao cadastrar usuário: $erro';
    }
  }

  /// Edita nome, CPF, sexo, nível e situação (ativo) de um usuário de nível
  /// 2 ou 3. Retorna a mensagem de erro, ou null se salvou.
  Future<String?> editar({
    required UsuarioModel usuario,
    required String nome,
    required String cpf,
    required String sexo,
    required NivelAcesso nivel,
    required bool ativo,
  }) async {
    final usuarioLogado = state.usuarioLogado;

    final cpfDigitos = somenteDigitos(cpf);
    if (!cpfValido(cpfDigitos)) return 'CPF inválido.';

    final nomeLimpo = nome.trim().replaceAll(RegExp(r'\s+'), ' ');
    final cpfNumero = int.parse(cpfDigitos);

    try {
      final (alvo, erro) = await _alvoEditavel(usuarioLogado, usuario);
      if (erro != null) return erro;

      if (alvo!.cpf != cpfNumero) {
        final existente =
            await _usuariosRef
                .where('cpf', isEqualTo: cpfNumero)
                .limit(2)
                .get();
        final outro =
            existente.docs.where((doc) => doc.id != alvo.userId).firstOrNull;

        if (outro != null) {
          return 'Já existe um usuário com este CPF: '
              '${outro.data()['nome'] ?? outro.id}.';
        }
      }

      final mudancas = <String>[
        if (alvo.nome != nomeLimpo) 'nome',
        if (alvo.cpf != cpfNumero) 'CPF',
        if (alvo.sexo != sexo) 'sexo',
        if (alvo.nivel != nivel) '${alvo.nivel.nome} → ${nivel.nome}',
        if ((alvo.ativo == 1) != ativo) ativo ? 'reativado' : 'desativado',
      ];

      if (mudancas.isEmpty) return null;

      // Versões antigas do app só leem "funcao": ela só é trocada quando não
      // dá mais o mesmo nível, para não perder o texto original.
      final funcaoContinuaValendo =
          NivelAcesso.daFuncao(alvo.funcao) == nivel &&
          int.tryParse(alvo.funcao) == null;

      await _usuariosRef.doc(alvo.userId).update({
        'nome': nomeLimpo,
        'cpf': cpfNumero,
        'sexo': sexo,
        'nivel_acesso': nivel.valor,
        if (!funcaoContinuaValendo) 'funcao': nivel.funcaoLegada,
        'ativo': ativo ? 1 : 0,
      });

      await _registrarLog(
        usuarioLogado!,
        'Editou o usuário $nomeLimpo (${mudancas.join(', ')})',
      );

      await loadData(usuarioLogado: usuarioLogado);

      return null;
    } on FirebaseException catch (erro, stackTrace) {
      log('Erro ao editar usuário', error: erro, stackTrace: stackTrace);
      return 'Erro Firebase [${erro.code}]: ${erro.message ?? 'sem detalhes'}';
    } catch (erro, stackTrace) {
      log('Erro ao editar usuário', error: erro, stackTrace: stackTrace);
      return 'Erro ao editar usuário: $erro';
    }
  }

  /// Exclui o documento do usuário. Os logs dele (subcoleção) ficam como
  /// histórico. Retorna a mensagem de erro, ou null se excluiu.
  Future<String?> excluir(UsuarioModel usuario) async {
    final usuarioLogado = state.usuarioLogado;

    try {
      final (alvo, erro) = await _alvoEditavel(usuarioLogado, usuario);
      if (erro != null) return erro;

      await _usuariosRef.doc(alvo!.userId).delete();

      await _registrarLog(
        usuarioLogado!,
        'Excluiu o usuário ${alvo.nome} (CPF ${alvo.cpf}, ${alvo.nivel.nome})',
      );

      await loadData(usuarioLogado: usuarioLogado);

      return null;
    } on FirebaseException catch (erro, stackTrace) {
      log('Erro ao excluir usuário', error: erro, stackTrace: stackTrace);
      return 'Erro Firebase [${erro.code}]: ${erro.message ?? 'sem detalhes'}';
    } catch (erro, stackTrace) {
      log('Erro ao excluir usuário', error: erro, stackTrace: stackTrace);
      return 'Erro ao excluir usuário: $erro';
    }
  }

  /// Relê o usuário no Firestore antes de alterar: a lista na tela pode estar
  /// desatualizada (ex.: alguém o promoveu a nível 1 pelo console).
  Future<(UsuarioModel?, String?)> _alvoEditavel(
    UsuarioModel? usuarioLogado,
    UsuarioModel usuario,
  ) async {
    if (usuarioLogado == null || usuario.userId == null) {
      return (null, 'Usuário não identificado.');
    }

    final doc = await _usuariosRef.doc(usuario.userId).get();
    final dados = doc.data();

    if (dados == null) {
      return (null, 'Este usuário não existe mais. Atualize a lista.');
    }

    final alvo = UsuarioModel.fromJson({'userId': doc.id, ...dados});

    if (!usuarioLogado.nivel.podeEditar(alvo.nivel)) {
      return (
        null,
        usuarioLogado.nivel == NivelAcesso.nivel1
            ? 'Usuários de nível 1 não podem ser alterados.'
            : 'Só usuários de nível 1 podem alterar usuários.',
      );
    }

    return (alvo, null);
  }

  /// Mesmo padrão dos logs de instância: usuarios/{quem fez}/logs/{timestamp}.
  /// Falha no log não desfaz nem esconde o cadastro.
  Future<void> _registrarLog(UsuarioModel autor, String acao) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;

      await _usuariosRef
          .doc(autor.userId)
          .collection('logs')
          .doc(timestamp.toString())
          .set({'tipo_acao': acao, 'local': 'Usuários', 'log_id': timestamp});
    } catch (erro, stackTrace) {
      log('Erro ao gravar log de cadastro', error: erro, stackTrace: stackTrace);
    }
  }
}
