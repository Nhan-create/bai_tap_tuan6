import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'provider/san_pham_provider.dart';
import 'view/product_list_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => SanPhamProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quản lý Sản phẩm',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const ProductListScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}