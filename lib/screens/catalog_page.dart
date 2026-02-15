import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/items.dart';
import '../models/item.dart';

class CatalogPage extends StatefulWidget {
  const CatalogPage({super.key});
  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  late List<Item> catalog;
  String query = "";

  @override
  void initState() {
    super.initState();
    catalog = items.map((m) => Item.fromMap(m)).toList();
  }

  List<Item> get filtered {
    if (query.isEmpty) return catalog;
    final q = query.toLowerCase();
    return catalog.where((i) => i.name.toLowerCase().contains(q)).toList();
  }

  Future<void> addToList(Item item) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList('shopping_list') ?? [];
    if (raw.any((e) => jsonDecode(e)['name'] == item.name)) return; // evita duplicados
    raw.add(jsonEncode(item.toJson()));
    await prefs.setStringList('shopping_list', raw);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catálogo'),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () => Navigator.pushNamed(context, '/list'),
          )
        ],
      ),
      body: Column(
        children: [
          // 🔍 Buscador
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Buscar fruta o verdura...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => query = v),
            ),
          ),
          // 📋 Lista
          Expanded(
            child: ListView.builder(
              itemCount: filtered.length,
              itemBuilder: (context, i) {
                final it = filtered[i];
                return ListTile(
                  leading: Image.network(
                    it.image, width: 48, height: 48, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(Icons.image),
                  ),
                  title: Text(it.name),
                  subtitle: Text(it.type),
                  trailing: IconButton(
                    icon: const Icon(Icons.add_circle, color: Colors.green),
                    onPressed: () async {
                      await addToList(it);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${it.name} agregado a la lista')));
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
