import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class EmployeePinPage extends StatefulWidget {
  const EmployeePinPage({super.key});

  @override
  State<EmployeePinPage> createState() =>
      _EmployeePinPageState();
}

class _EmployeePinPageState
    extends State<EmployeePinPage> {
  final db = Supabase.instance.client;
  final employeeId = TextEditingController();
  final pin = TextEditingController();

  String role = 'Staff';
  bool loading = false;

  Future<void> registerPin() async {
    if (loading) return;

    if (employeeId.text.trim().isEmpty ||
        !RegExp(r'^[0-9]{4}$').hasMatch(pin.text)) {
      message('Enter Employee ID and 4-digit PIN');
      return;
    }

    setState(() => loading = true);

    try {
      final response = await db.functions.invoke(
        'employee-pin-login',
        body: {
          'employee_id': employeeId.text.trim(),
          'pin': pin.text,
          'role': role,
        },
      );

      if (response.status >= 200 &&
          response.status < 300 &&
          response.data is Map &&
          response.data['success'] == true) {
        pin.clear();
        message('Employee PIN registered successfully');
      } else {
        message('Registration failed');
      }
    } catch (_) {
      message('Unable to register employee PIN');
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  void message(String text) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  @override
  void dispose() {
    employeeId.dispose();
    pin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5EFE6),
      appBar: AppBar(
        title: const Text('Employee PIN Setup'),
        backgroundColor: const Color(0xFF5D4037),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Icon(
            Icons.lock_person,
            size: 70,
            color: Color(0xFF5D4037),
          ),
          const SizedBox(height: 25),
          TextField(
            controller: employeeId,
            decoration: const InputDecoration(
              labelText: 'Employee ID',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 15),
          DropdownButtonFormField<String>(
            value: role,
            decoration: const InputDecoration(
              labelText: 'Access Role',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(
                value: 'Manager',
                child: Text('Manager'),
              ),
              DropdownMenuItem(
                value: 'Staff',
                child: Text('Staff'),
              ),
            ],
            onChanged: loading
                ? null
                : (value) {
                    setState(() => role = value!);
                  },
          ),
          const SizedBox(height: 15),
          TextField(
            controller: pin,
            obscureText: true,
            maxLength: 4,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Personal PIN',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF5D4037),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.all(16),
            ),
            onPressed: loading ? null : registerPin,
            child: Text(
              loading
                  ? 'Registering...'
                  : 'Register Employee PIN',
            ),
          ),
        ],
      ),
    );
  }
}
