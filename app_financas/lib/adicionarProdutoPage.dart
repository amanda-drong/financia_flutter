import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart'; 
import 'database_helper.dart';

class AdicionarProdutoPage extends StatefulWidget {
  const AdicionarProdutoPage({super.key});

  @override
  _AdicionarProdutoPageState createState() => _AdicionarProdutoPageState();
}

class _AdicionarProdutoPageState extends State<AdicionarProdutoPage> {
  final TextEditingController nomeController = TextEditingController();
  final TextEditingController valorController = TextEditingController();
  final TextEditingController gastosController = TextEditingController();
  final TextEditingController vendasDiaController = TextEditingController();

  final FocusNode nomeFocus = FocusNode();
  final FocusNode valorFocus = FocusNode();
  final FocusNode gastosFocus = FocusNode();
  final FocusNode vendasDiaFocus = FocusNode();

  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // Audiodescrição
  bool isAudiodescricaoAtiva = false;
  final FlutterTts flutterTts = FlutterTts();

  @override
  void initState() {
    super.initState();
    _carregarPreferenciaAudiodescricao();
  }

  Future<void> _carregarPreferenciaAudiodescricao() async {
    final valor = await DatabaseHelper.instance.getConfig("audiodescricao");
    setState(() {
      isAudiodescricaoAtiva = valor == 1;
    });
  }

  void _falar(String texto) {
    if (isAudiodescricaoAtiva) {
      flutterTts.speak(texto);
    }
  }

  void _showFeedback(String message, {bool isError = false}) {
    _falar(message); // Fala o feedback também
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isError ? Colors.redAccent : Colors.green,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(
          isError ? "Erro!" : "Sucesso!",
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Text(message, style: const TextStyle(color: Colors.white)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> salvarProduto() async {
    _falar("Salvando produto");

    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final String nome = nomeController.text.trim();
      final double? valor = double.tryParse(valorController.text.trim());
      final double? gastos = double.tryParse(gastosController.text.trim());
      final int? vendasPorMes = int.tryParse(vendasDiaController.text.trim());

      if (valor == null || gastos == null || vendasPorMes == null) {
        _showFeedback("Preencha todos os campos corretamente.", isError: true);
        setState(() => _isLoading = false);
        return;
      }

      final produto = {
        'name': nome,
        'cost': gastos,
        'price': valor,
        'quantity': vendasPorMes,
      };

      try {
        await DatabaseHelper.instance.insertProduct(produto);
        _showFeedback("Produto salvo com sucesso!");
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) Navigator.pop(context);
        });
      } catch (e) {
        _showFeedback("Erro ao salvar produto: $e", isError: true);
      }

      setState(() => _isLoading = false);
    }
  }

  InputDecoration inputDeco(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFFFAF3E0),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAF3E0),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        title: RichText(
          text: const TextSpan(
            children: [
              TextSpan(
                text: 'Adicionar ',
                style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 24),
              ),
              TextSpan(
                text: 'Produto',
                style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 24),
              ),
            ],
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              const SizedBox(height: 24),
              TextFormField(
                controller: nomeController,
                focusNode: nomeFocus,
                decoration: inputDeco('Nome do Produto'),
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.next,
                validator: (value) => value == null || value.trim().isEmpty ? 'Informe o nome' : null,
                onTap: () => _falar("Digite o nome do produto"),
                onEditingComplete: () => FocusScope.of(context).requestFocus(valorFocus),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: valorController,
                focusNode: valorFocus,
                decoration: inputDeco('Valor do Produto (R\$)'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                textInputAction: TextInputAction.next,
                validator: (value) => value == null || value.trim().isEmpty ? 'Informe o valor' : null,
                onTap: () => _falar("Digite o valor do produto"),
                onEditingComplete: () => FocusScope.of(context).requestFocus(gastosFocus),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: gastosController,
                focusNode: gastosFocus,
                decoration: inputDeco('Gastos totais (R\$)'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                textInputAction: TextInputAction.next,
                validator: (value) => value == null || value.trim().isEmpty ? 'Informe os gastos' : null,
                onTap: () => _falar("Digite os gastos totais"),
                onEditingComplete: () => FocusScope.of(context).requestFocus(vendasDiaFocus),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: vendasDiaController,
                focusNode: vendasDiaFocus,
                decoration: inputDeco('Vendas mensais (Kg)'),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                textInputAction: TextInputAction.done,
                validator: (value) => value == null || value.trim().isEmpty ? 'Informe a quantidade' : null,
                onTap: () => _falar("Digite as vendas mensais em quilos"),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _isLoading ? null : salvarProduto,
                icon: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Icon(Icons.save),
                label: Text(_isLoading ? "Salvando..." : "Salvar Produto"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(fontSize: 16),
                ),
                onHover: (_) => _falar("Botão salvar produto"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
