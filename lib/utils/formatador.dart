/// Formata um valor em reais, com duas casas decimais e separador de milhar.
///
/// Exemplos: `1234.5` vira `R$ 1.234,50` e `-80` vira `-R$ 80,00`.
String formatarReais(double valor) {
  final centavos = (valor.abs() * 100).round();
  final negativo = valor < 0 && centavos > 0;

  final inteiro = (centavos ~/ 100).toString();
  final decimal = (centavos % 100).toString().padLeft(2, '0');

  final buffer = StringBuffer();
  for (var i = 0; i < inteiro.length; i++) {
    final posicaoDaDireita = inteiro.length - i;
    buffer.write(inteiro[i]);
    if (posicaoDaDireita > 1 && posicaoDaDireita % 3 == 1) {
      buffer.write('.');
    }
  }

  return '${negativo ? '-' : ''}R\$ $buffer,$decimal';
}

/// Formata uma data no padrão brasileiro (dd/mm/aaaa).
String formatarData(DateTime data) {
  final dia = data.day.toString().padLeft(2, '0');
  final mes = data.month.toString().padLeft(2, '0');
  return '$dia/$mes/${data.year}';
}

/// Deixa a primeira letra maiúscula, mantendo o restante como foi digitado.
String capitalizar(String texto) {
  if (texto.isEmpty) return texto;
  return texto[0].toUpperCase() + texto.substring(1);
}
