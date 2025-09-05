import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'calendarpage.dart';
import 'database_helper.dart';

class RelatorioMensalPage extends StatefulWidget {
  const RelatorioMensalPage({super.key});

  @override
  State<RelatorioMensalPage> createState() => _RelatorioMensalPageState();
}

class _RelatorioMensalPageState extends State<RelatorioMensalPage> {
  double totalRecebido = 0.0; // Total de pagamentos recebidos
  double totalPendente = 0.0; // Total de valores pendentes dos clientes
  double totalVendido = 0.0; // Total de vendas realizadas no mês

  final Color backgroundColor = const Color(0xFFFAF3E0); // Cor de fundo da tela

  @override
  void initState() {
    super.initState();
    _carregarRelatorioMensal(); // Carrega os dados do relatório ao iniciar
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

  /// Carrega os dados financeiros do mês
  Future<void> _carregarRelatorioMensal() async {
    final db = DatabaseHelper.instance;
    final now = DateTime.now();
    final primeiroDia = DateFormat('yyyy-MM-01').format(now);
    final ultimoDia = DateFormat('yyyy-MM-dd').format(DateTime(now.year, now.month + 1, 0));

    final pagamentos = await db.fetchPaymentsBetweenDates(primeiroDia, ultimoDia);
    final recebido = pagamentos.fold(0.0, (sum, item) => sum + (item['amount'] ?? 0.0));

    final clientes = await db.fetchClients();
    final pendente = clientes.fold(0.0, (sum, item) => sum + (item['debt'] ?? 0.0));

    final transacoes = await db.fetchTransactionsBetweenDates(primeiroDia, ultimoDia);
    final vendido = transacoes.where((t) => t['type'] == 'venda').fold(0.0, (sum, item) => sum + (item['value'] ?? 0.0));

    setState(() {
      totalRecebido = recebido;
      totalPendente = pendente;
      totalVendido = vendido;
    });

    _showFeedback("Relatório mensal atualizado com sucesso!");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor, // Define a cor de fundo
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black), // Ícone de voltar preto
        centerTitle: true,
        title: RichText(
          text: const TextSpan(
            children: [
              TextSpan(
                text: 'Relatório ',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.orange),
              ),
              TextSpan(
                text: 'Mensal',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.blue),
              ),
            ],
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildCard('Total Recebido', totalRecebido, Colors.green),
            _buildCard('Total Pendente', totalPendente, Colors.red),
            _buildCard('Total Vendido', totalVendido, Colors.orange),
            const SizedBox(height: 30),
            _buildCalendarioButton(context), // Botão para abrir calendário
          ],
        ),
      ),
    );
  }

  /// Constrói um card com os valores financeiros
  Widget _buildCard(String title, double value, Color color) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 4,
      child: ListTile(
        leading: Icon(Icons.bar_chart, color: color),
        title: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        trailing: Text(
          'R\$ ${value.toStringAsFixed(2)}',
          style: TextStyle(fontSize: 18, color: color, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  /// Botão para abrir a tela de calendário
  Widget _buildCalendarioButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CalendarPage()),
          );
          _showFeedback("Acessando calendário...");
        },
        icon: const Icon(Icons.calendar_today, color: Colors.white),
        label: const Text(
          'Abrir Calendário',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.orange,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 4,
        ),
      ),
    );
  }
}