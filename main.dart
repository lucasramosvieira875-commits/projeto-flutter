import 'package:flutter/material.dart';

void main() => runApp(const MeuAppTarefas());

class MeuAppTarefas extends StatelessWidget {
  const MeuAppTarefas({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF14161F),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00E5FF), // Azul neon
          secondary: Color(0xFFFF4081), // Rosa vibrante
        ),
      ),
      home: const TelaLogin(),
    );
  }
}

class Tarefa {
  String titulo;
  DateTime data;
  bool concluida;

  Tarefa({required this.titulo, required this.data, this.concluida = false});
}

// --- TELA 1: LOGIN E CADASTRO ---
class TelaLogin extends StatefulWidget {
  const TelaLogin({super.key});

  @override
  State<TelaLogin> createState() => _TelaLoginState();
}

class _TelaLoginState extends State<TelaLogin> {
  bool modoLogin = true;
  final emailCtrl = TextEditingController(text: 'lucas@email.com');
  final senhaCtrl = TextEditingController(text: '123456');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Container(
          width: 360,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF1E2230),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF00E5FF), width: 1.5),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.task_alt, size: 60, color: Color(0xFF00E5FF)),
              const SizedBox(height: 10),
              Text(
                modoLogin ? 'Acesso ao Sistema' : 'Criar Nova Conta',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              if (!modoLogin) ...[
                const TextField(
                  decoration: InputDecoration(
                    labelText: 'Nome Completo',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              TextField(
                controller: emailCtrl,
                decoration: const InputDecoration(
                  labelText: 'E-mail',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: senhaCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Senha',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 45,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF4081),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const TelaPrincipal()),
                    );
                  },
                  child: Text(modoLogin ? 'ENTRAR' : 'CADASTRAR'),
                ),
              ),
              TextButton(
                onPressed: () => setState(() => modoLogin = !modoLogin),
                child: Text(
                  modoLogin
                      ? 'Não tem conta? Cadastre-se'
                      : 'Já tem conta? Faça login',
                  style: const TextStyle(color: Color(0xFF00E5FF)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- TELA 2 E 3: CALENDÁRIO + LISTA + ADICIONAR ---
class TelaPrincipal extends StatefulWidget {
  const TelaPrincipal({super.key});

  @override
  State<TelaPrincipal> createState() => _TelaPrincipalState();
}

class _TelaPrincipalState extends State<TelaPrincipal> {
  DateTime dataSelecionada = DateTime.now();
  List<Tarefa> tarefas = [
    Tarefa(titulo: 'Comprar materiais', data: DateTime.now(), concluida: false),
    Tarefa(titulo: 'Pagar conta de luz', data: DateTime.now(), concluida: false),
    Tarefa(titulo: 'Abastecer o carro', data: DateTime.now(), concluida: true),
  ];

  List<Tarefa> get tarefasDoDia {
    final lista = tarefas
        .where((t) =>
            t.data.year == dataSelecionada.year &&
            t.data.month == dataSelecionada.month &&
            t.data.day == dataSelecionada.day)
        .toList();

    lista.sort((a, b) {
      if (a.concluida != b.concluida) {
        return a.concluida ? 1 : -1;
      }
      return a.titulo.toLowerCase().compareTo(b.titulo.toLowerCase());
    });
    return lista;
  }

  void abrirDialogoAdicionar() {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E2230),
        title: const Text('Nova Tarefa', style: TextStyle(color: Color(0xFF00E5FF))),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(hintText: 'Digite a tarefa...'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF4081)),
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty) {
                setState(() {
                  tarefas.add(Tarefa(
                    titulo: ctrl.text.trim(),
                    data: dataSelecionada,
                    concluida: false,
                  ));
                });
                Navigator.pop(ctx);
              }
            },
            child: const Text('Salvar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lista = tarefasDoDia;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E2230),
        title: const Text('Minha Agenda Diária'),
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF1E2230),
              borderRadius: BorderRadius.circular(16),
            ),
            child: CalendarDatePicker(
              initialDate: dataSelecionada,
              firstDate: DateTime(2024),
              lastDate: DateTime(2030),
              onDateChanged: (novaData) => setState(() => dataSelecionada = novaData),
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text(
              'Tarefas do Dia (Pendentes primeiro em ordem alfabética)',
              style: TextStyle(color: Color(0xFF00E5FF), fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: lista.length,
              itemBuilder: (ctx, i) {
                final item = lista[i];
                return Card(
                  color: const Color(0xFF1E2230),
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: ListTile(
                    leading: Checkbox(
                      value: item.concluida,
                      activeColor: const Color(0xFF00E5FF),
                      onChanged: (val) => setState(() => item.concluida = val!),
                    ),
                    title: Text(
                      item.titulo,
                      style: TextStyle(
                        decoration: item.concluida ? TextDecoration.lineThrough : null,
                        color: item.concluida ? Colors.grey : Colors.white,
                      ),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Color(0xFFFF4081)),
                      onPressed: () => setState(() => tarefas.remove(item)),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF00E5FF),
        onPressed: abrirDialogoAdicionar,
        child: const Icon(Icons.add, color: Colors.black),
      ),
    );
  }
}
