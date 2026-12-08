import 'dart:io';

import '../utils/validador.dart';

/// Lançada quando a entrada padrão é encerrada (por exemplo, Ctrl+D).
class EntradaEncerradaException implements Exception {}

const larguraTela = 60;

/// Lê uma linha do terminal com `stdin.readLineSync()`.
String lerLinha(String rotulo) {
  stdout.write(rotulo);
  final linha = stdin.readLineSync();
  if (linha == null) throw EntradaEncerradaException();
  return linha;
}

/// Repete a pergunta até o [conversor] aceitar o que foi digitado.
///
/// Erros de validação são mostrados ao usuário sem encerrar o programa.
T perguntarAteValido<T>(String rotulo, T Function(String texto) conversor) {
  while (true) {
    try {
      return conversor(lerLinha(rotulo));
    } on EntradaInvalidaException catch (erro) {
      mostrarErro(erro.mensagem);
    }
  }
}

bool confirmar(String pergunta) {
  final resposta = lerLinha('$pergunta (s/n): ').trim().toLowerCase();
  return resposta == 's' || resposta == 'sim';
}

void titulo(String texto) {
  print('');
  print('═' * larguraTela);
  print('  $texto');
  print('═' * larguraTela);
}

void linhaDivisoria() => print('─' * larguraTela);

void mostrarErro(String mensagem) => print('  ✖ $mensagem');

void mostrarSucesso(String mensagem) => print('  ✔ $mensagem');

void mostrarAviso(String mensagem) => print('  • $mensagem');

void pausar() {
  lerLinha('\nPressione Enter para voltar ao menu...');
}
