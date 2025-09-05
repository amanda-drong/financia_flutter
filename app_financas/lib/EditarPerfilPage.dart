import 'package:flutter/material.dart';

class EditarPerfilPage extends StatefulWidget {
  final String nome;
  final String email;
  final String telefone;
  final String negocio;

  const EditarPerfilPage({
    super.key,
    required this.nome,
    required this.email,
    required this.telefone,
    required this.negocio,
  });

  @override
  State<EditarPerfilPage> createState() => _EditarPerfilPageState();
}

class _EditarPerfilPageState extends State<EditarPerfilPage> {
  late TextEditingController _emailController;
  late TextEditingController _telefoneController;
  late TextEditingController _negocioController;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.email);
    _telefoneController = TextEditingController(text: widget.telefone);
    _negocioController = TextEditingController(text: widget.negocio);
  }

  /// Exibe um diálogo de confirmação ao salvar as alterações
  void _showFeedback(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Método para salvar as alterações e retornar os novos dados
  void _salvarAlteracoes() {
    Navigator.pop(context, {
      'email': _emailController.text,
      'telefone': _telefoneController.text,
      'negocio': _negocioController.text,
    });
    _showFeedback("Perfil atualizado com sucesso!");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF3E0), // Define a cor de fundo da tela
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAF3E0),
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black), // Define a seta de voltar como preta
        title: const Text(
          'Editar Perfil',
          style: TextStyle(fontSize: 22, color: Colors.orange, fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildTextField(_emailController, 'Email'), // Campo de email
            const SizedBox(height: 16),
            _buildTextField(_telefoneController, 'Telefone'), // Campo de telefone
            const SizedBox(height: 16),
            _buildTextField(_negocioController, 'Nome do Negócio'), // Campo do negócio
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity, // Botão ocupa toda a largura disponível
              child: ElevatedButton(
                onPressed: _salvarAlteracoes, // Salva as alterações ao clicar
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange, // Cor do botão
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text(
                  'Salvar',
                  style: TextStyle(fontSize: 18, color: Colors.black),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Método para construir os campos de entrada
  Widget _buildTextField(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      style: const TextStyle(fontSize: 16),
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white, // Fundo branco para contraste
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)), // Bordas arredondadas
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}