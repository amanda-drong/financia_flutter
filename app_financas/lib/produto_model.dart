/// Classe que representa um produto no sistema
class Produto {
  final String nome;
  final String valorProduto;
  final String gastos;
  final String vendasPorDia;
  final String montante;
  final String lucroMensal;


  /// Construtor da classe Produto
  Produto({
    required this.nome,
    required this.valorProduto,
    required this.gastos,
    required this.vendasPorDia,
    required this.montante,
    required this.lucroMensal,
  });
}