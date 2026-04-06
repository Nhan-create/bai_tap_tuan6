import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/san_pham_provider.dart';
import 'add_edit_screen.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SanPhamProvider>().load();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showStats(BuildContext context) {
    final tongGia = context.read<SanPhamProvider>().tongGiaTri;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Thống kê kho'),
        content: Text(
          'Tổng giá trị: ${tongGia.toStringAsFixed(0)} VNĐ',
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _showThongTin(BuildContext context, String thongTin) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Thông tin sản phẩm'),
        content: Text(thongTin),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý Sản phẩm'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart),
            onPressed: () => _showStats(context),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Tìm kiếm theo tên sản phẩm...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
              onChanged: (value) =>
                  context.read<SanPhamProvider>().timKiem(value),
            ),
          ),
          Expanded(
            child: Consumer<SanPhamProvider>(
              builder: (context, provider, _) {
                final danhSach = provider.danhSach;
                if (danhSach.isEmpty) {
                  return const Center(
                    child: Text('Chưa có sản phẩm nào'),
                  );
                }
                return ListView.builder(
                  itemCount: danhSach.length,
                  itemBuilder: (context, index) {
                    final sp = danhSach[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text(
                            sp.ma.length > 2
                                ? sp.ma.substring(0, 2).toUpperCase()
                                : sp.ma.toUpperCase(),
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        title: Text(
                          sp.ten,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          'Giá: ${sp.gia.toStringAsFixed(0)} VNĐ - Giảm: ${sp.giamGia.toStringAsFixed(0)} VNĐ',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit,
                                  color: Colors.blue),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        AddEditScreen(sanPham: sp),
                                  ),
                                );
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete,
                                  color: Colors.red),
                              onPressed: () async {
                                await context
                                    .read<SanPhamProvider>()
                                    .xoa(sp.ma);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text('Đã xóa sản phẩm')),
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                        onTap: () =>
                            _showThongTin(context, sp.xuatThongTin()),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEditScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}