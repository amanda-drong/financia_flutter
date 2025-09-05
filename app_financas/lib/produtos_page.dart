import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'adicionarProdutoPage.dart';
import 'editarProdutos.dart';
import 'database_helper.dart';

class ProdutosPage extends StatefulWidget {
  const ProdutosPage({Key? key}) : super(key: key);

  @override
  State<ProdutosPage> createState() => _ProdutosPageState();
}

class _ProdutosPageState extends State<ProdutosPage> {
  List<Map<String, dynamic>> _produtos = []; // Lista de produtos carregados
  List<Map<String, dynamic>> _filteredProdutos = []; // Lista de produtos filtrados
  String _searchQuery = ''; // Texto da pesquisa

  final TextEditingController _searchController = TextEditingController(); // Controlador do campo de pesquisa

  @override
  void initState() {
    super.initState();
    _loadProdutos(); // Carrega os produtos ao iniciar
    _searchController.addListener(_onSearchChanged); // Observa mudanças na pesquisa
  }

  /// Atualiza a lista de produtos conforme a pesquisa
  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text.toLowerCase();
      _filterProdutos();
    });
  }

  /// Filtra produtos conforme o texto da pesquisa
  void _filterProdutos() {
    _filteredProdutos = _produtos.where((produto) {
      final nome = (produto['name'] ?? '').toString().toLowerCase();
      return nome.contains(_searchQuery);
    }).toList();
  }

  /// Carrega os produtos do banco de dados
  Future<void> _loadProdutos() async {
    final produtos = await DatabaseHelper.instance.fetchProducts();
    setState(() {
      _produtos = produtos;
      _filterProdutos();
    });
  }

  /// Formata valores monetários
  String formatCurrency(double value) {
    final formatter = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    return formatter.format(value);
  }

  /// Exibe um feedback visual para o usuário
  void _showFeedback(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF3E0), // Cor de fundo
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAF3E0),
        elevation: 0,
        centerTitle: true,
        title: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'Finan',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.orange),
              ),
              TextSpan(
                text: 'Cia',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.blue),
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Pesquisar produto',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
              ),
            ),
          ),
          Expanded(
            child: _filteredProdutos.isEmpty
                ? const Center(child: Text('Nenhum produto encontrado.'))
                : ListView.builder(
                    itemCount: _filteredProdutos.length,
                    itemBuilder: (context, index) {
                      final produto = _filteredProdutos[index];

                      final preco = (produto['price'] is int)
                          ? (produto['price'] as int).toDouble()
                          : (produto['price'] ?? 0.0) as double;

                      final custoTotal = (produto['cost'] is int)
                          ? (produto['cost'] as int).toDouble()
                          : (produto['cost'] ?? 0.0) as double;

                      final quantidade = (produto['quantity'] ?? 0) as int;

                      final custoUnitario = quantidade > 0 ? custoTotal / quantidade : 0;
                      final montante = preco * quantidade;
                      final lucro = (preco - custoUnitario) * quantidade;

                      return Card(
                        color: Colors.white,
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          title: Text(produto['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Preço: ${formatCurrency(preco)}'),
                              Text('Custo: ${formatCurrency(custoTotal)}'),
                              Text('Quantidade: $quantidade'),
                              Text('Montante: ${formatCurrency(montante)}'),
                              Text('Lucro: ${formatCurrency(lucro)}'),
                            ],
                          ),
                          trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => EditarProdutoPage(produto: produto),
                              ),
                            );
                            if (!context.mounted) return;
                            _loadProdutos();
                            _showFeedback("Produto atualizado com sucesso!");
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.orange,
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AdicionarProdutoPage()),
          );
          if (!context.mounted) return;
          _loadProdutos();
          _showFeedback("Produto adicionado com sucesso!");
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}