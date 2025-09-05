// Importações necessárias
import 'package:flutter/material.dart';
import 'login_page.dart';
import 'telaRegistro.dart' as registro;
import 'telaCliente.dart' as clientes;
import 'produtos_page.dart';
import 'configuracao.dart';
import 'database_helper.dart';
import 'relatorio_mensal_page.dart';
import 'perfil_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await DatabaseHelper.instance.database; // Inicializa o banco
  } catch (e) {
    debugPrint('Erro ao iniciar banco de dados: $e');
  }

  runApp(const MyBusinessApp());
}

final ValueNotifier<double> monthlyBalance = ValueNotifier<double>(2500.0);

class MyBusinessApp extends StatelessWidget {
  const MyBusinessApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gestão Simplificada - FinanCia',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const LoginPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MainPage extends StatelessWidget {
  const MainPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF3E0),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAF3E0),
        elevation: 0,
        centerTitle: true,

        // Botão para abrir a tela de perfil
        leading: IconButton(
          icon: const Icon(Icons.person, color: Colors.black),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const PerfilPage(userName: ''),
              ),
            ).then((_) {
              // Exibe mensagem após retorno da página
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Perfil atualizado com sucesso!'),
                  backgroundColor: Colors.green,
                  duration: Duration(seconds: 2),
                ),
              );
            });
          },
        ),

        // Título estilizado
        title: RichText(
          text: const TextSpan(
            children: [
              TextSpan(
                text: 'Finan',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange,
                ),
              ),
              TextSpan(
                text: 'Cia',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ],
          ),
        ),

        // Botão de configurações
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.black),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SettingsPage(),
                ),
              ).then((_) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Configurações salvas!'),
                    backgroundColor: Colors.green,
                    duration: Duration(seconds: 2),
                  ),
                );
              });
            },
          ),
        ],
      ),

      // Corpo da tela principal
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
        child: Column(
          children: [
            _buildBalanceCard(),
            const SizedBox(height: 30),
            _buildMenuGrid(context), // Gatilhos para navegação com feedback
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceCard() {
    return Card(
      color: Colors.white,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: ValueListenableBuilder<double>(
          valueListenable: monthlyBalance,
          builder: (context, value, _) {
            return Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet_rounded,
                    size: 32,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Saldo Mensal',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'R\$ ${value.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildMenuGrid(BuildContext context) {
    final List<_MenuItem> items = [
      _MenuItem(
        'Transações',
        Icons.attach_money_rounded,
        const Color(0xFFE1F5FE),
        Colors.teal,
        registro.TelaRegistro(monthlyBalance: monthlyBalance),
      ),
      _MenuItem(
        'Clientes',
        Icons.groups_rounded,
        const Color(0xFFE8F5E9),
        Colors.indigo,
        clientes.ClientsPage(),
      ),
      _MenuItem(
        'Produtos',
        Icons.inventory_2_rounded,
        const Color(0xFFFFF3E0),
        Colors.deepOrange,
        ProdutosPage(),
      ),
      _MenuItem(
        'Relatório',
        Icons.bar_chart_rounded,
        const Color(0xFFECEFF1),
        Colors.purple,
        const RelatorioMensalPage(),
      ),
    ];

    return Expanded(
      child: GridView.builder(
        itemCount: items.length,
        padding: const EdgeInsets.symmetric(vertical: 8),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 20,
          mainAxisSpacing: 20,
          childAspectRatio: 0.95,
        ),
        itemBuilder: (context, index) {
          final item = items[index];
          return GestureDetector(
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => item.targetScreen),
              );

              // Exibe feedback ao voltar da tela
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${item.title} carregado com sucesso!'),
                  backgroundColor: Colors.blueAccent,
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            child: Container(
              decoration: BoxDecoration(
                color: item.backgroundColor,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 6,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(18),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: item.iconColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(item.icon, size: 34, color: item.iconColor),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    item.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MenuItem {
  final String title;
  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
  final Widget targetScreen;

  _MenuItem(
    this.title,
    this.icon,
    this.backgroundColor,
    this.iconColor,
    this.targetScreen,
  );
}
