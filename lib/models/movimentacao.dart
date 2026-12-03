/// Tipos possíveis de uma movimentação financeira.
enum TipoMovimentacao {
  receita('Receita'),
  despesa('Despesa');

  const TipoMovimentacao(this.rotulo);

  /// Nome amigável exibido no terminal.
  final String rotulo;
}

/// Representa uma receita ou despesa registrada pelo usuário.
class Movimentacao {
  Movimentacao({
    required this.id,
    required this.descricao,
    required this.valor,
    required this.tipo,
    required this.categoria,
    DateTime? data,
  }) : data = data ?? DateTime.now();

  /// Identificador único, gerado pelo gerenciador.
  final int id;
  final String descricao;

  /// Valor sempre positivo. O sinal é definido pelo [tipo].
  final double valor;
  final TipoMovimentacao tipo;
  final String categoria;
  final DateTime data;

  bool get ehReceita => tipo == TipoMovimentacao.receita;
  bool get ehDespesa => tipo == TipoMovimentacao.despesa;

  /// Valor com sinal: positivo para receitas e negativo para despesas.
  double get valorComSinal => ehReceita ? valor : -valor;

  @override
  String toString() =>
      'Movimentacao(id: $id, $descricao, ${tipo.rotulo}, $categoria, $valor)';
}
