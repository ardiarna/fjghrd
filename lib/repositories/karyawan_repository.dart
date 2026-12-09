import 'package:fjghrd/utils/af_convert.dart';
import 'package:fjghrd/utils/af_database.dart';
import 'package:fjghrd/utils/hasil.dart';

class KaryawanRepository {

  Future<Hasil> findAll({String isStaf = '', String area = '', String statusKerja = ''}) async {
    return await AFdatabase.send(
      url: 'karyawan?aktif=Y&staf=$isStaf&area=$area&status_kerja=$statusKerja&sort_by=tanggal_masuk&sort_order=asc',
    );
  }

  /// Memuat daftar karyawan per halaman (opt-in `per_page`) lalu menggabungkannya.
  /// Payload per request kecil & stabil walau karyawan ribuan. Jika backend lama
  /// belum mengirim `meta.last_page`, hasil halaman pertama dipakai apa adanya.
  Future<Hasil> findAllChunked({
    String isStaf = '',
    String area = '',
    String statusKerja = '',
    int perPage = 200,
  }) async {
    final base =
        'karyawan?aktif=Y&staf=$isStaf&area=$area&status_kerja=$statusKerja&sort_by=tanggal_masuk&sort_order=asc&per_page=$perPage';
    final first = await AFdatabase.send(url: '$base&page=1');
    if (!first.success) return first;

    final lastPage = AFconvert.keInt(first.meta['last_page']);
    if (lastPage <= 1) return first;

    final rest = await Future.wait([
      for (var p = 2; p <= lastPage; p++) AFdatabase.send(url: '$base&page=$p'),
    ]);
    for (final r in rest) {
      if (!r.success) return r; // jangan tampilkan data parsial yang menyesatkan
      first.daftar.addAll(r.daftar);
    }
    return first;
  }

  Future<Hasil> masterDataBootstrap() async {
    return await AFdatabase.send(url: 'master-data/bootstrap');
  }

  Future<Hasil> demografi() async {
    return await AFdatabase.send(url: 'karyawan/demografi');
  }

  Future<Hasil> ulangTahun({int? bulan}) async {
    String url = 'karyawan/ulang-tahun';
    if (bulan != null) {
      url += '?bulan=$bulan';
    }
    return await AFdatabase.send(url: url);
  }

  Future<Hasil> create(Map<String, String> body) async {
    return await AFdatabase.send(
      url: 'karyawan',
      methodeRequest: MethodeRequest.post,
      body: body,
    );
  }

  Future<Hasil> update(String id, Map<String, String> body) async {
    return await AFdatabase.send(
      url: 'karyawan/$id',
      methodeRequest: MethodeRequest.put,
      body: body,
    );
  }

  Future<Hasil> delete(String id) async {
    return await AFdatabase.send(
      url: 'karyawan/$id',
      methodeRequest: MethodeRequest.delete,
    );
  }

  Future<Hasil> keluargaFindAll(String id) async {
    return await AFdatabase.send(
      url: 'karyawan/$id/keluarga?sort_by=tanggal_lahir&sort_order=asc',
    );
  }

  Future<Hasil> keluargaCreate(String id, Map<String, String> body) async {
    return await AFdatabase.send(
      url: 'karyawan/$id/keluarga',
      methodeRequest: MethodeRequest.post,
      body: body,
    );
  }

  Future<Hasil> keluargaUpdate(String id, Map<String, String> body) async {
    return await AFdatabase.send(
      url: 'karyawan/$id/keluarga/${body['id']}',
      methodeRequest: MethodeRequest.put,
      body: body,
    );
  }

  Future<Hasil> keluargaDelete(String id, String keluargaId) async {
    return await AFdatabase.send(
      url: 'karyawan/$id/keluarga/$keluargaId',
      methodeRequest: MethodeRequest.delete,
    );
  }

  Future<Hasil> kontakKeluargaFindAll(String id) async {
    return await AFdatabase.send(
      url: 'karyawan/$id/kontak-keluarga',
    );
  }

  Future<Hasil> kontakKeluargaCreate(String id, Map<String, String> body) async {
    return await AFdatabase.send(
      url: 'karyawan/$id/kontak-keluarga',
      methodeRequest: MethodeRequest.post,
      body: body,
    );
  }

  Future<Hasil> kontakKeluargaUpdate(String id, Map<String, String> body) async {
    return await AFdatabase.send(
      url: 'karyawan/$id/kontak-keluarga/${body['id']}',
      methodeRequest: MethodeRequest.put,
      body: body,
    );
  }

  Future<Hasil> kontakKeluargaDelete(String id, String kontakId) async {
    return await AFdatabase.send(
      url: 'karyawan/$id/kontak-keluarga/$kontakId',
      methodeRequest: MethodeRequest.delete,
    );
  }

  Future<Hasil> perjanjianKerjaFindAll(String id) async {
    return await AFdatabase.send(
      url: 'karyawan/$id/perjanjian-kerja',
    );
  }

  Future<Hasil> perjanjianKerjaCreate(String id, Map<String, String> body) async {
    return await AFdatabase.send(
      url: 'karyawan/$id/perjanjian-kerja',
      methodeRequest: MethodeRequest.post,
      body: body,
    );
  }

  Future<Hasil> perjanjianKerjaUpdate(String id, Map<String, String> body) async {
    return await AFdatabase.send(
      url: 'karyawan/$id/perjanjian-kerja/${body['id']}',
      methodeRequest: MethodeRequest.put,
      body: body,
    );
  }

  Future<Hasil> perjanjianKerjaDelete(String id, String perjanjianKerjaId) async {
    return await AFdatabase.send(
      url: 'karyawan/$id/perjanjian-kerja/$perjanjianKerjaId',
      methodeRequest: MethodeRequest.delete,
    );
  }


  Future<Hasil> trainingKaryawanFindAll(String id) async {
    return await AFdatabase.send(
      url: 'training-karyawan?karyawan_id=$id',
    );
  }

  Future<Hasil> trainingKaryawanCreate(Map<String, dynamic> body) async {
    return await AFdatabase.send(
      url: 'training-karyawan',
      methodeRequest: MethodeRequest.post,
      body: body,
    );
  }

  Future<Hasil> trainingKaryawanUpdate(Map<String, dynamic> body) async {
    return await AFdatabase.send(
      url: 'training-karyawan/${body['id']}',
      methodeRequest: MethodeRequest.put,
      body: body,
    );
  }

  Future<Hasil> trainingKaryawanDelete(String trainingKaryawanId) async {
    return await AFdatabase.send(
      url: 'training-karyawan/$trainingKaryawanId',
      methodeRequest: MethodeRequest.delete,
    );
  }

  Future<Hasil> mantanFindAll({String isStaf = ''}) async {
    return await AFdatabase.send(
      url: 'karyawan?aktif=N&staf=$isStaf&sort_by=tanggal_keluar&sort_order=desc',
    );
  }

  Future<Hasil> calonFindAll({String isStaf = '', String area = ''}) async {
    return await AFdatabase.send(
      url: 'karyawan?aktif=P&staf=$isStaf&area=$area&sort_by=tanggal_masuk&sort_order=asc',
    );
  }

  Future<Hasil> phkFindAll(String id) async {
    return await AFdatabase.send(
      url: 'karyawan/$id/phk?sort_by=tanggal_akhir&sort_order=asc',
    );
  }

  Future<Hasil> phkCreate(String id, Map<String, String> body) async {
    return await AFdatabase.send(
      url: 'karyawan/$id/phk',
      methodeRequest: MethodeRequest.post,
      body: body,
    );
  }

  Future<Hasil> phkUpdate(String id, Map<String, String> body) async {
    return await AFdatabase.send(
      url: 'karyawan/$id/phk/${body['id']}',
      methodeRequest: MethodeRequest.put,
      body: body,
    );
  }

  Future<Hasil> phkDelete(String id, String phkId) async {
    return await AFdatabase.send(
      url: 'karyawan/$id/phk/$phkId',
      methodeRequest: MethodeRequest.delete,
    );
  }

  Future<Hasil> phkHapus(String id, String phkId) async {
    return await AFdatabase.send(
      url: 'karyawan/$id/phk/$phkId?destroy=1',
      methodeRequest: MethodeRequest.delete,
    );
  }

  Future<Hasil> timelineMasakerja(String id) async {
    return await AFdatabase.send(
      url: 'karyawan/$id/timeline-masakerja',
    );
  }

  Future<Hasil> medicalRekap(String id, String tahun) async {
    return await AFdatabase.send(
      url: 'karyawan/$id/medical-rekap/$tahun',
    );
  }

  Future<Hasil> overtimeRekap(String id, String tahun) async {
    return await AFdatabase.send(
      url: 'karyawan/$id/overtime-rekap/$tahun',
    );
  }

  Future<Hasil> payrollFindAll({
    required String id,
    required String tahun,
  }) async {
    return await AFdatabase.send(
      url: 'karyawan/$id/payroll?tahun=$tahun&pph21=Y',
    );
  }

  Future<Hasil> excelPayroll({
    required String id,
    required String tahun,
    bool cantumkanBenefit = false,
  }) async {
    final q = cantumkanBenefit ? '?benefit=Y' : '';
    return await AFdatabase.download(url: 'excel/payroll/$id/$tahun$q');
  }

  Future<Hasil> excelListCuti({
    required String id,
    required String tahun,
  }) async {
    return await AFdatabase.download(url: 'excel/list-cuti-karyawan/$id/$tahun');
  }

  Future<Hasil> pdfListCuti({
    required String id,
    required String tahun,
  }) async {
    return await AFdatabase.download(url: 'excel/pdf-list-cuti-karyawan/$id/$tahun');
  }

  Future<Hasil> excelPayrollPeriode({
    required String id,
    required String tahunAwal,
    required String bulanAwal,
    required String tahunAkhir,
    required String bulanAkhir,
    bool cantumkanBenefit = false,
  }) async {
    final q = cantumkanBenefit ? '?benefit=Y' : '';
    return await AFdatabase.download(url: 'excel/payroll-periode/$id/$tahunAwal/$bulanAwal/$tahunAkhir/$bulanAkhir$q');
  }

  Future<Hasil> pdfPayroll({
    required String id,
    required String tahun,
    bool cantumkanBenefit = false,
  }) async {
    final q = cantumkanBenefit ? '?benefit=Y' : '';
    return await AFdatabase.download(url: 'excel/pdf-payroll/$id/$tahun$q');
  }

  Future<Hasil> pdfPayrollPeriode({
    required String id,
    required String tahunAwal,
    required String bulanAwal,
    required String tahunAkhir,
    required String bulanAkhir,
    bool cantumkanBenefit = false,
  }) async {
    final q = cantumkanBenefit ? '?benefit=Y' : '';
    return await AFdatabase.download(url: 'excel/pdf-payroll-periode/$id/$tahunAwal/$bulanAwal/$tahunAkhir/$bulanAkhir$q');
  }
  
      Future<Hasil> pdfBiodataKaryawan({
    required String id,
  }) async {
    return await AFdatabase.download(url: 'excel/pdf-biodata-karyawan/$id');
  }

  Future<Hasil> excelBiodataKaryawan({
    required String id,
  }) async {
    return await AFdatabase.download(url: 'excel/biodata-karyawan/$id');
  }

  Future<Hasil> excelSlipPhk({
    required String id,
    String? phkId,
  }) async {
    String url = 'excel/slip-phk/$id';
    if (phkId != null && phkId.isNotEmpty) {
      url += '?phk_id=$phkId';
    }
    return await AFdatabase.download(url: url);
  }

  Future<Hasil> pdfSlipPhk({
    required String id,
    String? phkId,
  }) async {
    String url = 'excel/pdf-slip-phk/$id';
    if (phkId != null && phkId.isNotEmpty) {
      url += '?phk_id=$phkId';
    }
    return await AFdatabase.download(url: url);
  }

  Future<Hasil> excelSlipGaji({
    required String id,
    required String tahun,
    required String bulans,
  }) async {
    return await AFdatabase.download(url: 'excel/slip-karyawan/$id/$tahun/$bulans');
  }

  Future<Hasil> pdfSlipGaji({
    required String id,
    required String tahun,
    required String bulans,
  }) async {
    return await AFdatabase.download(url: 'excel/pdf-slip-karyawan/$id/$tahun/$bulans');
  }

  Future<Hasil> rekapAreaKelamin() async {
    return await AFdatabase.send(
      url: 'karyawan/rekap/area-kelamin',
    );
  }

  Future<Hasil> payrollPhkFind(String id) async {
    return await AFdatabase.send(
      url: 'karyawan/$id/payroll-phk',
    );
  }

  Future<Hasil> payrollPhkUpdateOrCreate(
      String id, Map<String, String> body) async {
    return await AFdatabase.send(
      url: 'karyawan/$id/payroll-phk',
      methodeRequest: MethodeRequest.post,
      body: body,
    );
  }

  Future<Hasil> payrollPhkDelete(String id) async {
    return await AFdatabase.send(
      url: 'payroll_phk/$id',
      methodeRequest: MethodeRequest.delete,
    );
  }
}
