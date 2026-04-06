import 'package:flutter/foundation.dart';
import '../models/chi_tieu.dart';
import '../database/db_helper.dart';

class ChiTieuProvider extends ChangeNotifier {
  List<ChiTieu> _danhSach = [];
  bool _isLoading = false;

  List<ChiTieu> get danhSach => _danhSach;
  bool get isLoading => _isLoading;

  double get tongChiTieu =>
      _danhSach.fold(0.0, (sum, item) => sum + item.soTien);

  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();
    _danhSach = await DatabaseHelper.instance.getAll();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addChiTieu(ChiTieu chiTieu) async {
    await DatabaseHelper.instance.insert(chiTieu);
    await loadData();
  }

  Future<void> deleteChiTieu(int id) async {
    await DatabaseHelper.instance.delete(id);
    _danhSach.removeWhere((item) => item.id == id);
    notifyListeners();
  }
}