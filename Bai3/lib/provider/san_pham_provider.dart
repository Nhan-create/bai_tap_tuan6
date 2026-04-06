import 'package:flutter/material.dart';
import '../model/san_pham.dart';
import '../database/database_helper.dart';

class SanPhamProvider extends ChangeNotifier {
  List<SanPham> _danhSach = [];
  String _tuKhoa = '';

  List<SanPham> get danhSach => _tuKhoa.isEmpty
      ? List.unmodifiable(_danhSach)
      : List.unmodifiable(_danhSach
          .where((sp) =>
              sp.ten.toLowerCase().contains(_tuKhoa.toLowerCase()))
          .toList());

  double get tongGiaTri =>
      _danhSach.fold(0, (sum, sp) => sum + sp.gia);

  Future<void> load() async {
    _danhSach = await DatabaseHelper().query();
    notifyListeners();
  }

  Future<void> them(SanPham sanPham) async {
    await DatabaseHelper().insert(sanPham);
    _danhSach.add(sanPham);
    notifyListeners();
  }

  Future<void> capNhat(SanPham sanPham) async {
    await DatabaseHelper().update(sanPham);
    final index = _danhSach.indexWhere((sp) => sp.ma == sanPham.ma);
    if (index != -1) _danhSach[index] = sanPham;
    notifyListeners();
  }

  Future<void> xoa(String ma) async {
    await DatabaseHelper().delete(ma);
    _danhSach.removeWhere((sp) => sp.ma == ma);
    notifyListeners();
  }

  void timKiem(String tuKhoa) {
    _tuKhoa = tuKhoa;
    notifyListeners();
  }
}