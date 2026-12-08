import 'package:fjghrd/utils/af_constant.dart';
import 'package:fjghrd/utils/af_database.dart';
import 'package:fjghrd/models/cuti.dart';
import 'package:fjghrd/models/karyawan.dart';
import 'package:fjghrd/models/jatah_cuti_tahunan.dart';
import 'package:fjghrd/repositories/cic_cuti_repository.dart';
import 'package:fjghrd/utils/af_convert.dart';
import 'package:fjghrd/utils/af_widget.dart';
import 'package:fjghrd/controllers/cic_cuti_masal_control.dart' as cuti_masal;
import 'package:fjghrd/utils/af_combobox.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fjghrd/utils/validation_exception.dart';
import 'package:fjghrd/controllers/auth_control.dart';

class CicCutiControl extends GetxController {
  final authControl = Get.find<AuthControl>();
  cuti_masal.CicCutiMasalControl get _cicCutiMasalControl => Get.find<cuti_masal.CicCutiMasalControl>();
  final CicCutiRepository repo = CicCutiRepository();
  RxList<Cuti> listCuti = <Cuti>[].obs;
  RxBool isLoading = false.obs;
  bool cutiMasalPotongJatah = true;

  RxList<JatahCutiTahunan> listJatah = <JatahCutiTahunan>[].obs;
  RxBool isLoadingJatah = false.obs;
  Opsi? selectedKaryawanJatah;
  Opsi? selectedTahunFormJatah;

  late TextEditingController txtJatahId, txtJatahJumlahCuti, txtPlusTahunLalu, txtMinTahunLalu;
  bool cekJatahBolehMinus = false;
  double get totalCutiJatah => AFconvert.keDouble(txtJatahJumlahCuti.text) + AFconvert.keDouble(txtPlusTahunLalu.text) - AFconvert.keDouble(txtMinTahunLalu.text);


  String formType = 'CUTI';
  String currentId = '';

  Opsi filterTahunAwal = Opsi(value: DateTime.now().year.toString(), label: DateTime.now().year.toString());
  Opsi filterTahunAkhir = Opsi(value: DateTime.now().year.toString(), label: DateTime.now().year.toString());

  Future<void> downloadJadwalCutiPdf() async {
    Get.back();
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'cic/cuti/excel/pdf-jadwal-cuti/${filterTahun.value}');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(label: 'Laporan PDF Jadwal Cuti CIC berhasil didownload (${hasil.message})', warna: Colors.green, ikon: Icons.info);
    } else {
      AFwidget.formWarning(label: 'Gagal membuat PDF. [${hasil.message}]');
    }
  }

  Future<void> downloadJadwalCuti() async {
    Get.back();
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'cic/cuti/excel/jadwal/${filterTahun.value}');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(label: 'Laporan Excel Jadwal Cuti CIC berhasil didownload (${hasil.message})', warna: Colors.green, ikon: Icons.info);
    } else {
      AFwidget.formWarning(label: 'Gagal membuat excel. [${hasil.message}]');
    }
  }

  Future<void> downloadListCutiPdf() async {
    Get.back();
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'cic/cuti/excel/pdf-list/${filterTahunAwal.value}/${filterTahunAkhir.value}');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(label: 'Laporan PDF List Cuti CIC berhasil didownload (${hasil.message})', warna: Colors.green, ikon: Icons.info);
    } else {
      AFwidget.formWarning(label: 'Gagal membuat PDF. [${hasil.message}]');
    }
  }

  Future<void> downloadListCuti() async {
    Get.back();
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'cic/cuti/excel/list/${filterTahunAwal.value}/${filterTahunAkhir.value}');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(label: 'Laporan Excel List Cuti CIC berhasil didownload (${hasil.message})', warna: Colors.green, ikon: Icons.info);
    } else {
      AFwidget.formWarning(label: 'Gagal membuat excel. [${hasil.message}]');
    }
  }

  Future<void> downloadCutiTanpaPotonganPdf() async {
    Get.back();
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'cic/cuti/excel/pdf-tanpa-potongan/${filterTahunAwal.value}/${filterTahunAkhir.value}');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(label: 'Laporan PDF Cuti Tanpa Potongan CIC berhasil didownload (${hasil.message})', warna: Colors.green, ikon: Icons.info);
    } else {
      AFwidget.formWarning(label: 'Gagal membuat PDF. [${hasil.message}]');
    }
  }

  Future<void> downloadCutiTanpaPotongan() async {
    Get.back();
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'cic/cuti/excel/tanpa-potongan/${filterTahunAwal.value}/${filterTahunAkhir.value}');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(label: 'Laporan Excel Cuti Tanpa Potongan CIC berhasil didownload (${hasil.message})', warna: Colors.green, ikon: Icons.info);
    } else {
      AFwidget.formWarning(label: 'Gagal membuat excel. [${hasil.message}]');
    }
  }

  Future<void> downloadUnpaidLeavePdf() async {
    Get.back();
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'cic/cuti/excel/pdf-unpaid/${filterTahunAwal.value}/${filterTahunAkhir.value}');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(label: 'Laporan PDF Cuti Unpaid Leave CIC berhasil didownload (${hasil.message})', warna: Colors.green, ikon: Icons.info);
    } else {
      AFwidget.formWarning(label: 'Gagal membuat PDF. [${hasil.message}]');
    }
  }

  Future<void> downloadUnpaidLeave() async {
    Get.back();
    AFwidget.loading();
    var hasil = await AFdatabase.download(url: 'cic/cuti/excel/unpaid/${filterTahunAwal.value}/${filterTahunAkhir.value}');
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(label: 'Laporan Excel Cuti Unpaid Leave CIC berhasil didownload (${hasil.message})', warna: Colors.green, ikon: Icons.info);
    } else {
      AFwidget.formWarning(label: 'Gagal membuat excel. [${hasil.message}]');
    }
  }

  Opsi filterTahun = Opsi(value: DateTime.now().year.toString(), label: DateTime.now().year.toString());

  
  List<Opsi> listKaryawan = [];
  Karyawan? selectedKaryawan;

    TextEditingController txtTanggalKembali = TextEditingController();
    List<DateTime> tglKembaliMulti = [];

  String idDetailTahunan = '';
  String idDetailKhusus = '';
  String idDetailUnpaid = '';
  String idDetailGantiLibur = '';
  
  bool cekTahunan = false;
  bool cekIjinSetengah = false;
  bool cekIjinFull = false;
  bool hasJatah = false;
  double totalHakCuti = 0;
  double sudahDiambil = 0;
  double cutiMasal = 0;
  double belumDiambil = 0;
  TextEditingController txtAkanDiambil = TextEditingController();
  double sisaHakCuti = 0;
  List<DateTime> tglTahunan = [];
  TextEditingController txtKetTahunan = TextEditingController();

  double get akanDiambilTahunan => formType == 'IJIN'
      ? ((cekIjinSetengah ? 0.5 : 0.0) + (cekIjinFull ? AFconvert.keInt(txtAkanDiambil.text).toDouble() : 0.0))
      : AFconvert.keDouble(txtAkanDiambil.text);

  int get expectedTglTahunanCount => akanDiambilTahunan.ceil();

  String formatHari(double val) {
    final rounded = double.parse(val.toStringAsFixed(2));
    return rounded == rounded.truncateToDouble() ? rounded.toInt().toString() : rounded.toString();
  }

  void syncIjinDatesAndSisa() {
    int mx = expectedTglTahunanCount;
    while (tglTahunan.length > mx) {
      tglTahunan.removeLast();
    }
    hitungSisa();
  }

  // Khusus
  bool cekKhusus = false;
  Opsi? jenisKhusus;
  List<Opsi> listJenisKhusus = [];
  TextEditingController txtLamaKhusus = TextEditingController();
  List<DateTime> tglKhusus = [];
  TextEditingController txtKetKhusus = TextEditingController();
  TextEditingController txtTglAwalKhusus = TextEditingController();
  TextEditingController txtTglAkhirKhusus = TextEditingController();
  String satuanKhusus = 'hari';

  // Unpaid
  bool cekUnpaid = false;
  Opsi? jenisUnpaid;
  List<Opsi> listJenisUnpaid = [
    Opsi(value: 'SEBELUM_TIMBUL', label: 'Hak Cuti Sebelum Timbul (Potong Upah)'),
    Opsi(value: 'SUDAH_HABIS', label: 'Hak Cuti Sudah Habis (Potong Upah)'),
  ];
  List<DateTime> tglUnpaid = [];
  TextEditingController txtLamaUnpaid = TextEditingController();
  TextEditingController txtKetUnpaid = TextEditingController();

  // Ganti Hari Libur
  bool cekGantiLibur = false;
  List<DateTime> tglGantiLibur = [];
  TextEditingController txtLamaGantiLibur = TextEditingController();
  TextEditingController txtKetGantiLibur = TextEditingController();
  bool cekMasal = false;
  String idDetailMasal = '';
  TextEditingController txtLamaMasal = TextEditingController();
  TextEditingController txtKetMasal = TextEditingController();
  List<DateTime> tglMasal = [];


  final List<Worker> _workers = [];

  @override
  void onInit() {
    _workers.add(ever(authControl.cicKaryawanUpdateTrigger, (_) => loadKaryawan()));
    _workers.add(ever(authControl.cicMasterDataUpdateTrigger, (_) => loadJenisKhusus()));
    super.onInit();
    txtJatahId = TextEditingController();
    txtJatahJumlahCuti = TextEditingController();
    txtPlusTahunLalu = TextEditingController();
    txtMinTahunLalu = TextEditingController();
    txtJatahJumlahCuti.addListener(() => update(['form_cuti', 'total_jatah']));
    txtPlusTahunLalu.addListener(() => update(['form_cuti', 'total_jatah']));
    txtMinTahunLalu.addListener(() => update(['form_cuti', 'total_jatah']));
    txtLamaMasal.addListener(() { hitungSisa(); update(['form_cuti']); });
    loadCutis();
    loadKaryawan();
    loadJenisKhusus();
    loadPengaturanCutiMasal();
  }

  Future<void> loadPengaturanCutiMasal() async {
    try {
      var hasil = await AFdatabase.send(url: 'pengaturan/CIC_CUTI_MASAL_POTONG_JATAH');
      if (hasil.success) {
        final val = (hasil.data['nilai']?.toString() ?? 'Y').toUpperCase();
        cutiMasalPotongJatah = val == 'Y' || val == 'TRUE' || val == '1';
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<void> simpanPengaturanCutiMasal(bool potongJatah) async {
    AFwidget.loading();
    try {
      var hasil = await AFdatabase.send(
        url: 'pengaturan',
        methodeRequest: MethodeRequest.post,
        body: {
          'kode': 'CIC_CUTI_MASAL_POTONG_JATAH',
          'nilai': potongJatah ? 'Y' : 'N',
        },
        contentIsJson: true,
      );
      Get.back();
      if (hasil.success) {
        cutiMasalPotongJatah = potongJatah;
        Get.back();
        if (Get.isRegistered<cuti_masal.CicCutiMasalControl>()) {
          final masalCtrl = _cicCutiMasalControl;
          masalCtrl.cutiMasalPotongJatah = potongJatah;
          for (var k in masalCtrl.listKaryawan) {
            k.potongJatah = potongJatah;
          }
          masalCtrl.update();
        }
        AFwidget.snackbar(hasil.message);
      } else {
        AFwidget.formWarning(label: hasil.message);
      }
    } catch (e) {
      Get.back();
      AFwidget.formWarning(label: '$e');
    }
  }

  @override
  void onClose() {
    for (final w in _workers) {
      w.dispose();
    }
    _workers.clear();
    txtJatahId.dispose();
    txtJatahJumlahCuti.dispose();
    txtPlusTahunLalu.dispose();
    txtMinTahunLalu.dispose();
    txtTanggalKembali.dispose();
    txtAkanDiambil.dispose();
    txtKetTahunan.dispose();
    txtLamaKhusus.dispose();
    txtKetKhusus.dispose();
    txtTglAwalKhusus.dispose();
    txtTglAkhirKhusus.dispose();
    txtLamaUnpaid.dispose();
    txtKetUnpaid.dispose();
    txtLamaGantiLibur.dispose();
    txtKetGantiLibur.dispose();
    txtLamaMasal.dispose();
    txtKetMasal.dispose();
    super.onClose();
  }
  
  Future<void> loadJatah() async {
    isLoadingJatah.value = true;
    try {
      var hasil = await AFdatabase.send(url: 'cic/jatah-cuti-tahunan?tahun=${filterTahun.value}');
      if (hasil.success) {
        listJatah.assignAll(hasil.daftar.map((data) => JatahCutiTahunan.fromMap(data)).toList());
        if (selectedKaryawan != null) {
          hasJatah = listJatah.any((e) => e.karyawanId == selectedKaryawan!.id);
          if (formType == 'IJIN' && hasJatah) {
            cekTahunan = true;
          }
          if (!hasJatah) {
            idDetailTahunan = '';
            idDetailKhusus = '';
            idDetailUnpaid = '';
            idDetailGantiLibur = '';
            cekTahunan = false;
          }
          fetchInfoCuti();
        }
        update(['form_cuti']);
      }
    } finally {
      isLoadingJatah.value = false;
    }
  }

  Future<void> loadCutis() async {
    isLoading.value = true;
    try {
      final cutiFuture = repo.findAll(tahun: filterTahun.value);
      await Future.wait([cutiFuture, loadJatah()]);
      final hasil = await cutiFuture;
      if (hasil.success) {
        listCuti.assignAll(hasil.daftar.map((data) => Cuti.fromMap(data)).toList());
        update();
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadKaryawan() async {
    var hasil = await AFdatabase.send(
      url: 'cic/karyawan?aktif=Y&staf=&area=&status_kerja=&sort_by=tanggal_masuk&sort_order=asc',
    );
    if (hasil.success) {
      listKaryawan.clear();
      for (var data in hasil.daftar) {
        listKaryawan.add(
          Opsi(value: AFconvert.keString(data['id']), label: data['nama'], data: data),
        );
      }  
    }
  }

  Future<void> loadJenisKhusus() async {
    var hasil = await AFdatabase.send(url: 'cic/jenis-cuti-khusus');
    if (hasil.success) {
      listJenisKhusus.clear();
      for (var d in hasil.daftar) {
        listJenisKhusus.add(Opsi(
          value: AFconvert.keString(d['id']),
          label: d['nama'],
          data: d,
        ));
      }
    }
  }


  Future<Opsi?> pilihJenisKhusus({String value = ''}) async {
    return await AFcombobox.bottomSheet(
      listOpsi: listJenisKhusus,
      valueSelected: value,
      judul: 'Pilih Jenis Cuti Khusus',
    );
  }

  Future<Opsi?> pilihJenisUnpaid({String value = ''}) async {
    return await AFcombobox.bottomSheet(
      listOpsi: listJenisUnpaid,
      valueSelected: value,
      judul: 'Pilih Jenis Unpaid Leave',
    );
  }

Future<Opsi?> pilihTahun({String value = ''}) async {
    List<Opsi> listTahun = getListTahun();
    var a = await AFcombobox.bottomSheet(
      listOpsi: listTahun,
      valueSelected: value,
      judul: 'Pilih Tahun',
    );
    return a;
  }

  Future<Opsi?> pilihKaryawan({String value = ''}) async {
    var a = await AFcombobox.bottomSheet(
      listOpsi: listKaryawan,
      valueSelected: value,
      judul: 'Pilih Karyawan',
    );
    return a;
  }

  void setKaryawan(Karyawan k) {
    selectedKaryawan = k;
    if (formType == 'CUTI' || formType == 'IJIN') {
      hasJatah = listJatah.any((e) => e.karyawanId == k.id);
      if (formType == 'IJIN' && hasJatah) {
        cekTahunan = true;
      }
      if (!hasJatah) {
        idDetailTahunan = '';
    idDetailKhusus = '';
    idDetailUnpaid = '';
    idDetailGantiLibur = '';
    cekTahunan = false;
      }
    }
    fetchInfoCuti();
  }

  bool bolehMinusTahunan = false;
  
  Future<void> fetchInfoCuti({CutiDetail? snapDet}) async {
    if(selectedKaryawan == null) return;
    var hasil = await repo.fetchInfo(karyawanId: selectedKaryawan!.id, tahun: filterTahun.value);
    if(hasil.success) {
        var data = hasil.data;
        if(data['kuota'] != null) {
            bolehMinusTahunan = (data['kuota']['boleh_minus'] == 'Y');
            
            if (snapDet != null) {
                totalHakCuti   = snapDet.snapTotalHakCuti ?? 0;
                sudahDiambil   = snapDet.snapCutiTerambil ?? 0;
                cutiMasal      = snapDet.snapCutiMasal ?? 0;
                belumDiambil   = totalHakCuti - sudahDiambil - cutiMasal;
            } else {
                totalHakCuti = AFconvert.keDouble(data['kuota']['total_hak_cuti']);
                sudahDiambil = AFconvert.keDouble(data['kuota']['sudah_diambil']);
                cutiMasal = AFconvert.keDouble(data['kuota']['cuti_masal']);
                belumDiambil = AFconvert.keDouble(data['kuota']['belum_diambil']);
            }
            hitungSisa();
        }
    }
  }

  void hitungSisa() {
    double akanDiambil = akanDiambilTahunan;
    double masalAkanDiambil = AFconvert.keDouble(txtLamaMasal.text);
    sisaHakCuti = double.parse((belumDiambil - (cekTahunan ? akanDiambil : 0) - (cekMasal ? masalAkanDiambil : 0)).toStringAsFixed(2));
    update(['form_cuti']);
  }


  Future<void> hitungSisaJatah() async {
    if (selectedKaryawanJatah != null && selectedTahunFormJatah != null && txtJatahId.text == '') {
        var hasil = await AFdatabase.send(url: 'cic/jatah-cuti-tahunan/hitung-sisa?cic_karyawan_id=${selectedKaryawanJatah!.value}&tahun=${selectedTahunFormJatah!.value}');
        if(hasil.success) {
            if (hasil.data['exists'] == true) {
                AFwidget.formWarning(label: 'Jatah cuti untuk karyawan dan tahun tersebut sudah diinput sebelumnya.');
                selectedKaryawanJatah = null;
                txtPlusTahunLalu.text = '';
                txtMinTahunLalu.text = '';
                update(['total_jatah']);
                return;
            }
            
            var plus = hasil.data['plus_tahun_lalu'] ?? 0;
            var min = hasil.data['min_tahun_lalu'] ?? 0;
            String p = plus == 0 ? '' : plus.toString();
            String m = min == 0 ? '' : min.toString();
            txtPlusTahunLalu.value = TextEditingValue(text: p, selection: TextSelection.collapsed(offset: p.length));
            txtMinTahunLalu.value = TextEditingValue(text: m, selection: TextSelection.collapsed(offset: m.length));
            update(['total_jatah']);
        }
    }
  }

  Future<void> simpanJatah() async {
    try {
      if (selectedKaryawanJatah == null) throw ValidationException('Karyawan harus dipilih');
      if (selectedTahunFormJatah == null) throw ValidationException('Tahun harus dipilih');
      if (txtJatahJumlahCuti.text.isEmpty) throw ValidationException('Jumlah cuti harus diisi');

      var body = {
        'cic_karyawan_id': selectedKaryawanJatah!.value,
        'tahun': selectedTahunFormJatah!.value,
        'jumlah_cuti': AFconvert.keInt(txtJatahJumlahCuti.text),
        'plus_tahun_lalu': AFconvert.keInt(txtPlusTahunLalu.text),
        'min_tahun_lalu': AFconvert.keInt(txtMinTahunLalu.text),
        'boleh_minus': cekJatahBolehMinus ? 'Y' : 'N',
      };

      AFwidget.loading();
      var hasil = await AFdatabase.send(
        url: txtJatahId.text == '' ? 'cic/jatah-cuti-tahunan' : 'cic/jatah-cuti-tahunan/${txtJatahId.text}',
        methodeRequest: txtJatahId.text == '' ? MethodeRequest.post : MethodeRequest.put,
        body: body,
        contentIsJson: true,
      );
      Get.back();
      if (hasil.success) {
        loadJatah();
        if (Get.isRegistered<cuti_masal.CicCutiMasalControl>()) {
          if (selectedKaryawanJatah != null) {
            _cicCutiMasalControl.loadSingleInfoMasal(selectedKaryawanJatah!.value);
          }
        }
        Get.back(); // Close the jatah form dialog
        AFwidget.snackbar(hasil.message);
      } else {
        AFwidget.formWarning(label: hasil.message);
      }
    } catch (er) {
      AFwidget.formWarning(label: '$er');
    }
  }

  Future<void> hapusJatah(String id) async {
    AFwidget.formHapus(
      label: 'Jatah Cuti Tahunan',
      aksi: () async {
        try {
          AFwidget.loading();
          var hasil = await AFdatabase.send(url: 'cic/jatah-cuti-tahunan/$id', methodeRequest: MethodeRequest.delete);
          Get.back();
          if (hasil.success) {
            loadJatah();
            Get.back();
            Get.back();
            AFwidget.snackbar(hasil.message);
          } else {
            AFwidget.formWarning(label: hasil.message);
          }
        } catch (er) {
          AFwidget.formWarning(label: '$er');
        }
      },
    );
  }

  void editForm(String id, {Cuti? cutiObj, String? jenisFormRow}) {
    clearForm();
    Cuti? cuti = cutiObj ?? listCuti.firstWhereOrNull((element) => element.id == id && (jenisFormRow == null || element.jenisForm == jenisFormRow));
    if(cuti != null) {
      currentId = cuti.id;
      formType = cuti.jenisForm;
      selectedKaryawan = cuti.karyawan;

      // Check if TAHUNAN, IJIN, or CUTI_MASAL detail has a snapshot
      var snapDet = cuti.details.firstWhereOrNull(
        (d) => (d.kategori == 'TAHUNAN' || d.kategori == 'IJIN' || d.kategori == 'CUTI_MASAL') && d.snapTotalHakCuti != null
      );
      if (selectedKaryawan != null) {
          hasJatah = listJatah.any((e) => e.karyawanId == selectedKaryawan!.id);
          fetchInfoCuti(snapDet: snapDet);
      }
      if(cuti.tanggalKembali != null && cuti.tanggalKembali!.isNotEmpty) {
          if (cuti.tanggalKembali!.contains(',')) {
              List<String> tkList = cuti.tanggalKembali!.split(',');
              for(var t in tkList) {
                  DateTime? dt = AFconvert.keTanggal(t);
                  if (dt != null) tglKembaliMulti.add(dt);
              }
              txtTanggalKembali.text = tglKembaliMulti.isNotEmpty ? AFconvert.matYMD(tglKembaliMulti.first) : '';
          } else {
              DateTime? dt = AFconvert.keTanggal(cuti.tanggalKembali);
              if (dt != null) {
                  txtTanggalKembali.text = AFconvert.matYMD(dt);
                  tglKembaliMulti.add(dt);
              }
          }
      }
      
      for(var det in cuti.details) {
          String kat = det.kategori;
          if(kat == 'TAHUNAN') {
              idDetailTahunan = det.id;
              cekTahunan = true;
              txtAkanDiambil.text = det.lamaHari > 0 ? (det.lamaHari == det.lamaHari.toInt() ? det.lamaHari.toInt().toString() : det.lamaHari.toString()) : '';
              txtKetTahunan.text = det.keterangan;
              if(det.dates.isNotEmpty) {
                  for(var dt in det.dates) {
                      DateTime? t = dt.tanggal;
                      if(t != null) tglTahunan.add(t);
                  }
              }
              hitungSisa();
          } else if(kat == 'KHUSUS') {
              idDetailKhusus = det.id;
              cekKhusus = true;
              var dJenis = det.jenisCutiKhususId;
              if(dJenis != null) {
                  jenisKhusus = listJenisKhusus.firstWhereOrNull((e) => e.value == dJenis.toString());
              }
              txtLamaKhusus.text = det.lamaHari > 0 ? (det.lamaHari == det.lamaHari.toInt() ? det.lamaHari.toInt().toString() : det.lamaHari.toString()) : '';
              txtKetKhusus.text = det.keterangan;
              if(det.dates.isNotEmpty) {
                  for(var dt in det.dates) {
                      DateTime? t = dt.tanggal;
                      if(t != null) tglKhusus.add(t);
                  }
              }
          } else if(kat == 'CUTI_MASAL') {
              idDetailMasal = det.id;
              cekMasal = true;
              txtLamaMasal.text = det.lamaHari > 0 ? (det.lamaHari == det.lamaHari.toInt() ? det.lamaHari.toInt().toString() : det.lamaHari.toString()) : '';
              txtKetMasal.text = det.keterangan;
              if(det.dates.isNotEmpty) {
                  for(var dt in det.dates) {
                      DateTime? t = dt.tanggal;
                      if(t != null) tglMasal.add(t);
                  }
              }
          } else if(kat == 'UNPAID') {
              idDetailUnpaid = det.id;
              cekUnpaid = true;
              var dJenis = det.jenisUnpaid;
              if(dJenis != null) {
                  jenisUnpaid = listJenisUnpaid.firstWhereOrNull((e) => e.value == dJenis);
              }
              txtKetUnpaid.text = det.keterangan;
              if(det.dates.isNotEmpty) {
                  for(var dt in det.dates) {
                      DateTime? t = dt.tanggal;
                      if(t != null) tglUnpaid.add(t);
                  }
              }
          } else if(kat == 'GANTI_HARI_LIBUR') {
              idDetailGantiLibur = det.id;
              cekGantiLibur = true;
              txtKetGantiLibur.text = det.keterangan;
              if(det.dates.isNotEmpty) {
                  for(var dt in det.dates) {
                      DateTime? t = dt.tanggal;
                      if(t != null) tglGantiLibur.add(t);
                  }
              }
          } else if(kat == 'IJIN') {
              // Ijin form uses TAHUNAN variables under the hood in CicCutiFormView (it checks formType == 'IJIN' and displays Tahunan checklist)
              idDetailTahunan = det.id;
              cekTahunan = true;
              double totalLama = det.lamaHari;
              int fullDays = totalLama.floor();
              cekIjinSetengah = (totalLama - fullDays) >= 0.49;
              cekIjinFull = fullDays > 0;
              txtAkanDiambil.text = fullDays > 0 ? fullDays.toString() : '';
              txtKetTahunan.text = det.keterangan;
              if(det.dates.isNotEmpty) {
                  for(var dt in det.dates) {
                      DateTime? t = dt.tanggal;
                      if(t != null) tglTahunan.add(t);
                  }
              }
              hitungSisa();
          }
      }
      
      var detKhusus = cuti.details.firstWhereOrNull((d) => d.kategori == 'KHUSUS');
      if(detKhusus != null) {
          if(tglKhusus.length > 5 || satuanKhusus == 'bulan') {
              tglKhusus.sort();
              if(tglKhusus.isNotEmpty) {
                  txtTglAwalKhusus.text = AFconvert.matYMD(tglKhusus.first);
                  txtTglAkhirKhusus.text = AFconvert.matYMD(tglKhusus.last);
              }
          }
      }

      var detUnpaid = cuti.details.firstWhereOrNull((d) => d.kategori == 'UNPAID');
      if(detUnpaid != null) {
          txtLamaUnpaid.text = detUnpaid.lamaHari > 0 ? (detUnpaid.lamaHari == detUnpaid.lamaHari.toInt() ? detUnpaid.lamaHari.toInt().toString() : detUnpaid.lamaHari.toString()) : '';
      }
      
      var detLibur = cuti.details.firstWhereOrNull((d) => d.kategori == 'GANTI_HARI_LIBUR');
      if(detLibur != null) {
          txtLamaGantiLibur.text = detLibur.lamaHari > 0 ? (detLibur.lamaHari == detLibur.lamaHari.toInt() ? detLibur.lamaHari.toInt().toString() : detLibur.lamaHari.toString()) : '';
      }
      
      update(['form_cuti']);
    }
  }

  bool isTanggalDuplicate(DateTime date, {String skipKategori = ''}) {
    String strDate = AFconvert.matYMD(date);
    if (skipKategori != 'TAHUNAN' && tglTahunan.any((d) => AFconvert.matYMD(d) == strDate)) return true;
    if (skipKategori != 'UNPAID' && tglUnpaid.any((d) => AFconvert.matYMD(d) == strDate)) return true;
    if (skipKategori != 'GANTI_LIBUR' && tglGantiLibur.any((d) => AFconvert.matYMD(d) == strDate)) return true;
    
    if (skipKategori != 'KHUSUS') {
        double lm = AFconvert.keDouble(txtLamaKhusus.text);
        if (lm > 5 || satuanKhusus == 'bulan') {
            if (txtTglAwalKhusus.text.isNotEmpty && txtTglAkhirKhusus.text.isNotEmpty) {
                DateTime? start = AFconvert.keTanggal(txtTglAwalKhusus.text);
                DateTime? end = AFconvert.keTanggal(txtTglAkhirKhusus.text);
                if (start != null && end != null) {
                    if (date.compareTo(start) >= 0 && date.compareTo(end) <= 0) return true;
                }
            }
        } else {
            if (tglKhusus.any((d) => AFconvert.matYMD(d) == strDate)) return true;
        }
    }
    return false;
  }

  void clearForm() {
    bolehMinusTahunan = false;
    debugCanSubmitReason = '';
    currentId = '';
    selectedKaryawan = null;
    txtTanggalKembali.clear();
    tglKembaliMulti.clear();
    idDetailTahunan = '';
    idDetailKhusus = '';
    idDetailUnpaid = '';
    idDetailGantiLibur = '';
    cekTahunan = false; cekIjinSetengah = false; cekIjinFull = false; cekKhusus = false; cekUnpaid = false; cekGantiLibur = false;
    tglTahunan.clear(); tglKhusus.clear(); tglUnpaid.clear(); tglGantiLibur.clear();
    txtKetTahunan.clear(); txtKetKhusus.clear(); txtKetUnpaid.clear(); txtKetGantiLibur.clear();
    cekMasal = false;
    idDetailMasal = '';
    txtLamaMasal.clear();
    txtKetMasal.clear();
    tglMasal.clear();
    txtAkanDiambil.clear();
    txtLamaKhusus.clear();
    txtLamaUnpaid.clear();
    txtLamaGantiLibur.clear();
    txtTglAwalKhusus.clear();
    txtTglAkhirKhusus.clear();
    satuanKhusus = 'hari';
    jenisKhusus = null;
    jenisUnpaid = null;
    update(['form_cuti']);
  }

  String debugCanSubmitReason = '';
  
  bool get canSubmit {
    if (selectedKaryawan == null) { debugCanSubmitReason = ''; return false; }
    if (formType == 'CUTI' || formType == 'IJIN') {
        if (tglKembaliMulti.isEmpty) { debugCanSubmitReason = 'Tanggal Masuk Kembali belum diisi'; return false; }
    } else {
        if (txtTanggalKembali.text.isEmpty) { debugCanSubmitReason = 'Tanggal Masuk Kembali belum diisi'; return false; }
    }
    
    bool anyChecked = cekTahunan || cekKhusus || cekUnpaid || cekGantiLibur || cekMasal;
    if (!anyChecked) { debugCanSubmitReason = 'Pilih minimal satu jenis cuti'; return false; }
    
    if (cekTahunan) {
      double lm = akanDiambilTahunan;
      if (lm <= 0) { debugCanSubmitReason = formType == 'IJIN' ? 'Lama ijin belum diisi' : 'Lama cuti tahunan belum diisi'; return false; }
      if (!bolehMinusTahunan && sisaHakCuti < 0) { debugCanSubmitReason = 'Lama cuti tidak boleh lebih besar dari sisa cuti yang dapat diambil'; return false; }
      if (tglTahunan.length != expectedTglTahunanCount) { debugCanSubmitReason = formType == 'IJIN' ? 'Jumlah tanggal ijin tidak sesuai dengan lama ijin' : 'Jumlah tanggal cuti tahunan tidak sesuai dengan lama cuti'; return false; }
      if (txtKetTahunan.text.isEmpty) { debugCanSubmitReason = 'Keterangan cuti tahunan belum diisi'; return false; }
    }
    
    if (cekKhusus) {
      if (jenisKhusus == null) { debugCanSubmitReason = 'Jenis cuti khusus belum dipilih'; return false; }
      double lm = AFconvert.keDouble(txtLamaKhusus.text);
      if (lm <= 0) { debugCanSubmitReason = 'Lama cuti khusus belum diisi'; return false; }
      if (lm > 5 || satuanKhusus == 'bulan') {
        if (txtTglAwalKhusus.text.isEmpty || txtTglAkhirKhusus.text.isEmpty) { debugCanSubmitReason = 'Tanggal mulai/akhir cuti khusus belum dipilih'; return false; }
      } else {
        if (tglKhusus.length != lm.toInt()) { debugCanSubmitReason = 'Jumlah tanggal cuti khusus tidak sesuai dengan lama cuti'; return false; }
      }
      if (txtKetKhusus.text.isEmpty) { debugCanSubmitReason = 'Keterangan cuti khusus belum diisi'; return false; }
    }
    
    if (cekUnpaid) {
      if (jenisUnpaid == null) { debugCanSubmitReason = 'Jenis unpaid leave belum dipilih'; return false; }
      int lm = AFconvert.keInt(txtLamaUnpaid.text);
      if (lm <= 0) { debugCanSubmitReason = 'Lama unpaid leave belum diisi'; return false; }
      if (tglUnpaid.length != lm) { debugCanSubmitReason = 'Jumlah tanggal unpaid leave tidak sesuai dengan lama cuti'; return false; }
      if (txtKetUnpaid.text.isEmpty) { debugCanSubmitReason = 'Keterangan unpaid leave belum diisi'; return false; }
    }
    
    if (cekMasal) {
      if (txtKetMasal.text.isEmpty) { debugCanSubmitReason = 'Keterangan cuti masal belum diisi'; return false; }
    }
    
    if (cekGantiLibur) {
      int lm = AFconvert.keInt(txtLamaGantiLibur.text);
      if (lm <= 0) { debugCanSubmitReason = 'Lama ganti libur belum diisi'; return false; }
      if (tglGantiLibur.length != lm) { debugCanSubmitReason = 'Jumlah tanggal ganti libur tidak sesuai dengan lama libur'; return false; }
      if (txtKetGantiLibur.text.isEmpty) { debugCanSubmitReason = 'Keterangan ganti libur belum diisi'; return false; }
    }
    
    debugCanSubmitReason = '';
    return true;
  }

  Future<void> submitForm() async {
    if(selectedKaryawan == null) {
        AFwidget.snackbar('Pilih karyawan terlebih dahulu');
        return;
    }
    
    List<Map<String, dynamic>> details = [];
    
    if(cekTahunan) {
        details.add({
            'id': idDetailTahunan,
            'kategori': formType == 'IJIN' ? 'IJIN' : 'TAHUNAN',
            'lama_hari': akanDiambilTahunan,
            'keterangan': txtKetTahunan.text,
            'dates': tglTahunan.map((e) => AFconvert.matYMD(e)).toList(),
        });
    }
    if(cekKhusus) {
        List<DateTime> finalTglKhusus = [...tglKhusus];
        double lm = AFconvert.keDouble(txtLamaKhusus.text);
        if ((lm > 5 || satuanKhusus == 'bulan') && txtTglAwalKhusus.text.isNotEmpty && txtTglAkhirKhusus.text.isNotEmpty) {
            DateTime? start = AFconvert.keTanggal(txtTglAwalKhusus.text);
            DateTime? end = AFconvert.keTanggal(txtTglAkhirKhusus.text);
            if (start != null && end != null) {
                finalTglKhusus.clear();
                for (DateTime d = start; d.compareTo(end) <= 0; d = d.add(const Duration(days: 1))) {
                    finalTglKhusus.add(d);
                }
            }
        }
        details.add({
            'id': idDetailKhusus,
            'kategori': 'KHUSUS',
            'jenis_cuti_khusus_id': jenisKhusus?.value,
            'lama_hari': lm,
            'keterangan': txtKetKhusus.text,
            'dates': finalTglKhusus.map((e) => AFconvert.matYMD(e)).toList(),
        });
    }
    if(cekMasal) {
        details.add({
            'id': idDetailMasal,
            'kategori': 'CUTI_MASAL',
            'lama_hari': AFconvert.keInt(txtLamaMasal.text),
            'keterangan': txtKetMasal.text,
            'dates': tglMasal.map((e) => AFconvert.matYMD(e)).toList(),
        });
    }
    if(cekUnpaid) {
        details.add({
            'id': idDetailUnpaid,
            'kategori': 'UNPAID',
            'jenis_unpaid': jenisUnpaid?.value,
            'lama_hari': AFconvert.keInt(txtLamaUnpaid.text),
            'keterangan': txtKetUnpaid.text,
            'dates': tglUnpaid.map((e) => AFconvert.matYMD(e)).toList(),
        });
    }
    if(cekGantiLibur) {
        details.add({
            'id': idDetailGantiLibur,
            'kategori': 'GANTI_HARI_LIBUR',
            'lama_hari': AFconvert.keInt(txtLamaGantiLibur.text),
            'keterangan': txtKetGantiLibur.text,
            'dates': tglGantiLibur.map((e) => AFconvert.matYMD(e)).toList(),
        });
    }

    if(details.isEmpty) {
        AFwidget.snackbar('Pilih minimal 1 jenis cuti/ijin');
        return;
    }

    var body = {
        'id': currentId,
        'cic_karyawan_id': selectedKaryawan!.id,
        'jenis_form': formType,
          'tanggal_kembali': ((formType == 'CUTI' || formType == 'IJIN') && tglKembaliMulti.isNotEmpty) ? tglKembaliMulti.map((d) => AFconvert.matYMD(d)).join(',') : (txtTanggalKembali.text.isNotEmpty ? AFconvert.matYMD(AFconvert.keTanggal(txtTanggalKembali.text) ?? DateTime.now()) : null),
        'tahun': AFconvert.keInt(filterTahun.value),
        'details': details,
    };

    AFwidget.loading();
    var hasil = await repo.submit(body);
    Get.back();

    if(hasil.success) {
        clearForm();
        loadCutis();
        if (Get.isRegistered<cuti_masal.CicCutiMasalControl>()) {
            _cicCutiMasalControl.loadDataEdit();
        }
        Get.back(); // close dialog/form
        AFwidget.snackbar('Form berhasil disimpan');
    } else {
        AFwidget.formWarning(label: 'Gagal menyimpan: ${hasil.message}');
    }
  }

  Future<void> hapusData(String id) async {
    AFwidget.formHapus(
      label: 'Cuti / Ijin',
      aksi: () async {
        AFwidget.loading();
        var hasil = await repo.delete(id);
        Get.back();
        if(hasil.success) {
          loadCutis();
          if (Get.isRegistered<cuti_masal.CicCutiMasalControl>()) {
              _cicCutiMasalControl.loadDataEdit();
          }
          Get.back();
          Get.back();
          AFwidget.snackbar('Data berhasil dihapus');
        } else {
          AFwidget.formWarning(label: hasil.message);
        }
      },
    );
  }
}
