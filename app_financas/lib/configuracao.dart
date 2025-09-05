import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'database_helper.dart'; // Banco de dados local

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  double fontSize = 16.0;
  bool notificationsEnabled = true;
  bool isAudiodescricaoEnabled = false;
  final FlutterTts flutterTts = FlutterTts();

  @override
  void initState() {
    super.initState();
    _configurarTTS();
    _carregarPreferenciaAudiodescricaoBanco(); // Recupera a configuração da audiodescrição
  }

  /// Configura o mecanismo de texto para fala (TTS)
  void _configurarTTS() async {
    await flutterTts.setLanguage("pt-BR");
    await flutterTts.setSpeechRate(0.5);
    await flutterTts.setPitch(1.0);
  }

  /// Salva a preferência da audiodescrição no banco
  Future<void> _salvarPreferenciaAudiodescricaoBanco(bool valor) async {
    await DatabaseHelper.instance.updateConfig("audiodescricao", valor ? 1 : 0);
  }

  /// Carrega a preferência da audiodescrição do banco
  Future<void> _carregarPreferenciaAudiodescricaoBanco() async {
    final valor = await DatabaseHelper.instance.getConfig("audiodescricao");
    setState(() {
      isAudiodescricaoEnabled = valor == 1;
    });
  }

  /// Mostra feedback visual e narra se audiodescrição estiver ativa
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

  /// Narra uma mensagem se a audiodescrição estiver ativada
  void _narrar(String texto) {
    if (isAudiodescricaoEnabled) {
      flutterTts.speak(texto);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF3E0),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAF3E0),
        elevation: 0,
        centerTitle: true,
        title: RichText(
          text: const TextSpan(
            children: [
              TextSpan(
                text: 'Config',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.orange),
              ),
              TextSpan(
                text: 'urações',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue),
              ),
            ],
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: ListView(
          children: [
            const SizedBox(height: 20),

            /// Notificações
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              child: SwitchListTile(
                activeColor: Colors.orange,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                title: Text('Notificações', style: TextStyle(fontSize: fontSize)),
                value: notificationsEnabled,
                onChanged: (value) {
                  setState(() => notificationsEnabled = value);
                  _showFeedback(value ? "Notificações ativadas!" : "Notificações desativadas!");
                },
              ),
            ),

            const SizedBox(height: 16),

            /// Audiodescrição
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              child: SwitchListTile(
                activeColor: Colors.orange,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                title: Text('Audiodescrição', style: TextStyle(fontSize: fontSize)),
                value: isAudiodescricaoEnabled,
                onChanged: (value) {
                  setState(() => isAudiodescricaoEnabled = value);
                  _salvarPreferenciaAudiodescricaoBanco(value);
                  _showFeedback(value ? "Audiodescrição ativada!" : "Audiodescrição desativada!");
                },
              ),
            ),

            const SizedBox(height: 24),

            /// Tamanho da fonte
            Text(
              'Tamanho da Fonte:',
              style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: Colors.orange,
                thumbColor: Colors.orange,
                overlayColor: Colors.orange.withOpacity(0.2),
                inactiveTrackColor: Colors.orange.shade100,
              ),
              child: Slider(
                value: fontSize,
                min: 12.0,
                max: 24.0,
                divisions: 6,
                label: fontSize.toStringAsFixed(0),
                onChanged: (value) {
                  setState(() => fontSize = value);
                  _showFeedback("Tamanho da fonte ajustado para ${fontSize.toStringAsFixed(0)}");
                },
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
