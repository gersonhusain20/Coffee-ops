import 'package:flutter/material.dart';

void main() {
  runApp(const CoffeeOpsApp());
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
        scaffoldBackgroundColor: const Color(0xFFF7F1E9),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6F4E37),
        ),
      ),
      home: const DashboardScreen(),
    );
  }
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF493329),
        foregroundColor: Colors.white,
        title: const Text(
          'COFFEE OPS',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.all(12),
            child: Icon(Icons.notifications_outlined),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Welcome Back!',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: Color(0xFF493329),
              ),
            ),
            const Text(
              'Coffee Shop Management Dashboard',
              style: TextStyle(color: Colors.brown),
            ),
            const SizedBox(height: 24),
            const Text(
              'OVERVIEW',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 12),
            const Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                MetricCard(
                  title: 'Sales',
                  amount: 'SAR 0.00',
                  icon: Icons.point_of_sale,
                ),
                MetricCard(
                  title: 'Expenses',
                  amount: 'SAR 0.00',
                  icon: Icons.money_off,
                ),
                MetricCard(
                  title: 'Net Income',
                  amount: 'SAR 0.00',
                  icon: Icons.account_balance_wallet,
                ),
                MetricCard(
                  title: 'Inventory',
                  amount: '0 Items',
                  icon: Icons.inventory_2,
                ),
              ],
            ),
            const SizedBox(height: 28),
            const Text(
              'OPERATIONS',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 12),
            const OperationTile(
              title: 'Attendance',
              subtitle: 'Staff time-in and time-out',
              icon: Icons.calendar_month,
            ),
            const OperationTile(
              title: 'Inventory',
              subtitle: 'Daily stock and wastage',
              icon: Icons.inventory,
            ),
            const OperationTile(
              title: 'Sales',
              subtitle: 'Foodics and Jahez sales',
              icon: Icons.shopping_bag,
            ),
            const OperationTile(
              title: 'Reports',
              subtitle: 'Daily and monthly reports',
              icon: Icons.bar_chart,
            ),
          ],
        ),
      ),
    );
  }
}

class MetricCard extends StatelessWidget {
  final String title;
  final String amount;
  final IconData icon;

  const MetricCard({
    super.key,
    required this.title,
    required this.amount,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 155,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.brown.withValues(alpha: 0.08),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF795548), size: 28),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(color: Colors.brown)),
          const SizedBox(height: 5),
          Text(
            amount,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
        ],
      ),
    );
  }
}

class OperationTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const OperationTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFEDE0D3),
          child: Icon(icon, color: const Color(0xFF493329)),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }
}

