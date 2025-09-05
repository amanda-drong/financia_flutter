import 'package:flutter/material.dart';
import 'EditarPerfilPage.dart'; // Importe a tela de edição de perfil

class PerfilPage extends StatefulWidget {
  final String userName;

  const PerfilPage({super.key, required this.userName});

  @override
  State<PerfilPage> createState() => _PerfilPageState();
}

class _PerfilPageState extends State<PerfilPage> {
  String _email = 'FinanCia@gmail.com';
  String _telefone = '(00) 0000-0000';
  String _negocio = 'Padaria Nova Esperança';

  /// Método para abrir a tela de edição do perfil e atualizar os dados ao retornar
  void _abrirEditarPerfil() async {
    final resultado = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditarPerfilPage(
          nome: widget.userName,
          email: _email,
          telefone: _telefone,
          negocio: _negocio,
        ),
      ),
    );

    if (resultado != null) {
      setState(() {
        _email = resultado['email'];
        _telefone = resultado['telefone'];
        _negocio = resultado['negocio'];
      });

      _showFeedback("Perfil atualizado com sucesso!");
    }
  }

  /// Exibe um feedback visual ao usuário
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
      backgroundColor: const Color(0xFFFAF3E0), // Define a cor de fundo
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAF3E0),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black), // Define a seta de voltar como preta
        centerTitle: true,
        title: RichText(
          text: const TextSpan(
            children: [
              TextSpan(
                text: 'Per',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.orange),
              ),
              TextSpan(
                text: 'fil',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Imagem de perfil com sombra
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.orange.withOpacity(0.3),
                    blurRadius: 10,
                    spreadRadius: 3,
                  ),
                ],
              ),
              child: const CircleAvatar(
                radius: 60,
                backgroundColor: Colors.orange,
                child: Icon(Icons.person, size: 70, color: Colors.white),
              ),
            ),
            const SizedBox(height: 16),

            // Nome do usuário estilizado
            RichText(
              text: TextSpan(
                children: [
                  const TextSpan(
                    text: 'Olá ',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.orange),
                  ),
                  TextSpan(
                    text: widget.userName,
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.blue),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Card com informações do perfil
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    PerfilInfoRow(icon: Icons.email, label: 'Email', value: _email),
                    const Divider(height: 20, thickness: 1),
                    PerfilInfoRow(icon: Icons.phone, label: 'Telefone', value: _telefone),
                    const Divider(height: 20, thickness: 1),
                    PerfilInfoRow(icon: Icons.store, label: 'Nome do Negócio', value: _negocio),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),

            // Botão para editar perfil
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _abrirEditarPerfil,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.edit, color: Colors.black),
                label: const Text(
                  'Editar Perfil',
                  style: TextStyle(fontSize: 18, color: Colors.black),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Componente para exibir informações do perfil
class PerfilInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const PerfilInfoRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Colors.orange),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black54)),
              const SizedBox(height: 4),
              Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
            ],
          ),
        ),
      ],
    );
  }
}