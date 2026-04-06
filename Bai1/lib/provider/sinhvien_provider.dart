import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../model/sinhvien.dart';

class SinhVienProvider extends ChangeNotifier {
  List<SinhVien> _sinhViens = [];
  String _searchQuery = '';

  List<SinhVien> get sinhViens {
    if (_searchQuery.isEmpty) {
      return _sinhViens;
    }
    return _sinhViens
        .where((sv) => sv.name.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> loadSinhViens() async {
    _sinhViens = await DatabaseHelper.instance.getSinhViens();
    notifyListeners();
  }

  Future<void> addSinhVien(SinhVien sv) async {
    await DatabaseHelper.instance.insertSinhVien(sv);
    await loadSinhViens();
  }

  Future<void> deleteSinhVien(int id) async {
    await DatabaseHelper.instance.deleteSinhVien(id);
    await loadSinhViens();
  }

  Future<void> updateSinhVien(SinhVien sv) async {
    await DatabaseHelper.instance.updateSinhVien(sv);
    await loadSinhViens();
  }
}
