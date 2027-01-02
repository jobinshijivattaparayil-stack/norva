import 'package:flutter/material.dart';

const mealBg = Color(0xFF0B1320), mealCard = Color(0xFF141F33),
    mealLine = Color(0xFF26334A), mealGreen = Color(0xFF3DD598),
    mealMuted = Color(0xFF97A3B8), mealWhite = Color(0xFFEDF1F8);
const mealTitle = TextStyle(
    color: mealWhite, fontSize: 22, fontWeight: FontWeight.w800);
const _muted = TextStyle(color: mealMuted);

typedef Food = Map<String, dynamic>;

String _n(dynamic v) =>
    ((v as num?) ?? 0).toStringAsFixed(1).replaceAll('.0', '');

class MealPage extends StatefulWidget {
  const MealPage(this.title,
      {super.key, required this.items, required this.saved,
      required this.onAdd, required this.onRemove});
  final String title;
  final List<Food> Function() items;
  final List<Food> saved;
  final Future<void> Function(Food?) onAdd;
  final void Function(Food) onRemove;
  @override
  State<MealPage> createState() => _MealPageState();
}

class _MealPageState extends State<MealPage> {
  String query = '';

  Future<void> add([Food? food]) async {
    await widget.onAdd(food);
    if (mounted) setState(() {});
  }

  Widget row(String name, String detail, {VoidCallback? onTap, Widget? trailing}) =>
      Column(children: [
        const Divider(color: mealLine, height: 1),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(name, style: const TextStyle(color: mealWhite)),
          subtitle: Text(detail, style: _muted),
          onTap: onTap,
          trailing: trailing,
        ),
      ]);

  @override
  Widget build(BuildContext context) {
    final added = widget.items();
    final recent = widget.saved.reversed
        .where((f) => '${f['name']}'.toLowerCase().contains(query.toLowerCase()))
        .take(20);
    return Scaffold(
      backgroundColor: mealBg,
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: mealCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: mealGreen),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(widget.title, style: mealTitle)),
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close')),
              ]),
              const Text('Search foods', style: _muted),
              const SizedBox(height: 8),
              TextField(
                onChanged: (v) => setState(() => query = v),
                style: const TextStyle(color: mealWhite),
                decoration: const InputDecoration(
                  hintText: 'Rice, egg, paneer...',
                  filled: true,
                  fillColor: mealBg,
                  border: OutlineInputBorder(),
                ),
              ),
              if (added.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text('Added to this meal', style: _muted),
                for (final m in added)
                  row('${m['name']}',
                      '${_n(m['calories'])} kcal, ${_n(m['protein'])} g protein',
                      trailing: IconButton(
                        tooltip: 'Remove',
                        icon: const Icon(Icons.delete_outline, color: mealMuted),
                        onPressed: () => setState(() => widget.onRemove(m)),
                      )),
              ],
              const SizedBox(height: 16),
              const Text('Recently eaten', style: _muted),
              for (final f in recent)
                row('${f['name']}',
                    '${f['unit'] == 'piece' ? '1 piece' : '100 ${f['unit'] ?? 'g'}'}, '
                    '${_n(f['calories'])} kcal, ${_n(f['protein'])} g protein',
                    onTap: () => add(f)),
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(
                    backgroundColor: mealGreen, foregroundColor: mealBg),
                onPressed: add,
                child: const Text('Add a new food'),
              ),
              const SizedBox(height: 8),
              const Text('Foods you add are saved on this device.', style: _muted),
            ]),
          ),
        ]),
      ),
    );
  }
}
