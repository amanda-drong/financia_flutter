import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  _CalendarPageState createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  final CalendarFormat _formatoCalendario = CalendarFormat.month;
  DateTime _diaSelecionado = DateTime.now();
  final Set<DateTime> _diasTrabalhados = {}; // Registra os dias trabalhados
  final Map<DateTime, Map<String, String>> _horarios = {}; // Guarda horários de trabalho

  TimeOfDay? _inicio;
  TimeOfDay? _fim;

  /// Retorna apenas a data sem o horário
  DateTime _onlyDate(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  /// Formata a exibição do horário
  String formatTimeOfDay(TimeOfDay? time) {
    if (time == null) return "--:--";
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    return DateFormat.Hm().format(dt);
  }

  /// Exibe um diálogo de feedback visual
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

  /// Exibe o seletor de horário
  Future<void> _selectTime({required bool isInicio}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isInicio
          ? (_inicio ?? const TimeOfDay(hour: 8, minute: 0))
          : (_fim ?? const TimeOfDay(hour: 18, minute: 0)),
      initialEntryMode: TimePickerEntryMode.input, // Força modo digital
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.light().copyWith(
            primaryColor: Colors.orange,
            colorScheme: const ColorScheme.light(primary: Colors.orange),
            buttonTheme: const ButtonThemeData(textTheme: ButtonTextTheme.primary),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isInicio) {
          _inicio = picked;
        } else {
          _fim = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final dia = _onlyDate(_diaSelecionado);
    final isTrabalhado = _diasTrabalhados.contains(dia);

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
                text: 'Diário d',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.orange),
              ),
              TextSpan(
                text: 'e Caixa',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.blue),
              ),
            ],
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: TableCalendar(
                  focusedDay: DateTime.now(),
                  firstDay: DateTime.utc(2020, 1, 1),
                  lastDay: DateTime.utc(2030, 12, 31),
                  calendarFormat: _formatoCalendario,
                  selectedDayPredicate: (d) => isSameDay(d, _diaSelecionado),
                  onDaySelected: (selectedDay, _) {
                    if (selectedDay.isAfter(DateTime.now())) {
                      _showFeedback("Você não pode selecionar um dia futuro!", isError: true);
                    } else {
                      setState(() {
                        _diaSelecionado = selectedDay;
                      });
                    }
                  },
                  calendarStyle: const CalendarStyle(
                    todayDecoration: BoxDecoration(color: Colors.orange, shape: BoxShape.circle),
                    selectedDecoration: BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
                    weekendTextStyle: TextStyle(color: Colors.red),
                  ),
                  headerStyle: const HeaderStyle(
                    titleCentered: true,
                    formatButtonVisible: false,
                    titleTextStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                if (_diaSelecionado.isAfter(DateTime.now())) {
                  _showFeedback("Você não pode marcar um dia futuro!", isError: true);
                } else {
                  setState(() {
                    final dia = _onlyDate(_diaSelecionado);
                    if (isTrabalhado) {
                      _diasTrabalhados.remove(dia);
                      _horarios.remove(dia);
                      _inicio = null;
                      _fim = null;
                    } else {
                      _diasTrabalhados.add(dia);
                    }
                  });
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 4,
              ),
              child: Text(
                isTrabalhado ? "Remover dia trabalhado" : "Marcar como trabalhado",
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
            const SizedBox(height: 20),
            if (isTrabalhado) ...[
              const Text(
                "Horário de Funcionamento (opcional)",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Início: ${formatTimeOfDay(_inicio)}"),
                  TextButton(
                    onPressed: () => _selectTime(isInicio: true),
                    child: const Text("Selecionar", style: TextStyle(color: Colors.orange)),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Fim: ${formatTimeOfDay(_fim)}"),
                  TextButton(
                    onPressed: () => _selectTime(isInicio: false),
                    child: const Text("Selecionar", style: TextStyle(color: Colors.orange)),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}