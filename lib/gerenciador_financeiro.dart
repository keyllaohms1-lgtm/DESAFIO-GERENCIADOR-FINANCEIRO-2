import 'dart:io';

import 'movimentacao.dart';

class GerenciadorFinanceiro {
  final List<Movimentacao> movimentacoes = [];
  int _proximoId = 1;

  Movimentacao adicionar({
    required String descricao,
    required double valor,
    required TipoMovimentacao tipo,
    required String categoria,
  }) {
    if (descricao.trim().isEmpty || categoria.trim().isEmpty) {
      throw ArgumentError('Descrição e categoria são obrigatórias.');
    }
    if (!valor.isFinite || valor <= 0) {
      throw ArgumentError('O valor deve ser positivo e finito.');
    }

    final nova = Movimentacao(
      id: _proximoId++,
      descricao: descricao.trim(),
      valor: valor,
      tipo: tipo,
      categoria: categoria.trim(),
    );
    movimentacoes.add(nova);
    return nova;
  }

  List<Movimentacao> filtrarPorTipo(TipoMovimentacao tipo) {
    return movimentacoes.where((item) => item.tipo == tipo).toList();
  }

  List<Movimentacao> filtrarPorCategoria(String categoria) {
    return movimentacoes
        .where((item) =>
            item.categoria.toLowerCase() == categoria.trim().toLowerCase())
        .toList();
  }

  bool remover(int id) {
    final indice = movimentacoes.indexWhere((item) => item.id == id);
    if (indice == -1) return false;
    movimentacoes.removeAt(indice);
    return true;
  }

  double get totalReceitas => movimentacoes
      .where((item) => item.tipo == TipoMovimentacao.receita)
      .fold(0.0, (total, item) => total + item.valor);

  double get totalDespesas => movimentacoes
      .where((item) => item.tipo == TipoMovimentacao.despesa)
      .fold(0.0, (total, item) => total + item.valor);

  double get saldo => totalReceitas - totalDespesas;

  Map<String, double> gastosPorCategoria() {
    final Map<String, double> gastos = {};

    for (final item in movimentacoes) {
      if (item.tipo == TipoMovimentacao.despesa) {
        gastos[item.categoria] = (gastos[item.categoria] ?? 0) + item.valor;
      }
    }
    return gastos;
  }

  Future<void> exibirResumo() async {
    print('\nCarregando resumo financeiro...');
    await Future.delayed(const Duration(seconds: 2));

    print('\n========== RESUMO FINANCEIRO ==========');
    print('Total de receitas: ${formatarMoeda(totalReceitas)}');
    print('Total de despesas: ${formatarMoeda(totalDespesas)}');
    print('Saldo disponível:  ${formatarMoeda(saldo)}');

    final gastos = gastosPorCategoria();
    print('\nGastos por categoria:');
    if (gastos.isEmpty) {
      print('Nenhuma despesa cadastrada.');
    } else {
      for (final entrada in gastos.entries) {
        print('- ${entrada.key}: ${formatarMoeda(entrada.value)}');
      }
    }
    print('=======================================');
  }

  String formatarMoeda(double valor) {
    final negativo = valor < 0;
    final absoluto = valor.abs().toStringAsFixed(2).replaceAll('.', ',');
    return 'R\$ ${negativo ? '-' : ''}$absoluto';
  }
}
