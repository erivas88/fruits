import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';
import '../models/item.dart';

class ShoppingListPage extends StatefulWidget {
  const ShoppingListPage({super.key});
  @override
  State<ShoppingListPage> createState() => _ShoppingListPageState();
}

class _ShoppingListPageState extends State<ShoppingListPage> {
  List<Item> list = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList('shopping_list') ?? [];
    setState(() {
      list = raw.map((e) => Item.fromJson(jsonDecode(e))).toList();
    });
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = list.map((e) => jsonEncode(e.toJson())).toList();
    await prefs.setStringList('shopping_list', raw);
  }

  void removeAt(int i) async {
    setState(() => list.removeAt(i));
    await save();
  }

  void shareList() {
  final pending = list.where((e) => !e.bought).toList();
  if (pending.isEmpty) return;

  final text = pending.map((e) => "- ${e.name}").join("\n");
  Share.share("🛒 Mi lista del súper (pendiente):\n$text");
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Lista del Súper'),
        actions: [
          IconButton(icon: const Icon(Icons.share), onPressed: shareList),
        ],
      ),
      body: list.isEmpty
          ? const Center(child: Text('Tu lista está vacía'))
          : ListView.builder(
              itemCount: list.length,
              itemBuilder: (context, i) {
                final it = list[i];
                return ListTile(
                leading: Image.network(
                  it.image, width: 40, height: 40, fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(Icons.image),
                ),
                title: Text(
                  it.name,
                  style: TextStyle(
                    decoration: it.bought ? TextDecoration.lineThrough : null,
                    color: it.bought ? Colors.grey : null,
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Checkbox(
                      value: it.bought,
                      onChanged: (v) async {
                        setState(() => it.bought = v ?? false);
                        await save(); // guarda estado
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => removeAt(i),
                    ),
                  ],
                ),
              );

              },
            ),
    );
  }
}
