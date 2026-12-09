import '../models/movimentacao.dart';
import '../services/gerenciador_financeiro.dart';

/// Cadastra movimentações fictícias para testar o sistema rapidamente.
///
/// Devolve quantos registros foram adicionados.
int carregarDadosFicticios(GerenciadorFinanceiro gerenciador) {
  final hoje = DateTime.now();
  DateTime diasAtras(int dias) => hoje.subtract(Duration(days: dias));

  final exemplos = [
    ('Salário do mês', 3500.00, TipoMovimentacao.receita, 'Salário', 12),
    (
      'Freela de landing page',
      800.00,
      TipoMovimentacao.receita,
      'Freelance',
      6
    ),
    ('Aluguel', 1200.00, TipoMovimentacao.despesa, 'Moradia', 11),
    ('Conta de energia', 189.90, TipoMovimentacao.despesa, 'Moradia', 9),
    ('Compras do mês', 642.35, TipoMovimentacao.despesa, 'Mercado', 8),
    ('Padaria', 38.50, TipoMovimentacao.despesa, 'Mercado', 3),
    (
      'Recarga do cartão de ônibus',
      120.00,
      TipoMovimentacao.despesa,
      'Transporte',
      7
    ),
    ('Cinema com os amigos', 64.00, TipoMovimentacao.despesa, 'Lazer', 4),
    ('Curso de Dart', 97.00, TipoMovimentacao.despesa, 'Educação', 2),
  ];

  for (final (descricao, valor, tipo, categoria, dias) in exemplos) {
    gerenciador.cadastrar(
      descricao: descricao,
      valor: valor,
      tipo: tipo,
      categoria: categoria,
      data: diasAtras(dias),
    );
  }
  return exemplos.length;
}
