# Meu Bolso: Gerenciador Financeiro

Gerenciador financeiro de terminal feito em Dart para o **Desafio 3 (Meu Gerenciador Financeiro)**.

## Integrantes

- Iaze Guilherme
- Arthur Passos

## Trilha

<!-- Preencha com o nome da trilha -->
Trilha: _nome da trilha_

## Sobre o projeto

O **Meu Bolso** roda no terminal e permite registrar receitas e despesas, consultar e filtrar as movimentações, remover registros e acompanhar o saldo. O resumo financeiro mostra o total de receitas, o total de despesas, o saldo (que pode ficar negativo) e quanto foi gasto em cada categoria, com percentual e uma barra visual.

Os dados ficam em memória enquanto o programa está aberto. Não há banco de dados, Flutter nem APIs externas.

## Funcionalidades

- Menu interativo lido com `stdin.readLineSync()`, que continua rodando até o usuário escolher sair
- Cadastro de receitas e despesas com descrição, valor e categoria (com categorias sugeridas ou personalizadas)
- Identificador único e sequencial para cada movimentação
- Listagem de todas as movimentações com ID, data, tipo, categoria e valor
- Filtro por tipo (receita ou despesa) ou por categoria
- Remoção por identificador, com confirmação e saldo atualizado
- Resumo financeiro carregado de forma assíncrona (`Future`, `async`, `await` e `Future.delayed`), com mensagem de carregamento
- Gastos por categoria agrupados em um `Map`
- Valores exibidos em reais com duas casas decimais (ex.: `R$ 1.234,56`)
- Opção para carregar dados fictícios e testar rapidamente

### Validações

- Valores precisam ser numéricos, positivos e finitos (aceita `150`, `150.75`, `150,75` e `1.250,90`)
- Descrição e categoria não podem ficar vazias
- Opções inválidas e IDs inexistentes mostram uma mensagem e o menu continua funcionando
- Erros são tratados com `try/catch`, sem encerrar o programa

## Estrutura

```
bin/
  gerenciador_financeiro.dart   # ponto de entrada (main)
lib/
  models/                       # Movimentacao e ResumoFinanceiro
  services/                     # regras financeiras (cadastro, filtros, remoção e resumo)
  ui/                           # menu e leitura do terminal
  utils/                        # validação e formatação
  data/                         # dados fictícios para testes
test/
  gerenciador_financeiro_test.dart
```

## Como executar

Pré-requisito: [Dart SDK](https://dart.dev/get-dart) 3.0 ou superior.

```bash
git clone <url-do-repositorio>
cd gerenciador_financeiro
dart pub get
dart run
```

Para rodar os testes automatizados:

```bash
dart test
```

## Vídeo de apresentação

<!-- Cole aqui o link do vídeo -->
Link: _adicionar link do vídeo_
