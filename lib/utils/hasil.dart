class Hasil {
  bool success;
  String message;
  Map<String, dynamic> data = {};
  List<dynamic> daftar = [];
  Map<String, dynamic> meta = {};

  Hasil({
    this.success = false,
    this.message = "",
  });

}