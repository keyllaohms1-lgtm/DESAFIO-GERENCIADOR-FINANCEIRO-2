enum TipoMovimentacao { receita, despesa }

extension TipoMovimentacaoTexto on TipoMovimentacao {
  String get nome {
    switch (this) {
      case TipoMovimentacao.receita:
        return 'receita';
      case TipoMovimentacao.despesa:
        return 'despesa';
    }
  }
}

class Movimentacao {
  final int id;
  final String descricao;
  final double valor;
  final TipoMovimentacao tipo;
  final String categoria;

  Movimentacao({
    required this.id,
    required this.descricao,
    required this.valor,
    required this.tipo,
    required this.categoria,
  });

  @override
  String toString() {
    final sinal = tipo == TipoMovimentacao.receita ? '+' : '-';
    return 'ID: $id | ${tipo.nome.toUpperCase()} | $descricao | '
        'R\$ ${valor.toStringAsFixed(2).replaceAll('.', ',')} '
        '($sinal) | Categoria: $categoria';
  }
}
