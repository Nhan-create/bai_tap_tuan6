import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../model/sinhvien.dart';
import '../provider/sinhvien_provider.dart';

class SinhVienScreen extends StatefulWidget {
  const SinhVienScreen({super.key});

  @override
  State<SinhVienScreen> createState() => _SinhVienScreenState();
}

class _SinhVienScreenState extends State<SinhVienScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<SinhVienProvider>().loadAll());
  }

  void _showForm({SinhVien? sv}) {
    final hoTenCtrl = TextEditingController(text: sv?.hoTen ?? '');
    final mssvCtrl = TextEditingController(text: sv?.mssv ?? '');
    final diemCtrl = TextEditingController(text: sv?.diemTB.toString() ?? '');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(sv == null ? 'Thêm sinh viên' : 'Sửa sinh viên',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: hoTenCtrl, decoration: _dec('Họ tên')),
            const SizedBox(height: 12),
            TextField(controller: mssvCtrl, decoration: _dec('MSSV')),
            const SizedBox(height: 12),
            TextField(
              controller: diemCtrl,
              decoration: _dec('Điểm TB'),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              final diem = double.tryParse(diemCtrl.text) ?? 0;
              final newSv = SinhVien(
                id: sv?.id,
                hoTen: hoTenCtrl.text.trim(),
                mssv: mssvCtrl.text.trim(),
                diemTB: diem,
              );
              final provider = context.read<SinhVienProvider>();
              if (sv == null) {
                provider.them(newSv);
              } else {
                provider.sua(newSv);
              }
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFD000),
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Lưu', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  InputDecoration _dec(String label) => InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F0FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFD000),
        elevation: 0,
        title: const Text(
          'QUẢN LÝ SINH VIÊN',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w900,
            fontSize: 18,
            letterSpacing: 1,
          ),
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2),
          child: Container(height: 2, color: Colors.black),
        ),
      ),
      body: Consumer<SinhVienProvider>(
        builder: (_, provider, __) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.danhSach.isEmpty) {
            return const Center(
              child: Text('Chưa có sinh viên nào.\nNhấn + để thêm mới.',
                  textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.danhSach.length,
            itemBuilder: (_, i) {
              final sv = provider.danhSach[i];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.black, width: 1.5),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFFE8D8F8),
                    child: Text(
                      sv.hoTen.isNotEmpty ? sv.hoTen[0].toUpperCase() : '?',
                      style: const TextStyle(color: Color(0xFF6B21A8), fontWeight: FontWeight.bold),
                    ),
                  ),
                  title: Text(sv.hoTen, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('MSSV: ${sv.mssv}  •  ĐTB: ${sv.diemTB.toStringAsFixed(1)}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, size: 20, color: Color(0xFF6B21A8)),
                        onPressed: () => _showForm(sv: sv),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                        onPressed: () => provider.xoa(sv.id!),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(),
        backgroundColor: const Color(0xFFFFD000),
        foregroundColor: Colors.black,
        shape: const CircleBorder(side: BorderSide(color: Colors.black, width: 1.5)),
        child: const Icon(Icons.add),
      ),
    );
  }
}