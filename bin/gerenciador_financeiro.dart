import 'package:gerenciador_financeiro/gerenciador_financeiro.dart';

Future<void> main() async {
  final gerenciador = GerenciadorFinanceiro();
  final resumoService = ResumoService(gerenciador);
  final menu = MenuFinanceiro(gerenciador, resumoService);

  await menu.executar();
}
