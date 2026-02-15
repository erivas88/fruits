import 'package:flutter/material.dart';
import 'screens/catalog_page.dart';
import 'screens/shopping_list_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Super List',
      theme: ThemeData(primarySwatch: Colors.green),
      home: const CatalogPage(),
      routes: {
        '/list': (_) => const ShoppingListPage(),
      },
    );
  }
}
