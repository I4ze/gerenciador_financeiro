import '../models/movimentacao.dart';
import '../utils/validador.dart';

/// Erro lançado quando um identificador não existe na lista.
class MovimentacaoNaoEncontradaException implements Exception {
  MovimentacaoNaoEncontradaException(this.id);

  final int id;

  @override
  String toString() => 'Nenhuma movimentação encontrada com o ID $id.';
}

/// Guarda as movimentações em memória e aplica as regras de cadastro,
/// consulta, filtro e remoção.
class GerenciadorFinanceiro {
  final List<Movimentacao> _movimentacoes = [];
  int _proximoId = 1;

  /// Cópia somente leitura da lista, para ninguém alterar por fora.
  List<Movimentacao> get movimentacoes => List.unmodifiable(_movimentacoes);

  bool get estaVazio => _movimentacoes.isEmpty;

  /// Cadastra uma nova movimentação e devolve o registro criado.
  Movimentacao cadastrar({
    required String descricao,
    required double valor,
    required TipoMovimentacao tipo,
    required String categoria,
    DateTime? data,
  }) {
    final descricaoValida = validarTextoObrigatorio(descricao, 'A descrição');
    final categoriaValida = validarTextoObrigatorio(categoria, 'A categoria');

    if (!valor.isFinite || valor <= 0) {
      throw EntradaInvalidaException(
        'O valor precisa ser um número positivo e finito.',
      );
    }

    final movimentacao = Movimentacao(
      id: _proximoId++,
      descricao: descricaoValida,
      valor: valor,
      tipo: tipo,
      categoria: categoriaValida,
      data: data,
    );
    _movimentacoes.add(movimentacao);
    return movimentacao;
  }

  /// Busca uma movimentação pelo identificador.
  Movimentacao buscarPorId(int id) {
    for (final movimentacao in _movimentacoes) {
      if (movimentacao.id == id) return movimentacao;
    }
    throw MovimentacaoNaoEncontradaException(id);
  }

  /// Remove a movimentação com o [id] informado e devolve o item removido.
  Movimentacao remover(int id) {
    final movimentacao = buscarPorId(id);
    _movimentacoes.remove(movimentacao);
    return movimentacao;
  }

  List<Movimentacao> filtrarPorTipo(TipoMovimentacao tipo) =>
      _movimentacoes.where((m) => m.tipo == tipo).toList();

  /// Filtra por categoria sem diferenciar maiúsculas de minúsculas.
  List<Movimentacao> filtrarPorCategoria(String categoria) {
    final procurada = categoria.trim().toLowerCase();
    return _movimentacoes
        .where((m) => m.categoria.toLowerCase() == procurada)
        .toList();
  }

  /// Categorias já usadas, sem repetição e em ordem alfabética.
  List<String> categoriasCadastradas() {
    final categorias = <String, String>{};
    for (final movimentacao in _movimentacoes) {
      categorias.putIfAbsent(
        movimentacao.categoria.toLowerCase(),
        () => movimentacao.categoria,
      );
    }
    return categorias.values.toList()..sort();
  }
}
