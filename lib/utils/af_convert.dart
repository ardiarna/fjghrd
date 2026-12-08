import 'package:fjghrd/utils/af_constant.dart';
import 'package:intl/intl.dart';

abstract class AFconvert {
  static final DateFormat _fmtDate = DateFormat('dd-MM-yyyy');
  static final DateFormat _fmtYMD = DateFormat('yyyy-MM-dd');
  static final DateFormat _fmtYMDTime = DateFormat('yyyy-MM-dd HH:mm');
  static final DateFormat _fmtMD = DateFormat('MM-dd');
  static final DateFormat _fmtYear = DateFormat('yyyy');
  static final NumberFormat _fmtNumber = NumberFormat('#,###');
  static final Map<int, NumberFormat> _fmtDecimalCache = {};
  static final RegExp _apiDecimalRegex = RegExp(r'^-?\d+\.\d{1,2}$');

  static String keString(dynamic nilai) {
    if (nilai is String) {
      return nilai;
    } else if (nilai is List<String>) {
      return nilai.join(',');
    } else if (nilai is bool) {
      return nilai == true ? 'Y' : 'N';
    } else if (nilai != null) {
      return nilai.toString();
    } else {
      return '';
    }
  }

  static int keInt(dynamic nilai) {
    if (nilai is num) {
      return nilai.round();
    } else if (nilai != null && nilai != '') {
      String strVal = nilai.toString().trim();
      if (strVal.isEmpty) return 0;
      // Tangani angka desimal standar dari JSON API (mis. "1500000.00" atau "0.5")
      if (_apiDecimalRegex.hasMatch(strVal)) {
        return double.parse(strVal).round();
      }
      strVal = strVal.replaceAll(',', '').replaceAll('.', '');
      if (int.tryParse(strVal) != null) {
        return int.parse(strVal);
      }
      if (double.tryParse(strVal) != null) {
        return double.parse(strVal).round();
      }
    }
    return 0;
  }

  static double keDouble(dynamic nilai) {
    if (nilai is num) {
      return nilai.toDouble();
    } else if (nilai != null) {
      String strVal = nilai.toString().trim();
      if (double.tryParse(strVal) != null) {
        return double.parse(strVal);
      }
    }
    return 0;
  }

  static bool keBool(dynamic nilai) {
    if (nilai is bool) {
      return nilai;
    }
    if (nilai is num) {
      return nilai != 0;
    }
    if (nilai is String) {
      final v = nilai.trim().toLowerCase();
      return v == 'y' || v == 'true' || v == 't' || v == '1';
    }
    return false;
  }

  static DateTime? keTanggal(dynamic nilai) {
    if (nilai is DateTime) {
      return nilai;
    } else if (nilai != null && nilai != '') {
      String str = nilai.toString().trim();
      DateTime? dt = DateTime.tryParse(str);
      if (dt != null) return dt;
      try {
        return _fmtDate.parse(str);
      } catch (_) {}
      return null;
    } else {
      return null;
    }
  }

  static String matDate(DateTime? nilai) {
    return nilai != null ? _fmtDate.format(nilai) : '';
  }

  static String matYMD(DateTime? nilai) {
    return nilai != null ? _fmtYMD.format(nilai) : '';
  }

  static String matYMDTime(DateTime? nilai) {
    return nilai != null ? _fmtYMDTime.format(nilai) : '';
  }

  static String matMD(DateTime? nilai) {
    return nilai != null ? _fmtMD.format(nilai) : '';
  }

  static String matDMYtoYMD(String nilai) {
    if (nilai.isEmpty) return '';
    List<String> tanggal = nilai.split('-');
    if (tanggal.length != 3) return nilai;
    if (tanggal[0].length == 4) return nilai;
    return '${tanggal[2]}-${tanggal[1]}-${tanggal[0]}';
  }

  static String matMonthYear(DateTime? nilai) {
    return nilai != null ? '${mapBulan[nilai.month]} ${_fmtYear.format(nilai)}' : '';
  }

  static String matNumber(dynamic nilai) {
    return nilai != null ? _fmtNumber.format(nilai) : '0';
  }

  static String matNumberWithDecimal(dynamic nilai, {int decimal = 2}) {
    final mat = _fmtDecimalCache.putIfAbsent(
      decimal,
      () => NumberFormat('#,##0.${'0' * decimal}'),
    );
    return nilai != null ? mat.format(nilai) : '0';
  }

}