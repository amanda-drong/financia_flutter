import 'package:flutter/material.dart';
import 'database_helper.dart';

class ClientsPage extends StatefulWidget {
  const ClientsPage({Key? key}) : super(key: key);

  @override
  State<ClientsPage> createState() => _ClientsPageState();
}

class _ClientsPageState extends State<ClientsPage> {
  final _bg = const Color(0xFFFAF3E0);

  final _searchCtl   = TextEditingController();
  final _nameCtl     = TextEditingController();
  final _debtCtl     = TextEditingController();
  final _editDebtCtl = TextEditingController();

  List<Map<String, dynamic>> _clients = [];
  List<Map<String, dynamic>> _view    = [];

  String _sortOrder = 'recent';

  @override
  void initState() {
    super.initState();
    _loadClients();
    _searchCtl.addListener(_filterAndSort);
  }

  @override
  void dispose() {
    _searchCtl.dispose();
    _nameCtl.dispose();
    _debtCtl.dispose();
    _editDebtCtl.dispose();
    super.dispose();
  }

  void _filterAndSort() {
    final q = _searchCtl.text.toLowerCase().trim();
    _view = _clients.where((c) => c['name'].toLowerCase().contains(q)).toList();
    _applySorting();
  }

  void _applySorting() {
    switch (_sortOrder) {
      case 'recent':
        _view.sort((a,b)=>b['id'].compareTo(a['id']));
        break;
      case 'oldest':
        _view.sort((a,b)=>a['id'].compareTo(b['id']));
        break;
      case 'alphabetical':
        _view.sort((a,b)=>a['name'].compareTo(b['name']));
        break;
      case 'debtHigh':
        _view.sort((a,b)=>(b['debt'] as double).compareTo(a['debt']));
        break;
      case 'debtLow':
        _view.sort((a,b)=>(a['debt'] as double).compareTo(b['debt']));
        break;
    }
    setState(() {});
  }

  Future<void> _loadClients() async {
    _clients = await DatabaseHelper.instance.fetchClients();
    _filterAndSort();
  }

  InputDecoration _dec(String lbl) => InputDecoration(
        labelText: lbl,
        labelStyle: const TextStyle(color: Colors.black54),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.transparent),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.orange),
        ),
      );

  Widget _input(TextEditingController c, String lbl, {bool num = false}) => TextField(
        controller: c,
        keyboardType: num ? TextInputType.number : TextInputType.text,
        decoration: _dec(lbl),
      );

  void _showAddClientDialog() {
    _nameCtl.clear();
    _debtCtl.clear();

    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: _bg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.person_add_alt_1, size: 50, color: Colors.orange),
              const SizedBox(height: 12),
              const Text(
                'Adicionar Cliente',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              _input(_nameCtl, 'Nome completo'),
              const SizedBox(height: 12),
              _input(_debtCtl, 'Valor da dívida (opcional)', num: true),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.red),
                    label: const Text('Cancelar',
                        style: TextStyle(color: Colors.red)),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: () async {
                      final name = _nameCtl.text.trim();
                      final debt = double.tryParse(_debtCtl.text.trim()) ?? 0.0;

                      if (name.isNotEmpty) {
                        await DatabaseHelper.instance.insertClient({
                          'name': name,
                          'debt': debt,
                        });
                        await _loadClients();
                        Navigator.pop(context);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('O nome não pode estar vazio.')),
                        );
                      }
                    },
                    icon: const Icon(Icons.check),
                    label: const Text('Salvar'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditClientDialog(Map<String, dynamic> client) {
    _editDebtCtl.clear();
    _nameCtl.text = client['name'];

    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: _bg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.edit_note, size: 40, color: Colors.blue),
              const SizedBox(height: 12),
              const Text(
                'Editar Cliente',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _input(_nameCtl, 'Nome'),
              const SizedBox(height: 12),
              Text('Dívida atual: R\$ ${client['debt'].toStringAsFixed(2)}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.black)),
              const SizedBox(height: 12),
              _input(_editDebtCtl, 'Valor de ajuste', num: true),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  ElevatedButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text('Nova Dívida'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => _updateDebt(client, 'add'),
                  ),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.payment),
                    label: const Text('Pagamento'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => _updateDebt(client, 'pay'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Fechar'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _updateDebt(Map<String, dynamic> client, String type) async {
    final amount = double.tryParse(_editDebtCtl.text.trim()) ?? 0.0;
    if (amount <= 0) return;

    double newDebt = client['debt'];

    if (type == 'pay') {
      if (amount > newDebt) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Pagamento não pode ser maior que a dívida atual.')));
        return;
      }
      newDebt -= amount;
    } else {
      newDebt += amount;
    }

    await DatabaseHelper.instance.updateClient(client['id'], {
      'name': _nameCtl.text.trim(),
      'debt': newDebt,
    });

    await DatabaseHelper.instance.insertTransaction({
      'description': type == 'add' ? 'Nova dívida' : 'Pagamento',
      'value': amount,
      'type': type,
      'date': DateTime.now().toIso8601String(),
    });

    Navigator.pop(context);
    await _loadClients();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        centerTitle: true,
        title: Text.rich(const TextSpan(children: [
          TextSpan(
              text: 'Clien',
              style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange)),
          TextSpan(
              text: 'tes',
              style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue)),
        ])),
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Ordenar',
            icon: const Icon(Icons.sort),
            onSelected: (val) {
              _sortOrder = val;
              _applySorting();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'recent',
                child: ListTile(leading: Icon(Icons.fiber_new), title: Text('Mais recentes')),
              ),
              PopupMenuItem(
                value: 'oldest',
                child: ListTile(leading: Icon(Icons.history), title: Text('Mais antigos')),
              ),
              PopupMenuItem(
                value: 'alphabetical',
                child: ListTile(leading: Icon(Icons.sort_by_alpha), title: Text('A‑Z')),
              ),
              PopupMenuItem(
                value: 'debtHigh',
                child: ListTile(leading: Icon(Icons.trending_up), title: Text('Dívida ↑')),
              ),
              PopupMenuItem(
                value: 'debtLow',
                child: ListTile(leading: Icon(Icons.trending_down), title: Text('Dívida ↓')),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchCtl,
              decoration: _dec('Pesquisar cliente').copyWith(
                prefixIcon: const Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: _view.isEmpty
                ? const Center(child: Text('Nenhum cliente encontrado.'))
                : ListView.builder(
                    itemCount: _view.length,
                    itemBuilder: (_, i) {
                      final c = _view[i];
                      return Card(
                        elevation: 4,
                        color: Colors.white,
                        margin:
                            const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        child: ListTile(
                          title: Text(c['name'],
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(
                              'Dívida: R\$ ${c['debt'].toStringAsFixed(2)}'),
                          trailing: IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () => _showEditClientDialog(c),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.orange,
        onPressed: _showAddClientDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}
