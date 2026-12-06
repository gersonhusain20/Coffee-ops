
import 'package:flutter/material.dart';

void main() {
  runApp(const CoffeeOpsApp());
}

const coffeeBrown = Color(0xFF5D4037);
const coffeeCream = Color(0xFFF5EFE6);

class CoffeeOpsApp extends StatelessWidget {
  const CoffeeOpsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Coffee Ops',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: coffeeCream,
        colorScheme: ColorScheme.fromSeed(
          seedColor: coffeeBrown,
        ),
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

  final List<String> titles = [
    'Dashboard',
    'Attendance',
    'Inventory',
    'Sales',
    'Reports',
  ];

  void openPage(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardPage(onOpen: openPage),
      const ModulePage(
        title: 'Attendance',
        description: 'Staff attendance and time records',
        icon: Icons.people,
      ),
      const ModulePage(
        title: 'Inventory',
        description: 'Daily stock, receiving, wastage and stock history',
        icon: Icons.inventory_2,
      ),
      const ModulePage(
        title: 'Sales',
        description: 'Foodics and Jahez sales records',
        icon: Icons.point_of_sale,
      ),
      const ModulePage(
        title: 'Reports',
        description: 'Daily, monthly and yearly business reports',
        icon: Icons.bar_chart,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: coffeeBrown,
        foregroundColor: Colors.white,
        title: Text(titles[selectedIndex]),
      ),
      body: IndexedStack(
        index: selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: openPage,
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
  final Function(int) onOpen;

  const DashboardPage({super.key, required this.onOpen});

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
        const SizedBox(height: 8),
        const Text('Your Coffee Shop Operations Dashboard'),
        const SizedBox(height: 20),
        const Row(
          children: [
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
        const Row(
          children: [
            Expanded(
              child: MetricCard(
                title: 'Net Income',
                value: '0.00',
                icon: Icons.trending_up,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: MetricCard(
                title: 'Inventory',
                value: '0',
                icon: Icons.inventory,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        const Text(
          'Operations',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: coffeeBrown,
          ),
        ),
        const SizedBox(height: 10),
        OperationTile(
          title: 'Attendance',
          subtitle: 'Manage staff attendance',
          icon: Icons.people,
          onTap: () => onOpen(1),
        ),
        OperationTile(
          title: 'Inventory',
          subtitle: 'Manage stock and wastage',
          icon: Icons.inventory_2,
          onTap: () => onOpen(2),
        ),
        OperationTile(
          title: 'Sales',
          subtitle: 'Foodics and Jahez sales',
          icon: Icons.point_of_sale,
          onTap: () => onOpen(3),
        ),
        OperationTile(
          title: 'Reports',
          subtitle: 'View business reports',
          icon: Icons.bar_chart,
          onTap: () => onOpen(4),
        ),
      ],
    );
  }
}

class MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const MetricCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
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
              value,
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
              'Module page ready for development.',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
