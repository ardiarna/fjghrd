import 'package:fjghrd/models/karyawan.dart';
import 'package:fjghrd/utils/af_convert.dart';

class JatahCutiTahunan {
  String id;
  String karyawanId;
  String tahun;
  double jumlahCuti;
  double plusTahunLalu;
  double minTahunLalu;
  String bolehMinus;
  Karyawan? karyawan;

  double get totalCuti => jumlahCuti + plusTahunLalu - minTahunLalu;

  JatahCutiTahunan({
    this.id = '',
    this.karyawanId = '',
    this.tahun = '',
    this.jumlahCuti = 0,
    this.plusTahunLalu = 0,
    this.minTahunLalu = 0,
    this.bolehMinus = 'N',
    this.karyawan,
  });

  factory JatahCutiTahunan.fromMap(Map<String, dynamic> data) {
    var obj = JatahCutiTahunan(
      id: AFconvert.keString(data['id']),
      karyawanId: AFconvert.keString(data['karyawan_id'] ?? data['cic_karyawan_id']),
      tahun: AFconvert.keString(data['tahun']),
      jumlahCuti: AFconvert.keDouble(data['jumlah_cuti']),
      plusTahunLalu: AFconvert.keDouble(data['plus_tahun_lalu']),
      minTahunLalu: AFconvert.keDouble(data['min_tahun_lalu']),
      bolehMinus: data['boleh_minus']?.toString() ?? 'N',
    );
if (data['karyawan'] != null) {
      obj.karyawan = Karyawan.fromMap(data['karyawan']);
    } else if (data['cic_karyawan'] != null) {
      obj.karyawan = Karyawan.fromMap(data['cic_karyawan']);
    }
    return obj;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'karyawan_id': karyawanId,
      'tahun': tahun,
      'jumlah_cuti': jumlahCuti,
      'plus_tahun_lalu': plusTahunLalu,
      'min_tahun_lalu': minTahunLalu,
      'boleh_minus': bolehMinus,
    };
  }
}
