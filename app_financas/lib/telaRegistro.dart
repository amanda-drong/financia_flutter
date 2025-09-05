import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart'; // Importa Flutter TTS para audiodescrição
import 'database_helper.dart';

class TelaRegistro extends StatefulWidget {
  final ValueNotifier<double> monthlyBalance;

  const TelaRegistro({super.key, required this.monthlyBalance});

  @override
  _TelaRegistroState createState() => _TelaRegistroState();
}

class _TelaRegistroState extends State<TelaRegistro> {
  final TextEditingController _descricaoController = TextEditingController();
  final TextEditingController _valorController = TextEditingController();
  String? _tipoTransacao;
  List<Map<String, dynamic>> transacoes = [];
  final FlutterTts flutterTts = FlutterTts(); // Inicializa o controlador de TTS
  bool isAudiodescricaoEnabled = false; // Ativa ou desativa audiodescrição

  @override
  void initState() {
    super.initState();
    _configurarTTS();
    _carregarTransacoesDoBanco();
    _narrar("Tela de registro de transações aberta."); // Narra ao abrir a tela
  }

  /// Configura o TTS com propriedades básicas
  void _configurarTTS() async {
    await flutterTts.setLanguage("pt-BR");
    await flutterTts.setSpeechRate(0.5); // Ajusta velocidade da fala
    await flutterTts.setPitch(1.0); // Ajusta tom da voz
  }

  /// Exibe um feedback visual e narra a mensagem se a audiodescrição estiver ativada
  void _showFeedback(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
    _narrar(message);
  }

  /// Narra mensagens se a audiodescrição estiver ativada
  void _narrar(String texto) {
    if (isAudiodescricaoEnabled) {
      flutterTts.speak(texto);
    }
  }

  /// Carrega as transações do banco de dados
  Future<void> _carregarTransacoesDoBanco() async {
    final dados = await DatabaseHelper.instance.fetchTransactions();
    setState(() {
      transacoes = dados;
    });
    _narrar("Transações carregadas. Número total de registros: ${transacoes.length}");
  }

  /// Salva uma transação e atualiza o saldo mensal
  Future<void> _salvarTransacao() async {
    if (_descricaoController.text.isNotEmpty &&
        _valorController.text.isNotEmpty &&
        _tipoTransacao != null) {
      double valor = double.tryParse(_valorController.text) ?? 0.0;

      // Atualiza saldo
      if (_tipoTransacao == 'Entrada') {
        widget.monthlyBalance.value += valor;
      } else {
        widget.monthlyBalance.value -= valor;
      }

      Map<String, dynamic> novaTransacao = {
        'description': _descricaoController.text,
        'value': valor,
        'type': _tipoTransacao,
        'date': DateTime.now().toString().split(' ')[0],
      };

      await DatabaseHelper.instance.insertTransaction(novaTransacao);

      _descricaoController.clear();
      _valorController.clear();
      setState(() {
        _tipoTransacao = null;
      });

      _showFeedback("Transação registrada com sucesso!");
      _carregarTransacoesDoBanco();
    } else {
      _showFeedback("Preencha todos os campos");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF1DC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAF3E0),
        elevation: 0,
        centerTitle: true,
        title: RichText(
          text: const TextSpan(
            children: [
              TextSpan(
                text: 'Trans',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.orange),
              ),
              TextSpan(
                text: 'ações',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.blue),
              ),
            ],
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
        child: Column(
          children: [
            _buildFormularioTransacao(),
            const SizedBox(height: 30),
            _buildHistoricoTransacoes(),
          ],
        ),
      ),
    );
  }

  /// Formulário para registrar nova transação
  Widget _buildFormularioTransacao() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _descricaoController,
              decoration: const InputDecoration(
                labelText: 'Descrição',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _valorController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Valor',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: _tipoTransacao,
              items: ['Entrada', 'Saída']
                  .map((tipo) => DropdownMenuItem(value: tipo, child: Text(tipo)))
                  .toList(),
              onChanged: (value) => setState(() => _tipoTransacao = value),
              decoration: const InputDecoration(
                labelText: 'Tipo de Transação',
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _salvarTransacao,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orangeAccent,
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 50),
              ),
              child: const Text(
                'Salvar',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Histórico de transações registradas
  Widget _buildHistoricoTransacoes() {
    return Expanded(
      child: transacoes.isEmpty
          ? const Center(
              child: Text(
                "Nenhuma transação registrada",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black54),
              ),
            )
          : ListView.builder(
              itemCount: transacoes.length,
              itemBuilder: (context, index) {
                final transacao = transacoes[index];
                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    leading: Icon(
                      transacao['type'] == 'Entrada' ? Icons.arrow_upward : Icons.arrow_downward,
                      color: transacao['type'] == 'Entrada' ? Colors.green : Colors.red,
                      size: 30,
                    ),
                    title: Text(transacao['description'], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    subtitle: Text("R\$ ${transacao['value'].toStringAsFixed(2)}", style: const TextStyle(fontSize: 16, color: Colors.black54)),
                    trailing: Text(transacao['date'], style: const TextStyle(fontSize: 16, color: Colors.black87)),
                  ),
                );
              },
            ),
    );
  }
}