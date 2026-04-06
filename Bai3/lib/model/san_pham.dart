class SanPham {
  String ma;
  String ten;
  double gia;
  double giamGia;

  SanPham({
    required this.ma,
    required this.ten,
    required this.gia,
    required this.giamGia,
  });

  double tinhThueNhapKhau() => gia * 0.1;

  String xuatThongTin() =>
      'Mã sản phẩm: $ma\n'
      'Tên sản phẩm: $ten\n'
      'Đơn giá: ${gia.toStringAsFixed(0)} VNĐ\n'
      'Giảm giá: ${giamGia.toStringAsFixed(0)} VNĐ\n'
      'Thuế nhập khẩu: ${tinhThueNhapKhau().toStringAsFixed(0)} VNĐ';

  Map<String, dynamic> toMap() => {
        'ma': ma,
        'ten': ten,
        'gia': gia,
        'giamGia': giamGia,
      };

  factory SanPham.fromMap(Map<String, dynamic> map) => SanPham(
        ma: map['ma'] as String,
        ten: map['ten'] as String,
        gia: (map['gia'] as num).toDouble(),
        giamGia: (map['giamGia'] as num).toDouble(),
      );
}