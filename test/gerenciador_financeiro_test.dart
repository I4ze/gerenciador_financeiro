import 'package:gerenciador_financeiro/gerenciador_financeiro.dart';
import 'package:test/test.dart';

void main() {
  late GerenciadorFinanceiro gerenciador;
  late ResumoService resumo;

  setUp(() {
    gerenciador = GerenciadorFinanceiro();
    resumo = ResumoService(gerenciador, tempoDeCarregamento: Duration.zero);

    gerenciador.cadastrar(
      descricao: 'Salário',
      valor: 3000,
      tipo: TipoMovimentacao.receita,
      categoria: 'Salário',
    );
    gerenciador.cadastrar(
      descricao: 'Aluguel',
      valor: 1200,
      tipo: TipoMovimentacao.despesa,
      categoria: 'Moradia',
    );
    gerenciador.cadastrar(
      descricao: 'Feira',
      valor: 150.50,
      tipo: TipoMovimentacao.despesa,
      categoria: 'Mercado',
    );
    gerenciador.cadastrar(
      descricao: 'Padaria',
      valor: 20,
      tipo: TipoMovimentacao.despesa,
      categoria: 'mercado',
    );
  });

  group('Cadastro e listagem', () {
    test('gera identificadores únicos e sequenciais', () {
      expect(gerenciador.movimentacoes.map((m) => m.id), [1, 2, 3, 4]);
    });

    test('não reaproveita o ID de um item removido', () {
      gerenciador.remover(4);
      final nova = gerenciador.cadastrar(
        descricao: 'Ônibus',
        valor: 5,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Transporte',
      );
      expect(nova.id, 5);
    });

    test('rejeita descrição ou categoria vazias', () {
      expect(
        () => gerenciador.cadastrar(
          descricao: '   ',
          valor: 10,
          tipo: TipoMovimentacao.despesa,
          categoria: 'Lazer',
        ),
        throwsA(isA<EntradaInvalidaException>()),
      );
      expect(
        () => gerenciador.cadastrar(
          descricao: 'Cinema',
          valor: 10,
          tipo: TipoMovimentacao.despesa,
          categoria: '',
        ),
        throwsA(isA<EntradaInvalidaException>()),
      );
    });

    test('rejeita valores negativos, zero ou infinitos', () {
      for (final valor in [-1.0, 0.0, double.infinity, double.nan]) {
        expect(
          () => gerenciador.cadastrar(
            descricao: 'Teste',
            valor: valor,
            tipo: TipoMovimentacao.receita,
            categoria: 'Outros',
          ),
          throwsA(isA<EntradaInvalidaException>()),
        );
      }
    });
  });

  group('Filtros', () {
    test('por tipo', () {
      expect(gerenciador.filtrarPorTipo(TipoMovimentacao.receita).length, 1);
      expect(gerenciador.filtrarPorTipo(TipoMovimentacao.despesa).length, 3);
    });

    test('por categoria, sem diferenciar maiúsculas', () {
      final mercado = gerenciador.filtrarPorCategoria('MERCADO');
      expect(mercado.map((m) => m.descricao), ['Feira', 'Padaria']);
    });

    test('categoria inexistente devolve lista vazia', () {
      expect(gerenciador.filtrarPorCategoria('Viagem'), isEmpty);
    });
  });

  group('Remoção', () {
    test('atualiza os totais do resumo', () {
      expect(resumo.totalDespesas(), closeTo(1370.50, 0.001));
      gerenciador.remover(2);
      expect(resumo.totalDespesas(), closeTo(170.50, 0.001));
      expect(resumo.saldo(), closeTo(2829.50, 0.001));
    });

    test('ID inexistente lança erro tratável', () {
      expect(
        () => gerenciador.remover(99),
        throwsA(isA<MovimentacaoNaoEncontradaException>()),
      );
    });
  });

  group('Resumo financeiro', () {
    test('calcula receitas, despesas e saldo', () {
      expect(resumo.totalReceitas(), 3000);
      expect(resumo.totalDespesas(), closeTo(1370.50, 0.001));
      expect(resumo.saldo(), closeTo(1629.50, 0.001));
    });

    test('agrupa gastos por categoria em um Map ordenado', () {
      final gastos = resumo.gastosPorCategoria();
      expect(gastos.keys, ['Moradia', 'Mercado']);
      expect(gastos['Mercado'], closeTo(170.50, 0.001));
    });

    test('saldo pode ficar negativo', () {
      gerenciador.cadastrar(
        descricao: 'Notebook',
        valor: 5000,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Eletrônicos',
      );
      expect(resumo.saldo(), lessThan(0));
    });

    test('carregamento assíncrono devolve o mesmo resultado', () async {
      final carregado = await resumo.carregarResumo();
      expect(carregado.saldo, closeTo(resumo.saldo(), 0.001));
      expect(carregado.quantidadeMovimentacoes, 4);
    });
  });

  group('Validação de entradas', () {
    test('aceita formatos comuns de valor', () {
      expect(validarValor('150'), 150);
      expect(validarValor('150.75'), 150.75);
      expect(validarValor('150,75'), 150.75);
      expect(validarValor('1.250,90'), 1250.90);
      expect(validarValor('R\$ 99,90'), 99.90);
    });

    test('recusa textos, negativos, zero e valores não finitos', () {
      for (final texto in [
        'abc',
        '-10',
        '0',
        '0,001',
        'NaN',
        'Infinity',
        '1e9',
        ''
      ]) {
        expect(
          () => validarValor(texto),
          throwsA(isA<EntradaInvalidaException>()),
          reason: 'deveria recusar "$texto"',
        );
      }
    });

    test('recusa identificadores inválidos', () {
      for (final texto in ['abc', '0', '-3', '1.5', '']) {
        expect(
            () => validarId(texto), throwsA(isA<EntradaInvalidaException>()));
      }
    });
  });

  group('Formatação', () {
    test('exibe valores em reais com duas casas', () {
      expect(formatarReais(0), 'R\$ 0,00');
      expect(formatarReais(9.5), 'R\$ 9,50');
      expect(formatarReais(1234.56), 'R\$ 1.234,56');
      expect(formatarReais(1000000), 'R\$ 1.000.000,00');
      expect(formatarReais(-80), '-R\$ 80,00');
    });
  });
}
