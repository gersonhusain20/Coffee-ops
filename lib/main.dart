
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'daily_sales.dart';
import 'employee_pin.dart';
const coffeeBrown = Color(0xFF5D4037);
const coffeeCream = Color(0xFFF5EFE6);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://hrmtgpifudtablzzliri.supabase.co',
    anonKey: 'sb_publishable_jjVbTxs-cHOJVUSUxxFTYg_o2fz_6hR',
  );

  runApp(const CoffeeOpsApp());
}

final db = Supabase.instance.client;

class CoffeeOpsApp extends StatelessWidget {
  const CoffeeOpsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Coffee Ops',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: coffeeBrown,
        ),
        scaffoldBackgroundColor: coffeeCream,
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: db.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final user = db.auth.currentUser;

        if (user == null) {
          return const LoginPage();
        }

        return AdminGate(
          key: ValueKey(user.id),
          userId: user.id,
        );
      },
    );
  }
}

class AdminGate extends StatefulWidget {
  final String userId;

  const AdminGate({
    super.key,
    required this.userId,
  });

  @override
  State<AdminGate> createState() => _AdminGateState();
}

class _AdminGateState extends State<AdminGate> {
  late final Future<dynamic> role;

  @override
  void initState() {
    super.initState();
    role = db.from('user_roles')
        .select('role')
        .eq('user_id', widget.userId)
        .maybeSingle();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<dynamic>(
      future: role,
      builder: (context, snapshot) {
        if (snapshot.connectionState !=
            ConnectionState.done) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError ||
            snapshot.data?['role'] != 'Admin') {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Admin access required.',
                  ),
                  FilledButton(
                    onPressed: () async {
                      await db.auth.signOut();
                    },
                    child: const Text('Logout'),
                  ),
                ],
              ),
            ),
          );
        }

        return const MainScreen();
      },
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final password = TextEditingController();

  bool loading = false;
  bool hidden = true;

  Future<void> login() async {
    if (loading) return;

    setState(() => loading = true);

    try {
      await db.auth.signInWithPassword(
        email: email.text.trim(),
        password: password.text,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(30),
            child: Column(
              children: [
                const Icon(
                  Icons.coffee,
                  size: 85,
                  color: coffeeBrown,
                ),
                const SizedBox(height: 15),
                const Text(
                  'COFFEE OPS',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: coffeeBrown,
                  ),
                ),
                const Text(
                  'Coffee Shop Management System',
                ),
                const SizedBox(height: 35),
                TextField(
                  controller: email,
                  keyboardType:
                      TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email Address',
                    prefixIcon: Icon(Icons.email),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: password,
                  obscureText: hidden,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(
                        hidden
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() => hidden = !hidden);
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton(
                    onPressed: loading ? null : login,
                    child: loading
                        ? const CircularProgressIndicator()
                        : const Text('LOGIN'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selected = 0;
  int? employeeCount;

  final titles = [
    'Dashboard',
    'Attendance',
    'Inventory',
    'Sales',
    'Reports',
  ];

  @override
  void initState() {
    super.initState();
    loadCount();
  }

  Future<void> loadCount() async {
    try {
      final rows = await db.from('employees').select('id');
      if (mounted) {
        setState(() => employeeCount = rows.length);
      }
    } catch (_) {
      if (mounted) {
        setState(() => employeeCount = null);
      }
    }
  }

  Future<void> openEmployees() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const EmployeesPage(),
      ),
    );
    if (mounted) await loadCount();
  }

  Widget tile(
    String title,
    String subtitle,
    IconData icon,
    VoidCallback action,
  ) {
    return Card(
      color: Colors.white,
      child: ListTile(
        leading: Icon(icon, color: coffeeBrown),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: action,
      ),
    );
  }

  Widget metric(String title, String value) {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(title),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: coffeeBrown,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget dashboard() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [ 
        const Text(
          'Welcome to Coffee Ops ☕',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: coffeeBrown,
          ),
        ),
        const Text('Administrator Dashboard'),
        const SizedBox(height: 20),
        ElevatedButton.icon(
  icon: const Icon(Icons.lock_person),
  label: const Text('Employee PIN Setup'),
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const EmployeePinPage(),
      ),
    );
  },
),
const SizedBox(height: 15),
        Row(
          children: [
            Expanded(child: metric('Sales', '—')),
            Expanded(child: metric('Expenses', '—')),
          ],
        ),
        Row(
          children: [
            Expanded(child: metric('Net Income', '—')),
            Expanded(
              child: metric(
                'Employees',
                employeeCount?.toString() ?? '—',
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        tile(
          'Employee Management',
          'Add, edit and manage employees',
          Icons.manage_accounts,
          openEmployees,
        ),
        tile(
          'Attendance',
          'Staff attendance records',
          Icons.people,
          () => setState(() => selected = 1),
        ),
        tile(
          'Inventory',
          'Stock, receiving and wastage',
          Icons.inventory_2,
          () => setState(() => selected = 2),
        ),
        tile(
          'Sales',
          'Daily and online sales',
          Icons.point_of_sale,
          () => setState(() => selected = 3),
        ),
        tile(
          'Reports',
          'Monthly and yearly reports',
          Icons.bar_chart,
          () => setState(() => selected = 4),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: coffeeBrown,
        foregroundColor: Colors.white,
        title: Text(titles[selected]),
        actions: [
          IconButton(
            tooltip: 'Employees',
            icon: const Icon(Icons.manage_accounts),
            onPressed: openEmployees,
          ),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await db.auth.signOut();
            },
          ),
        ],
      ),
body: selected == 0
    ? dashboard()
    : selected == 3
        ? const DailySalesPage()
        : Center(
              child: Text(
                '${titles[selected]}\nComing Soon',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 22),
              ),
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected,
        onDestinationSelected: (value) {
          setState(() => selected = value);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.people),
            label: 'Attendance',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2),
            label: 'Inventory',
          ),
          NavigationDestination(
            icon: Icon(Icons.point_of_sale),
            label: 'Sales',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart),
            label: 'Reports',
          ),
        ],
      ),
    );
  }
}

class EmployeesPage extends StatefulWidget {
  const EmployeesPage({super.key});

  @override
  State<EmployeesPage> createState() => _EmployeesPageState();
}

class _EmployeesPageState extends State<EmployeesPage> {
  List<Map<String, dynamic>> employees = [];
  bool loading = true;
  bool saving = false;
  String? error;

  @override
  void initState() {
    super.initState();
    loadEmployees();
  }

  void message(String text) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  Future<void> loadEmployees() async {
    if (!mounted) return;

    setState(() {
      loading = true;
      error = null;
    });

    try {
      final data = await db.from('employees')
          .select()
          .order('name');

      if (mounted) {
        setState(() {
          employees =
              List<Map<String, dynamic>>.from(data);
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => error = e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  Future<void> changeRecord(
    Future<void> Function() action,
    String success,
  ) async {
    if (saving) return;

    setState(() => saving = true);

    try {
      await action();
      message(success);
      await loadEmployees();
    } catch (e) {
      message(e.toString());
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
    }
  }

  Future<void> employeeForm({
    Map<String, dynamic>? employee,
  }) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => EmployeeForm(employee: employee),
    );

    if (result == null || !mounted) return;

    await changeRecord(() async {
      if (employee == null) {
        await db.from('employees').insert(result);
      } else {
        await db.from('employees')
            .update(result)
            .eq('id', employee['id']);
      }
    }, 'Employee saved successfully');
  }

  Future<void> deleteEmployee(
    Map<String, dynamic> employee,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Employee?'),
        content: Text(
          'Permanently delete ${employee['name']}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    await changeRecord(() async {
      await db.from('employees')
          .delete()
          .eq('id', employee['id']);
    }, 'Employee deleted');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: coffeeBrown,
        foregroundColor: Colors.white,
        title: const Text('Employee Management'),
        actions: [
          IconButton(
            onPressed: saving ? null : loadEmployees,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: coffeeBrown,
        foregroundColor: Colors.white,
        onPressed: saving || loading
            ? null
            : () => employeeForm(),
        icon: const Icon(Icons.person_add),
        label: const Text('Add Employee'),
      ),
      body: loading || saving
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(error!),
                  ),
                )
              : employees.isEmpty
                  ? const Center(
                      child: Text('No employees yet.'),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(
                        12, 12, 12, 90,
                      ),
                      itemCount: employees.length,
                      itemBuilder: (context, index) {
                        final e = employees[index];

                        return Card(
                          color: Colors.white,
                          child: Column(
                            children: [
                              ListTile(
                                leading: const CircleAvatar(
                                  child: Icon(Icons.person),
                                ),
                                title: Text('${e['name']}'),
                                subtitle: Text(
                                  '${e['position']}'
                                  ' • ID: ${e['employee_id']}\n'
                                  '${e['branch'] ?? ''}',
                                ),
                                trailing: PopupMenuButton<String>(
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      employeeForm(employee: e);
                                    } else {
                                      deleteEmployee(e);
                                    }
                                  },
                                  itemBuilder: (_) => const [
                                    PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Edit'),
                                    ),
                                    PopupMenuItem(
                                      value: 'delete',
                                      child: Text('Delete'),
                                    ),
                                  ],
                                ),
                              ),
                              SwitchListTile(
                                title: const Text('Active'),
                                value: e['active'] == true,
                                onChanged: (value) async {
                                  await changeRecord(() async {
                                    await db.from('employees')
                                        .update({'active': value})
                                        .eq('id', e['id']);
                                  }, 'Status updated');
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    ),
    );
  }
}

class EmployeeForm extends StatefulWidget {
  final Map<String, dynamic>? employee;

  const EmployeeForm({super.key, this.employee});

  @override
  State<EmployeeForm> createState() => _EmployeeFormState();
}

class _EmployeeFormState extends State<EmployeeForm> {
  late final TextEditingController name;
  late final TextEditingController employeeId;
  late final TextEditingController phone;
  late final TextEditingController branch;
  late String position;

  final formKey = GlobalKey<FormState>();

  final positions = [
    'Staff',
    'Barista',
    'Cashier',
    'Supervisor',
    'Manager',
  ];

  @override
  void initState() {
    super.initState();
    final e = widget.employee;

    name = TextEditingController(text: e?['name'] ?? '');
    employeeId = TextEditingController(
      text: e?['employee_id'] ?? '',
    );
    phone = TextEditingController(text: e?['phone'] ?? '');
    branch = TextEditingController(text: e?['branch'] ?? '');

    position = e?['position'] ?? 'Staff';

    if (!positions.contains(position)) {
      positions.add(position);
    }
  }

  @override
  void dispose() {
    name.dispose();
    employeeId.dispose();
    phone.dispose();
    branch.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.employee == null
            ? 'Add Employee'
            : 'Edit Employee',
      ),
      content: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
 
              TextFormField(
                controller: name,
                decoration: const InputDecoration(
                  labelText: 'Employee Name',
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Required'
                        : null,
              ),
              TextFormField(
                controller: employeeId,
                decoration: const InputDecoration(
                  labelText: 'Employee ID',
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Required'
                        : null,
              ),
              TextFormField(
                controller: phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Contact Number',
                ),
              ),
              TextFormField(
                controller: branch,
                decoration: const InputDecoration(
                  labelText: 'Branch',
                ),
              ),
              DropdownButtonFormField<String>(
                value: position,
                decoration: const InputDecoration(
                  labelText: 'Position',
                ),
                items: positions.map((p) {
                  return DropdownMenuItem(
                    value: p,
                    child: Text(p),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => position = value);
                  }
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!formKey.currentState!.validate()) return;

            Navigator.pop(context, {
              'name': name.text.trim(),
              'employee_id': employeeId.text.trim(),
              'phone': phone.text.trim(),
              'branch': branch.text.trim(),
              'position': position,
            });
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

