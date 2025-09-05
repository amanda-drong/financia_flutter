import 'produto_model.dart';

// Lista de produtos disponíveis no sistema
final List<Produto> produtos = [
// Produto: Pão Francês
  Produto(
    nome: "Pão Francês",
    valorProduto: "R\$ 25,00 / KG",
    gastos: "R\$ 345,60 / mensalmente",
    vendasPorDia: "30 pães por dia em 24 dias",
    montante: "R\$ 1080,00",
    lucroMensal: "R\$ 734,40",
  ),
// Produto: Bolo Simples
  Produto(
    nome: "Bolo Simples",
    valorProduto: "R\$ 8,00 / KG",
    gastos: "R\$ 4320,00 / mensalmente",
    vendasPorDia: "30 KG em 24 dias",
    montante: "R\$ 5760,00",
    lucroMensal: "R\$ 1440,00",
  ),
// Produto: Bolo de Festa
  Produto(
    nome: "Bolo de Festa",
    valorProduto: "R\$ 60,00 / KG",
    gastos: "R\$ 1800,00 / mensalmente",
    vendasPorDia: "30 KG em 24 dias",
    montante: "R\$ 3000,00",
    lucroMensal: "R\$ 1200,00",
  ),
];