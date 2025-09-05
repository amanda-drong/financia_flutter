import 'package:flutter/material.dart';

class CadastroPage extends StatefulWidget {
  const CadastroPage({super.key});

  @override
  _CadastroPageState createState() => _CadastroPageState();
}

class _CadastroPageState extends State<CadastroPage> {
  // Controladores para os campos de entrada
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController(); // Campo telefone
  final TextEditingController _businessController = TextEditingController(); // Campo nome do negócio
  final TextEditingController _passwordController = TextEditingController();

  bool _isPasswordVisible = false; // Define se a senha está visível
  bool _isLoading = false; // Indica se o cadastro está em processamento

  /// Exibe um diálogo de feedback visual com mensagem de sucesso ou erro
  void _showFeedback(String message, {bool isError = false}) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isError ? Colors.redAccent : Colors.green, // Define a cor do alerta
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), // Bordas arredondadas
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

  /// Método para realizar o cadastro do usuário
  void _cadastrar() {
    if (_nameController.text.isNotEmpty &&
        _emailController.text.isNotEmpty &&
        _phoneController.text.isNotEmpty &&
        _businessController.text.isNotEmpty &&
        _passwordController.text.isNotEmpty) {
      setState(() => _isLoading = true); // Ativa a animação de carregamento

      _showFeedback("Cadastro realizado com sucesso!");

      // Aguarda 2 segundos antes de voltar à tela de login
      Future.delayed(const Duration(seconds: 2), () {
        if (!mounted) return;
        Navigator.pop(context); // Retorna para tela de login
      });
    } else {
      // Exibe aviso caso algum campo esteja vazio
      _showFeedback("Preencha todos os campos", isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF3E0), // Cor de fundo bege
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAF3E0),
        elevation: 0, // Remove sombra do AppBar
        centerTitle: true,
        title: RichText(
          text: const TextSpan(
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
        iconTheme: const IconThemeData(color: Colors.black), // Ícone preto no AppBar
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
        child: Column(
          children: [
            const Icon(Icons.person_add_alt_1, size: 80, color: Colors.orange), // Ícone de cadastro
            const SizedBox(height: 16),
            _buildTextField(_nameController, 'Nome completo'), // Campo nome
            const SizedBox(height: 14),
            _buildTextField(_emailController, 'E-mail'), // Campo e-mail
            const SizedBox(height: 14),
            _buildTextField(_phoneController, 'Telefone'), // Campo telefone
            const SizedBox(height: 14),
            _buildTextField(_businessController, 'Nome do negócio'), // Campo nome do negócio
            const SizedBox(height: 14),
            _buildPasswordField(), // Campo senha
            const SizedBox(height: 28),
            _buildButton(), // Botão de cadastro
          ],
        ),
      ),
    );
  }

  /// Método para construir um campo de texto
  Widget _buildTextField(TextEditingController controller, String hint) {
    return TextField(
      controller: controller,
      style: const TextStyle(fontSize: 16),
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white, // Fundo branco no campo
        contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)), // Bordas arredondadas
      ),
    );
  }

  /// Método para construir o campo de senha
  Widget _buildPasswordField() {
    return TextField(
      controller: _passwordController,
      obscureText: !_isPasswordVisible, // Alterna a visibilidade da senha
      style: const TextStyle(fontSize: 16),
      decoration: InputDecoration(
        hintText: 'Senha',
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)), // Bordas arredondadas
        suffixIcon: IconButton(
          icon: Icon(
            _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
            color: Colors.brown,
          ),
          onPressed: () {
            setState(() => _isPasswordVisible = !_isPasswordVisible);
          },
        ),
      ),
    );
  }

  /// Método para construir o botão de cadastro
  Widget _buildButton() {
    return SizedBox(
      width: double.infinity, // Faz o botão ocupar toda a largura disponível
      child: ElevatedButton(
        onPressed: _isLoading ? null : _cadastrar, // Desativa o botão enquanto carrega
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.orange, // Cor do botão
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), // Bordas arredondadas
        ),
        child: _isLoading
            ? const CircularProgressIndicator(color: Colors.white) // Exibe carregamento
            : const Text(
                'Cadastrar',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
      ),
    );
  }
}