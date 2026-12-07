/// Resultado consolidado das movimentações.
class ResumoFinanceiro {
  const ResumoFinanceiro({
    required this.totalReceitas,
    required this.totalDespesas,
    required this.gastosPorCategoria,
    required this.quantidadeMovimentacoes,
  });

  final double totalReceitas;
  final double totalDespesas;

  /// Despesas agrupadas por categoria, da maior para a menor.
  final Map<String, double> gastosPorCategoria;
  final int quantidadeMovimentacoes;

  /// Saldo disponível. Pode ser negativo.
  double get saldo => totalReceitas - totalDespesas;
}
