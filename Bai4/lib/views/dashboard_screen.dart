import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/chitieu_provider.dart';
import '../models/chi_tieu.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi Tiêu Cá Nhân'),
        centerTitle: true,
      ),
      body: Consumer<ChiTieuProvider>(
        builder: (context, provider, child) {
          return Column(
            children: [
              _TongChiTieuCard(tong: provider.tongChiTieu),
              Expanded(
                child: provider.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : provider.danhSach.isEmpty
                        ? const _EmptyState()
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            itemCount: provider.danhSach.length,
                            itemBuilder: (context, index) {
                              final item = provider.danhSach[index];
                              return _ChiTieuItem(item: item);
                            },
                          ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          builder: (_) => const AddExpenseSheet(),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _TongChiTieuCard extends StatelessWidget {
  final double tong;

  const _TongChiTieuCard({required this.tong});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16.0),
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(16.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tổng chi tiêu',
            style: TextStyle(
              color: colorScheme.onPrimaryContainer,
              fontSize: 14.0,
            ),
          ),
          const SizedBox(height: 8.0),
          Text(
            '${_formatCurrency(tong)} đ',
            style: TextStyle(
              color: colorScheme.onPrimaryContainer,
              fontSize: 28.0,
              fontWeight: FontWeight.bold,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.receipt_long,
            size: 80.0,
            color: Colors.grey.withValues(alpha: 0.4),
          ),
          const SizedBox(height: 16.0),
          Text(
            'Chưa có dữ liệu',
            style: TextStyle(
              color: Colors.grey.withValues(alpha: 0.6),
              fontSize: 16.0,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChiTieuItem extends StatelessWidget {
  final ChiTieu item;

  const _ChiTieuItem({required this.item});

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key('${item.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16.0),
        color: Colors.red,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Xác nhận xóa'),
            content: const Text('Bạn có chắc muốn xóa chi tiêu này không?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Hủy'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Xóa', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        ) ??
            false;
      },
      onDismissed: (_) {
        final id = item.id;
        if (id != null) {
          context.read<ChiTieuProvider>().deleteChiTieu(id);
        }
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16.0,
            vertical: 8.0,
          ),
          title: Text(
            item.noiDung,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: item.ghiChu.isNotEmpty ? Text(item.ghiChu) : null,
          trailing: Text(
            '${_formatCurrency(item.soTien)} đ',
            style: const TextStyle(
              fontFeatures: [FontFeature.tabularFigures()],
              fontWeight: FontWeight.bold,
              fontSize: 15.0,
            ),
          ),
        ),
      ),
    );
  }
}

String _formatCurrency(double amount) {
  final parts = amount.toStringAsFixed(0).split('');
  final result = <String>[];
  for (int i = 0; i < parts.length; i++) {
    if (i > 0 && (parts.length - i) % 3 == 0) {
      result.add(',');
    }
    result.add(parts[i]);
  }
  return result.join();
}

class AddExpenseSheet extends StatefulWidget {
  const AddExpenseSheet({super.key});

  @override
  State<AddExpenseSheet> createState() => _AddExpenseSheetState();
}

class _AddExpenseSheetState extends State<AddExpenseSheet> {
  final _formKey = GlobalKey<FormState>();
  final _noiDungController = TextEditingController();
  final _soTienController = TextEditingController();
  final _ghiChuController = TextEditingController();

  @override
  void dispose() {
    _noiDungController.dispose();
    _soTienController.dispose();
    _ghiChuController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final chiTieu = ChiTieu(
        noiDung: _noiDungController.text.trim(),
        soTien: double.parse(_soTienController.text),
        ghiChu: _ghiChuController.text.trim(),
      );
      context.read<ChiTieuProvider>().addChiTieu(chiTieu);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16.0,
        right: 16.0,
        top: 24.0,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24.0,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Thêm chi tiêu',
              style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16.0),
            TextFormField(
              controller: _noiDungController,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Nội dung',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Vui lòng nhập nội dung';
                }
                return null;
              },
            ),
            const SizedBox(height: 16.0),
            TextFormField(
              controller: _soTienController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              ],
              decoration: const InputDecoration(
                labelText: 'Số tiền',
                border: OutlineInputBorder(),
                suffixText: 'đ',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Vui lòng nhập số tiền';
                }
                final amount = double.tryParse(value);
                if (amount == null || amount <= 0) {
                  return 'Số tiền phải lớn hơn 0';
                }
                return null;
              },
            ),
            const SizedBox(height: 16.0),
            TextFormField(
              controller: _ghiChuController,
              decoration: const InputDecoration(
                labelText: 'Ghi chú (tuỳ chọn)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24.0),
            FilledButton(
              onPressed: _submit,
              child: const Text('Lưu'),
            ),
          ],
        ),
      ),
    );
  }
}