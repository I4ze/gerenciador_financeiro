import 'dart:async';
import 'dart:io';

import '../data/dados_ficticios.dart';
import '../models/movimentacao.dart';
import '../services/gerenciador_financeiro.dart';
import '../services/resumo_service.dart';
import '../utils/formatador.dart';
import '../utils/validador.dart';
import 'console_io.dart';

const nomeDoApp = 'Meu Bolso';

/// Sugestões de categorias exibidas no cadastro. O usuário também pode
/// digitar uma categoria nova.
const categoriasSugeridas = {
  TipoMovimentacao.receita: ['Salário', 'Freelance', 'Investimentos', 'Outros'],
  TipoMovimentacao.despesa: [
    'Moradia',
    'Mercado',
    'Transporte',
    'Saúde',
    'Lazer',
    'Educação',
    'Outros',
  ],
};

/// Controla o menu interativo do terminal.
class MenuFinanceiro {
  MenuFinanceiro(this._gerenciador, this._resumoService);

  final GerenciadorFinanceiro _gerenciador;
  final ResumoService _resumoService;

  void boasVindas() {
    print('');
    print('╔${'═' * (larguraTela - 2)}╗');
    print('║${' $nomeDoApp'.padRight(larguraTela - 2)}║');
    print(
      '║${' Seu gerenciador financeiro no terminal'.padRight(larguraTela - 2)}║',
    );
    print('╚${'═' * (larguraTela - 2)}╝');
    print('Olá! Registre suas receitas e despesas, acompanhe o saldo');
    print('e descubra para onde o seu dinheiro está indo.');
  }

  /// Mantém o menu em execução até o usuário escolher sair.
  Future<void> executar() async {
    boasVindas();

    var continuar = true;
    while (continuar) {
      try {
        _mostrarOpcoes();
        final opcao = lerLinha('Escolha uma opção: ').trim();

        switch (opcao) {
          case '1':
            _cadastrar(TipoMovimentacao.receita);
          case '2':
            _cadastrar(TipoMovimentacao.despesa);
          case '3':
            _listarTodas();
          case '4':
            _filtrar();
          case '5':
            _remover();
          case '6':
            await _mostrarResumo();
          case '7':
            _carregarExemplos();
          case '0':
            continuar = false;
          default:
            mostrarErro('Opção inválida. Digite um número de 0 a 7.');
        }
      } on EntradaEncerradaException {
        continuar = false;
      } catch (erro) {
        // Qualquer erro inesperado é mostrado e o menu continua rodando.
        mostrarErro('Algo deu errado: $erro');
      }
    }

    print('\nAté logo! Obrigado por usar o $nomeDoApp. 👋\n');
  }

  void _mostrarOpcoes() {
    titulo('MENU PRINCIPAL');
    print('  1 - Cadastrar receita');
    print('  2 - Cadastrar despesa');
    print('  3 - Listar movimentações');
    print('  4 - Filtrar movimentações');
    print('  5 - Remover movimentação');
    print('  6 - Resumo financeiro');
    print('  7 - Carregar dados fictícios');
    print('  0 - Sair');
    linhaDivisoria();
  }

  void _cadastrar(TipoMovimentacao tipo) {
    titulo('NOVA ${tipo.rotulo.toUpperCase()}');

    final descricao = perguntarAteValido(
      'Descrição: ',
      (texto) => validarTextoObrigatorio(texto, 'A descrição'),
    );
    final valor = perguntarAteValido('Valor (R\$): ', validarValor);
    final categoria = _perguntarCategoria(tipo);

    final movimentacao = _gerenciador.cadastrar(
      descricao: descricao,
      valor: valor,
      tipo: tipo,
      categoria: categoria,
    );

    mostrarSucesso(
      '${tipo.rotulo} cadastrada com o ID ${movimentacao.id}: '
      '${movimentacao.descricao} (${formatarReais(movimentacao.valor)}).',
    );
  }

  String _perguntarCategoria(TipoMovimentacao tipo) {
    final sugestoes = categoriasSugeridas[tipo]!;
    print('\nCategorias sugeridas:');
    for (var i = 0; i < sugestoes.length; i++) {
      print('  ${i + 1} - ${sugestoes[i]}');
    }

    return perguntarAteValido(
      'Digite o número ou o nome de uma nova categoria: ',
      (texto) {
        final categoria = validarTextoObrigatorio(texto, 'A categoria');
        final indice = int.tryParse(categoria);
        if (indice != null) {
          if (indice < 1 || indice > sugestoes.length) {
            throw EntradaInvalidaException(
              'Escolha um número entre 1 e ${sugestoes.length}.',
            );
          }
          return sugestoes[indice - 1];
        }
        return capitalizar(categoria);
      },
    );
  }

  void _listarTodas() {
    titulo('MOVIMENTAÇÕES REGISTRADAS');
    _imprimirTabela(_gerenciador.movimentacoes);
  }

  void _filtrar() {
    titulo('FILTRAR MOVIMENTAÇÕES');
    if (_gerenciador.estaVazio) {
      mostrarAviso('Nenhuma movimentação cadastrada ainda.');
      return;
    }

    print('  1 - Por tipo (receita ou despesa)');
    print('  2 - Por categoria');
    final opcao = perguntarAteValido('Filtrar por: ', (texto) {
      final limpo = texto.trim();
      if (limpo != '1' && limpo != '2') {
        throw EntradaInvalidaException('Digite 1 ou 2.');
      }
      return limpo;
    });

    if (opcao == '1') {
      print('\n  1 - Receitas\n  2 - Despesas');
      final tipo = perguntarAteValido('Tipo: ', (texto) {
        return switch (texto.trim()) {
          '1' => TipoMovimentacao.receita,
          '2' => TipoMovimentacao.despesa,
          _ => throw EntradaInvalidaException('Digite 1 ou 2.'),
        };
      });
      titulo('${tipo.rotulo.toUpperCase()}S');
      _imprimirTabela(_gerenciador.filtrarPorTipo(tipo));
      return;
    }

    final categorias = _gerenciador.categoriasCadastradas();
    print('\nCategorias cadastradas:');
    for (var i = 0; i < categorias.length; i++) {
      print('  ${i + 1} - ${categorias[i]}');
    }
    final categoria = perguntarAteValido('Digite o número ou o nome: ', (
      texto,
    ) {
      final valor = validarTextoObrigatorio(texto, 'A categoria');
      final indice = int.tryParse(valor);
      if (indice != null) {
        if (indice < 1 || indice > categorias.length) {
          throw EntradaInvalidaException(
            'Escolha um número entre 1 e ${categorias.length}.',
          );
        }
        return categorias[indice - 1];
      }
      return valor;
    });

    titulo('CATEGORIA: ${capitalizar(categoria)}');
    _imprimirTabela(_gerenciador.filtrarPorCategoria(categoria));
  }

  void _remover() {
    titulo('REMOVER MOVIMENTAÇÃO');
    if (_gerenciador.estaVazio) {
      mostrarAviso('Nenhuma movimentação cadastrada ainda.');
      return;
    }

    final id = perguntarAteValido('ID da movimentação: ', validarId);

    try {
      final movimentacao = _gerenciador.buscarPorId(id);
      print(
        '\n  [${movimentacao.id}] ${movimentacao.descricao} | '
        '${movimentacao.tipo.rotulo} | ${movimentacao.categoria} | '
        '${formatarReais(movimentacao.valor)}',
      );
      if (!confirmar('Confirma a remoção?')) {
        mostrarAviso('Remoção cancelada.');
        return;
      }

      _gerenciador.remover(id);
      mostrarSucesso('Movimentação $id removida.');
      mostrarAviso(
        'Saldo atualizado: ${formatarReais(_resumoService.saldo())}',
      );
    } on MovimentacaoNaoEncontradaException catch (erro) {
      mostrarErro(erro.toString());
    }
  }

  Future<void> _mostrarResumo() async {
    titulo('RESUMO FINANCEIRO');

    // A animação roda enquanto o Future do resumo não termina.
    stdout.write('  Carregando resumo financeiro');
    final animacao = Timer.periodic(
      const Duration(milliseconds: 400),
      (_) => stdout.write('.'),
    );
    final resumo = await _resumoService.carregarResumo();
    animacao.cancel();
    print(' pronto!\n');

    print('  Total de receitas:  ${formatarReais(resumo.totalReceitas)}');
    print('  Total de despesas:  ${formatarReais(resumo.totalDespesas)}');
    linhaDivisoria();
    print('  Saldo:              ${formatarReais(resumo.saldo)}');
    if (resumo.saldo < 0) {
      mostrarAviso('Atenção: suas despesas passaram das receitas.');
    }

    print('\n  Gastos por categoria:');
    if (resumo.gastosPorCategoria.isEmpty) {
      mostrarAviso('Nenhuma despesa cadastrada.');
    } else {
      resumo.gastosPorCategoria.forEach((categoria, total) {
        final percentual = total / resumo.totalDespesas * 100;
        final barra = '█' * (percentual / 5).round();
        print(
          '  ${categoria.padRight(14)} ${formatarReais(total).padLeft(14)}  '
          '${percentual.toStringAsFixed(1).replaceAll('.', ',').padLeft(5)}% $barra',
        );
      });
    }
  }

  void _carregarExemplos() {
    final quantidade = carregarDadosFicticios(_gerenciador);
    mostrarSucesso('$quantidade movimentações fictícias adicionadas.');
  }

  void _imprimirTabela(List<Movimentacao> lista) {
    if (lista.isEmpty) {
      mostrarAviso('Nenhuma movimentação encontrada.');
      return;
    }

    print(
      '  ${'ID'.padRight(4)}${'Data'.padRight(12)}${'Tipo'.padRight(9)}'
      '${'Categoria'.padRight(13)}${'Valor'.padLeft(14)}  Descrição',
    );
    linhaDivisoria();

    var total = 0.0;
    for (final m in lista) {
      final valor = formatarReais(m.valorComSinal);
      print(
        '  ${m.id.toString().padRight(4)}${formatarData(m.data).padRight(12)}'
        '${m.tipo.rotulo.padRight(9)}${m.categoria.padRight(13)}'
        '${valor.padLeft(14)}  ${m.descricao}',
      );
      total += m.valorComSinal;
    }

    linhaDivisoria();
    print('  ${lista.length} registro(s) | Total: ${formatarReais(total)}');
  }
}
