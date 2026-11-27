import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseService.instance.database;
  runApp(const AgendaAcademicaApp());
}

class AcademicTask {
  final int? id;
  final String title;
  final String subject;
  final String description;
  final DateTime dueDate;
  final String priority;
  final bool completed;

  const AcademicTask({
    this.id,
    required this.title,
    required this.subject,
    required this.description,
    required this.dueDate,
    required this.priority,
    this.completed = false,
  });

  Map<String, Object?> toMap() => {
    'id': id,
    'title': title,
    'subject': subject,
    'description': description,
    'due_date': dueDate.toIso8601String(),
    'priority': priority,
    'completed': completed ? 1 : 0,
  };

  factory AcademicTask.fromMap(Map<String, Object?> map) => AcademicTask(
    id: map['id'] as int,
    title: map['title'] as String,
    subject: map['subject'] as String,
    description: map['description'] as String,
    dueDate: DateTime.parse(map['due_date'] as String),
    priority: map['priority'] as String,
    completed: (map['completed'] as int) == 1,
  );

  AcademicTask copyWith({int? id, String? title, String? subject,
    String? description, DateTime? dueDate, String? priority, bool? completed}) {
    return AcademicTask(
      id: id ?? this.id, title: title ?? this.title,
      subject: subject ?? this.subject, description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate, priority: priority ?? this.priority,
      completed: completed ?? this.completed,
    );
  }
}

class DatabaseService {
  DatabaseService._();
  static final instance = DatabaseService._();
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final dbPath = p.join(await getDatabasesPath(), 'agenda_academica.db');
    _database = await openDatabase(dbPath, version: 1, onCreate: (db, version) async {
      await db.execute('''
        CREATE TABLE tasks(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          subject TEXT NOT NULL,
          description TEXT NOT NULL,
          due_date TEXT NOT NULL,
          priority TEXT NOT NULL,
          completed INTEGER NOT NULL DEFAULT 0
        )
      ''');
    });
    return _database!;
  }

  Future<List<AcademicTask>> getTasks() async {
    final db = await database;
    final rows = await db.query('tasks', orderBy: 'completed ASC, due_date ASC');
    return rows.map(AcademicTask.fromMap).toList();
  }

  Future<int> insertTask(AcademicTask task) async =>
      (await database).insert('tasks', task.toMap());

  Future<int> updateTask(AcademicTask task) async =>
      (await database).update('tasks', task.toMap(), where: 'id = ?', whereArgs: [task.id]);

  Future<int> deleteTask(int id) async =>
      (await database).delete('tasks', where: 'id = ?', whereArgs: [id]);
}

class AgendaAcademicaApp extends StatefulWidget {
  const AgendaAcademicaApp({super.key});
  @override
  State<AgendaAcademicaApp> createState() => _AgendaAcademicaAppState();
}

class _AgendaAcademicaAppState extends State<AgendaAcademicaApp> {
  ThemeMode _themeMode = ThemeMode.light;
  bool _loggedIn = false;
  String _userName = 'Estudante';

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _themeMode = (prefs.getBool('dark_mode') ?? false) ? ThemeMode.dark : ThemeMode.light;
      _userName = prefs.getString('user_name') ?? 'Estudante';
    });
  }

  Future<void> setDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', value);
    setState(() => _themeMode = value ? ThemeMode.dark : ThemeMode.light);
  }

  Future<void> signIn(String name) async {
    final cleanName = name.trim().isEmpty ? 'Estudante' : name.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', cleanName);
    setState(() { _userName = cleanName; _loggedIn = true; });
  }

  void signOut() => setState(() => _loggedIn = false);

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF5267C8);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Agenda Acadêmica',
      themeMode: _themeMode,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: seed),
        useMaterial3: true, scaffoldBackgroundColor: const Color(0xFFF6F7FB),
        appBarTheme: const AppBarTheme(centerTitle: false)),
      darkTheme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark),
        useMaterial3: true),
      home: _loggedIn
        ? MainNavigation(userName: _userName, darkMode: _themeMode == ThemeMode.dark,
            onThemeChanged: setDarkMode, onLogout: signOut)
        : LoginScreen(onLogin: signIn),
    );
  }
}

class LoginScreen extends StatefulWidget {
  final Future<void> Function(String) onLogin;
  const LoginScreen({super.key, required this.onLogin});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _obscure = true;

  @override
  void dispose() { _name.dispose(); _email.dispose(); _password.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: SafeArea(child: Center(child: SingleChildScrollView(
      padding: const EdgeInsets.all(24), child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440), child: Form(
          key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const SizedBox(height: 32),
            Container(height: 84, width: 84, alignment: Alignment.center,
              decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(26)),
              child: Icon(Icons.school_rounded, size: 44, color: Theme.of(context).colorScheme.primary)),
            const SizedBox(height: 28),
            Text('Sua vida acadêmica,\\nmais organizada.', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text('Entre para organizar atividades, provas e trabalhos em um só lugar.',
              style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 30),
            TextFormField(controller: _name, decoration: const InputDecoration(labelText: 'Seu nome', prefixIcon: Icon(Icons.person_outline), border: OutlineInputBorder()),
              validator: (v) => (v == null || v.trim().length < 2) ? 'Informe seu nome.' : null),
            const SizedBox(height: 14),
            TextFormField(controller: _email, keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'E-mail', prefixIcon: Icon(Icons.email_outlined), border: OutlineInputBorder()),
              validator: (v) => (v == null || !RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(v.trim())) ? 'Informe um e-mail válido.' : null),
            const SizedBox(height: 14),
            TextFormField(controller: _password, obscureText: _obscure,
              decoration: InputDecoration(labelText: 'Senha', prefixIcon: const Icon(Icons.lock_outline), border: const OutlineInputBorder(),
                suffixIcon: IconButton(onPressed: () => setState(() => _obscure = !_obscure), icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off))),
              validator: (v) => (v == null || v.length < 4) ? 'A senha deve ter pelo menos 4 caracteres.' : null),
            const SizedBox(height: 22),
            FilledButton(onPressed: () {
              if (_formKey.currentState!.validate()) widget.onLogin(_name.text);
            }, child: const Padding(padding: EdgeInsets.all(14), child: Text('Entrar'))),
            const SizedBox(height: 12),
            Text('Acesso demonstrativo: os dados são validados no aparelho; não há autenticação em servidor.',
              textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
          ]),
        ),
      ),
    ))));
  }
}

class MainNavigation extends StatefulWidget {
  final String userName;
  final bool darkMode;
  final ValueChanged<bool> onThemeChanged;
  final VoidCallback onLogout;
  const MainNavigation({super.key, required this.userName, required this.darkMode,
    required this.onThemeChanged, required this.onLogout});
  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _index = 0;
  int _refresh = 0;
  void _changed() => setState(() => _refresh++);
  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(userName: widget.userName, refreshKey: _refresh, onTasksChanged: _changed,
        onOpenTasks: () => setState(() => _index = 1)),
      TasksScreen(refreshKey: _refresh, onTasksChanged: _changed),
      ProfileScreen(userName: widget.userName),
      SettingsScreen(darkMode: widget.darkMode, onThemeChanged: widget.onThemeChanged, onLogout: widget.onLogout),
    ];
    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(selectedIndex: _index, onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Início'),
          NavigationDestination(icon: Icon(Icons.checklist_outlined), selectedIcon: Icon(Icons.checklist), label: 'Tarefas'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Perfil'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Ajustes'),
        ]),
      floatingActionButton: _index < 2 ? FloatingActionButton.extended(
        onPressed: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => TaskFormScreen())); _changed(); },
        icon: const Icon(Icons.add), label: const Text('Nova tarefa')) : null,
    );
  }
}

class HomeScreen extends StatefulWidget {
  final String userName; final int refreshKey; final VoidCallback onTasksChanged; final VoidCallback onOpenTasks;
  const HomeScreen({super.key, required this.userName, required this.refreshKey, required this.onTasksChanged, required this.onOpenTasks});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  List<AcademicTask> _tasks = [];
  @override
  void initState() { super.initState(); _load(); }
  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) { super.didUpdateWidget(oldWidget); if (oldWidget.refreshKey != widget.refreshKey) _load(); }
  Future<void> _load() async { final data = await DatabaseService.instance.getTasks(); if (mounted) setState(() => _tasks = data); }
  @override
  Widget build(BuildContext context) {
    final pending = _tasks.where((t) => !t.completed).length;
    final completed = _tasks.where((t) => t.completed).length;
    final upcoming = _tasks.where((t) => !t.completed).take(3).toList();
    return Scaffold(appBar: AppBar(title: const Text('Agenda Acadêmica')),
      body: RefreshIndicator(onRefresh: _load, child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 100), children: [
        Text('Olá, ${widget.userName.split(' ').first}! 👋', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6), Text('Vamos deixar seus estudos em dia?', style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 22),
        Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(
          gradient: LinearGradient(colors: [Theme.of(context).colorScheme.primary, Theme.of(context).colorScheme.tertiary]),
          borderRadius: BorderRadius.circular(22)),
          child: Row(children: [
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Organização é o primeiro passo', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
              SizedBox(height: 8), Text('Planeje suas entregas e acompanhe seu progresso.', style: TextStyle(color: Colors.white70)),
            ])),
            const Icon(Icons.auto_awesome, color: Colors.white, size: 42),
          ])),
        const SizedBox(height: 20),
        Row(children: [
          Expanded(child: _StatCard(label: 'Pendentes', value: '$pending', icon: Icons.pending_actions, color: Colors.orange)),
          const SizedBox(width: 12),
          Expanded(child: _StatCard(label: 'Concluídas', value: '$completed', icon: Icons.task_alt, color: Colors.green)),
        ]),
        const SizedBox(height: 26),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Próximas tarefas', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          TextButton(onPressed: widget.onOpenTasks, child: const Text('Ver todas')),
        ]),
        if (upcoming.isEmpty)
          const EmptyState(message: 'Nenhuma tarefa pendente. Toque em “Nova tarefa” para começar.', icon: Icons.event_available)
        else ...upcoming.map((task) => TaskTile(task: task, onChanged: () { _load(); widget.onTasksChanged(); })),
      ])));
  }
}

class _StatCard extends StatelessWidget {
  final String label, value; final IconData icon; final Color color;
  const _StatCard({required this.label, required this.value, required this.icon, required this.color});
  @override
  Widget build(BuildContext context) => Card(elevation: 0, child: Padding(padding: const EdgeInsets.all(16),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: color), const SizedBox(height: 12),
      Text(value, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
      Text(label, style: Theme.of(context).textTheme.bodyMedium),
    ])));
}

class TasksScreen extends StatefulWidget {
  final int refreshKey; final VoidCallback onTasksChanged;
  const TasksScreen({super.key, required this.refreshKey, required this.onTasksChanged});
  @override
  State<TasksScreen> createState() => _TasksScreenState();
}
class _TasksScreenState extends State<TasksScreen> {
  List<AcademicTask> _tasks = []; String _filter = 'Todas';
  @override
  void initState() { super.initState(); _load(); }
  @override
  void didUpdateWidget(covariant TasksScreen oldWidget) { super.didUpdateWidget(oldWidget); if (oldWidget.refreshKey != widget.refreshKey) _load(); }
  Future<void> _load() async { final data = await DatabaseService.instance.getTasks(); if (mounted) setState(() => _tasks = data); }
  @override
  Widget build(BuildContext context) {
    final filtered = _tasks.where((t) => _filter == 'Todas' || (_filter == 'Pendentes' ? !t.completed : t.completed)).toList();
    return Scaffold(appBar: AppBar(title: const Text('Minhas tarefas')),
      body: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 12), child: SegmentedButton<String>(
          segments: const [ButtonSegment(value: 'Todas', label: Text('Todas')), ButtonSegment(value: 'Pendentes', label: Text('Pendentes')), ButtonSegment(value: 'Concluídas', label: Text('Concluídas'))],
          selected: {_filter}, onSelectionChanged: (v) => setState(() => _filter = v.first))),
        Expanded(child: filtered.isEmpty
          ? const EmptyState(message: 'Nada por aqui ainda. Cadastre uma tarefa para organizar seus estudos.', icon: Icons.assignment_outlined)
          : ListView.builder(padding: const EdgeInsets.fromLTRB(16, 0, 16, 100), itemCount: filtered.length,
              itemBuilder: (_, i) => TaskTile(task: filtered[i], onChanged: () { _load(); widget.onTasksChanged(); }))),
      ]));
  }
}

class TaskTile extends StatelessWidget {
  final AcademicTask task; final VoidCallback onChanged;
  const TaskTile({super.key, required this.task, required this.onChanged});
  Color _priorityColor(BuildContext context) => task.priority == 'Alta' ? Colors.red : task.priority == 'Média' ? Colors.orange : Colors.green;
  @override
  Widget build(BuildContext context) {
    final date = DateFormat('dd/MM/yyyy').format(task.dueDate);
    return Card(elevation: 0, margin: const EdgeInsets.only(bottom: 10), child: Padding(padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        Checkbox(value: task.completed, onChanged: (v) async {
          await DatabaseService.instance.updateTask(task.copyWith(completed: v ?? false)); onChanged();
        }),
        Expanded(child: InkWell(onTap: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => TaskFormScreen(task: task))); onChanged();
        }, child: Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(task.title, style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600, decoration: task.completed ? TextDecoration.lineThrough : null)),
          const SizedBox(height: 4), Text('${task.subject} • Entrega: $date', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 7), Row(children: [
            Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(color: _priorityColor(context).withOpacity(.12), borderRadius: BorderRadius.circular(20)),
              child: Text('Prioridade ${task.priority}', style: TextStyle(color: _priorityColor(context), fontSize: 11, fontWeight: FontWeight.w600))),
            if (task.completed) const Padding(padding: EdgeInsets.only(left: 8), child: Text('Concluída', style: TextStyle(color: Colors.green, fontSize: 11))),
          ]),
        ])))),
        PopupMenuButton<String>(onSelected: (value) async {
          if (value == 'edit') { await Navigator.push(context, MaterialPageRoute(builder: (_) => TaskFormScreen(task: task))); onChanged(); }
          if (value == 'delete') {
            final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
              title: const Text('Excluir tarefa?'), content: Text('Deseja excluir “${task.title}”?'),
              actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
                FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Excluir'))]));
            if (ok == true && task.id != null) { await DatabaseService.instance.deleteTask(task.id!); onChanged(); }
          }
        }, itemBuilder: (_) => const [PopupMenuItem(value: 'edit', child: Text('Editar')), PopupMenuItem(value: 'delete', child: Text('Excluir'))]),
      ])));
  }
}

class TaskFormScreen extends StatefulWidget {
  final AcademicTask? task;
  const TaskFormScreen({super.key, this.task});
  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}
class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title, _subject, _description;
  late DateTime _dueDate;
  String _priority = 'Média';
  bool _saving = false;
  @override
  void initState() {
    super.initState(); final t = widget.task;
    _title = TextEditingController(text: t?.title ?? '');
    _subject = TextEditingController(text: t?.subject ?? '');
    _description = TextEditingController(text: t?.description ?? '');
    _dueDate = t?.dueDate ?? DateTime.now().add(const Duration(days: 1));
    _priority = t?.priority ?? 'Média';
  }
  @override
  void dispose() { _title.dispose(); _subject.dispose(); _description.dispose(); super.dispose(); }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(context: context, initialDate: _dueDate,
      firstDate: DateTime(2020), lastDate: DateTime(2100));
    if (picked != null) setState(() => _dueDate = picked);
  }
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final task = AcademicTask(id: widget.task?.id, title: _title.text.trim(), subject: _subject.text.trim(),
      description: _description.text.trim(), dueDate: _dueDate, priority: _priority, completed: widget.task?.completed ?? false);
    if (widget.task == null) { await DatabaseService.instance.insertTask(task); }
    else { await DatabaseService.instance.updateTask(task); }
    if (mounted) Navigator.pop(context);
  }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(widget.task == null ? 'Nova tarefa' : 'Editar tarefa')),
    body: Form(key: _formKey, child: ListView(padding: const EdgeInsets.all(20), children: [
      TextFormField(controller: _title, maxLength: 70, decoration: const InputDecoration(labelText: 'Nome da tarefa *', hintText: 'Ex.: Trabalho de programação', prefixIcon: Icon(Icons.edit_note), border: OutlineInputBorder()),
        validator: (v) => (v == null || v.trim().isEmpty) ? 'Informe o nome da tarefa.' : null),
      const SizedBox(height: 12),
      TextFormField(controller: _subject, maxLength: 50, decoration: const InputDecoration(labelText: 'Matéria / disciplina *', hintText: 'Ex.: Desenvolvimento Mobile', prefixIcon: Icon(Icons.menu_book_outlined), border: OutlineInputBorder()),
        validator: (v) => (v == null || v.trim().isEmpty) ? 'Informe a matéria.' : null),
      const SizedBox(height: 12),
      TextFormField(controller: _description, maxLines: 4, maxLength: 300, decoration: const InputDecoration(labelText: 'Descrição (opcional)', alignLabelWithHint: true, border: OutlineInputBorder())),
      const SizedBox(height: 18),
      Text('Data de entrega', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      OutlinedButton.icon(onPressed: _pickDate, icon: const Icon(Icons.calendar_month), label: Text(DateFormat('dd/MM/yyyy').format(_dueDate))),
      const SizedBox(height: 18),
      DropdownButtonFormField<String>(value: _priority, decoration: const InputDecoration(labelText: 'Prioridade', border: OutlineInputBorder()),
        items: const ['Baixa', 'Média', 'Alta'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
        onChanged: (v) => setState(() => _priority = v ?? 'Média')),
      const SizedBox(height: 26),
      FilledButton.icon(onPressed: _saving ? null : _save, icon: const Icon(Icons.save_outlined),
        label: Padding(padding: const EdgeInsets.all(12), child: Text(_saving ? 'Salvando...' : 'Salvar tarefa'))),
    ])));
  }
}

class ProfileScreen extends StatelessWidget {
  final String userName;
  const ProfileScreen({super.key, required this.userName});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Meu perfil')),
    body: ListView(padding: const EdgeInsets.all(24), children: [
      CircleAvatar(radius: 42, backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        child: Icon(Icons.person, size: 44, color: Theme.of(context).colorScheme.primary)),
      const SizedBox(height: 16), Center(child: Text(userName, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold))),
      const SizedBox(height: 6), const Center(child: Text('Estudante')),
      const SizedBox(height: 28), const Divider(),
      const ListTile(leading: Icon(Icons.school_outlined), title: Text('Agenda Acadêmica'), subtitle: Text('Organizador pessoal de atividades e prazos de estudo')),
      const ListTile(leading: Icon(Icons.storage_outlined), title: Text('Armazenamento'), subtitle: Text('Suas tarefas ficam salvas localmente neste dispositivo.')),
    ]));
}

class SettingsScreen extends StatelessWidget {
  final bool darkMode; final ValueChanged<bool> onThemeChanged; final VoidCallback onLogout;
  const SettingsScreen({super.key, required this.darkMode, required this.onThemeChanged, required this.onLogout});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Configurações')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      Card(elevation: 0, child: SwitchListTile(
        secondary: const Icon(Icons.dark_mode_outlined), title: const Text('Tema escuro'),
        subtitle: const Text('Altera a aparência do aplicativo'), value: darkMode, onChanged: onThemeChanged)),
      const SizedBox(height: 12),
      Card(elevation: 0, child: ListTile(leading: const Icon(Icons.info_outline), title: const Text('Sobre o aplicativo'),
        subtitle: const Text('Agenda Acadêmica • Projeto acadêmico em Flutter'))),
      const SizedBox(height: 12),
      Card(elevation: 0, child: ListTile(leading: const Icon(Icons.logout, color: Colors.red), title: const Text('Sair da conta'),
        onTap: () => showDialog(context: context, builder: (ctx) => AlertDialog(
          title: const Text('Sair do aplicativo?'), content: const Text('Você voltará para a tela de entrada.'),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            FilledButton(onPressed: () { Navigator.pop(ctx); onLogout(); }, child: const Text('Sair'))])))),
    ]));
}

class EmptyState extends StatelessWidget {
  final String message; final IconData icon;
  const EmptyState({super.key, required this.message, required this.icon});
  @override
  Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(28),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 54, color: Theme.of(context).colorScheme.primary.withOpacity(.7)),
      const SizedBox(height: 14), Text(message, textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyLarge),
    ])));
}
