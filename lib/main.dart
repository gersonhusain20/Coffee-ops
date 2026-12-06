
import 'package:flutter/material.dart';

void main() {
  runApp(const CoffeeOpsApp());
}

const coffeeBrown = Color(0xFF5D4037);
const coffeeCream = Color(0xFFF5EFE6);

class Employee {
  String name;
  String employeeId;
  String phone;
  String branch;
  String position;
  bool active;

  Employee({
    required this.name,
    required this.employeeId,
    required this.phone,
    required this.branch,
    required this.position,
    this.active = true,
  });
}

class CoffeeOpsApp extends StatelessWidget {
  const CoffeeOpsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Coffee Ops',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: coffeeBrown),
        scaffoldBackgroundColor: coffeeCream,
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;

  final List<Employee> employees = [];

  final List<String> titles = [
    'Dashboard',
    'Attendance',
    'Inventory',
    'Sales',
    'Reports',
  ];

  void openEmployees() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EmployeeManagementPage(
          employees: employees,
          onChanged: () => setState(() {}),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardPage(
        employeeCount: employees.length,
        onOpenEmployees: openEmployees,
        onOpenPage: (index) => setState(() => selectedIndex = index),
      ),
      const ModulePage(
        title: 'Attendance',
        description: 'Staff attendance and time records',
        icon: Icons.people,
      ),
      const ModulePage(
        title: 'Inventory',
        description: 'Daily stock, receiving and wastage',
        icon: Icons.inventory_2,
      ),
      const ModulePage(
        title: 'Sales',
        description: 'Foodics and Jahez sales records',
        icon: Icons.point_of_sale,
      ),
      const ModulePage(
        title: 'Reports',
        description: 'Daily, monthly and yearly reports',
        icon: Icons.bar_chart,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: coffeeBrown,
        foregroundColor: Colors.white,
        title: Text(titles[selectedIndex]),
        actions: [
          IconButton(
            tooltip: 'Employee Management',
            icon: const Icon(Icons.manage_accounts),
            onPressed: openEmployees,
          ),
        ],
      ),
      body: IndexedStack(
        index: selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);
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

class DashboardPage extends StatelessWidget {
  final int employeeCount;
  final VoidCallback onOpenEmployees;
  final Function(int) onOpenPage;

  const DashboardPage({
    super.key,
    required this.employeeCount,
    required this.onOpenEmployees,
    required this.onOpenPage,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Welcome to Coffee Ops ☕',
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.bold,
            color: coffeeBrown,
          ),
        ),
        const SizedBox(height: 6),
        const Text('Coffee Shop Operations Dashboard'),
        const SizedBox(height: 20),
        Row(
          children: const [
            Expanded(
              child: MetricCard(
                title: 'Sales',
                value: '0.00',
                icon: Icons.payments,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: MetricCard(
                title: 'Expenses',
                value: '0.00',
                icon: Icons.money_off,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Expanded(
              child: MetricCard(
                title: 'Net Income',
                value: '0.00',
                icon: Icons.trending_up,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: MetricCard(
                title: 'Employees',
                value: '',
                icon: Icons.people,
                customValue: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          '$employeeCount registered employee(s)',
          style: const TextStyle(color: coffeeBrown),
        ),
        const SizedBox(height: 24),
        const Text(
          'Management',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: coffeeBrown,
          ),
        ),
        Card(
          color: Colors.white,
          child: ListTile(
            leading: const Icon(
              Icons.manage_accounts,
              color: coffeeBrown,
              size: 32,
            ),
            title: const Text(
              'Employee Management',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: const Text('Add and edit employees'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: onOpenEmployees,
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Operations',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: coffeeBrown,
          ),
        ),
        OperationTile(
          title: 'Attendance',
          subtitle: 'Manage staff attendance',
          icon: Icons.people,
          onTap: () => onOpenPage(1),
        ),
        OperationTile(
          title: 'Inventory',
          subtitle: 'Manage stock and wastage',
          icon: Icons.inventory_2,
          onTap: () => onOpenPage(2),
        ),
        OperationTile(
          title: 'Sales',
          subtitle: 'Foodics and Jahez sales',
          icon: Icons.point_of_sale,
          onTap: () => onOpenPage(3),
        ),
        OperationTile(
          title: 'Reports',
          subtitle: 'View business reports',
          icon: Icons.bar_chart,
          onTap: () => onOpenPage(4),
        ),
      ],
    );
  }
}

class MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final bool customValue;

  const MetricCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    this.customValue = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: coffeeBrown, size: 28),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 5),
            Text(
              customValue ? 'Manage' : value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: coffeeBrown,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OperationTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const OperationTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      child: ListTile(
        leading: Icon(icon, color: coffeeBrown, size: 30),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}

class EmployeeManagementPage extends StatefulWidget {
  final List<Employee> employees;
  final VoidCallback onChanged;

  const EmployeeManagementPage({
    super.key,
    required this.employees,
    required this.onChanged,
  });

  @override
  State<EmployeeManagementPage> createState() =>
      _EmployeeManagementPageState();
}

class _EmployeeManagementPageState
    extends State<EmployeeManagementPage> {

  Future<void> showEmployeeForm({Employee? employee}) async {
    final nameController =
        TextEditingController(text: employee?.name ?? '');
    final idController =
        TextEditingController(text: employee?.employeeId ?? '');
    final phoneController =
        TextEditingController(text: employee?.phone ?? '');
    final branchController =
        TextEditingController(text: employee?.branch ?? '');

    String position = employee?.position ?? 'Staff';

    final result = await showDialog<Employee>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                employee == null ? 'Add Employee' : 'Edit Employee',
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Employee Name',
                      ),
                    ),
                    TextField(
                      controller: idController,
                      decoration: const InputDecoration(
                        labelText: 'Employee ID',
                      ),
                    ),
                    TextField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Contact Number',
                      ),
                    ),
                    TextField(
                      controller: branchController,
                      decoration: const InputDecoration(
                        labelText: 'Branch',
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: position,
                      decoration: const InputDecoration(
                        labelText: 'Position',
                      ),
                      items: const [
                        'Staff',
                        'Barista',
                        'Cashier',
                        'Supervisor',
                        'Manager',
                      ].map((role) {
                        return DropdownMenuItem(
                          value: role,
                          child: Text(role),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() => position = value);
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    if (nameController.text.trim().isEmpty ||
                        idController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Name and Employee ID are required'),
                        ),
                      );
                      return;
                    }

                    Navigator.pop(
                      dialogContext,
                      Employee(
                        name: nameController.text.trim(),
                        employeeId: idController.text.trim(),
                        phone: phoneController.text.trim(),
                        branch: branchController.text.trim(),
                        position: position,
                        active: employee?.active ?? true,
                      ),
                    );
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();
    idController.dispose();
    phoneController.dispose();
    branchController.dispose();

    if (result != null) {
      setState(() {
        if (employee == null) {
          widget.employees.add(result);
        } else {
          employee.name = result.name;
          employee.employeeId = result.employeeId;
          employee.phone = result.phone;
          employee.branch = result.branch;
          employee.position = result.position;
        }
      });
      widget.onChanged();
    }
  }

  void toggleStatus(Employee employee, bool value) {
    setState(() => employee.active = value);
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Employee Management'),
        backgroundColor: coffeeBrown,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: coffeeBrown,
        foregroundColor: Colors.white,
        onPressed: () => showEmployeeForm(),
        icon: const Icon(Icons.person_add),
        label: const Text('Add Employee'),
      ),
      body: widget.employees.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No employees yet.\nTap Add Employee to get started.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 17),
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.only(
                left: 12,
                right: 12,
                top: 12,
                bottom: 90,
              ),
              itemCount: widget.employees.length,
              itemBuilder: (context, index) {
                final employee = widget.employees[index];

                return Card(
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      children: [
                        ListTile(
                          leading: CircleAvatar(
                            backgroundColor: coffeeCream,
                            child: const Icon(
                              Icons.person,
                              color: coffeeBrown,
                            ),
                          ),
                          title: Text(
                            employee.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            '${employee.position} • ID: ${employee.employeeId}\n'
                            '${employee.branch}',
                          ),
                          isThreeLine: true,
                          trailing: IconButton(
                            icon: const Icon(
                              Icons.edit,
                              color: coffeeBrown,
                            ),
                            onPressed: () =>
                                showEmployeeForm(employee: employee),
                          ),
                        ),
                        SwitchListTile(
                          title: const Text('Active Employee'),
                          value: employee.active,
                          activeColor: coffeeBrown,
                          onChanged: (value) =>
                              toggleStatus(employee, value),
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

class ModulePage extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;

  const ModulePage({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 70, color: coffeeBrown),
            const SizedBox(height: 20),
            Text(
              title,
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: coffeeBrown,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              description,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            const Text(
              'Module ready for development.',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
