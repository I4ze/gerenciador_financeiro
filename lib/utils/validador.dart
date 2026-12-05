/// Erro lançado quando o usuário digita um dado inválido.
class EntradaInvalidaException implements Exception {
  EntradaInvalidaException(this.mensagem);

  final String mensagem;

  @override
  String toString() => mensagem;
}

/// Valida textos obrigatórios, como descrição e categoria.
String validarTextoObrigatorio(String? texto, String campo) {
  final limpo = (texto ?? '').trim();
  if (limpo.isEmpty) {
    throw EntradaInvalidaException('$campo não pode ficar vazia.');
  }
  return limpo;
}

/// Converte o texto digitado em um valor monetário válido.
///
/// Aceita formatos como `150`, `150.75`, `150,75`, `1.250,90` e `R$ 99,90`.
/// Só são aceitos números positivos e finitos.
double validarValor(String? texto) {
  var limpo = (texto ?? '').trim().replaceAll('R\$', '').replaceAll(' ', '');

  if (limpo.isEmpty) {
    throw EntradaInvalidaException('Informe um valor.');
  }

  // Formato brasileiro: ponto como milhar e vírgula como decimal.
  if (limpo.contains(',')) {
    limpo = limpo.replaceAll('.', '').replaceAll(',', '.');
  }

  // Só dígitos e um ponto decimal opcional. Isso bloqueia "NaN", "Infinity",
  // notação científica e sinais.
  if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(limpo)) {
    throw EntradaInvalidaException(
      'Valor inválido. Digite apenas números, como 150,75.',
    );
  }

  final valor = double.parse(limpo);
  if (!valor.isFinite) {
    throw EntradaInvalidaException('O valor precisa ser um número finito.');
  }

  final arredondado = (valor * 100).round() / 100;
  if (arredondado <= 0) {
    throw EntradaInvalidaException('O valor precisa ser maior que zero.');
  }

  return arredondado;
}

/// Converte o texto digitado em um identificador inteiro positivo.
int validarId(String? texto) {
  final id = int.tryParse((texto ?? '').trim());
  if (id == null || id <= 0) {
    throw EntradaInvalidaException(
      'Identificador inválido. Digite um número inteiro positivo.',
    );
  }
  return id;
}
