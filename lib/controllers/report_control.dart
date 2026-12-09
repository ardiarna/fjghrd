import 'package:fjghrd/controllers/auth_control.dart';
import 'package:fjghrd/repositories/area_repository.dart';
import 'package:fjghrd/utils/af_combobox.dart';
import 'package:fjghrd/utils/af_constant.dart';
import 'package:fjghrd/utils/af_convert.dart';
import 'package:fjghrd/utils/af_database.dart';
import 'package:fjghrd/utils/af_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ReportControl extends GetxController {

  Map<int, bool> bulanTerpilih = {
    1: false, 2: false, 3: false, 4: false, 5: false, 6: false,
    7: false, 8: false, 9: false, 10: false, 11: false, 12: false,
  };

  final authControl = Get.find<AuthControl>();

  final DateTime _now = DateTime.now();

  List<Opsi> listArea = [];
  List<Opsi> listDivisi = [];
  List<Opsi> listBulan = mapBulan.entries.map((e) => Opsi(value: e.key.toString(), label: e.value)).toList();
  late List<Opsi> listTahun;

  late Opsi filterTahun;
  late Opsi filterTahunAwal;
  late Opsi filterTahunAkhir;
  bool includeExKaryawanJoint = false;
  late Opsi filterBulan;
  Opsi filterArea = Opsi(value: '', label: '');
  String filterJenis = '';

  Future<void> loadDivisis() async {
    var hasil = await AFdatabase.send(url: 'divisi');
    if (hasil.success) {
      listDivisi = hasil.daftar.map<Opsi>((e) => Opsi(value: e['id'].toString(), label: e['nama'].toString())).toList();
      update();
    }
  }

  Future<void> loadAreas() async {
    AreaRepository repo = AreaRepository();
    var hasil = await repo.findAll();
    if(hasil.success) {
      listArea.clear();
      for (var data in hasil.daftar) {
        listArea.add(
          Opsi(value: AFconvert.keString(data['id']), label: data['nama'], data: data),
        );
      }
      if(listArea.isNotEmpty) {
        filterArea = listArea[0];
      }
      update(['filter_12', 'filter_13', 'filter_15']);
    }
  }

  Future<void> _downloadJadwalReport(String url, String successLabel, String errPrefix) async {
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: url);
    Get.back();
    if (hasil.success) {
      AFwidget.formWarning(
        label: '$successLabel (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: '$errPrefix [${hasil.message}]');
    }
  }

  Future<void> downloadJadwalCutiPdf() => _downloadJadwalReport(
    'cuti/excel/pdf-jadwal-cuti/${filterTahun.value}',
    'Laporan PDF Jadwal Cuti telah berhasil dibuat. Silakan periksa directory Download anda',
    'Gagal membuat PDF.',
  );

  Future<void> downloadJadwalCuti() => _downloadJadwalReport(
    'cuti/excel/jadwal/${filterTahun.value}',
    'Laporan Jadwal Cuti telah berhasil dibuat. Silakan periksa directory Download anda',
    'Gagal membuat excel.',
  );

  Future<void> downloadJadwalCutiEnPdf() => _downloadJadwalReport(
    'cuti/excel/pdf-jadwal-cuti-divisi/EN/${filterTahun.value}',
    'Laporan PDF Jadwal Cuti ENGINEERING DEPT telah berhasil dibuat. Silakan periksa directory Download anda',
    'Gagal membuat PDF.',
  );

  Future<void> downloadJadwalCutiEn() => _downloadJadwalReport(
    'cuti/excel/jadwal-divisi/EN/${filterTahun.value}',
    'Laporan Jadwal Cuti ENGINEERING DEPT telah berhasil dibuat. Silakan periksa directory Download anda',
    'Gagal membuat excel.',
  );

  Future<void> downloadCutiTanpaPotonganPdf() async {
    Get.back();
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'cuti/excel/pdf-tanpa-potongan/${filterTahunAwal.value}/${filterTahunAkhir.value}');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'Laporan PDF Cuti Tanpa Potongan telah berhasil dibuat. Silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat PDF. [${hasil.message}]');
    }
  }

  Future<void> downloadCutiTanpaPotongan() async {
    Get.back();
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'cuti/excel/tanpa-potongan/${filterTahunAwal.value}/${filterTahunAkhir.value}');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'Laporan Cuti Tanpa Potongan telah berhasil dibuat. Silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat excel. [${hasil.message}]');
    }
  }

  Future<void> downloadUnpaidLeavePdf() async {
    Get.back();
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'cuti/excel/pdf-unpaid/${filterTahunAwal.value}/${filterTahunAkhir.value}');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'Laporan PDF Cuti Unpaid Leave & Ganti Hari Libur telah berhasil dibuat. Silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat PDF. [${hasil.message}]');
    }
  }

  Future<void> downloadUnpaidLeave() async {
    Get.back();
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'cuti/excel/unpaid/${filterTahunAwal.value}/${filterTahunAkhir.value}');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'Laporan Cuti Unpaid Leave & Ganti Hari Libur telah berhasil dibuat. Silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat excel. [${hasil.message}]');
    }
  }

  Future<void> downloadListCutiPdf() async {
    Get.back();
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'cuti/excel/pdf-list/${filterTahunAwal.value}/${filterTahunAkhir.value}');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'Laporan PDF List Cuti telah berhasil dibuat. Silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat PDF. [${hasil.message}]');
    }
  }

  Future<void> downloadListCuti() async {
    Get.back();
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'cuti/excel/list/${filterTahunAwal.value}/${filterTahunAkhir.value}');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'Laporan List Cuti telah berhasil dibuat. Silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat excel. [${hasil.message}]');
    }
  }

  Future<void> dowloadListpayrollPdf() async {
    List<int> selected = bulanTerpilih.entries
        .where((entry) => entry.value)
        .map((entry) => entry.key)
        .toList();
    if(selected.isEmpty) {
        AFwidget.formWarning(label: 'Silakan pilih minimal 1 bulan');
        return;
    }
    var bulans = selected.join('-');
    Get.back();
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'excel/pdf-list-payroll/${filterTahun.value}/$bulans');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'laporan pdf list payroll telah berhasil dibuat. silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat pdf. [${hasil.message}]');
    }
  }

  Future<void> dowloadListpayroll() async {
    List<int> selected = bulanTerpilih.entries
        .where((entry) => entry.value)
        .map((entry) => entry.key)
        .toList();
    if(selected.isEmpty) {
        AFwidget.formWarning(label: 'Silakan pilih minimal 1 bulan');
        return;
    }
    var bulans = selected.join('-');
    Get.back();
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'excel/list-payroll/${filterTahun.value}/$bulans');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'laporan excel list payroll telah berhasil dibuat. silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat excel. [${hasil.message}]');
    }
  }
  Future<void> dowloadListSalaryBasic() async {
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'excel/list-salary?type=basic');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'laporan excel list salary telah berhasil dibuat. silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat excel. [${hasil.message}]');
    }
  }

  Future<void> dowloadListSalaryPdfBasic() async {
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'excel/pdf-list-salary?type=basic');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'laporan pdf list salary telah berhasil dibuat. silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat pdf. [${hasil.message}]');
    }
  }


  Future<void> dowloadListSalary() async {
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'excel/list-salary');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'laporan excel list salary & tunjangan telah berhasil dibuat. silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat excel. [${hasil.message}]');
    }
  }

  Future<void> dowloadListSalaryPdf() async {
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'excel/pdf-list-salary');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'laporan pdf list salary & tunjangan telah berhasil dibuat. silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat pdf. [${hasil.message}]');
    }
  }


  Future<void> dowloadDataKaryawanPerJoint() async {
    Get.back();
    AFwidget.loading();
    String incEx = includeExKaryawanJoint ? '1' : '0';
    var hasil = await AFdatabase.download(url: 'excel/data-karyawan-per-joint/${filterTahunAwal.value}/${filterTahunAkhir.value}/$incEx');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'laporan excel Data Karyawan Per Joint telah berhasil dibuat. silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat excel. [${hasil.message}]');
    }
  }

  Future<void> dowloadDataKaryawanPerJointPdf() async {
    Get.back();
    AFwidget.loading();
    String incEx = includeExKaryawanJoint ? '1' : '0';
    var hasil = await AFdatabase.download(url: 'excel/pdf-data-karyawan-per-joint/${filterTahunAwal.value}/${filterTahunAkhir.value}/$incEx');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'Laporan PDF Data Karyawan Per Joint telah berhasil dibuat. Silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat pdf. [${hasil.message}]');
    }
  }

  Future<void> dowloadDataProfessionalService() async {
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'excel/data-divisi/PS');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'laporan excel Data PROFESSIONAL SERVICE telah berhasil dibuat. silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat excel. [${hasil.message}]');
    }
  }

  Future<void> dowloadDataProfessionalServicePdf() async {
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'excel/pdf-data-divisi/PS');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'Laporan PDF Data PROFESSIONAL SERVICE telah berhasil dibuat. Silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat pdf. [${hasil.message}]');
    }
  }

  Future<void> dowloadAlamatProfessionalService() async {
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'excel/alamat-divisi/PS');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'laporan excel Alamat PROFESSIONAL SERVICE telah berhasil dibuat. silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat excel. [${hasil.message}]');
    }
  }

  Future<void> dowloadAlamatDivisi(String id, String nama) async {
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'excel/alamat-divisi/$id');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'laporan excel Alamat $nama telah berhasil dibuat. silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat excel. [${hasil.message}]');
    }
  }

  Future<void> dowloadAlamatProfessionalServicePdf() async {
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'excel/pdf-alamat-divisi/PS');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'Laporan PDF Alamat PROFESSIONAL SERVICE telah berhasil dibuat. Silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat pdf. [${hasil.message}]');
    }
  }

  Future<void> dowloadAlamatDivisiPdf(String id, String nama) async {
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'excel/pdf-alamat-divisi/$id');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'Laporan PDF Alamat $nama telah berhasil dibuat. Silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat pdf. [${hasil.message}]');
    }
  }

  Future<void> dowloadNikTlpKaryawan() async {
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'excel/nik-tlp-karyawan');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'laporan excel NIK & TLP Karyawan telah berhasil dibuat. silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat excel. [${hasil.message}]');
    }
  }

  Future<void> dowloadNikTlpKaryawanPdf() async {
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'excel/pdf-nik-tlp-karyawan');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'laporan PDF NIK & TLP Karyawan telah berhasil dibuat. silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat pdf. [${hasil.message}]');
    }
  }

  Future<void> dowloadDataDivisi(String id, String nama) async {
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'excel/data-divisi/$id');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'laporan excel Data $nama telah berhasil dibuat. silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat excel. [${hasil.message}]');
    }
  }

  Future<void> dowloadDataDivisiPdf(String id, String nama) async {
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'excel/pdf-data-divisi/$id');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'Laporan PDF Data $nama telah berhasil dibuat. Silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat pdf. [${hasil.message}]');
    }
  }

    Future<void> dowloadDataPendidikanKaryawan() async {
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'excel/data-pendidikan-karyawan');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'laporan excel Data PENDIDIKAN Karyawan telah berhasil dibuat. silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat excel. [${hasil.message}]');
    }
  }

  Future<void> dowloadDataPendidikanKaryawanPdf() async {
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'excel/pdf-data-pendidikan-karyawan');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'Laporan PDF Data PENDIDIKAN Karyawan telah berhasil dibuat. Silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat pdf. [${hasil.message}]');
    }
  }

  Future<void> dowloadDataPelatihanKaryawan() async {
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'excel/data-pelatihan-karyawan');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'Laporan excel Data Pelatihan Karyawan telah berhasil dibuat. Silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat excel. [${hasil.message}]');
    }
  }

  Future<void> dowloadDataPelatihanKaryawanPdf() async {
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'excel/pdf-data-pelatihan-karyawan');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'Laporan PDF Data Pelatihan Karyawan telah berhasil dibuat. Silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat pdf. [${hasil.message}]');
    }
  }

  Future<void> dowloadDataJabatanKaryawan() async {
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'excel/data-jabatan-karyawan');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'laporan excel Data Jabatan Karyawan telah berhasil dibuat. silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat excel. [${hasil.message}]');
    }
  }

  Future<void> dowloadDataJabatanKaryawanPdf() async {
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'excel/pdf-data-jabatan-karyawan');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'Laporan PDF Data Jabatan Karyawan telah berhasil dibuat. Silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat pdf. [${hasil.message}]');
    }
  }

  Future<void> dowloadDataStatusKaryawan() async {    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'excel/data-status-karyawan');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'laporan excel Data Status Karyawan telah berhasil dibuat. silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat excel. [${hasil.message}]');
    }
  }

  Future<void> dowloadDataStatusKaryawanPdf() async {
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'excel/pdf-data-status-karyawan');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'Laporan PDF Data Status Karyawan telah berhasil dibuat. Silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat pdf. [${hasil.message}]');
    }
  }

  Future<void> dowloadListDataKaryawan() async {    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'excel/list-karyawan');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'laporan excel list data karyawan telah berhasil dibuat. silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat excel. [${hasil.message}]');
    }
  }

  Future<void> dowloadListDataKaryawanPdf() async {
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'excel/pdf-list-karyawan');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'Laporan PDF Data General Karyawan telah berhasil dibuat. Silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat pdf. [${hasil.message}]');
    }
  }

  Future<void> dowloadDataKontakKeluarga() async {
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'excel/data-kontak-keluarga');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'Laporan excel Data Kontak Keluarga telah berhasil dibuat. Silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat excel. [${hasil.message}]');
    }
  }

  Future<void> dowloadDataKontakKeluargaPdf() async {
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'excel/pdf-data-kontak-keluarga');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'Laporan PDF Data Kontak Keluarga telah berhasil dibuat. Silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat pdf. [${hasil.message}]');
    }
  }

  Future<void> dowloadListExKaryawan() async {
    Get.back();
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'excel/list-ex-karyawan/${filterTahunAwal.value}/${filterTahunAkhir.value}');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'laporan excel list ex karyawan telah berhasil dibuat. silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat excel. [${hasil.message}]');
    }
  }

  Future<void> dowloadListExKaryawanPdf() async {
    Get.back();
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'excel/pdf-list-ex-karyawan/${filterTahunAwal.value}/${filterTahunAkhir.value}');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'Laporan PDF list ex karyawan telah berhasil dibuat. Silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat pdf. [${hasil.message}]');
    }
  }

  Future<void> dowloadListPHKPdf() async {
    Get.back();
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'excel/pdf-list-phk/${filterTahunAwal.value}/${filterTahunAkhir.value}');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'Laporan pdf list phk telah berhasil dibuat. silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    }
  }

  Future<void> dowloadListPHK() async {
    Get.back();
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'excel/list-phk/${filterTahunAwal.value}/${filterTahunAkhir.value}');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'laporan excel list phk telah berhasil dibuat. silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat excel. [${hasil.message}]');
    }
  }

  Future<void> dowloadRekapPayrollPdf() async {
    AFwidget.loading();
    var hasil = await AFdatabase.downloadReport(
      report: 'pdf-rekap-gaji',
      params: {'tahun': filterTahun.value},
      fallbackUrl: 'excel/pdf-rekap-gaji/${filterTahun.value}',
    );
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'Laporan PDF rekap gaji telah berhasil dibuat. silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat PDF. [${hasil.message}]');
    }
  }

  Future<void> dowloadRekapPayroll() async {
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'excel/rekap-gaji/${filterTahun.value}');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'laporan excel rekap gaji telah berhasil dibuat. silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat excel. [${hasil.message}]');
    }
  }

  Future<void> dowloadRekapMedicalPdf() async {
    AFwidget.loading();
    var hasil = await AFdatabase.downloadReport(
      report: 'pdf-rekap-medical',
      params: {'tahun': filterTahun.value},
      fallbackUrl: 'excel/pdf-rekap-medical/${filterTahun.value}',
    );
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'Laporan PDF rekap medical telah berhasil dibuat. silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat PDF. [${hasil.message}]');
    }
  }

  Future<void> dowloadRekapMedical() async {
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'excel/rekap-medical/${filterTahun.value}');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'laporan excel rekap medikal telah berhasil dibuat. silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat excel. [${hasil.message}]');
    }
  }

  Future<void> dowloadRekapOvertimePdf() async {
    AFwidget.loading();
    var hasil = await AFdatabase.downloadReport(
      report: 'pdf-rekap-overtime',
      params: {'tahun': filterTahun.value},
      fallbackUrl: 'excel/pdf-rekap-overtime/${filterTahun.value}',
    );
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'Laporan PDF rekap overtime telah berhasil dibuat. silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat PDF. [${hasil.message}]');
    }
  }

  Future<void> dowloadRekapOvertime() async {
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'excel/rekap-overtime/${filterTahun.value}');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'laporan excel rekap overtime telah berhasil dibuat. silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat excel. [${hasil.message}]');
    }
  }

  Future<void> dowloadRekapPayrollPerKaryawanPdf() async {
    if(filterJenis == '') {
      AFwidget.formWarning(label: 'Silakan pilih divisi terlebih dahulu');
      return;
    }
    if(filterArea.value == '') {
      AFwidget.formWarning(label: 'Silakan pilih area terlebih dahulu');
      return;
    }
    Get.back();
    AFwidget.loading();
    var hasil = await AFdatabase.downloadReport(
      report: 'pdf-rekap-payroll-perkaryawan',
      params: {'jenis': filterJenis, 'tahun': filterTahun.value, 'area': filterArea.value},
      fallbackUrl: 'excel/pdf-rekap-payroll-perkaryawan/$filterJenis/${filterTahun.value}/${filterArea.value}',
    );
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'Laporan PDF Rekap Payroll Per Karyawan telah berhasil dibuat. Silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat PDF. [${hasil.message}]');
    }
  }

  Future<void> dowloadRekapPayrollPerKaryawan() async {
    if(filterJenis == '') {
      AFwidget.formWarning(label: 'Silakan pilih divisi terlebih dahulu');
      return;
    }
    if(filterArea.value == '') {
      AFwidget.formWarning(label: 'Silakan pilih area terlebih dahulu');
      return;
    }
    Get.back();
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'excel/rekap-payroll-perkaryawan/$filterJenis/${filterTahun.value}/${filterArea.value}');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'laporan excel rekap payroll per karyawan telah berhasil dibuat. silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat excel. [${hasil.message}]');
    }
  }

  Future<void> downloadSlipGaji() async {
    if(filterBulan.value == '') {
      AFwidget.formWarning(label: 'Silakan pilih bulan terlebih dahulu');
      return;
    }
    if(filterJenis == '') {
      AFwidget.formWarning(label: 'Silakan pilih divisi terlebih dahulu');
      return;
    }
    if(filterArea.value == '') {
      AFwidget.formWarning(label: 'Silakan pilih area terlebih dahulu');
      return;
    }
    Get.back();
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'excel/slip-gaji/${filterTahun.value}/${filterBulan.value}/$filterJenis/${filterArea.value}');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'excel slip gaji telah berhasil dibuat. silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat excel. [${hasil.message}]');
    }
  }

  Future<void> downloadSlipGajiPdf() async {
    if(filterBulan.value == '') {
      AFwidget.formWarning(label: 'Silakan pilih bulan terlebih dahulu');
      return;
    }
    if(filterJenis == '') {
      AFwidget.formWarning(label: 'Silakan pilih divisi terlebih dahulu');
      return;
    }
    if(filterArea.value == '') {
      AFwidget.formWarning(label: 'Silakan pilih area terlebih dahulu');
      return;
    }
    Get.back();
    AFwidget.loading();
    var hasil = await AFdatabase.downloadReport(
      report: 'pdf-slip-gaji',
      params: {'tahun': filterTahun.value, 'bulan': filterBulan.value, 'jenis': filterJenis, 'area': filterArea.value},
      fallbackUrl: 'excel/pdf-slip-gaji/${filterTahun.value}/${filterBulan.value}/$filterJenis/${filterArea.value}',
    );
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'pdf slip gaji telah berhasil dibuat. silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat pdf. [${hasil.message}]');
    }
  }

  Future<void> dowloadRekapPPh21Pdf() async {
    if(filterJenis == '') {
      AFwidget.formWarning(label: 'Silakan pilih divisi terlebih dahulu');
      return;
    }
    if(filterArea.value == '') {
      AFwidget.formWarning(label: 'Silakan pilih area terlebih dahulu');
      return;
    }
    Get.back();
    AFwidget.loading();
    var hasil = await AFdatabase.downloadReport(
      report: 'pdf-rekap-pph21',
      params: {'jenis': filterJenis, 'tahun': filterTahun.value, 'area': filterArea.value},
      fallbackUrl: 'excel/pdf-rekap-pph21/$filterJenis/${filterTahun.value}/${filterArea.value}',
    );
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'Laporan PDF Rekap PPh 21 telah berhasil dibuat. Silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat pdf. [${hasil.message}]');
    }
  }

  Future<void> dowloadRekapPPh21() async {
    if(filterJenis == '') {
      AFwidget.formWarning(label: 'Silakan pilih divisi terlebih dahulu');
      return;
    }
    if(filterArea.value == '') {
      AFwidget.formWarning(label: 'Silakan pilih area terlebih dahulu');
      return;
    }
    Get.back();
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'excel/rekap-pph21/$filterJenis/${filterTahun.value}/${filterArea.value}');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'laporan excel rekap pph 21 telah berhasil dibuat. silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat excel. [${hasil.message}]');
    }
  }

  Future<Opsi?> pilihTahun({String value = ''}) async {
    var a = await AFcombobox.bottomSheet(
      listOpsi: listTahun,
      valueSelected: value,
      judul: 'Pilih Tahun',
    );
    return a;
  }

  Future<Opsi?> pilihBulan({String value = ''}) async {
    var a = await AFcombobox.bottomSheet(
      listOpsi: listBulan,
      valueSelected: value,
      judul: 'Pilih Bulan',
      withCari: false,
    );
    return a;
  }

  Future<Opsi?> pilihArea({String value = '', bool withSemua = false}) async {
    List<Opsi> list = [...listArea];
    if(withSemua) {
      list.add(Opsi(value: 'all', label: 'SEMUA'));
    }
    var a = await AFcombobox.bottomSheet(
      listOpsi: list,
      valueSelected: value,
      judul: 'Pilih Area',
    );
    return a;
  }

  @override
  void onInit() {
    loadAreas();
    loadDivisis();
    filterTahun = Opsi(value: '${_now.year}', label: '${_now.year}');
    filterTahunAwal = Opsi(value: '${_now.year - 4}', label: '${_now.year - 4}');
    filterTahunAkhir = Opsi(value: '${_now.year}', label: '${_now.year}');
    filterBulan = Opsi(value: '${_now.month}', label: mapBulan[_now.month]!);
    listTahun = getListTahun();
    super.onInit();
  }

  @override
  void onClose() {
    listArea.clear();
    listDivisi.clear();
    bulanTerpilih.clear();
    super.onClose();
  }

}