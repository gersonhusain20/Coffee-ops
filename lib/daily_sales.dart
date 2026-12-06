import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DailySalesPage extends StatefulWidget {
  const DailySalesPage({super.key});

  @override
  State<DailySalesPage> createState() => _DailySalesPageState();
}

class _DailySalesPageState extends State<DailySalesPage> {
  final db = Supabase.instance.client;
  final brown = const Color(0xFF5D4037);

  DateTime date = DateTime.now();
  bool deducted = true;
  bool saving = false;

  final fields = <String, TextEditingController>{};

  final products = {
    'qty_250g': '250 Grams',
    'qty_cold_drinks': 'Cold Drinks',
    'qty_filter_box': 'Filter Box',
    'qty_hot_drinks': 'Hot Drinks',
    'qty_sweets': 'Sweets',
    'qty_sandwiches': 'Sandwiches',
    'qty_kg': 'KG',
    'qty_12oz_cup': '12oz Cup',
    'qty_hot_chocolate': 'Hot Chocolate',
    'qty_beans_packages': 'Beans Packages',
    'qty_gift_packages': 'Gift Packages',
  };

  final platforms = {
    'keeta': 'Keeta',
    'nuqttah': 'Nuqttah',
    'the_chefs': 'The Chefs',
  };

  final notes = TextEditingController();

  TextEditingController controller(String key) {
    return fields.putIfAbsent(
      key,
      () => TextEditingController(),
    );
  }

  double amount(String key) {
    return double.tryParse(controller(key).text) ?? 0;
  }

  double get actualTotal =>
      amount('card') + amount('cash') -
      (deducted ? 0 : amount('returns'));

  double get onlineTotal =>
      amount('keeta_amount') +
      amount('nuqttah_amount') +
      amount('the_chefs_amount');

  String get dateText =>
      date.toIso8601String().substring(0, 10);

  Widget section(String title) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 20, bottom: 12),
      padding: const EdgeInsets.all(12),
      color: brown,
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget field(String key, String label,
      {bool integer = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller(key),
        enabled: !saving,
        keyboardType: TextInputType.numberWithOptions(
          decimal: !integer,
        ),
        decoration: InputDecoration(
          labelText: label,
          hintText: '0',
          border: const OutlineInputBorder(),
        ),
        onChanged: (_) => setState(() {}),
      ),
    );
  }

  Widget total(String label, double value) {
    return Card(
      child: ListTile(
        title: Text(label),
        trailing: Text(
          'SAR ${value.toStringAsFixed(2)}',
          style: TextStyle(
            color: brown,
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
      ),
    );
  }

  Future<void> saveSales() async {
    if (saving) return;

    final data = <String, dynamic>{
      'sales_date': dateText,
      'branch': 'Main Branch',
      'return_already_deducted': deducted,
      'notes': notes.text.trim(),
    };

    final moneyKeys = [
      'card',
      'cash',
      'returns',
      'keeta_amount',
      'nuqttah_amount',
      'the_chefs_amount',
    ];

    final quantityKeys = [
      'keeta_orders',
      'nuqttah_orders',
      'the_chefs_orders',
      ...products.keys,
    ];

    for (final key in moneyKeys) {
      final text = controller(key).text.trim();
      final value = double.tryParse(
        text.isEmpty ? '0' : text,
      );

      if (value == null || !value.isFinite || value < 0) {
        notify('Please enter valid sales amounts.');
        return;
      }

      data[key] = value;
    }

    for (final key in quantityKeys) {
      final text = controller(key).text.trim();
      final value = int.tryParse(
        text.isEmpty ? '0' : text,
      );

      if (value == null || value < 0) {
        notify('Please enter valid whole quantities.');
        return;
      }

      data[key] = value;
    }

    setState(() => saving = true);

    try {
      await db.from('daily_sales').insert(data);
      notify('Daily sales saved successfully.');
    } on PostgrestException catch (e) {
      notify(e.code == '23505'
          ? 'A report already exists for this date.'
          : e.message);
    } catch (e) {
      notify(e.toString());
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
    }
  }

  void notify(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    for (final c in fields.values) {
      c.dispose();
    }
    notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'DAILY SALES REPORT',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: brown,
            ),
          ),
          const Text('Main Branch | SAR'),
          const SizedBox(height: 12),
          ListTile(
            leading: const Icon(Icons.calendar_month),
            title: Text(dateText),
            trailing: const Icon(Icons.edit_calendar),
            onTap: saving ? null : () async {
              final selected = await showDatePicker(
                context: context,
                initialDate: date,
                firstDate: DateTime(2020),
                lastDate: DateTime(2100),
              );

              if (selected != null && mounted) {
                setState(() => date = selected);
              }
            },
          ),

          section('ACTUAL SALES'),
          field('card', 'Card'),
          field('cash', 'Cash'),
          field('returns', 'Returns'),

          SwitchListTile(
            title: const Text(
              'Returns already deducted?',
            ),
            value: deducted,
            onChanged: saving ? null : (value) {
              setState(() => deducted = value);
            },
          ),

          total('Actual Total', actualTotal),

          section('ONLINE SALES'),

          for (final app in platforms.entries) ...[
            Text(
              app.value,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: field(
                    '${app.key}_orders',
                    'Orders',
                    integer: true,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: field(
                    '${app.key}_amount',
                    'Amount',
                  ),
                ),
              ],
            ),
          ],

          total('Online Total', onlineTotal),

          Container(
            padding: const EdgeInsets.all(20),
            color: brown,
            child: Column(
              children: [
                const Text(
                  'TOTAL DAILY SALES',
                  style: TextStyle(color: Colors.white),
                ),
                Text(
                  'SAR ${(actualTotal + onlineTotal).toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          section('PRODUCT MIX (QTY)'),

          for (final product in products.entries)
            field(
              product.key,
              product.value,
              integer: true,
            ),

          section('NOTES'),

          TextField(
            controller: notes,
            enabled: !saving,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: 'Additional remarks...',
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 20),

          FilledButton.icon(
            onPressed: saving ? null : saveSales,
            icon: const Icon(Icons.save),
            label: Text(
              saving ? 'Saving...' : 'SAVE DAILY SALES',
            ),
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }
}
