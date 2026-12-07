import '../models/movimentacao.dart';
import '../models/resumo_financeiro.dart';
import 'gerenciador_financeiro.dart';

/// Faz os cálculos do resumo financeiro a partir do gerenciador.
class ResumoService {
  ResumoService(
    this._gerenciador, {
    this.tempoDeCarregamento = const Duration(seconds: 2),
  });

  final GerenciadorFinanceiro _gerenciador;

  /// Atraso usado para simular uma consulta demorada.
  final Duration tempoDeCarregamento;

  double totalReceitas() => _somar(TipoMovimentacao.receita);

  double totalDespesas() => _somar(TipoMovimentacao.despesa);

  double saldo() => totalReceitas() - totalDespesas();

  /// Agrupa as despesas por categoria em um Map, ordenado do maior gasto
  /// para o menor.
  Map<String, double> gastosPorCategoria() {
    final agrupado = <String, double>{};
    for (final despesa in _gerenciador.filtrarPorTipo(
      TipoMovimentacao.despesa,
    )) {
      final chave = _chaveExistente(agrupado, despesa.categoria);
      agrupado[chave] = (agrupado[chave] ?? 0) + despesa.valor;
    }

    final ordenado = agrupado.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(ordenado);
  }

  /// Monta o resumo completo de forma síncrona.
  ResumoFinanceiro calcularResumo() => ResumoFinanceiro(
        totalReceitas: totalReceitas(),
        totalDespesas: totalDespesas(),
        gastosPorCategoria: gastosPorCategoria(),
        quantidadeMovimentacoes: _gerenciador.movimentacoes.length,
      );

  /// Simula o carregamento do resumo, como se os dados viessem de um
  /// servidor, e devolve o resultado depois do [tempoDeCarregamento].
  Future<ResumoFinanceiro> carregarResumo() async {
    await Future.delayed(tempoDeCarregamento);
    return calcularResumo();
  }

  double _somar(TipoMovimentacao tipo) => _gerenciador
      .filtrarPorTipo(tipo)
      .fold(0.0, (total, m) => total + m.valor);

  /// Reaproveita a grafia da categoria que já está no Map, para que
  /// "Mercado" e "mercado" fiquem no mesmo grupo.
  String _chaveExistente(Map<String, double> mapa, String categoria) {
    for (final chave in mapa.keys) {
      if (chave.toLowerCase() == categoria.toLowerCase()) return chave;
    }
    return categoria;
  }
}
