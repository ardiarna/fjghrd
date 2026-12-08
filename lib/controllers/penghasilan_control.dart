import 'package:fjghrd/controllers/home_control.dart';
import 'package:fjghrd/models/karyawan.dart';
import 'package:fjghrd/models/penghasilan.dart';
import 'package:fjghrd/models/upah.dart';
import 'package:fjghrd/repositories/karyawan_repository.dart';
import 'package:fjghrd/repositories/penghasilan_repository.dart';
import 'package:fjghrd/repositories/upah_repository.dart';
import 'package:fjghrd/utils/af_combobox.dart';
import 'package:fjghrd/utils/af_constant.dart';
import 'package:fjghrd/utils/af_convert.dart';
import 'package:fjghrd/utils/af_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fjghrd/utils/validation_exception.dart';
import 'package:fjghrd/controllers/auth_control.dart';

class PenghasilanControl extends GetxController {
  final authControl = Get.find<AuthControl>();
  final homeControl = Get.find<HomeControl>();
  final PenghasilanRepository _repo = PenghasilanRepository();

  final DateTime _now = DateTime.now();

  RxList<Penghasilan> listPenghasilan = <Penghasilan>[].obs;
  RxBool isLoading = false.obs;
  List<Opsi> listKaryawan = [];
  List<Opsi> listJenis = [
    Opsi(value: 'GP', label: 'Gaji Pokok'),
    Opsi(value: 'AB', label: 'Kehadiran'),
    Opsi(value: 'HR', label: 'THR'),
    Opsi(value: 'BN', label: 'Bonus'),
    Opsi(value: 'IN', label: 'Insentif'),
    Opsi(value: 'TK', label: 'Telkomsel'),
    Opsi(value: 'KG', label: 'Kenaikan Gaji'),
    Opsi(value: 'LL', label: 'Lain-Lain'),
  ];
  List<Opsi> listBulan = mapBulan.entries.map((e) => Opsi(value: e.key.toString(), label: e.value)).toList();
  late List<Opsi> listTahun;

  Opsi filterJenis = Opsi(value: '', label: 'Semua');
  late Opsi filterTahun;
  late Opsi filterBulan;

  late TextEditingController txtId, txtTanggal, txtHari, txtJumlah, txtKeterangan, txtTglAwal, txtTglAkhir;
  Karyawan karyawan = Karyawan();
  Opsi jenis = Opsi(value: '', label: '');
  late Opsi tahun;
  late Opsi bulan;
  Upah upah = Upah();
  bool updateMasterGaji = false;

  
  void setUpdateMasterGaji(bool val) {
    updateMasterGaji = val;
    update(['form_penghasilan']);
  }

  Future<void> loadPenghasilans() async {
    isLoading.value = true;
    try {
      var hasil = await _repo.findAll(
        tahun: filterTahun.value,
        bulan: filterBulan.value,
        jenis: filterJenis.value,
      );
      if (hasil.success) {
        listPenghasilan.assignAll(hasil.daftar.map((data) => Penghasilan.fromMap(data)).toList());
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadKaryawans() async {
    KaryawanRepository repo = KaryawanRepository();
    var hasil = await repo.findAll();
    if(hasil.success) {
      listKaryawan.clear();
      for (var data in hasil.daftar) {
        listKaryawan.add(
          Opsi(value: AFconvert.keString(data['id']), label: data['nama'], data: data),
        );
      }
    }
  }

  Future<void> loadPayroll() async {
    UpahRepository repo = UpahRepository();
    var hasil = await repo.find(karyawan.id);
    if(hasil.success) {
      upah = Upah.fromMap(hasil.data);
    } else {
      upah = Upah();
    }
    update(['info_upah']);
  }  

  String get pesanValidasi {
    if(bulan.value.isEmpty || tahun.value.isEmpty) return 'Periode harus diisi';
    if(jenis.value.isEmpty) return 'Silakan pilih jenis penghasilan';
    if(karyawan.id.isEmpty) return 'Silakan pilih karyawan';
    if(jenis.value == 'AB' && txtHari.text.isEmpty) return 'Jumlah hari harus diisi';
    if(txtJumlah.text.isEmpty) return 'Jumlah IDR harus diisi';
    
    int valJumlah = AFconvert.keInt(txtJumlah.text);
    if(jenis.value != 'AB' && valJumlah == 0) return 'Jumlah IDR tidak boleh 0';
    return '';
  }

  Future<void> tambahData() async {
    try {
      if(jenis.value.isEmpty) {
        throw ValidationException('Silakan pilih jenis penghasilan');
      }
      if(bulan.value.isEmpty || tahun.value.isEmpty) {
        throw ValidationException('Periode harus diisi');
      }
      if(txtTanggal.text.isEmpty) {
        throw ValidationException('Tanggal harus diisi');
      }
      if(karyawan.id.isEmpty) {
        throw ValidationException('Silakan pilih karyawan');
      }
      if(jenis.value == 'AB' && txtHari.text.isEmpty) {
        throw ValidationException('Jumlah hari harus diisi');
      }
      if(txtJumlah.text.isEmpty) {
        throw ValidationException('Jumlah IDR harus diisi');
      }

      var a = Penghasilan(
        jenis: jenis.value,
        tanggal: AFconvert.keTanggal('${AFconvert.matDMYtoYMD(txtTanggal.text)} 08:00:00'),
        tahun: AFconvert.keInt(tahun.value),
        bulan: AFconvert.keInt(bulan.value),
        hari: AFconvert.keDouble(txtHari.text),
        jumlah: AFconvert.keInt(txtJumlah.text),
        tglAwal: txtTglAwal.text != '' ? AFconvert.matDMYtoYMD(txtTglAwal.text) : '',
        tglAkhir: txtTglAkhir.text != '' ? AFconvert.matDMYtoYMD(txtTglAkhir.text) : '',
        keterangan: txtKeterangan.text,
      );
      a.karyawan = karyawan;

      AFwidget.loading();
      var hasil = await _repo.create(a.toMap());
      Get.back();
      if(hasil.success) {
        if(a.jenis == 'GP' && updateMasterGaji) {
          UpahRepository repo = UpahRepository();
          AFwidget.loading();
          await repo.create(a.karyawan.id, {
            'id': '',
            'karyawan_id': a.karyawan.id,
            'gaji': AFconvert.keString(a.jumlah),
          });
          Get.back();
          authControl.karyawanUpdateTrigger.value++;
        }
        loadPenghasilans();
        Get.back();
        AFwidget.snackbar(hasil.message);
      } else {
        AFwidget.formWarning(label: hasil.message);
      }
    } catch (er) {
      AFwidget.formWarning(label: '$er');
    }
  }

  Future<void> ubahData() async {
    try {
      if(txtId.text.isEmpty) {
        throw ValidationException('ID penghasilan tidak ditemukan');
      }
      if(karyawan.id.isEmpty) {
        throw ValidationException('Silakan pilih karyawan');
      }
      if(jenis.value.isEmpty) {
        throw ValidationException('Silakan pilih jenis penghasilan');
      }
      if(bulan.value.isEmpty || tahun.value.isEmpty) {
        throw ValidationException('Periode harus diisi');
      }
      if(txtTanggal.text.isEmpty) {
        throw ValidationException('Tanggal harus diisi');
      }
      if(jenis.value == 'AB' && txtHari.text.isEmpty) {
        throw ValidationException('Jumlah hari harus diisi');
      }
      if(txtJumlah.text.isEmpty) {
        throw ValidationException('Jumlah IDR harus diisi');
      }
      var a = Penghasilan(
        jenis: jenis.value,
        tanggal: AFconvert.keTanggal('${AFconvert.matDMYtoYMD(txtTanggal.text)} 08:00:00'),
        tahun: AFconvert.keInt(tahun.value),
        bulan: AFconvert.keInt(bulan.value),
        hari: AFconvert.keDouble(txtHari.text),
        jumlah: AFconvert.keInt(txtJumlah.text),
        tglAwal: txtTglAwal.text != '' ? AFconvert.matDMYtoYMD(txtTglAwal.text) : '',
        tglAkhir: txtTglAkhir.text != '' ? AFconvert.matDMYtoYMD(txtTglAkhir.text) : '',
        keterangan: txtKeterangan.text,
      );
      a.karyawan = karyawan;

      AFwidget.loading();
      var hasil = await _repo.update(txtId.text, a.toMap());
      Get.back();
      if(hasil.success) {
        if(a.jenis == 'GP' && updateMasterGaji) {
          UpahRepository repo = UpahRepository();
          AFwidget.loading();
          await repo.create(a.karyawan.id, {
            'id': '',
            'karyawan_id': a.karyawan.id,
            'gaji': AFconvert.keString(a.jumlah),
          });
          Get.back();
          authControl.karyawanUpdateTrigger.value++;
        }
        loadPenghasilans();
        Get.back();
        AFwidget.snackbar(hasil.message);
      } else {
        AFwidget.formWarning(label: hasil.message);
      }
    } catch (er) {
      AFwidget.formWarning(label: '$er');
    }
  }

  Future<void> hapusData(String id) async {
    try {
      if(id == '') {
        throw ValidationException('ID penghasilan tidak ditemukan');
      }
      AFwidget.loading();
      var hasil = await _repo.delete(id);
      Get.back();
      if(hasil.success) {
        loadPenghasilans();
        Get.back();
        Get.back();
        AFwidget.snackbar(hasil.message);
      } else {
        AFwidget.formWarning(label: hasil.message);
      }
    } catch (er) {
      AFwidget.formWarning(label: '$er');
    }
  }

  Future<void> hapusBanyakData() async {
    try {
      AFwidget.loading();
      var hasil = await _repo.deleteAll(
        tahun: filterTahun.value,
        bulan: filterBulan.value,
        jenis: filterJenis.value,
      );
      Get.back();
      if(hasil.success) {
        loadPenghasilans();
        Get.back();
        AFwidget.snackbar(hasil.message);
      } else {
        AFwidget.formWarning(label: hasil.message);
      }
    } catch (er) {
      AFwidget.formWarning(label: '$er');
    }
  }

  Future<Opsi?> pilihKaryawan({String value = ''}) async {
    var a = await AFcombobox.bottomSheet(
      listOpsi: listKaryawan,
      valueSelected: value,
      judul: 'Pilih Karyawan',
    );
    return a;
  }

  Future<Opsi?> pilihJenis({String value = '', bool withSemua = false}) async {
    List<Opsi> list = [...listJenis];
    if(withSemua) {
      list.insert(0, Opsi(value: '', label: 'Semua'));
    }
    var a = await AFcombobox.bottomSheet(
      listOpsi: list,
      valueSelected: value,
      judul: 'Pilih Jenis Penghasilan',
    );
    return a;
  }

  Future<Opsi?> pilihTahun({String value = ''}) async {
    var a = await AFcombobox.bottomSheet(
      listOpsi: listTahun,
      valueSelected: value,
      judul: 'Pilih Tahun',
    );
    return a;
  }

  Future<Opsi?> pilihBulan({String value = '', bool includeSemua = false}) async {
    List<Opsi> options = List.from(listBulan);
    if (includeSemua) {
      options.insert(0, Opsi(value: '', label: 'Semua'));
    }
    var a = await AFcombobox.bottomSheet(
      listOpsi: options,
      valueSelected: value,
      judul: 'Pilih Bulan',
      withCari: false,
    );
    return a;
  }

  void hitungJumlahIdr(String nilai) {
    if(jenis.value == 'AB') {
      if(upah.makanHarian) {
        var jumlahIdr = AFconvert.keInt(upah.uangMakan)*AFconvert.keInt(nilai);
        txtJumlah.text = AFconvert.matNumber(jumlahIdr);
      } else {
        txtJumlah.text = AFconvert.matNumber(upah.uangMakan);
      }
    } else {
      txtHari.text = '';
    }
    update(['form_penghasilan']);
  }

  final List<Worker> _workers = [];

  @override
  void onInit() {
    loadKaryawans();
    _workers.add(ever(authControl.karyawanUpdateTrigger, (_) => loadKaryawans()));
    filterTahun = Opsi(value: '${_now.year}', label: '${_now.year}');
    filterBulan = Opsi(value: '${_now.month}', label: mapBulan[_now.month]!);
    tahun = Opsi(value: '${_now.year}', label: '${_now.year}');
    bulan = Opsi(value: '${_now.month}', label: mapBulan[_now.month]!);
    listTahun = getListTahun();
    txtId = TextEditingController();
    txtTanggal = TextEditingController();
    txtHari = TextEditingController();
    txtTglAwal = TextEditingController();
    txtTglAkhir = TextEditingController();
    txtJumlah = TextEditingController();
    txtKeterangan = TextEditingController();
    loadPenghasilans();
    super.onInit();
  }

  @override
  void onClose() {
    for (final w in _workers) {
      w.dispose();
    }
    _workers.clear();
    txtId.dispose();
    txtTanggal.dispose();
    txtHari.dispose();
    txtTglAwal.dispose();
    txtTglAkhir.dispose();
    txtJumlah.dispose();
    txtKeterangan.dispose();
    super.onClose();
  }
}
