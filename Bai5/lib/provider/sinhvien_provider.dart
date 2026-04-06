import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../model/sinhvien.dart';

class SinhVienProvider extends ChangeNotifier {
  List<SinhVien> _danhSach = [];
  bool _isLoading = false;

  List<SinhVien> get danhSach => _danhSach;
  bool get isLoading => _isLoading;

  Future<void> loadAll() async {
    _isLoading = true;
    notifyListeners();
    try {
      _danhSach = await DatabaseHelper().getAllSinhVien();
    } catch (_) {}
    _isLoading = false;
    notifyListeners();
  }

  Future<void> them(SinhVien sv) async {
    try {
      await DatabaseHelper().insertSinhVien(sv);
      await loadAll();
    } catch (_) {}
  }

  Future<void> sua(SinhVien sv) async {
    try {
      await DatabaseHelper().updateSinhVien(sv);
      await loadAll();
    } catch (_) {}
  }

  Future<void> xoa(int id) async {
    try {
      await DatabaseHelper().deleteSinhVien(id);
      await loadAll();
    } catch (_) {}
  }
}