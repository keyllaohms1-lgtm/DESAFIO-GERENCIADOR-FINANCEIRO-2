import 'dart:io';

import 'package:finan_tech/gerenciador_financeiro.dart';
import 'package:finan_tech/movimentacao.dart';

Future<void> main() async {
  final gerenciador = GerenciadorFinanceiro();

  print('==========================================');
  print('             FINANTECH');
  print('       Seu dinheiro sob controle!');
  print('==========================================');
  print('Bem-vindo(a) ao seu gerenciador financeiro.\n');

  while (true) {
    exibirMenu();
    final opcao = stdin.readLineSync()?.trim();

    switch (opcao) {
      case '1':
        cadastrarMovimentacao(gerenciador, TipoMovimentacao.receita);
        break;
      case '2':
        cadastrarMovimentacao(gerenciador, TipoMovimentacao.despesa);
        break;
      case '3':
        listarMovimentacoes(gerenciador.movimentacoes);
        break;
      case '4':
        filtrarMovimentacoes(gerenciador);
        break;
      case '5':
        removerMovimentacao(gerenciador);
        break;
      case '6':
        await gerenciador.exibirResumo();
        break;
      case '0':
        print('\nObrigado por utilizar o FinanTech. Até a próxima!');
        return;
      default:
        print('\nOpção inválida. Digite uma opção do menu.');
    }
  }
}

void exibirMenu() {
  print('\n--------------- MENU ---------------');
  print('1 - Cadastrar receita');
  print('2 - Cadastrar despesa');
  print('3 - Consultar movimentações');
  print('4 - Filtrar movimentações');
  print('5 - Remover movimentação');
  print('6 - Consultar resumo financeiro');
  print('0 - Sair');
  stdout.write('Escolha uma opção: ');
}

void cadastrarMovimentacao(
  GerenciadorFinanceiro gerenciador,
  TipoMovimentacao tipo,
) {
  print('\n--- Cadastro de ${tipo.nome} ---');

  stdout.write('Descrição: ');
  final descricao = stdin.readLineSync()?.trim() ?? '';
  if (descricao.isEmpty) {
    print('A descrição não pode ficar vazia.');
    return;
  }

  stdout.write('Valor (ex.: 125,50): ');
  final entradaValor = stdin.readLineSync()?.trim().replaceAll(',', '.') ?? '';
  final valor = double.tryParse(entradaValor);

  if (valor == null || !valor.isFinite || valor <= 0) {
    print('Valor inválido. Digite um número positivo e finito.');
    return;
  }

  stdout.write('Categoria: ');
  final categoria = stdin.readLineSync()?.trim() ?? '';
  if (categoria.isEmpty) {
    print('A categoria não pode ficar vazia.');
    return;
  }

  try {
    final movimentacao = gerenciador.adicionar(
      descricao: descricao,
      valor: valor,
      tipo: tipo,
      categoria: categoria,
    );
    print('Movimentação cadastrada! ID: ${movimentacao.id}');
  } catch (erro) {
    print('Não foi possível cadastrar: $erro');
  }
}

void listarMovimentacoes(List<Movimentacao> movimentacoes) {
  print('\n--- Todas as movimentações ---');
  if (movimentacoes.isEmpty) {
    print('Nenhuma movimentação cadastrada.');
    return;
  }

  for (final item in movimentacoes) {
    print(item);
  }
}

void filtrarMovimentacoes(GerenciadorFinanceiro gerenciador) {
  print('\n--- Filtros ---');
  print('1 - Por tipo');
  print('2 - Por categoria');
  stdout.write('Escolha: ');
  final opcao = stdin.readLineSync()?.trim();

  List<Movimentacao> resultado = [];

  if (opcao == '1') {
    print('1 - Receita');
    print('2 - Despesa');
    stdout.write('Tipo: ');
    final tipoEscolhido = stdin.readLineSync()?.trim();

    if (tipoEscolhido == '1') {
      resultado = gerenciador.filtrarPorTipo(TipoMovimentacao.receita);
    } else if (tipoEscolhido == '2') {
      resultado = gerenciador.filtrarPorTipo(TipoMovimentacao.despesa);
    } else {
      print('Tipo inválido.');
      return;
    }
  } else if (opcao == '2') {
    stdout.write('Digite a categoria: ');
    final categoria = stdin.readLineSync()?.trim() ?? '';
    if (categoria.isEmpty) {
      print('A categoria não pode ficar vazia.');
      return;
    }
    resultado = gerenciador.filtrarPorCategoria(categoria);
  } else {
    print('Opção de filtro inválida.');
    return;
  }

  listarMovimentacoes(resultado);
}

void removerMovimentacao(GerenciadorFinanceiro gerenciador) {
  stdout.write('\nDigite o ID da movimentação que deseja remover: ');
  final id = int.tryParse(stdin.readLineSync()?.trim() ?? '');

  if (id == null || id <= 0) {
    print('Identificador inválido.');
    return;
  }

  try {
    final removida = gerenciador.remover(id);
    if (removida) {
      print('Movimentação $id removida com sucesso.');
    } else {
      print('Não existe movimentação com o ID $id.');
    }
  } catch (erro) {
    print('Erro ao remover movimentação: $erro');
  }
}
