class SinhVien {
  int? id;
  String hoTen;
  String mssv;
  double diemTB;

  SinhVien({this.id, required this.hoTen, required this.mssv, required this.diemTB});

  Map<String, dynamic> toMap() => {
        'id': id,
        'hoTen': hoTen,
        'mssv': mssv,
        'diemTB': diemTB,
      };

  factory SinhVien.fromMap(Map<String, dynamic> map) => SinhVien(
        id: map['id'],
        hoTen: map['hoTen'],
        mssv: map['mssv'],
        diemTB: map['diemTB'],
      );
}