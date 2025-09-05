import 'package:flutter/material.dart';
import 'database_helper.dart';

class EditarProdutoPage extends StatefulWidget {
  final Map<String, dynamic> produto;

  const EditarProdutoPage({super.key, required this.produto});

  @override
  State<EditarProdutoPage> createState() => _EditarProdutoPageState();
}

class _EditarProdutoPageState extends State<EditarProdutoPage> {
  late final TextEditingController _nameCtl;
  late final TextEditingController _priceCtl;
  late final TextEditingController _costCtl;
  late final TextEditingController _qtyCtl;

  final Color _bg = const Color(0xFFFAF3E0);

  @override
  void initState() {
    super.initState();
    _nameCtl  = TextEditingController(text: widget.produto['name'] ?? '');
    _priceCtl = TextEditingController(text: (widget.produto['price'] ?? '').toString());
    _costCtl  = TextEditingController(text: (widget.produto['cost']  ?? '').toString());
    _qtyCtl   = TextEditingController(text: (widget.produto['quantity'] ?? '').toString());
  }

  /// Exibe um diálogo de confirmação ao salvar ou excluir um produto
  void _showFeedback(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Método para salvar as alterações do produto
  Future<void> _salvar() async {
    final nome = _nameCtl.text.trim();
    final preco = double.tryParse(_priceCtl.text.replaceAll(',', '.')) ?? 0;
    final custo = double.tryParse(_costCtl.text.replaceAll(',', '.')) ?? 0;
    final qtd   = int.tryParse(_qtyCtl.text) ?? 0;

    if (nome.isEmpty) {
      _showFeedback('O nome do produto não pode ficar vazio.', isError: true);
      return;
    }

    await DatabaseHelper.instance.updateProduct(widget.produto['id'], {
      'name': nome,
      'price': preco,
      'cost': custo,
      'quantity': qtd,
    });

    _showFeedback("Produto atualizado com sucesso!");
    Navigator.pop(context, true);
  }

  /// Método para excluir o produto
  Future<void> _excluir() async {
    await DatabaseHelper.instance.deleteProduct(widget.produto['id']);
    _showFeedback("Produto excluído com sucesso!", isError: false);
    Navigator.pop(context, true);
  }

  /// Configuração do estilo dos campos de entrada
  InputDecoration _dec(String label, {String? hint}) => InputDecoration(
        labelText: label,
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.orange, width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        centerTitle: true,
        title: Text.rich(const TextSpan(children: [
          TextSpan(text: 'Editar ', style: TextStyle(fontSize: 24,fontWeight: FontWeight.bold,color: Colors.orange)),
          TextSpan(text: 'Produto', style: TextStyle(fontSize: 24,fontWeight: FontWeight.bold,color: Colors.blue)),
        ])),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Campos de entrada para editar o produto
            TextField(controller: _nameCtl,  decoration: _dec('Nome',             hint: 'Nome do produto')),
            const SizedBox(height: 16),
            TextField(controller: _priceCtl, decoration: _dec('Valor',            hint: '0,00'),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true)),
            const SizedBox(height: 16),
            TextField(controller: _costCtl,  decoration: _dec('Gasto de Produção',hint: '0,00'),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true)),
            const SizedBox(height: 16),
            TextField(controller: _qtyCtl,   decoration: _dec('Vendas por dia',   hint: '0'),
                      keyboardType: TextInputType.number),
            const SizedBox(height: 32),

            // Botões de ação para salvar ou excluir o produto
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: _salvar,
                  icon: const Icon(Icons.save),
                  label: const Text('Salvar'),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                ),
                ElevatedButton.icon(
                  onPressed: _excluir,
                  icon: const Icon(Icons.delete),
                  label: const Text('Excluir'),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}