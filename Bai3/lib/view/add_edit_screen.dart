import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../model/san_pham.dart';
import '../provider/san_pham_provider.dart';

class AddEditScreen extends StatefulWidget {
  final SanPham? sanPham;

  const AddEditScreen({super.key, this.sanPham});

  @override
  State<AddEditScreen> createState() => _AddEditScreenState();
}

class _AddEditScreenState extends State<AddEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _maController;
  late final TextEditingController _tenController;
  late final TextEditingController _giaController;
  late final TextEditingController _giamGiaController;

  bool get _isEditing => widget.sanPham != null;

  @override
  void initState() {
    super.initState();
    _maController =
        TextEditingController(text: widget.sanPham?.ma ?? '');
    _tenController =
        TextEditingController(text: widget.sanPham?.ten ?? '');
    _giaController = TextEditingController(
        text: widget.sanPham != null
            ? widget.sanPham!.gia.toStringAsFixed(0)
            : '');
    _giamGiaController = TextEditingController(
        text: widget.sanPham != null
            ? widget.sanPham!.giamGia.toStringAsFixed(0)
            : '');
  }

  @override
  void dispose() {
    _maController.dispose();
    _tenController.dispose();
    _giaController.dispose();
    _giamGiaController.dispose();
    super.dispose();
  }

  Future<void> _luu() async {
    if (!_formKey.currentState!.validate()) return;

    final sanPham = SanPham(
      ma: _maController.text.trim(),
      ten: _tenController.text.trim(),
      gia: double.parse(_giaController.text.trim()),
      giamGia: double.parse(_giamGiaController.text.trim()),
    );

    final provider = context.read<SanPhamProvider>();
    if (_isEditing) {
      await provider.capNhat(sanPham);
    } else {
      await provider.them(sanPham);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              _isEditing ? 'Cập nhật thành công' : 'Thêm sản phẩm thành công'),
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Sửa Sản Phẩm' : 'Thêm Sản Phẩm'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          TextButton(
            onPressed: _luu,
            child: const Text(
              'Lưu',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _maController,
                enabled: !_isEditing,
                decoration: const InputDecoration(
                  labelText: 'Mã sản phẩm',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Vui lòng nhập mã sản phẩm';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _tenController,
                decoration: const InputDecoration(
                  labelText: 'Tên sản phẩm',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Tên sản phẩm không được để trống';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _giaController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Giá (VNĐ)',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Vui lòng nhập giá';
                  }
                  final parsed = double.tryParse(value.trim());
                  if (parsed == null || parsed < 0) {
                    return 'Giá phải là số dương';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _giamGiaController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Giảm giá (VNĐ)',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Vui lòng nhập mức giảm giá';
                  }
                  final parsed = double.tryParse(value.trim());
                  if (parsed == null || parsed < 0) {
                    return 'Giảm giá phải là số không âm';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _luu,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    _isEditing ? 'Cập nhật sản phẩm' : 'Thêm sản phẩm',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}