import 'package:fjghrd/controllers/auth_control.dart';
import 'package:fjghrd/models/agama.dart';
import 'package:fjghrd/models/area.dart';
import 'package:fjghrd/models/divisi.dart';
import 'package:fjghrd/models/jabatan.dart';
import 'package:fjghrd/models/karyawan.dart';
import 'package:fjghrd/models/cuti.dart';
import 'package:fjghrd/repositories/cuti_repository.dart';
import 'package:fjghrd/models/keluarga_karyawan.dart';
import 'package:fjghrd/models/keluarga_kontak.dart';
import 'package:fjghrd/models/payroll.dart';
import 'package:fjghrd/models/pendidikan.dart';
import 'package:fjghrd/models/perjanjian_kerja.dart';
import 'package:fjghrd/models/training.dart';
import 'package:fjghrd/models/training_karyawan.dart';
import 'package:fjghrd/models/upah.dart';
import 'package:fjghrd/repositories/training_repository.dart';

import 'package:fjghrd/models/phk.dart';
import 'package:fjghrd/models/payroll_phk.dart';
import 'package:fjghrd/models/payroll_phk_form_item.dart';
import 'package:fjghrd/models/ptkp.dart';
import 'package:fjghrd/models/status_kerja.dart';
import 'package:fjghrd/models/status_phk.dart';
import 'package:fjghrd/models/timeline_masakerja.dart';
import 'package:fjghrd/models/uang_phk_2.dart';
import 'package:fjghrd/repositories/agama_repository.dart';
import 'package:fjghrd/repositories/area_repository.dart';
import 'package:fjghrd/repositories/divisi_repository.dart';
import 'package:fjghrd/repositories/jabatan_repository.dart';
import 'package:fjghrd/repositories/upah_repository.dart';
import 'package:fjghrd/repositories/karyawan_repository.dart';
import 'package:fjghrd/repositories/pendidikan_repository.dart';
import 'package:fjghrd/repositories/ptkp_repository.dart';
import 'package:fjghrd/repositories/status_kerja_repository.dart';
import 'package:fjghrd/repositories/status_phk_repository.dart';
import 'package:fjghrd/repositories/uang_phk_repository.dart';
import 'package:fjghrd/utils/af_combobox.dart';
import 'package:fjghrd/utils/af_constant.dart';
import 'package:fjghrd/utils/af_convert.dart';
import 'package:fjghrd/utils/af_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pluto_grid/pluto_grid.dart';
import 'package:fjghrd/utils/validation_exception.dart';

class KaryawanControl extends GetxController {
  final authControl = Get.find<AuthControl>();
  final KaryawanRepository _repo = KaryawanRepository();

  DateTime get _now => DateTime.now();

  Karyawan current = Karyawan();
  RxList<Karyawan> listKaryawan = <Karyawan>[].obs;
  RxInt karyawanVersion = 0.obs;
  bool isKaryawanLoaded = false;
  final List<Worker> _workers = [];
  RxList<Karyawan> listCalonKaryawan = <Karyawan>[].obs;
  RxList<Karyawan> listMantanKaryawan = <Karyawan>[].obs;
  List<Karyawan> listUlangTahun = [];
  RxBool isLoadingKaryawan = true.obs;
  RxBool isLoadingCalon = false.obs;
  RxBool isLoadingMantan = false.obs;
  RxBool isLoadingPayroll = false.obs;
  bool cutiMasalPotongJatah = true;
  bool isLoadingBeranda = true;
  bool isLoadingDemografi = false;
  bool isDemografiLoaded = false;
  bool isCalonLoaded = false;
  bool isMantanLoaded = false;
  PlutoGridStateManager? gridStateManager;
  PlutoGridStateManager? gridCalonStateManager;
  PlutoGridStateManager? gridMantanStateManager;
  List<Opsi> listAgama = [];
  List<Opsi> listArea = [];
  List<Opsi> listDivisi = [];
  List<Opsi> listJabatan = [];
  List<Opsi> listPendidikan = [];
  List<Opsi> listStatusKerja = [];
  List<Opsi> listStatusPhk = [];
  List<Opsi> listPtkp = [];
  List<KeluargaKaryawan> listKeluarga = [];
  List<KeluargaKontak> listKontak = [];
  List<PerjanjianKerja> listPerjanjianKerja = [];
  List<TrainingKaryawan> listTrainingKaryawan = [];
  List<TimelineMasakerja> listTimelineMasakerja = [];
  RxList<Payroll> listPayroll = <Payroll>[].obs;
  RxList<Cuti> listCutiKaryawan = <Cuti>[].obs;
  int totalHakCuti = 0;
  PayrollPhk payrollPhk = PayrollPhk();
  RxBool isPayrollPhkBaru = false.obs;
  RxBool sertakanKalkulasiPhk = false.obs;
  RxBool expandKalkulasiPhk = false.obs;
  RxBool sertakanPayrollPhk = false.obs;
  RxList<Phk> listHistoryPhk = <Phk>[].obs;
  Opsi filterStaf = Opsi(value: 'Y', label: 'STAF');
  Opsi filterArea = Opsi(value: '', label: 'SEMUA');
  Opsi filterStatusKerja = Opsi(value: '', label: 'SEMUA');
  Map<String, int> totalKaryawanPerArea = {};
  Map<String, int> demografiTotalKaryawanPerArea = {};
  Map<String, int> totalCalonKaryawanPerArea = {};
  Map<String, Map<String, int>> totalKaryawanPerStatuskerjaPerArea = {};
  Map<String, Map<String, int>> totalKaryawanPerKelamin = {};
  Map<String, Map<String, int>> totalKaryawanPerKawin = {};
  Map<String, Map<String, int>> totalKaryawanPerAgama = {};
  Map<String, Map<String, int>> totalKaryawanPerPendidikan = {};
  Map<String, Map<String, int>> totalKaryawanPerUsia = {};

  
  final ScrollController scrollFormLeft = ScrollController();
  final ScrollController scrollFormRight = ScrollController();
  final ScrollController scrollPayroll = ScrollController();

  late TextEditingController txtGaji, txtUangMakan;
  bool? upahMakanHarian = true;
  bool? upahOvertime = false;

  late TextEditingController txtId, txtNama, txtNik, txtTanggalMasuk, txtTanggalKeluar, txtNomorKk,
      txtNomorKtp, txtNomorPaspor, txtNomorPwp, txtTempatLahir, txtTanggalLahir, txtAlamatKtp,
      txtAlamatTinggal, txtTelepon, txtEmail, txtPendidikanAlmamater, txtPendidikanJurusan;
  late TextEditingController txtKeluargaId, txtKeluargaNama, txtKeluargaNomorKtp, txtKeluargaTempatLahir,
      txtKeluargaTanggalLahir, txtKeluargaTelepon, txtKeluargaEmail;
  late TextEditingController txtKontakId, txtKontakNama, txtKontakTelepon, txtKontakEmail;
  late TextEditingController txtPerjanjianId, txtPerjanjianNomor, txtPerjanjianTglAwal, txtPerjanjianTglAkhir, txtPhkKeterangan;
  late TextEditingController txtTrainingKaryawanId, txtTrainingKaryawanTanggalAwal, txtTrainingKaryawanTanggalAkhir, txtTrainingKaryawanKeterangan;
  late TextEditingController txtKompensasi, txtKetKompensasi, txtPesangon, txtKetPesangon, txtMasaKerja, txtKetMasaKerja, txtUangPisah, txtKetUangPisah, txtSisaCutiHari, txtSisaCutiJumlah, txtLain,
      txtPotKas, txtPotCicilan, txtPotCutiHari, txtPotCutiJumlah, txtPotLain, txtKetLain, txtKetPotLain;
  var totalPhkKalkulasi = 0.obs;
  var totalPenghasilanPayroll = 0.obs;
  var totalPotonganPayroll = 0.obs;
  var totalPhkDiterima = 0.obs;
  RxList<String> listTelepon = <String>[].obs;

  void tambahTelepon([String? nomor]) {
    var val = (nomor ?? txtTelepon.text).trim();
    if (val.isEmpty) return;
    if (val.contains(',')) {
      var parts = val.split(',');
      for (var p in parts) {
        var t = p.trim();
        if (t.isNotEmpty && !listTelepon.contains(t)) {
          listTelepon.add(t);
        }
      }
    } else {
      if (!listTelepon.contains(val)) {
        listTelepon.add(val);
      }
    }
    txtTelepon.clear();
  }

  void hapusTelepon(String nomor) {
    listTelepon.remove(nomor);
  }

  String getTeleponString() {
    var tempList = List<String>.from(listTelepon);
    var currentInput = txtTelepon.text.trim();
    if (currentInput.isNotEmpty) {
      if (currentInput.contains(',')) {
        var parts = currentInput.split(',');
        for (var p in parts) {
          var t = p.trim();
          if (t.isNotEmpty && !tempList.contains(t)) {
            tempList.add(t);
          }
        }
      } else if (!tempList.contains(currentInput)) {
        tempList.add(currentInput);
      }
    }
    return tempList.join(',');
  }

  RxList<String> listEmail = <String>[].obs;

  void tambahEmail([String? email]) {
    var val = (email ?? txtEmail.text).trim();
    if (val.isEmpty) return;
    if (val.contains(',')) {
      var parts = val.split(',');
      for (var p in parts) {
        var t = p.trim();
        if (t.isNotEmpty && !listEmail.contains(t)) {
          listEmail.add(t);
        }
      }
    } else {
      if (!listEmail.contains(val)) {
        listEmail.add(val);
      }
    }
    txtEmail.clear();
  }

  void hapusEmail(String email) {
    listEmail.remove(email);
  }

  String getEmailString() {
    var tempList = List<String>.from(listEmail);
    var currentInput = txtEmail.text.trim();
    if (currentInput.isNotEmpty) {
      if (currentInput.contains(',')) {
        var parts = currentInput.split(',');
        for (var p in parts) {
          var t = p.trim();
          if (t.isNotEmpty && !tempList.contains(t)) {
            tempList.add(t);
          }
        }
      } else if (!tempList.contains(currentInput)) {
        tempList.add(currentInput);
      }
    }
    return tempList.join(',');
  }

  RxList<PayrollPhkFormItem> listPayrollPhkForms = <PayrollPhkFormItem>[].obs;
  List<String> originalPayrollPhkIds = [];

  void tambahPayrollPhkForm() {
    int nextTahun = DateTime.now().year;
    int nextBulan = DateTime.now().month;
    if (listPayrollPhkForms.isNotEmpty) {
      final last = listPayrollPhkForms.last;
      final lastThn = AFconvert.keInt(last.tahunPhk.value);
      final lastBln = AFconvert.keInt(last.bulanPhk.value);
      if (lastThn > 0 && lastBln > 0) {
        if (lastBln == 12) {
          nextBulan = 1;
          nextTahun = lastThn + 1;
        } else {
          nextBulan = lastBln + 1;
          nextTahun = lastThn;
        }
      }
    }
    final newItem = PayrollPhkFormItem.baru(
      current,
      tahun: nextTahun,
      bulan: nextBulan,
    );
    newItem.isSelected.value = true;
    newItem.isExpanded.value = true;
    listPayrollPhkForms.add(newItem);
    hitungTotalPhk();
  }

  void _clearPayrollPhkForms() {
    for (final item in listPayrollPhkForms) {
      item.dispose();
    }
    listPayrollPhkForms.clear();
  }

  void hapusPayrollPhkFormItem(int index) {
    if (index > 0 && index < listPayrollPhkForms.length) {
      final removed = listPayrollPhkForms.removeAt(index);
      removed.dispose();
      hitungTotalPhk();
    }
  }

  void validatePayrollPhkPeriodes() {
    final seen = <String>{};
    for (final formItem in listPayrollPhkForms) {
      if (!formItem.isSelected.value) continue;
      final key = '${formItem.tahunPhk.value}-${formItem.bulanPhk.value}';
      if (!seen.add(key)) {
        throw ValidationException(
          'Periode Payroll ${formItem.bulanPhk.label} ${formItem.tahunPhk.label} tidak boleh sama',
        );
      }
    }
  }

  Future<List<PayrollPhk>> syncPayrollPhkItems(String phkId) async {
    final selectedForms = listPayrollPhkForms.where((e) => e.isSelected.value).toList();

    final keptIds = selectedForms
        .map((e) => e.existingId)
        .where((id) => id.isNotEmpty)
        .toSet();

    for (final oldId in originalPayrollPhkIds) {
      if (oldId.isNotEmpty && !keptIds.contains(oldId)) {
        await _repo.payrollPhkDelete(oldId);
      }
    }

    final List<PayrollPhk> savedList = [];
    for (final formItem in selectedForms) {
      final c = formItem.toPayrollPhk(current, phkId: phkId);
      final hasilC = await _repo.payrollPhkUpdateOrCreate(current.id, c.toMap());
      if (!hasilC.success) {
        throw ValidationException(hasilC.message);
      }
      String savedId = c.id;
      if (savedId.isEmpty && hasilC.data.containsKey('id')) {
        savedId = AFconvert.keString(hasilC.data['id']);
      }
      c.id = savedId;
      formItem.existingId = savedId;
      savedList.add(c);
    }
    return savedList;
  }

  void hitungTotalPhk([String? _]) {
    int kalkulasi = sertakanKalkulasiPhk.value
        ? (AFconvert.keInt(txtKompensasi.text) +
           AFconvert.keInt(txtPesangon.text) +
           AFconvert.keInt(txtMasaKerja.text) +
           AFconvert.keInt(txtUangPisah.text) +
           AFconvert.keInt(txtSisaCutiJumlah.text))
        : 0;

    int penghasilan = 0;
    int potongan = 0;
    bool anySelected = false;
    for (final formItem in listPayrollPhkForms) {
      if (formItem.isSelected.value) {
        anySelected = true;
        formItem.hitungTotal();
        penghasilan += formItem.totalPenghasilan.value;
        potongan += formItem.totalPotongan.value;
      }
    }
    sertakanPayrollPhk.value = anySelected;

    totalPhkKalkulasi.value = kalkulasi;
    totalPenghasilanPayroll.value = penghasilan;
    totalPotonganPayroll.value = potongan;
    totalPhkDiterima.value = kalkulasi + (penghasilan - potongan);
    if (listPayrollPhkForms.isNotEmpty) {
      txtPayrollPhkTotalDiterima.text = listPayrollPhkForms.first.txtTotalDiterima.text;
    } else {
      txtPayrollPhkTotalDiterima.text = AFconvert.matNumber(penghasilan - potongan);
    }
  }

  late TextEditingController txtPayrollPhkTglAwal, txtPayrollPhkTglAkhir, txtPayrollPhkTglGajiAwal, txtPayrollPhkTglGajiAkhir, txtPayrollPhkGaji, txtPayrollPhkKenaikanGaji, txtPayrollPhkHariMakan, txtPayrollPhkUangMakanHarian,
      txtPayrollPhkUangMakanJumlah, txtPayrollPhkOvertimeFjg, txtPayrollPhkOvertimeCus, txtPayrollPhkMedical, txtPayrollPhkThr,
      txtPayrollPhkBonus, txtPayrollPhkInsentif, txtPayrollPhkTelkomsel, txtPayrollPhkLain, txtPayrollPhkPot25hari,
      txtPayrollPhkPot25jumlah, txtPayrollPhkPotTelepon, txtPayrollPhkPotBensin, txtPayrollPhkPotKas, txtPayrollPhkPotCicilan,
      txtPayrollPhkPotBpjs, txtPayrollPhkPotCutiHari, txtPayrollPhkPotCutiJumlah, txtPayrollPhkPotLain, txtPayrollPhkPotKompensasiJam,
      txtPayrollPhkPotKompensasiJumlah, txtPayrollPhkTotalDiterima, txtPayrollPhkKeterangan;
  Agama agama = Agama();
  Area area = Area();
  Divisi divisi = Divisi();
  Jabatan jabatan = Jabatan();
  Pendidikan pendidikan = Pendidikan();
  StatusKerja statusKerja = StatusKerja();
  StatusKerja statusKerjaPerjanjian = StatusKerja();
  Training? trainingTerpilih;
  StatusPhk statusPhk = StatusPhk();
  Ptkp ptkp = Ptkp();

  String kawin = '';
  String kelamin = '';
  String aktif = '';
  bool? staf = true;
  bool? manajemen = false;
  String keluargaHubungan = '';

  late Opsi filterTahun;
  late Opsi tahunPhk;
  late Opsi bulanPhk;
  late List<Opsi> listTahun;
  List<Opsi> listTraining = [];
  List<Opsi> listBulan = mapBulan.entries.map((e) => Opsi(value: e.key.toString(), label: e.value)).toList();

  // Field untuk dialog download Excel Payroll per periode
  Opsi payrollBulanAwal = Opsi(value: '1', label: 'JANUARI');
  Opsi payrollBulanAkhir = Opsi(value: '12', label: 'DESEMBER');
  late Opsi payrollTahunAwal;
  late Opsi payrollTahunAkhir;


  Map<int, bool> bulanTerpilih = {
    1: false,
    2: false,
    3: false,
    4: false,
    5: false,
    6: false,
    7: false,
    8: false,
    9: false,
    10: false,
    11: false,
    12: false,
  };

  Map<String, String> mapKeluargaHubungan = {
    'S' : 'Suami',
    'I' : 'Istri',
    'A' : 'Anak',
    'M' : 'Menantu',
    'C' : 'Cucu',
    'O' : 'Orang Tua',
    'T' : 'Mertua',
    'F' : 'Famili Lain',
  };

  bool payrollPhkMakanHarian = true;

  Future<void> loadDataBeranda() async {
    isLoadingBeranda = true;
    update(['ulang_tahun', 'beranda']);
    try {
      var hasil = await _repo.ulangTahun(bulan: _now.month);
      if (hasil.success) {
        listUlangTahun.clear();
        for (var u in hasil.daftar) {
          if (u is Map) {
            listUlangTahun.add(Karyawan(
              id: AFconvert.keString(u['id']),
              nama: AFconvert.keString(u['nama']),
              tanggalLahir: AFconvert.keTanggal(u['tanggal_lahir']),
            ));
          }
        }

        listUlangTahun.sort((a, b) {
          int dayA = a.tanggalLahir?.day ?? 0;
          int dayB = b.tanggalLahir?.day ?? 0;
          return dayA.compareTo(dayB);
        });
      }
    } finally {
      isLoadingBeranda = false;
      update(['ulang_tahun', 'beranda']);
    }
  }

  Future<void> loadDemografi({bool force = false}) async {
    if (isDemografiLoaded && !force) return;
    isLoadingDemografi = true;
    update(['demografi']);
    try {
      var hasil = await _repo.demografi();
      if (hasil.success) {
        demografiTotalKaryawanPerArea.clear();
        totalKaryawanPerKelamin.clear();
        totalKaryawanPerKawin.clear();
        totalKaryawanPerAgama.clear();
        totalKaryawanPerPendidikan.clear();
        totalKaryawanPerUsia.clear();

        var data = hasil.data;
        if (data.isNotEmpty) {
          if (data['total_per_area'] is Map) {
            (data['total_per_area'] as Map).forEach((k, v) {
              demografiTotalKaryawanPerArea[AFconvert.keString(k)] = AFconvert.keInt(v);
            });
          }

          void parseNestedMap(dynamic source, Map<String, Map<String, int>> target) {
            if (source is Map) {
              source.forEach((k1, v1) {
                String key1 = AFconvert.keString(k1);
                target[key1] = {};
                if (v1 is Map) {
                  v1.forEach((k2, v2) {
                    target[key1]![AFconvert.keString(k2)] = AFconvert.keInt(v2);
                  });
                }
              });
            }
          }

          parseNestedMap(data['total_per_kelamin'], totalKaryawanPerKelamin);
          parseNestedMap(data['total_per_kawin'], totalKaryawanPerKawin);
          parseNestedMap(data['total_per_agama'], totalKaryawanPerAgama);
          parseNestedMap(data['total_per_pendidikan'], totalKaryawanPerPendidikan);
          parseNestedMap(data['total_per_usia'], totalKaryawanPerUsia);

          isDemografiLoaded = true;
        }
      }
    } finally {
      isLoadingDemografi = false;
      update(['demografi']);
    }
  }

  Future<void> loadKaryawans() async {
    gridStateManager?.setShowLoading(true);
    isLoadingKaryawan.value = true;
    update(['summary_karyawan']);
    try {
      var hasil = await _repo.findAllChunked(
        isStaf: filterStaf.value,
        area: filterArea.value,
        statusKerja: filterStatusKerja.value,
      );
      if (hasil.success) {
        List<Karyawan> tempKaryawans = [];
        totalKaryawanPerArea.clear();
        totalKaryawanPerStatuskerjaPerArea.clear();

        for (var data in hasil.daftar) {
          var k = Karyawan.fromMap(data);
          tempKaryawans.add(k);

          if (totalKaryawanPerArea.containsKey('TOTAL KARYAWAN')) {
            totalKaryawanPerArea['TOTAL KARYAWAN'] =
                totalKaryawanPerArea['TOTAL KARYAWAN']! + 1;
          } else {
            totalKaryawanPerArea['TOTAL KARYAWAN'] = 1;
          }
          if (totalKaryawanPerArea.containsKey(k.area.kode)) {
            totalKaryawanPerArea[k.area.kode] =
                totalKaryawanPerArea[k.area.kode]! + 1;
          } else {
            totalKaryawanPerArea[k.area.kode] = 1;
          }

          if (!totalKaryawanPerStatuskerjaPerArea
              .containsKey(k.statusKerja.nama)) {
            totalKaryawanPerStatuskerjaPerArea[k.statusKerja.nama] = {};
            totalKaryawanPerStatuskerjaPerArea[k.statusKerja.nama]![
                'TOTAL KARYAWAN'] = 0;
          }
          if (totalKaryawanPerStatuskerjaPerArea[k.statusKerja.nama]!
              .containsKey(k.area.kode)) {
            totalKaryawanPerStatuskerjaPerArea[k.statusKerja.nama]![
                k.area.kode] = totalKaryawanPerStatuskerjaPerArea[
                    k.statusKerja.nama]![k.area.kode]! +
                1;
          } else {
            totalKaryawanPerStatuskerjaPerArea[k.statusKerja.nama]![
                k.area.kode] = 1;
          }
          totalKaryawanPerStatuskerjaPerArea[k.statusKerja.nama]![
              'TOTAL KARYAWAN'] = totalKaryawanPerStatuskerjaPerArea[
                  k.statusKerja.nama]!['TOTAL KARYAWAN']! +
              1;
        }
        listKaryawan.assignAll(tempKaryawans);
        isKaryawanLoaded = true;
        karyawanVersion.value++;
      }
    } finally {
      isLoadingKaryawan.value = false;
      gridStateManager?.setShowLoading(false);
      update(['summary_karyawan']);
    }
  }

  Future<void> loadCalonKaryawans() async {
    isLoadingCalon.value = true;
    gridCalonStateManager?.setShowLoading(true);
    try {
      var hasil = await _repo.calonFindAll(isStaf: filterStaf.value, area: filterArea.value);
      if (hasil.success) {
        List<Karyawan> tempCalon = [];
        totalCalonKaryawanPerArea.clear();
        for (var data in hasil.daftar) {
          var k = Karyawan.fromMap(data);
          tempCalon.add(k);
          if(filterArea.value == '') {
            if (totalCalonKaryawanPerArea.containsKey('TOTAL KARYAWAN')) {
              totalCalonKaryawanPerArea['TOTAL KARYAWAN'] = totalCalonKaryawanPerArea['TOTAL KARYAWAN']! + 1;
            } else {
              totalCalonKaryawanPerArea['TOTAL KARYAWAN'] = 1;
            }
          }
          if (totalCalonKaryawanPerArea.containsKey(k.area.kode)) {
            totalCalonKaryawanPerArea[k.area.kode] = totalCalonKaryawanPerArea[k.area.kode]! + 1;
          } else {
            totalCalonKaryawanPerArea[k.area.kode] = 1;
          }
        }
        listCalonKaryawan.assignAll(tempCalon);
        isCalonLoaded = true;
        update(['summary_calon']);
      }
    } finally {
      isLoadingCalon.value = false;
      gridCalonStateManager?.setShowLoading(false);
    }
  }

  Future<void> loadMantanKaryawans() async {
    isLoadingMantan.value = true;
    gridMantanStateManager?.setShowLoading(true);
    try {
      var hasil = await _repo.mantanFindAll(isStaf: filterStaf.value);
      if (hasil.success) {
        listMantanKaryawan.assignAll(hasil.daftar.map<Karyawan>((data) => Karyawan.fromMap(data)).toList());
        isMantanLoaded = true;
      }
    } finally {
      isLoadingMantan.value = false;
      gridMantanStateManager?.setShowLoading(false);
    }
  }

  Future<void> loadKeluargas() async {
    listKeluarga.clear();
    var hasil = await _repo.keluargaFindAll(current.id);
    if (hasil.success) {
      for (var data in hasil.daftar) {
        listKeluarga.add(KeluargaKaryawan.fromMap(data));
      }
    }
    update(['detail_karyawan']);
  }

  Future<void> loadKontaks() async {
    listKontak.clear();
    var hasil = await _repo.kontakKeluargaFindAll(current.id);
    if (hasil.success) {
      for (var data in hasil.daftar) {
        listKontak.add(KeluargaKontak.fromMap(data));
      }
    }
    update(['detail_karyawan']);
  }

  Future<void> loadTrainings() async {
    TrainingRepository repo = TrainingRepository();
    var hasil = await repo.findAll();
    
      if(hasil.success) {

      listTraining.clear();
      for (var data in hasil.daftar) {
        listTraining.add(
          Opsi(value: AFconvert.keString(data['id']), label: data['nama'], data: data),
        );
      }
    }
  }

  Future<void> loadTrainingKaryawan() async {
    listTrainingKaryawan.clear();
    var hasil = await _repo.trainingKaryawanFindAll(current.id.toString());
    if (hasil.success) {
      for (var data in hasil.daftar) {
        listTrainingKaryawan.add(TrainingKaryawan.fromMap(data));
      }
    }
    update(['detail_karyawan']);
  }

  Future<void> loadPerjanjianKerjas() async {
    listPerjanjianKerja.clear();
    var hasil = await _repo.perjanjianKerjaFindAll(current.id);
    if (hasil.success) {
      for (var data in hasil.daftar) {
        listPerjanjianKerja.add(PerjanjianKerja.fromMap(data));
      }
    }
    update(['detail_karyawan']);
  }

  Future<void> loadTimelineMasakerja() async {
    listTimelineMasakerja.clear();
    var hasil = await _repo.timelineMasakerja(current.id);
    if (hasil.success) {
      for (var data in hasil.daftar) {
        listTimelineMasakerja.add(TimelineMasakerja.fromMap(data));
      }
    }
    update(['detail_karyawan']);
  }

  Future<void> loadUpahCurrent() async {
    if (current.id.isNotEmpty && (current.upah.id.isEmpty || (current.upah.gaji == 0 && current.upah.uangMakan == 0))) {
      try {
        UpahRepository upahRepo = UpahRepository();
        var hasil = await upahRepo.find(current.id);
        if (hasil.success && hasil.data.isNotEmpty) {
          current.upah = Upah.fromMap(hasil.data);
          update();
        }
      } catch (_) {}
    }
  }

  Future<void> loadPayrolls() async {
    isLoadingPayroll.value = true;
    try {
      listPayroll.clear();
      listCutiKaryawan.clear();
      totalHakCuti = 0;
      var cutiRepo = CutiRepository();

      final results = await Future.wait([
        _repo.payrollFindAll(id: current.id, tahun: filterTahun.value),
        cutiRepo.fetchInfo(karyawanId: current.id, tahun: filterTahun.value),
        cutiRepo.findAll(tahun: filterTahun.value, karyawanId: current.id),
      ]);

      final hasil = results[0];
      final hasilInfo = results[1];
      final hasilCuti = results[2];

      if (hasil.success) {
        for (var data in hasil.daftar) {
          listPayroll.add(Payroll.fromMap(data));
        }
      }

      if (hasilInfo.success && hasilInfo.data['kuota'] != null) {
        totalHakCuti = hasilInfo.data['kuota']['total_hak_cuti'] ?? 0;
        cutiMasalPotongJatah = hasilInfo.data['kuota']['cuti_masal_potong_jatah'] ?? true;
      }

      if (hasilCuti.success) {
        for (var data in hasilCuti.daftar) {
          listCutiKaryawan.add(Cuti.fromMap(data));
        }
      }

      update(['detail_karyawan']);
    } finally {
      isLoadingPayroll.value = false;
    }
  }

  void ubahForm(String id, String statusAktif) {
    if(statusAktif == 'P') {
      current = listCalonKaryawan.where((element) => element.id == id).first;
    } else if(statusAktif == 'N') {
      current = listMantanKaryawan.where((element) => element.id == id).first;
    } else {
      current = listKaryawan.where((element) => element.id == id).first;
    }
    txtId.text = current.id;
    txtNama.text = current.nama;
    txtNik.text = current.nik;
    txtTanggalMasuk.text = AFconvert.matYMD(current.tanggalMasuk);
    txtTanggalKeluar.text = AFconvert.matYMD(current.tanggalKeluar);
    txtNomorKk.text = current.nomorKk;
    txtNomorKtp.text = current.nomorKtp;
    txtNomorPaspor.text = current.nomorPaspor;
    txtNomorPwp.text = current.nomorPwp;
    txtTempatLahir.text = current.tempatLahir;
    txtTanggalLahir.text = AFconvert.matYMD(current.tanggalLahir);
    txtAlamatKtp.text = current.alamatKtp;
    txtAlamatTinggal.text = current.alamatTinggal;
    listTelepon.clear();
    if (current.telepon.isNotEmpty) {
      var parts = current.telepon.split(',');
      for (var p in parts) {
        var t = p.trim();
        if (t.isNotEmpty && !listTelepon.contains(t)) {
          listTelepon.add(t);
        }
      }
    }
    txtTelepon.text = '';
    listEmail.clear();
    if (current.email.isNotEmpty) {
      var parts = current.email.split(',');
      for (var p in parts) {
        var t = p.trim();
        if (t.isNotEmpty && !listEmail.contains(t)) {
          listEmail.add(t);
        }
      }
    }
    txtEmail.text = '';
    txtPendidikanAlmamater.text = current.pendidikanAlmamater;
    txtPendidikanJurusan.text = current.pendidikanJurusan;
    agama = current.agama;
    area = current.area;
    divisi = current.divisi;
    jabatan = current.jabatan;
    pendidikan = current.pendidikan;
    statusKerja = current.statusKerja;
    ptkp = current.ptkp;
    kawin = current.kawin;
    kelamin = current.kelamin;
    aktif = current.aktif;
    staf = current.staf;
    manajemen = current.manajemen;
    loadKeluargas();
    loadKontaks();
    loadPerjanjianKerjas();
    loadTrainingKaryawan();
    loadTimelineMasakerja();
    loadUpahCurrent();
    loadFormData();
    Get.toNamed(Rute.karyawanForm);
  }

  void payrollView(String id) {
    current = listKaryawan.firstWhereOrNull((element) => element.id == id) ??
        listMantanKaryawan.firstWhereOrNull((element) => element.id == id) ??
        listCalonKaryawan.firstWhereOrNull((element) => element.id == id) ??
        current;
    if (current.tanggalKeluar != null && current.aktif == 'N') {
      filterTahun = Opsi(value: '${current.tanggalKeluar!.year}', label: '${current.tanggalKeluar!.year}');
    } else {
      filterTahun = Opsi(value: '${DateTime.now().year}', label: '${DateTime.now().year}');
    }
    loadPayrolls();
    Get.toNamed(Rute.karyawanPayrollView);
  }

  Future<void> tambahData() async {
    try {
      if(area.id == '') {
        throw ValidationException('Silakan pilih area');
      }
      if(staf == null) {
        throw ValidationException('Silakan pilih jenis karyawan (staf atau non staf)');
      }
      if(aktif == '') {
        throw ValidationException('Silakan pilih status aktif');
      }
      if(txtNama.text.isEmpty) {
        throw ValidationException('Nama harus diisi');
      }
      if(txtTanggalMasuk.text.isEmpty) {
        throw ValidationException('Masa kerja harus diisi');
      }
      if(jabatan.id == '') {
        throw ValidationException('Silakan pilih jabatan');
      }
      if(txtNomorKtp.text.isEmpty) {
        throw ValidationException('Nomor KTP harus diisi');
      }
      if(txtTempatLahir.text.isEmpty || txtTanggalLahir.text.isEmpty) {
        throw ValidationException('Tempat & tanggal lahir harus diisi');
      }
      if(txtAlamatKtp.text.isEmpty) {
        throw ValidationException('Alamat sesuai KTP harus diisi');
      }
      String teleponValue = getTeleponString();
      if(teleponValue.isEmpty) {
        throw ValidationException('Nomor telepon harus diisi');
      }
      if(kawin == '') {
        throw ValidationException('Silakan isi status kawin');
      }
      if(kelamin == '') {
        throw ValidationException('Silakan pilih jenis kelamin');
      }
      var a = Karyawan(
        nama: txtNama.text,
        nik: txtNik.text,
        nomorKtp: txtNomorKtp.text,
        tanggalMasuk: AFconvert.keTanggal('${txtTanggalMasuk.text} 08:00:00'),
        tempatLahir: txtTempatLahir.text,
        tanggalLahir: AFconvert.keTanggal('${txtTanggalLahir.text} 08:00:00'),
        alamatKtp: txtAlamatKtp.text,
        alamatTinggal: txtAlamatTinggal.text,
        telepon: teleponValue,
        email: getEmailString(),
        kawin: kawin,
        kelamin: kelamin,
        nomorKk: txtNomorKk.text,
        nomorPaspor: txtNomorPaspor.text,
        nomorPwp: txtNomorPwp.text,
        pendidikanAlmamater: txtPendidikanAlmamater.text,
        pendidikanJurusan: txtPendidikanJurusan.text,
        aktif: aktif,
        staf: staf ?? true,
        manajemen: manajemen ?? false,
      );
      a.agama = agama;
      a.area = area;
      a.jabatan = jabatan;
      a.divisi = divisi;
      a.pendidikan = pendidikan;
      a.statusKerja = statusKerja;
      a.ptkp = ptkp;

      AFwidget.loading();
      var hasil = await _repo.create(a.toMap());
      Get.back();
      if(hasil.success) {
        try {
          String newKaryawanId = AFconvert.keString(hasil.data['id']);
          UpahRepository upahRepo = UpahRepository();
          await upahRepo.create(newKaryawanId, {
            'id': '',
            'karyawan_id': newKaryawanId,
            'gaji': AFconvert.keString(AFconvert.keInt(txtGaji.text)),
            'uang_makan': AFconvert.keString(AFconvert.keInt(txtUangMakan.text)),
            'makan_harian': upahMakanHarian == true ? 'Y' : 'N',
            'overtime': upahOvertime == true ? 'Y' : 'N',
          });
        } catch (e) {
          debugPrint('Gagal inisialisasi upah: $e');
        }
        loadKaryawans();
        authControl.karyawanUpdateTrigger.value++;
        loadCalonKaryawans();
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
        throw ValidationException('ID harus diisi');
      }
      if(txtNama.text.isEmpty) {
        throw ValidationException('Nama harus diisi');
      }
      if(txtTanggalMasuk.text.isEmpty) {
        throw ValidationException('Masa kerja harus diisi');
      }
      if(area.id == '') {
        throw ValidationException('Silakan pilih area');
      }
      if(divisi.id == '') {
        throw ValidationException('Silakan pilih divisi');
      }
      if(jabatan.id == '') {
        throw ValidationException('Silakan pilih jabatan');
      }
      if(txtNomorKtp.text.isEmpty) {
        throw ValidationException('Nomor KTP harus diisi');
      }
      if(txtTempatLahir.text.isEmpty || txtTanggalLahir.text.isEmpty) {
        throw ValidationException('Tempat & tanggal lahir harus diisi');
      }
      if(txtAlamatKtp.text.isEmpty) {
        throw ValidationException('Alamat sesuai KTP harus diisi');
      }
      String teleponValue = getTeleponString();
      if(teleponValue.isEmpty) {
        throw ValidationException('Nomor telepon harus diisi');
      }
      if(kawin == '') {
        throw ValidationException('Silakan isi status kawin');
      }
      if(staf == null) {
        throw ValidationException('Silakan pilih jenis karyawan (staf atau non staf)');
      }
      if(aktif == '') {
        throw ValidationException('Silakan pilih status aktif');
      }
      if(kelamin == '') {
        throw ValidationException('Silakan pilih jenis kelamin');
      }
      if(statusKerja.id == '') {
        throw ValidationException('Silakan pilih status karyawan');
      }
      var a = Karyawan(
        id: txtId.text,
        nama: txtNama.text,
        nik: txtNik.text,
        nomorKtp: txtNomorKtp.text,
        tanggalMasuk: AFconvert.keTanggal('${txtTanggalMasuk.text} 08:00:00'),
        tempatLahir: txtTempatLahir.text,
        tanggalLahir: AFconvert.keTanggal('${txtTanggalLahir.text} 08:00:00'),
        alamatKtp: txtAlamatKtp.text,
        alamatTinggal: txtAlamatTinggal.text,
        telepon: teleponValue,
        email: getEmailString(),
        kawin: kawin,
        kelamin: kelamin,
        nomorKk: txtNomorKk.text,
        nomorPaspor: txtNomorPaspor.text,
        nomorPwp: txtNomorPwp.text,
        pendidikanAlmamater: txtPendidikanAlmamater.text,
        pendidikanJurusan: txtPendidikanJurusan.text,
        aktif: aktif,
        staf: staf ?? true,
        manajemen: manajemen ?? false,
      );
      a.agama = agama;
      a.area = area;
      a.jabatan = jabatan;
      a.divisi = divisi;
      a.pendidikan = pendidikan;
      a.statusKerja = statusKerja;
      a.ptkp = ptkp;

      AFwidget.loading();
      var hasil = await _repo.update(a.id, a.toMap());
      Get.back();
      if(hasil.success) {
        loadKaryawans();
        authControl.karyawanUpdateTrigger.value++;
        loadCalonKaryawans();
        loadMantanKaryawans();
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
        throw ValidationException('ID Karyawan null');
      }
      AFwidget.loading();
      var hasil = await _repo.delete(id);
      Get.back();
      if(hasil.success) {
        loadKaryawans();
        authControl.karyawanUpdateTrigger.value++;
        loadCalonKaryawans();
        loadMantanKaryawans();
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

  Future<void> simpanKeluargaData() async {
    try {
      if(current.id.isEmpty) {
        throw ValidationException('ID Karyawan tidak ditemukan');
      }
      if(txtKeluargaNama.text.isEmpty) {
        throw ValidationException('Nama harus diisi');
      }
      if(keluargaHubungan == '') {
        throw ValidationException('Silakan pilih hubungan keluarga dengan karyawan');
      }
      if(txtKeluargaTempatLahir.text.isEmpty || txtKeluargaTanggalLahir.text.isEmpty) {
        throw ValidationException('Tempat & tanggal lahir harus diisi');
      }
      var a = KeluargaKaryawan(
        id: txtKeluargaId.text,
        nama: txtKeluargaNama.text,
        nomorKtp: txtKeluargaNomorKtp.text,
        tempatLahir: txtKeluargaTempatLahir.text,
        tanggalLahir: AFconvert.keTanggal('${txtKeluargaTanggalLahir.text} 08:00:00'),
        telepon: txtKeluargaTelepon.text,
        email: txtKeluargaEmail.text,
        hubungan: keluargaHubungan,
      );
      a.karyawan = current;

      AFwidget.loading();
      var hasil = txtKeluargaId.text == ''
          ? await _repo.keluargaCreate(a.karyawan.id, a.toMap())
          : await _repo.keluargaUpdate(a.karyawan.id, a.toMap());
      Get.back();
      if(hasil.success) {
        loadKeluargas();
        loadKaryawans();
        authControl.karyawanUpdateTrigger.value++;
        Get.back();
        AFwidget.snackbar(hasil.message);
      } else {
        AFwidget.formWarning(label: hasil.message);
      }
    } catch (er) {
      AFwidget.formWarning(label: '$er');
    }
  }

  Future<void> hapusKeluargaData(String keluargaId) async {
    try {
      if(current.id == '') {
        throw ValidationException('ID karyawan null');
      }
      if(keluargaId == '') {
        throw ValidationException('ID keluarga null');
      }
      AFwidget.loading();
      var hasil = await _repo.keluargaDelete(current.id, keluargaId);
      Get.back();
      if(hasil.success) {
        loadKeluargas();
        loadKaryawans();
        authControl.karyawanUpdateTrigger.value++;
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

  Future<void> simpanKontakData() async {
    try {
      if(current.id.isEmpty) {
        throw ValidationException('ID Karyawan tidak ditemukan');
      }
      if(txtKontakTelepon.text.isEmpty) {
        throw ValidationException('Nomor Telepon harus diisi');
      }
      if(txtKontakNama.text.isEmpty) {
        throw ValidationException('Keterangan harus diisi');
      }
      var a = KeluargaKontak(
        id: txtKontakId.text,
        nama: txtKontakNama.text,
        telepon: txtKontakTelepon.text,
        email: txtKontakEmail.text,
      );
      a.karyawan = current;

      AFwidget.loading();
      var hasil = txtKontakId.text == ''
          ? await _repo.kontakKeluargaCreate(a.karyawan.id, a.toMap())
          : await _repo.kontakKeluargaUpdate(a.karyawan.id, a.toMap());
      Get.back();
      if(hasil.success) {
        loadKontaks();
        Get.back();
        AFwidget.snackbar(hasil.message);
      } else {
        AFwidget.formWarning(label: hasil.message);
      }
    } catch (er) {
      AFwidget.formWarning(label: '$er');
    }
  }

  Future<void> hapusKontakData(String kontakId) async {
    try {
      if(current.id == '') {
        throw ValidationException('ID karyawan null');
      }
      if(kontakId == '') {
        throw ValidationException('ID kontak keluarga null');
      }
      AFwidget.loading();
      var hasil = await _repo.kontakKeluargaDelete(current.id, kontakId);
      Get.back();
      if(hasil.success) {
        loadKontaks();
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

  Future<Opsi?> pilihTraining({String value = ''}) async {
    if (listTraining.isEmpty) {
      await loadTrainings();
    }
    var a = await AFcombobox.bottomSheet(
      listOpsi: listTraining,
      valueSelected: value,
      judul: 'Pilih Training - Meeting - Pameran - Tugas LN',
    );
    return a;
  }

  Future<void> simpanTrainingKaryawanData() async {
    try {
      if(current.id.isEmpty) {
        throw ValidationException('ID Karyawan tidak ditemukan');
      }
      if(trainingTerpilih == null) {
        throw ValidationException('Silakan pilih Training');
      }

      Map<String, dynamic> body = {
        'id': txtTrainingKaryawanId.text,
        'karyawan_id': current.id,
        'training_id': trainingTerpilih!.id,
        'tanggal_awal': txtTrainingKaryawanTanggalAwal.text,
        'tanggal_akhir': txtTrainingKaryawanTanggalAkhir.text,
        'keterangan': txtTrainingKaryawanKeterangan.text,
      };

      AFwidget.loading();
      var hasil = body['id'] == ''
          ? await _repo.trainingKaryawanCreate(body)
          : await _repo.trainingKaryawanUpdate(body);
      Get.back();

      if(hasil.success) {
        loadTrainingKaryawan();
        Get.back();
        AFwidget.snackbar(hasil.message);
      } else {
        AFwidget.formWarning(label: hasil.message);
      }
    } catch (er) {
      AFwidget.formWarning(label: '$er');
    }
  }

  Future<void> hapusTrainingKaryawanData(String id) async {
    AFwidget.loading();
    var hasil = await _repo.trainingKaryawanDelete(id);
    Get.back();
    if(hasil.success) {
      Get.back();
      AFwidget.snackbar(hasil.message);
      loadTrainingKaryawan();
    } else {
      AFwidget.formWarning(label: hasil.message);
    }
  }

  Future<void> simpanPerjanjianData() async {
    try {
      if(current.id.isEmpty) {
        throw ValidationException('ID Karyawan tidak ditemukan');
      }
      if(txtPerjanjianNomor.text.isEmpty) {
        throw ValidationException('Nomor perjanjian kerja harus diisi');
      }
      if(txtPerjanjianTglAwal.text.isEmpty) {
        throw ValidationException('Tanggal awal harus diisi');
      }
      if(statusKerjaPerjanjian.id == '') {
        throw ValidationException('Silakan pilih status');
      }

      var a = PerjanjianKerja(
        id: txtPerjanjianId.text,
        nomor: txtPerjanjianNomor.text,
        tanggalAwal: AFconvert.keTanggal('${txtPerjanjianTglAwal.text} 08:00:00'),
        tanggalAKhir: txtPerjanjianTglAkhir.text.isNotEmpty ? AFconvert.keTanggal('${txtPerjanjianTglAkhir.text} 08:00:00') : null,
      );
      a.karyawan = current;
      a.statusKerja = statusKerjaPerjanjian;

      AFwidget.loading();
      var hasil = txtPerjanjianId.text == ''
          ? await _repo.perjanjianKerjaCreate(a.karyawan.id, a.toMap())
          : await _repo.perjanjianKerjaUpdate(a.karyawan.id, a.toMap());
      Get.back();
      if(hasil.success) {
        statusKerja = a.statusKerja;
        loadPerjanjianKerjas();
    loadTrainingKaryawan();
        loadTimelineMasakerja();
        loadKaryawans();
        authControl.karyawanUpdateTrigger.value++;
        Get.back();
        AFwidget.snackbar(hasil.message);
      } else {
        AFwidget.formWarning(label: hasil.message);
      }
    } catch (er) {
      AFwidget.formWarning(label: '$er');
    }
  }

  Future<void> hapusPerjanjianData(String perjanjianKerjaid) async {
    try {
      if(current.id == '') {
        throw ValidationException('ID karyawan null');
      }
      if(perjanjianKerjaid == '') {
        throw ValidationException('ID perjanjian kerja null');
      }
      AFwidget.loading();
      var hasil = await _repo.perjanjianKerjaDelete(current.id, perjanjianKerjaid);
      Get.back();
      if(hasil.success) {
        loadPerjanjianKerjas();
    loadTrainingKaryawan();
        loadTimelineMasakerja();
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

  Future<void> simpanPhkData({bool skipKonfirmasi = false}) async {
    try {
      if(current.id.isEmpty) {
        throw ValidationException('ID Karyawan tidak ditemukan');
      }
      if(txtTanggalMasuk.text.isEmpty) {
        throw ValidationException('Tanggal awal masa kerja harus diisi');
      }
      if(txtTanggalKeluar.text.isEmpty) {
        throw ValidationException('Tanggal akhir masa kerja harus diisi');
      }
      if(statusPhk.id == '') {
        throw ValidationException('Silakan pilih status phk');
      }
      validatePayrollPhkPeriodes();

      // Cek apakah ada bagian yang awalnya memiliki data lalu di-uncheck
      if (!skipKonfirmasi && current.phk.id.isNotEmpty) {
        bool wasUangPhkAda = current.phk.uangPhkId.isNotEmpty || current.phk.uangPhk.id.isNotEmpty;
        bool wasPayrollPhkAda = originalPayrollPhkIds.isNotEmpty || current.phk.payrollPhks.isNotEmpty;
        bool isUangPhkUnchecked = wasUangPhkAda && !sertakanKalkulasiPhk.value;
        bool isPayrollPhkUnchecked = wasPayrollPhkAda && !sertakanPayrollPhk.value;

        if (isUangPhkUnchecked || isPayrollPhkUnchecked) {
          String bagian;
          if (isUangPhkUnchecked && isPayrollPhkUnchecked) {
            bagian = 'Kalkulasi PHK dan Payroll PHK';
          } else if (isUangPhkUnchecked) {
            bagian = 'Kalkulasi PHK';
          } else {
            bagian = 'Payroll PHK';
          }

          AFwidget.formWarning(
            label: 'Anda memilih untuk tidak menyertakan $bagian. Rincian data $bagian yang tersimpan sebelumnya akan dihapus. Tetap simpan perubahan?',
            ikon: Icons.warning_amber_rounded,
            warna: Colors.red,
            isKonfirmasi: true,
            labelBatal: 'Batal',
            labelYa: 'Ya, lanjutkan',
            aksi: () {
              Get.back();
              simpanPhkData(skipKonfirmasi: true);
            },
          );
          return;
        }
      }

      var a = Phk(
        id: current.phk.id,
        karyawanId: current.id,
        tanggalAwal: AFconvert.keTanggal('${txtTanggalMasuk.text} 08:00:00'),
        tanggalAKhir: AFconvert.keTanggal('${txtTanggalKeluar.text} 08:00:00'),
        keterangan: txtPhkKeterangan.text,
      );
      a.statusKerja = statusKerja;
      a.statusPhk = statusPhk;

      AFwidget.loading();

      // 1. Uang PHK (hanya dibuat/diupdate jika sertakanKalkulasiPhk diceklis)
      String uangPhkId = '';
      UangPhk2? b;
      if (sertakanKalkulasiPhk.value) {
        final selectedList = listPayrollPhkForms.where((e) => e.isSelected.value).toList();
        final firstPayroll = selectedList.isNotEmpty ? selectedList.first : null;
        b = UangPhk2(
          id: current.uangPhk.id,
          karyawanId: current.id,
          tahun: a.tanggalAKhir!.year,
          kompensasi: AFconvert.keInt(txtKompensasi.text),
          uangPisah: AFconvert.keInt(txtUangPisah.text),
          pesangon: AFconvert.keInt(txtPesangon.text),
          masaKerja: AFconvert.keInt(txtMasaKerja.text),
          sisaCutiHari: AFconvert.keInt(txtSisaCutiHari.text),
          sisaCutiJumlah: AFconvert.keInt(txtSisaCutiJumlah.text),
          lain: firstPayroll != null ? AFconvert.keInt(firstPayroll.txtLain.text) : 0,
          potKas: firstPayroll != null ? AFconvert.keInt(firstPayroll.txtPotKas.text) : 0,
          potCicilan: firstPayroll != null ? AFconvert.keInt(firstPayroll.txtPotCicilan.text) : 0,
          potCutiHari: firstPayroll != null ? AFconvert.keInt(firstPayroll.txtPotCutiHari.text) : 0,
          potCutiJumlah: firstPayroll != null ? AFconvert.keInt(firstPayroll.txtPotCutiJumlah.text) : 0,
          potLain: firstPayroll != null ? AFconvert.keInt(firstPayroll.txtPotLain.text) : 0,
          keterangan: txtPhkKeterangan.text,
          ketKompensasi: txtKetKompensasi.text,
          ketUangPisah: txtKetUangPisah.text,
          ketPesangon: txtKetPesangon.text,
          ketMasaKerja: txtKetMasaKerja.text,
          ketLain: txtKetLain.text,
          ketPotLain: txtKetPotLain.text,
        );

        UangPhkRepository repoUang = UangPhkRepository();
        var hasilB = current.uangPhk.id == ''
            ? await repoUang.create(b.toMap())
            : await repoUang.update(b.id, b.toMap());

        if (!hasilB.success) {
          Get.back();
          AFwidget.formWarning(label: hasilB.message);
          return;
        }

        uangPhkId = current.uangPhk.id;
        if (uangPhkId == '' && hasilB.data.containsKey('id')) {
          uangPhkId = AFconvert.keString(hasilB.data['id']);
        }
        b.id = uangPhkId;
      }
      a.uangPhkId = uangPhkId;

      // 2 & 3. Save PHK dan sinkronisasi per-item Payroll PHK
      List<PayrollPhk> savedPayrolls = [];
      dynamic hasilA;
      if (current.phk.id == '') {
        hasilA = await _repo.phkCreate(a.karyawanId, a.toMap());
        if (hasilA.success) {
          if (hasilA.data.containsKey('id')) {
            a.id = AFconvert.keString(hasilA.data['id']);
          }
          savedPayrolls = await syncPayrollPhkItems(a.id);
        }
      } else {
        savedPayrolls = await syncPayrollPhkItems(a.id);
        hasilA = await _repo.phkUpdate(a.karyawanId, a.toMap());
      }
      Get.back();
      if(hasilA.success) {
        if (b != null) {
          b.id = uangPhkId;
          a.uangPhk = b;
          current.uangPhk = b;
        } else {
          a.uangPhk = UangPhk2();
          current.uangPhk = UangPhk2();
        }
        if (savedPayrolls.isNotEmpty) {
          a.payrollPhks = savedPayrolls;
          current.payrollPhk = savedPayrolls.first;
          payrollPhk = savedPayrolls.first;
          originalPayrollPhkIds = savedPayrolls.map((e) => e.id).where((id) => id.isNotEmpty).toList();
          isPayrollPhkBaru.value = false;
        } else {
          a.payrollPhks = [];
          current.payrollPhk = PayrollPhk();
          payrollPhk = PayrollPhk();
          originalPayrollPhkIds = [];
          isPayrollPhkBaru.value = true;
        }
        current.phk = a;
        current.phkId = a.id;
        current.aktif = 'N';
        current.tanggalKeluar = a.tanggalAKhir;
        txtTanggalKeluar.text = AFconvert.matYMD(current.tanggalKeluar);
        loadTimelineMasakerja();
        update(['form_karyawan']);
        update(['detail_karyawan']);
        loadKaryawans();
        authControl.karyawanUpdateTrigger.value++;
        loadMantanKaryawans();
        Get.back();
        AFwidget.snackbar(hasilA.message);
      } else {
        AFwidget.formWarning(label: hasilA.message);
      }
    } catch (er) {
      AFwidget.formWarning(label: '$er');
    }
  }

  Future<void> hapusPhkData() async {
    try {
      if(current.id.isEmpty) {
        throw ValidationException('ID Karyawan tidak ditemukan');
      }
      if(current.phk.id.isEmpty) {
        throw ValidationException('ID PHK tidak ditemukan');
      }
      var hasil = await _repo.phkDelete(current.id, current.phk.id);
      if(hasil.success) {
        current.aktif = 'Y';
        current.tanggalKeluar = null;
        current.phkId = '';
        current.phk = Phk();
        current.uangPhk = UangPhk2();
        current.payrollPhk = PayrollPhk();
        payrollPhk = PayrollPhk();
        sertakanKalkulasiPhk.value = false;
        sertakanPayrollPhk.value = false;
        isPayrollPhkBaru.value = true;
        setPayrollPhkBaru();
        loadKaryawans();
        authControl.karyawanUpdateTrigger.value++;
        loadMantanKaryawans();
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

  Future<void> initPhkForm() async {
    txtPhkKeterangan.text = current.phk.keterangan;
    txtTanggalMasuk.text = AFconvert.matYMD(current.phk.tanggalAwal ?? current.tanggalMasuk);
    txtTanggalKeluar.text = AFconvert.matYMD(current.phk.tanggalAKhir ?? DateTime.now());
    statusPhk = current.phk.statusPhk;
    txtKompensasi.text = AFconvert.matNumber(current.uangPhk.kompensasi);
    txtKetKompensasi.text = current.uangPhk.ketKompensasi;
    txtUangPisah.text = AFconvert.matNumber(current.uangPhk.uangPisah);
    txtKetUangPisah.text = current.uangPhk.ketUangPisah;
    txtPesangon.text = AFconvert.matNumber(current.uangPhk.pesangon);
    txtKetPesangon.text = current.uangPhk.ketPesangon;
    txtMasaKerja.text = AFconvert.matNumber(current.uangPhk.masaKerja);
    txtKetMasaKerja.text = current.uangPhk.ketMasaKerja;
    txtSisaCutiHari.text = AFconvert.matNumber(current.uangPhk.sisaCutiHari);
    txtSisaCutiJumlah.text = AFconvert.matNumber(current.uangPhk.sisaCutiJumlah);
    txtKetLain.text = current.uangPhk.ketLain;
    txtKetPotLain.text = current.uangPhk.ketPotLain;

    _clearPayrollPhkForms();
    originalPayrollPhkIds.clear();

    if (current.aktif == 'Y' || current.phk.id.isEmpty) {
      sertakanKalkulasiPhk.value = false;
      expandKalkulasiPhk.value = false;
      sertakanPayrollPhk.value = false;
      isPayrollPhkBaru.value = true;
      setPayrollPhkBaru();
      final firstItem = PayrollPhkFormItem.baru(current, gunakanFallbackUangPhk: true);
      firstItem.isSelected.value = false;
      listPayrollPhkForms.add(firstItem);
    } else {
      sertakanKalkulasiPhk.value = current.phk.uangPhkId.isNotEmpty || current.phk.uangPhk.id.isNotEmpty;
      expandKalkulasiPhk.value = sertakanKalkulasiPhk.value;
      List<PayrollPhk> existingList = [];
      if (current.phk.payrollPhks.isNotEmpty) {
        existingList = List<PayrollPhk>.from(current.phk.payrollPhks);
      } else if (current.payrollPhk.id.isNotEmpty) {
        existingList = [current.payrollPhk];
      }

      sertakanPayrollPhk.value = existingList.isNotEmpty;

      if (existingList.isNotEmpty) {
        originalPayrollPhkIds = existingList.map((e) => e.id).where((id) => id.isNotEmpty).toList();
        payrollPhk = existingList.first;
        isPayrollPhkBaru.value = false;
        isiFormPayrollPhk(existingList.first);
        for (int i = 0; i < existingList.length; i++) {
          listPayrollPhkForms.add(
            PayrollPhkFormItem.fromPayrollPhk(
              existingList[i],
              current,
              uangPhkFallback: i == 0 ? current.uangPhk : null,
            ),
          );
        }
      } else {
        isPayrollPhkBaru.value = true;
        setPayrollPhkBaru();
        final firstItem = PayrollPhkFormItem.baru(current, gunakanFallbackUangPhk: true);
      firstItem.isSelected.value = false;
      listPayrollPhkForms.add(firstItem);
      }
    }
    await loadHistoryPhk();
    hitungTotalPhk();
    update();
  }

  Future<void> loadHistoryPhk() async {
    try {
      if (current.id.isEmpty) {
        listHistoryPhk.clear();
        return;
      }
      var hasil = await _repo.phkFindAll(current.id);
      List<dynamic> listRaw = hasil.daftar.isNotEmpty
          ? hasil.daftar
          : (hasil.data.containsKey('data') && hasil.data['data'] is List ? hasil.data['data'] as List : []);
      if (listRaw.isNotEmpty) {
        List<Phk> semua = listRaw.map((x) => Phk.fromMap(x as Map<String, dynamic>)).toList();
        if (current.aktif == 'Y') {
          // Karyawan aktif, semua record PHK di database adalah riwayat masa lalu (history)
          listHistoryPhk.value = semua;
        } else {
          // Karyawan non-aktif, phk aktif adalah yang digunakan saat ini
          final activePhkId = current.phkId.isNotEmpty ? current.phkId : current.phk.id;
          if (activePhkId.isNotEmpty) {
            listHistoryPhk.value = semua.where((p) => p.id != activePhkId).toList();
          } else {
            listHistoryPhk.value = semua;
          }
        }
      } else {
        listHistoryPhk.clear();
      }
    } catch (_) {
      listHistoryPhk.clear();
    }
  }

  Future<bool> hapusHistoryPhk(String phkId) async {
    try {
      AFwidget.loading();
      var hasil = await _repo.phkHapus(current.id, phkId);
      Get.back(); // close loading
      if (hasil.success) {
        AFwidget.snackbar('Data riwayat PHK berhasil dihapus');
        await loadHistoryPhk();
        loadTimelineMasakerja();
        return true;
      } else {
        AFwidget.formWarning(label: hasil.message);
        return false;
      }
    } catch (e) {
      Get.back();
      AFwidget.formWarning(label: '$e');
      return false;
    }
  }

  Future<void> initHistoryPhkForm(Phk targetPhk) async {
    txtPhkKeterangan.text = targetPhk.keterangan;
    txtTanggalMasuk.text = AFconvert.matYMD(targetPhk.tanggalAwal ?? current.tanggalMasuk);
    txtTanggalKeluar.text = AFconvert.matYMD(targetPhk.tanggalAKhir ?? DateTime.now());
    statusPhk = targetPhk.statusPhk;
    statusKerja = targetPhk.statusKerja.id.isNotEmpty ? targetPhk.statusKerja : current.statusKerja;
    txtKompensasi.text = AFconvert.matNumber(targetPhk.uangPhk.kompensasi);
    txtKetKompensasi.text = targetPhk.uangPhk.ketKompensasi;
    txtUangPisah.text = AFconvert.matNumber(targetPhk.uangPhk.uangPisah);
    txtKetUangPisah.text = targetPhk.uangPhk.ketUangPisah;
    txtPesangon.text = AFconvert.matNumber(targetPhk.uangPhk.pesangon);
    txtKetPesangon.text = targetPhk.uangPhk.ketPesangon;
    txtMasaKerja.text = AFconvert.matNumber(targetPhk.uangPhk.masaKerja);
    txtKetMasaKerja.text = targetPhk.uangPhk.ketMasaKerja;
    txtSisaCutiHari.text = AFconvert.matNumber(targetPhk.uangPhk.sisaCutiHari);
    txtSisaCutiJumlah.text = AFconvert.matNumber(targetPhk.uangPhk.sisaCutiJumlah);
    txtKetLain.text = targetPhk.uangPhk.ketLain;
    txtKetPotLain.text = targetPhk.uangPhk.ketPotLain;

    _clearPayrollPhkForms();
    originalPayrollPhkIds.clear();

    sertakanKalkulasiPhk.value = targetPhk.uangPhkId.isNotEmpty || targetPhk.uangPhk.id.isNotEmpty;
    expandKalkulasiPhk.value = sertakanKalkulasiPhk.value;
    List<PayrollPhk> existingList = List<PayrollPhk>.from(targetPhk.payrollPhks);
    sertakanPayrollPhk.value = existingList.isNotEmpty;

    if (existingList.isNotEmpty) {
      originalPayrollPhkIds = existingList.map((e) => e.id).where((id) => id.isNotEmpty).toList();
      payrollPhk = existingList.first;
      isPayrollPhkBaru.value = false;
      isiFormPayrollPhk(existingList.first);
      for (int i = 0; i < existingList.length; i++) {
        listPayrollPhkForms.add(
          PayrollPhkFormItem.fromPayrollPhk(
            existingList[i],
            current,
            uangPhkFallback: i == 0 ? targetPhk.uangPhk : null,
          ),
        );
      }
    } else {
      isPayrollPhkBaru.value = true;
      setPayrollPhkBaru();
      final firstItem = PayrollPhkFormItem.baru(current, gunakanFallbackUangPhk: true);
      firstItem.isSelected.value = false;
      listPayrollPhkForms.add(firstItem);
    }
    hitungTotalPhk();
    update();
  }

  Future<void> simpanHistoryPhkData(Phk targetPhk, {bool skipKonfirmasi = false}) async {
    try {
      if (current.id.isEmpty) {
        throw ValidationException('ID Karyawan tidak ditemukan');
      }
      if (txtTanggalMasuk.text.isEmpty) {
        throw ValidationException('Tanggal awal masa kerja harus diisi');
      }
      if (txtTanggalKeluar.text.isEmpty) {
        throw ValidationException('Tanggal akhir masa kerja harus diisi');
      }
      if (statusPhk.id == '') {
        throw ValidationException('Silakan pilih status phk');
      }
      validatePayrollPhkPeriodes();

      // Cek apakah ada bagian yang awalnya memiliki data lalu di-uncheck
      if (!skipKonfirmasi && targetPhk.id.isNotEmpty) {
        bool wasUangPhkAda = targetPhk.uangPhkId.isNotEmpty || targetPhk.uangPhk.id.isNotEmpty;
        bool wasPayrollPhkAda = originalPayrollPhkIds.isNotEmpty || targetPhk.payrollPhks.isNotEmpty;
        bool isUangPhkUnchecked = wasUangPhkAda && !sertakanKalkulasiPhk.value;
        bool isPayrollPhkUnchecked = wasPayrollPhkAda && !sertakanPayrollPhk.value;

        if (isUangPhkUnchecked || isPayrollPhkUnchecked) {
          String bagian;
          if (isUangPhkUnchecked && isPayrollPhkUnchecked) {
            bagian = 'Kalkulasi PHK dan Payroll PHK';
          } else if (isUangPhkUnchecked) {
            bagian = 'Kalkulasi PHK';
          } else {
            bagian = 'Payroll PHK';
          }

          AFwidget.formWarning(
            label: 'Anda memilih untuk tidak menyertakan $bagian. Rincian data $bagian yang tersimpan sebelumnya akan dihapus. Tetap simpan perubahan?',
            ikon: Icons.warning_amber_rounded,
            warna: Colors.red,
            isKonfirmasi: true,
            labelBatal: 'Batal',
            labelYa: 'Ya, lanjutkan',
            aksi: () {
              Get.back();
              simpanHistoryPhkData(targetPhk, skipKonfirmasi: true);
            },
          );
          return;
        }
      }

      var a = Phk(
        id: targetPhk.id,
        karyawanId: current.id,
        tanggalAwal: AFconvert.keTanggal('${txtTanggalMasuk.text} 08:00:00'),
        tanggalAKhir: AFconvert.keTanggal('${txtTanggalKeluar.text} 08:00:00'),
        keterangan: txtPhkKeterangan.text,
      );
      a.statusKerja = statusKerja.id.isNotEmpty ? statusKerja : targetPhk.statusKerja;
      a.statusPhk = statusPhk;

      AFwidget.loading();

      // 1. Uang PHK
      String uangPhkId = '';
      UangPhk2? b;
      if (sertakanKalkulasiPhk.value) {
        final selectedList = listPayrollPhkForms.where((e) => e.isSelected.value).toList();
        final firstPayroll = selectedList.isNotEmpty ? selectedList.first : null;
        b = UangPhk2(
          id: targetPhk.uangPhk.id,
          karyawanId: current.id,
          tahun: a.tanggalAKhir!.year,
          kompensasi: AFconvert.keInt(txtKompensasi.text),
          uangPisah: AFconvert.keInt(txtUangPisah.text),
          pesangon: AFconvert.keInt(txtPesangon.text),
          masaKerja: AFconvert.keInt(txtMasaKerja.text),
          sisaCutiHari: AFconvert.keInt(txtSisaCutiHari.text),
          sisaCutiJumlah: AFconvert.keInt(txtSisaCutiJumlah.text),
          lain: firstPayroll != null ? AFconvert.keInt(firstPayroll.txtLain.text) : 0,
          potKas: firstPayroll != null ? AFconvert.keInt(firstPayroll.txtPotKas.text) : 0,
          potCicilan: firstPayroll != null ? AFconvert.keInt(firstPayroll.txtPotCicilan.text) : 0,
          potCutiHari: firstPayroll != null ? AFconvert.keInt(firstPayroll.txtPotCutiHari.text) : 0,
          potCutiJumlah: firstPayroll != null ? AFconvert.keInt(firstPayroll.txtPotCutiJumlah.text) : 0,
          potLain: firstPayroll != null ? AFconvert.keInt(firstPayroll.txtPotLain.text) : 0,
          keterangan: txtPhkKeterangan.text,
          ketKompensasi: txtKetKompensasi.text,
          ketUangPisah: txtKetUangPisah.text,
          ketPesangon: txtKetPesangon.text,
          ketMasaKerja: txtKetMasaKerja.text,
          ketLain: txtKetLain.text,
          ketPotLain: txtKetPotLain.text,
        );

        UangPhkRepository repoUang = UangPhkRepository();
        var hasilB = targetPhk.uangPhk.id == ''
            ? await repoUang.create(b.toMap())
            : await repoUang.update(b.id, b.toMap());

        if (!hasilB.success) {
          Get.back();
          AFwidget.formWarning(label: hasilB.message);
          return;
        }

        uangPhkId = targetPhk.uangPhk.id;
        if (uangPhkId == '' && hasilB.data.containsKey('id')) {
          uangPhkId = AFconvert.keString(hasilB.data['id']);
        }
        b.id = uangPhkId;
      }
      a.uangPhkId = uangPhkId;

      // 2. Payroll PHK (treatment per-item: update yang diedit, insert yang baru, delete yang dihapus/uncheck)
      await syncPayrollPhkItems(targetPhk.id);

      // 3. Save Phk (is_history = '1' agar backend tidak mengupdate karyawans)
      var mapData = a.toMap();
      mapData['is_history'] = '1';
      var hasilA = await _repo.phkUpdate(a.karyawanId, mapData);
      Get.back(); // close loading

      if (hasilA.success) {
        // karyawans TIDAK di-update!
        await loadHistoryPhk();
        await initPhkForm(); // kembalikan form utama ke data aktif
        Get.back(); // tutup modal edit
        AFwidget.snackbar('Data riwayat PHK berhasil diubah');
      } else {
        AFwidget.formWarning(label: hasilA.message);
      }
    } catch (er) {
      AFwidget.formWarning(label: '$er');
    }
  }

  void isiFormPayrollPhk(PayrollPhk item) {
    payrollPhk = item;
    txtPayrollPhkGaji.text = AFconvert.matNumber(item.gaji);
    txtPayrollPhkKenaikanGaji.text = AFconvert.matNumber(item.kenaikanGaji);
    txtPayrollPhkHariMakan.text = AFconvert.matNumber(item.hariMakan);
    txtPayrollPhkUangMakanHarian.text = AFconvert.matNumber(current.upah.uangMakan);
    txtPayrollPhkUangMakanJumlah.text = AFconvert.matNumber(item.uangMakanJumlah);
    txtPayrollPhkOvertimeFjg.text = AFconvert.matNumber(item.overtimeFjg);
    txtPayrollPhkOvertimeCus.text = AFconvert.matNumber(item.overtimeCus);
    txtPayrollPhkMedical.text = AFconvert.matNumber(item.medical);
    txtPayrollPhkThr.text = AFconvert.matNumber(item.thr);
    txtPayrollPhkBonus.text = AFconvert.matNumber(item.bonus);
    txtPayrollPhkInsentif.text = AFconvert.matNumber(item.insentif);
    txtPayrollPhkTelkomsel.text = AFconvert.matNumber(item.telkomsel);
    txtPayrollPhkLain.text = AFconvert.matNumber(item.lain != 0 ? item.lain : current.uangPhk.lain);
    txtPayrollPhkPot25hari.text = AFconvert.matNumber(item.pot25hari);
    txtPayrollPhkPot25jumlah.text = AFconvert.matNumber(item.pot25jumlah);
    txtPayrollPhkPotTelepon.text = AFconvert.matNumber(item.potTelepon);
    txtPayrollPhkPotBensin.text = AFconvert.matNumber(item.potBensin);
    txtPayrollPhkPotKas.text = AFconvert.matNumber(item.potKas != 0 ? item.potKas : current.uangPhk.potKas);
    txtPayrollPhkPotCicilan.text = AFconvert.matNumber(item.potCicilan != 0 ? item.potCicilan : current.uangPhk.potCicilan);
    txtPayrollPhkPotBpjs.text = AFconvert.matNumber(item.potBpjs);
    txtPayrollPhkPotCutiHari.text = AFconvert.matNumber(item.potCutiHari != 0 ? item.potCutiHari : current.uangPhk.potCutiHari);
    txtPayrollPhkPotCutiJumlah.text = AFconvert.matNumber(item.potCutiJumlah != 0 ? item.potCutiJumlah : current.uangPhk.potCutiJumlah);
    txtPayrollPhkPotKompensasiJam.text = AFconvert.matNumberWithDecimal(item.potKompensasiJam, decimal: 1);
    txtPayrollPhkPotKompensasiJumlah.text = AFconvert.matNumber(item.potKompensasiJumlah);
    txtPayrollPhkPotLain.text = AFconvert.matNumber(item.potLain != 0 ? item.potLain : current.uangPhk.potLain);
    txtPayrollPhkTotalDiterima.text = AFconvert.matNumber(item.totalDiterima);
    txtPayrollPhkKeterangan.text = item.keterangan;
    txtKetLain.text = current.uangPhk.ketLain;
    txtKetPotLain.text = current.uangPhk.ketPotLain;
    int vTahun = item.tahun == 0 ? DateTime.now().year : item.tahun;
    int vBulan = item.bulan == 0 ? DateTime.now().month : item.bulan;
    int prevBulan = vBulan == 1 ? 12 : vBulan - 1;
    int prevTahun = vBulan == 1 ? vTahun - 1 : vTahun;

    txtPayrollPhkTglAwal.text = item.tanggalAwal == null
        ? AFconvert.matYMD(DateTime(prevTahun, prevBulan, 19))
        : AFconvert.matYMD(item.tanggalAwal);
    txtPayrollPhkTglAkhir.text = item.tanggalAkhir == null
        ? AFconvert.matYMD(DateTime(vTahun, vBulan, 18))
        : AFconvert.matYMD(item.tanggalAkhir);
    txtPayrollPhkTglGajiAwal.text = item.tglGajiAwal == null
        ? AFconvert.matYMD(DateTime(prevTahun, prevBulan, 26))
        : AFconvert.matYMD(item.tglGajiAwal);
    txtPayrollPhkTglGajiAkhir.text = item.tglGajiAkhir == null
        ? AFconvert.matYMD(DateTime(vTahun, vBulan, 25))
        : AFconvert.matYMD(item.tglGajiAkhir);
    tahunPhk = item.tahun == 0
        ? Opsi(value: '${DateTime.now().year}', label: '${DateTime.now().year}')
        : Opsi(value: '${item.tahun}', label: '${item.tahun}');
    bulanPhk = item.bulan == 0
        ? Opsi(value: '${DateTime.now().month}', label: mapBulan[DateTime.now().month]!)
        : Opsi(value: '${item.bulan}', label: mapBulan[item.bulan] ?? '${item.bulan}');
    payrollPhkMakanHarian = current.upah.makanHarian;
    hitungTotalPhk();
    update();
  }

  void setPayrollPhkBaru() {
    isPayrollPhkBaru.value = true;
    payrollPhk = PayrollPhk();
    var now = DateTime.now();
    txtPayrollPhkGaji.text = AFconvert.matNumber(current.upah.gaji);
    txtPayrollPhkKenaikanGaji.text = '0';
    txtPayrollPhkHariMakan.text = '0';
    txtPayrollPhkUangMakanHarian.text = AFconvert.matNumber(current.upah.uangMakan);
    txtPayrollPhkUangMakanJumlah.text = current.upah.makanHarian ? '0' : AFconvert.matNumber(current.upah.uangMakan);
    txtPayrollPhkOvertimeFjg.text = '0';
    txtPayrollPhkOvertimeCus.text = '0';
    txtPayrollPhkMedical.text = '0';
    txtPayrollPhkThr.text = '0';
    txtPayrollPhkBonus.text = '0';
    txtPayrollPhkInsentif.text = '0';
    txtPayrollPhkTelkomsel.text = '0';
    txtPayrollPhkLain.text = AFconvert.matNumber(current.uangPhk.lain);
    txtPayrollPhkPot25hari.text = '0';
    txtPayrollPhkPot25jumlah.text = '0';
    txtPayrollPhkPotTelepon.text = '0';
    txtPayrollPhkPotBensin.text = '0';
    txtPayrollPhkPotKas.text = AFconvert.matNumber(current.uangPhk.potKas);
    txtPayrollPhkPotCicilan.text = AFconvert.matNumber(current.uangPhk.potCicilan);
    txtPayrollPhkPotBpjs.text = '0';
    txtPayrollPhkPotCutiHari.text = AFconvert.matNumber(current.uangPhk.potCutiHari);
    txtPayrollPhkPotCutiJumlah.text = AFconvert.matNumber(current.uangPhk.potCutiJumlah);
    txtPayrollPhkPotKompensasiJam.text = '0';
    txtPayrollPhkPotKompensasiJumlah.text = '0';
    txtPayrollPhkPotLain.text = AFconvert.matNumber(current.uangPhk.potLain);
    txtPayrollPhkTotalDiterima.text = AFconvert.matNumber(current.upah.gaji);
    txtPayrollPhkKeterangan.text = '';
    txtKetLain.text = current.uangPhk.ketLain;
    txtKetPotLain.text = current.uangPhk.ketPotLain;

    DateTime tglAwal = DateTime(now.month == 1 ? (now.year - 1) : now.year, now.month == 1 ? 12 : now.month - 1, 19);
    DateTime tglAkhir = DateTime(now.year, now.month, 18);
    txtPayrollPhkTglAwal.text = AFconvert.matYMD(tglAwal);
    txtPayrollPhkTglAkhir.text = AFconvert.matYMD(tglAkhir);

    DateTime tglGajiAwal = DateTime(now.month == 1 ? (now.year - 1) : now.year, now.month == 1 ? 12 : now.month - 1, 26);
    DateTime tglGajiAkhir = DateTime(now.year, now.month, 25);
    txtPayrollPhkTglGajiAwal.text = AFconvert.matYMD(tglGajiAwal);
    txtPayrollPhkTglGajiAkhir.text = AFconvert.matYMD(tglGajiAkhir);

    tahunPhk = Opsi(value: '${now.year}', label: '${now.year}');
    bulanPhk = Opsi(value: '${now.month}', label: mapBulan[now.month] ?? '${now.month}');
    payrollPhkMakanHarian = current.upah.makanHarian;
    hitungTotalPhk();
    update();
  }

  void hitungPayrollPhkPenerimaanBersih ([String? nilai]) {
    hitungTotalPhk(nilai);
  }

  void hitungPayrollPhkStandalone([String? _]) {
    int a = AFconvert.keInt(txtPayrollPhkGaji.text) +
        AFconvert.keInt(txtPayrollPhkKenaikanGaji.text) +
        AFconvert.keInt(txtPayrollPhkUangMakanJumlah.text) +
        AFconvert.keInt(txtPayrollPhkOvertimeFjg.text) +
        AFconvert.keInt(txtPayrollPhkOvertimeCus.text) +
        AFconvert.keInt(txtPayrollPhkMedical.text) +
        AFconvert.keInt(txtPayrollPhkThr.text) +
        AFconvert.keInt(txtPayrollPhkBonus.text) +
        AFconvert.keInt(txtPayrollPhkInsentif.text) +
        AFconvert.keInt(txtPayrollPhkTelkomsel.text) +
        AFconvert.keInt(txtPayrollPhkLain.text);
    int b = AFconvert.keInt(txtPayrollPhkPot25jumlah.text) +
        AFconvert.keInt(txtPayrollPhkPotTelepon.text) +
        AFconvert.keInt(txtPayrollPhkPotBensin.text) +
        AFconvert.keInt(txtPayrollPhkPotKas.text) +
        AFconvert.keInt(txtPayrollPhkPotCicilan.text) +
        AFconvert.keInt(txtPayrollPhkPotBpjs.text) +
        AFconvert.keInt(txtPayrollPhkPotCutiJumlah.text) +
        AFconvert.keInt(txtPayrollPhkPotKompensasiJumlah.text) +
        AFconvert.keInt(txtPayrollPhkPotLain.text);
    txtPayrollPhkTotalDiterima.text = AFconvert.matNumber(a - b);
  }

  Future<void> initFormPayrollPhkStandalone({Payroll? item}) async {
    if (current.upah.id.isEmpty) {
      try {
        final upahRepo = UpahRepository();
        var hasil = await upahRepo.find(current.id);
        if (hasil.success && hasil.data.isNotEmpty) {
          current.upah = Upah.fromMap(hasil.data);
        }
      } catch (_) {}
    }

    if (item == null) {
      payrollPhk = PayrollPhk(karyawanId: current.id);
      int vTahun = AFconvert.keInt(filterTahun.value);
      if (vTahun == 0) vTahun = DateTime.now().year;
      int vBulan = DateTime.now().month;
      int prevBulan = vBulan == 1 ? 12 : vBulan - 1;
      int prevTahun = vBulan == 1 ? vTahun - 1 : vTahun;

      tahunPhk = Opsi(value: '$vTahun', label: '$vTahun');
      bulanPhk = Opsi(value: '$vBulan', label: mapBulan[vBulan] ?? '$vBulan');
      txtPayrollPhkTglAwal.text = AFconvert.matYMD(DateTime(prevTahun, prevBulan, 19));
      txtPayrollPhkTglAkhir.text = AFconvert.matYMD(DateTime(vTahun, vBulan, 18));
      txtPayrollPhkTglGajiAwal.text = AFconvert.matYMD(DateTime(prevTahun, prevBulan, 26));
      txtPayrollPhkTglGajiAkhir.text = AFconvert.matYMD(DateTime(vTahun, vBulan, 25));

      payrollPhkMakanHarian = current.upah.makanHarian;
      txtPayrollPhkGaji.text = AFconvert.matNumber(current.upah.gaji);
      txtPayrollPhkKenaikanGaji.text = '0';
      txtPayrollPhkHariMakan.text = '0';
      txtPayrollPhkUangMakanHarian.text = AFconvert.matNumber(current.upah.uangMakan);
      txtPayrollPhkUangMakanJumlah.text = current.upah.makanHarian ? '0' : AFconvert.matNumber(current.upah.uangMakan);
      txtPayrollPhkOvertimeFjg.text = '0';
      txtPayrollPhkOvertimeCus.text = '0';
      txtPayrollPhkMedical.text = '0';
      txtPayrollPhkThr.text = '0';
      txtPayrollPhkBonus.text = '0';
      txtPayrollPhkInsentif.text = '0';
      txtPayrollPhkTelkomsel.text = '0';
      txtPayrollPhkLain.text = '0';
      txtPayrollPhkPot25hari.text = '0';
      txtPayrollPhkPot25jumlah.text = '0';
      txtPayrollPhkPotTelepon.text = '0';
      txtPayrollPhkPotBensin.text = '0';
      txtPayrollPhkPotKas.text = '0';
      txtPayrollPhkPotCicilan.text = '0';
      txtPayrollPhkPotBpjs.text = '0';
      txtPayrollPhkPotCutiHari.text = '0';
      txtPayrollPhkPotCutiJumlah.text = '0';
      txtPayrollPhkPotKompensasiJam.text = '0';
      txtPayrollPhkPotKompensasiJumlah.text = '0';
      txtPayrollPhkPotLain.text = '0';
      txtPayrollPhkKeterangan.text = '';
    } else {
      payrollPhk = PayrollPhk(
        id: item.id,
        karyawanId: current.id,
        tahun: item.tahun,
        bulan: item.bulan,
      );
      int vTahun = item.tahun == 0 ? DateTime.now().year : item.tahun;
      int vBulan = item.bulan == 0 ? DateTime.now().month : item.bulan;
      int prevBulan = vBulan == 1 ? 12 : vBulan - 1;
      int prevTahun = vBulan == 1 ? vTahun - 1 : vTahun;

      tahunPhk = Opsi(value: '$vTahun', label: '$vTahun');
      bulanPhk = Opsi(value: '$vBulan', label: mapBulan[vBulan] ?? '$vBulan');
      txtPayrollPhkTglAwal.text = item.tanggalAwal != null
          ? AFconvert.matYMD(item.tanggalAwal)
          : AFconvert.matYMD(DateTime(prevTahun, prevBulan, 19));
      txtPayrollPhkTglAkhir.text = item.tanggalAkhir != null
          ? AFconvert.matYMD(item.tanggalAkhir)
          : AFconvert.matYMD(DateTime(vTahun, vBulan, 18));
      txtPayrollPhkTglGajiAwal.text = item.tglGajiAwal != null
          ? AFconvert.matYMD(item.tglGajiAwal)
          : AFconvert.matYMD(DateTime(prevTahun, prevBulan, 26));
      txtPayrollPhkTglGajiAkhir.text = item.tglGajiAkhir != null
          ? AFconvert.matYMD(item.tglGajiAkhir)
          : AFconvert.matYMD(DateTime(vTahun, vBulan, 25));

      payrollPhkMakanHarian = item.makanHarian;
      txtPayrollPhkGaji.text = AFconvert.matNumber(item.gaji);
      txtPayrollPhkKenaikanGaji.text = AFconvert.matNumber(item.kenaikanGaji);
      txtPayrollPhkHariMakan.text = AFconvert.matNumber(item.hariMakan);
      txtPayrollPhkUangMakanHarian.text = AFconvert.matNumber(
        item.uangMakanHarian > 0 ? item.uangMakanHarian : current.upah.uangMakan,
      );
      txtPayrollPhkUangMakanJumlah.text = AFconvert.matNumber(item.uangMakanJumlah);
      txtPayrollPhkOvertimeFjg.text = AFconvert.matNumber(item.overtimeFjg);
      txtPayrollPhkOvertimeCus.text = AFconvert.matNumber(item.overtimeCus);
      txtPayrollPhkMedical.text = AFconvert.matNumber(item.medical);
      txtPayrollPhkThr.text = AFconvert.matNumber(item.thr);
      txtPayrollPhkBonus.text = AFconvert.matNumber(item.bonus);
      txtPayrollPhkInsentif.text = AFconvert.matNumber(item.insentif);
      txtPayrollPhkTelkomsel.text = AFconvert.matNumber(item.telkomsel);
      txtPayrollPhkLain.text = AFconvert.matNumber(item.lain);
      txtPayrollPhkPot25hari.text = AFconvert.matNumber(item.pot25hari);
      txtPayrollPhkPot25jumlah.text = AFconvert.matNumber(item.pot25jumlah);
      txtPayrollPhkPotTelepon.text = AFconvert.matNumber(item.potTelepon);
      txtPayrollPhkPotBensin.text = AFconvert.matNumber(item.potBensin);
      txtPayrollPhkPotKas.text = AFconvert.matNumber(item.potKas);
      txtPayrollPhkPotCicilan.text = AFconvert.matNumber(item.potCicilan);
      txtPayrollPhkPotBpjs.text = AFconvert.matNumber(item.potBpjs);
      txtPayrollPhkPotCutiHari.text = AFconvert.matNumber(item.potCutiHari);
      txtPayrollPhkPotCutiJumlah.text = AFconvert.matNumber(item.potCutiJumlah);
      txtPayrollPhkPotKompensasiJam.text = AFconvert.matNumberWithDecimal(item.potKompensasiJam, decimal: 1);
      txtPayrollPhkPotKompensasiJumlah.text = AFconvert.matNumber(item.potKompensasiJumlah);
      txtPayrollPhkPotLain.text = AFconvert.matNumber(item.potLain);
      txtPayrollPhkKeterangan.text = item.keterangan;
    }

    hitungPayrollPhkStandalone();
    update();
  }

  Future<void> simpanPayrollPhkStandalone() async {
    try {
      if (txtPayrollPhkTglAwal.text.isEmpty || txtPayrollPhkTglAkhir.text.isEmpty) {
        throw ValidationException('Silakan isi Periode Cut-Off');
      }
      if (txtPayrollPhkTglGajiAwal.text.isEmpty || txtPayrollPhkTglGajiAkhir.text.isEmpty) {
        throw ValidationException('Silakan isi Periode Gaji');
      }

      PayrollPhk c = PayrollPhk(
        id: payrollPhk.id,
        karyawanId: current.id,
        tahun: AFconvert.keInt(tahunPhk.value),
        bulan: AFconvert.keInt(bulanPhk.value),
        tanggalAwal: AFconvert.keTanggal(txtPayrollPhkTglAwal.text),
        tanggalAkhir: AFconvert.keTanggal(txtPayrollPhkTglAkhir.text),
        tglGajiAwal: AFconvert.keTanggal(txtPayrollPhkTglGajiAwal.text),
        tglGajiAkhir: AFconvert.keTanggal(txtPayrollPhkTglGajiAkhir.text),
        makanHarian: payrollPhkMakanHarian,
        gaji: AFconvert.keInt(txtPayrollPhkGaji.text),
        kenaikanGaji: AFconvert.keInt(txtPayrollPhkKenaikanGaji.text),
        hariMakan: AFconvert.keInt(txtPayrollPhkHariMakan.text),
        uangMakanHarian: AFconvert.keInt(txtPayrollPhkUangMakanHarian.text),
        uangMakanJumlah: AFconvert.keInt(txtPayrollPhkUangMakanJumlah.text),
        overtimeFjg: AFconvert.keInt(txtPayrollPhkOvertimeFjg.text),
        overtimeCus: AFconvert.keInt(txtPayrollPhkOvertimeCus.text),
        medical: AFconvert.keInt(txtPayrollPhkMedical.text),
        thr: AFconvert.keInt(txtPayrollPhkThr.text),
        bonus: AFconvert.keInt(txtPayrollPhkBonus.text),
        insentif: AFconvert.keInt(txtPayrollPhkInsentif.text),
        telkomsel: AFconvert.keInt(txtPayrollPhkTelkomsel.text),
        lain: AFconvert.keInt(txtPayrollPhkLain.text),
        pot25hari: AFconvert.keInt(txtPayrollPhkPot25hari.text),
        pot25jumlah: AFconvert.keInt(txtPayrollPhkPot25jumlah.text),
        potTelepon: AFconvert.keInt(txtPayrollPhkPotTelepon.text),
        potBensin: AFconvert.keInt(txtPayrollPhkPotBensin.text),
        potKas: AFconvert.keInt(txtPayrollPhkPotKas.text),
        potCicilan: AFconvert.keInt(txtPayrollPhkPotCicilan.text),
        potBpjs: AFconvert.keInt(txtPayrollPhkPotBpjs.text),
        potCutiHari: AFconvert.keInt(txtPayrollPhkPotCutiHari.text),
        potCutiJumlah: AFconvert.keInt(txtPayrollPhkPotCutiJumlah.text),
        potKompensasiJam: AFconvert.keDouble(txtPayrollPhkPotKompensasiJam.text),
        potKompensasiJumlah: AFconvert.keInt(txtPayrollPhkPotKompensasiJumlah.text),
        potLain: AFconvert.keInt(txtPayrollPhkPotLain.text),
        totalDiterima: AFconvert.keInt(txtPayrollPhkTotalDiterima.text),
        keterangan: txtPayrollPhkKeterangan.text,
      );

      var body = c.toMap();
      body['skip_link_phk'] = '1';

      AFwidget.loading();
      var hasil = await _repo.payrollPhkUpdateOrCreate(current.id, body);
      Get.back();
      if (hasil.success) {
        await loadPayrolls();
        Get.back();
        AFwidget.snackbar(hasil.message);
      } else {
        AFwidget.formWarning(label: hasil.message);
      }
    } catch (er) {
      AFwidget.formWarning(label: '$er');
    }
  }

  Future<void> loadAgamas() async {
    AgamaRepository repo = AgamaRepository();
    var hasil = await repo.findAll();
    if(hasil.success) {
      listAgama.clear();
      for (var data in hasil.daftar) {
        listAgama.add(
          Opsi(value: AFconvert.keString(data['id']), label: data['nama'], data: data),
        );
      }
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
    }
  }

  Future<void> loadDivisis() async {
    DivisiRepository repo = DivisiRepository();
    var hasil = await repo.findAll();
    if(hasil.success) {
      listDivisi.clear();
      for (var data in hasil.daftar) {
        listDivisi.add(
          Opsi(value: AFconvert.keString(data['id']), label: '${data['nama']} (${data['kode']})', data: data),
        );
      }
    }
  }

  Future<void> loadJabatans() async {
    JabatanRepository repo = JabatanRepository();
    var hasil = await repo.findAll();
    if(hasil.success) {
      listJabatan.clear();
      for (var data in hasil.daftar) {
        listJabatan.add(
          Opsi(value: AFconvert.keString(data['id']), label: data['nama'], data: data),
        );
      }
    }
  }

  Future<void> loadPendidikans() async {
    PendidikanRepository repo = PendidikanRepository();
    var hasil = await repo.findAll();
    if(hasil.success) {
      listPendidikan.clear();
      for (var data in hasil.daftar) {
        listPendidikan.add(
          Opsi(value: AFconvert.keString(data['id']), label: data['nama'], data: data),
        );
      }
    }
  }

  Future<void> loadStatusKerjas() async {
    StatusKerjaRepository repo = StatusKerjaRepository();
    var hasil = await repo.findAll();
    if(hasil.success) {
      listStatusKerja.clear();
      for (var data in hasil.daftar) {
        listStatusKerja.add(
          Opsi(value: AFconvert.keString(data['id']), label: data['nama'], data: data),
        );
      }
      update(['summary_karyawan', 'filter_karyawan']);
    }
  }

  Future<void> loadStatusPhks() async {
    StatusPhkRepository repo = StatusPhkRepository();
    var hasil = await repo.findAll();
    if(hasil.success) {
      listStatusPhk.clear();
      for (var data in hasil.daftar) {
        listStatusPhk.add(
          Opsi(value: AFconvert.keString(data['id']), label: data['nama'], data: data),
        );
      }
    }
  }

  Future<void> loadPtkps() async {
    PtkpRepository repo = PtkpRepository();
    var hasil = await repo.findAll();
    if(hasil.success) {
      listPtkp.clear();
      for (var data in hasil.daftar) {
        listPtkp.add(
          Opsi(value: AFconvert.keString(data['id']), label: data['kode'], data: data),
        );
      }
    }
  }

  bool isFormDataLoaded = false;
  bool isLoadingFormData = false;

  /// Memuat data master utama yang esensial untuk Beranda (Demografi)
  Future<void> loadStartupMasterData() async {
    await loadAreas();
  }

  /// Lazy loading data master dropdown yang hanya digunakan di form / dialog.
  /// Menggunakan 1 request ter-cache `master-data/bootstrap` dengan fallback ke endpoint lama.
  Future<void> loadFormData({bool force = false}) async {
    if (isLoadingFormData) return;
    if (isFormDataLoaded && !force) return;
    isLoadingFormData = true;
    try {
      final hasil = await _repo.masterDataBootstrap();
      if (hasil.success && hasil.data.isNotEmpty) {
        final d = hasil.data;
        if (d['areas'] is List) {
          listArea = (d['areas'] as List)
              .map((e) => Opsi(value: AFconvert.keString(e['id']), label: AFconvert.keString(e['nama']), data: e))
              .toList();
        }
        if (d['status_kerjas'] is List) {
          listStatusKerja = (d['status_kerjas'] as List)
              .map((e) => Opsi(value: AFconvert.keString(e['id']), label: AFconvert.keString(e['nama']), data: e))
              .toList();
        }
        if (d['agamas'] is List) {
          listAgama = (d['agamas'] as List)
              .map((e) => Opsi(value: AFconvert.keString(e['id']), label: AFconvert.keString(e['nama']), data: e))
              .toList();
        }
        if (d['divisis'] is List) {
          listDivisi = (d['divisis'] as List)
              .map((e) => Opsi(value: AFconvert.keString(e['id']), label: '${e['nama']} (${e['kode']})', data: e))
              .toList();
        }
        if (d['jabatans'] is List) {
          listJabatan = (d['jabatans'] as List)
              .map((e) => Opsi(value: AFconvert.keString(e['id']), label: AFconvert.keString(e['nama']), data: e))
              .toList();
        }
        if (d['pendidikans'] is List) {
          listPendidikan = (d['pendidikans'] as List)
              .map((e) => Opsi(value: AFconvert.keString(e['id']), label: AFconvert.keString(e['nama']), data: e))
              .toList();
        }
        if (d['trainings'] is List) {
          listTraining = (d['trainings'] as List)
              .map((e) => Opsi(value: AFconvert.keString(e['id']), label: AFconvert.keString(e['nama']), data: e))
              .toList();
        }
        if (d['status_phks'] is List) {
          listStatusPhk = (d['status_phks'] as List)
              .map((e) => Opsi(value: AFconvert.keString(e['id']), label: AFconvert.keString(e['nama']), data: e))
              .toList();
        }
        if (d['ptkps'] is List) {
          listPtkp = (d['ptkps'] as List)
              .map((e) => Opsi(value: AFconvert.keString(e['id']), label: AFconvert.keString(e['kode']), data: e))
              .toList();
        }
      } else {
        await Future.wait([
          if (listArea.isEmpty || force) loadAreas(),
          if (listStatusKerja.isEmpty || force) loadStatusKerjas(),
          if (listAgama.isEmpty || force) loadAgamas(),
          if (listDivisi.isEmpty || force) loadDivisis(),
          if (listJabatan.isEmpty || force) loadJabatans(),
          if (listPendidikan.isEmpty || force) loadPendidikans(),
          if (listTraining.isEmpty || force) loadTrainings(),
          if (listStatusPhk.isEmpty || force) loadStatusPhks(),
          if (listPtkp.isEmpty || force) loadPtkps(),
        ]);
      }
      isFormDataLoaded = true;
      update(['form_karyawan', 'summary_karyawan', 'filter_karyawan']);
    } finally {
      isLoadingFormData = false;
    }
  }

  Future<void> loadAllData() async {
    await Future.wait([
      loadAreas(),
      loadStatusKerjas(),
      if (isFormDataLoaded) ...[
        loadAgamas(),
        loadDivisis(),
        loadJabatans(),
        loadPendidikans(),
        loadTrainings(),
        loadStatusPhks(),
        loadPtkps(),
      ],
    ]);
    update(['form_karyawan']);
  }

  Future<Opsi?> pilihAgama({String value = ''}) async {
    if (listAgama.isEmpty) {
      await loadAgamas();
    }
    var a = await AFcombobox.bottomSheet(
      listOpsi: listAgama,
      valueSelected: value,
      judul: 'Pilih Agama',
    );
    return a;
  }

  Future<Opsi?> pilihArea({String value = '', bool withSemua = false}) async {
    if (listArea.isEmpty) {
      await loadAreas();
    }
    List<Opsi> list = [...listArea];
    if(withSemua) {
      list.add(Opsi(value: '', label: 'SEMUA'));
    }
    var a = await AFcombobox.bottomSheet(
      listOpsi: list,
      valueSelected: value,
      judul: 'Pilih Area',
    );
    return a;
  }

  Future<Opsi?> pilihDivisi({String value = ''}) async {
    if (listDivisi.isEmpty) {
      await loadDivisis();
    }
    var a = await AFcombobox.bottomSheet(
      listOpsi: listDivisi,
      valueSelected: value,
      judul: 'Pilih Divisi',
    );
    return a;
  }

  Future<Opsi?> pilihJabatan({String value = ''}) async {
    if (listJabatan.isEmpty) {
      await loadJabatans();
    }
    var a = await AFcombobox.bottomSheet(
      listOpsi: listJabatan,
      valueSelected: value,
      judul: 'Pilih Jabatan',
    );
    return a;
  }

  Future<Opsi?> pilihPendidikan({String value = ''}) async {
    if (listPendidikan.isEmpty) {
      await loadPendidikans();
    }
    var a = await AFcombobox.bottomSheet(
      listOpsi: listPendidikan,
      valueSelected: value,
      judul: 'Pilih Pendidikan',
    );
    return a;
  }

  Future<Opsi?> pilihStatusKerja({String value = '', bool withSemua = false}) async {
    if (listStatusKerja.isEmpty) {
      await loadStatusKerjas();
    }
    List<Opsi> list = [...listStatusKerja];
    if(withSemua) {
      list.add(Opsi(value: '', label: 'SEMUA'));
    }
    var a = await AFcombobox.bottomSheet(
      listOpsi: list,
      valueSelected: value,
      judul: 'Pilih Status Karyawan',
    );
    return a;
  }

  Future<Opsi?> pilihStatusPhk({String value = ''}) async {
    if (listStatusPhk.isEmpty) {
      await loadStatusPhks();
    }
    var a = await AFcombobox.bottomSheet(
      listOpsi: listStatusPhk,
      valueSelected: value,
      judul: 'Pilih Status PHK',
    );
    return a;
  }

  Future<Opsi?> pilihStaf({String value = ''}) async {
    var a = await AFcombobox.bottomSheet(
      listOpsi: [
        Opsi(value: 'Y', label: 'STAF'),
        Opsi(value: 'N', label: 'NON STAF'),
        Opsi(value: '', label: 'STAF & NON STAF'),
      ],
      valueSelected: value,
      judul: 'Pilih Jenis Karyawan',
      withCari: false,
    );
    return a;
  }

  Future<Opsi?> pilihPtkp({String value = ''}) async {
    if (listPtkp.isEmpty) {
      await loadPtkps();
    }
    var a = await AFcombobox.bottomSheet(
      listOpsi: listPtkp,
      valueSelected: value,
      judul: 'Pilih PTKP',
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

  Future<Opsi?> pilihBulan({String value = ''}) async {
    var a = await AFcombobox.bottomSheet(
      listOpsi: listBulan,
      valueSelected: value,
      judul: 'Pilih Bulan',
      withCari: false,
    );
    return a;
  }

  Future<void> dowloadPayroll({bool cantumkanBenefit = false}) async {
    AFwidget.loading();
    var hasil = await _repo.excelPayroll(
      id: current.id,
      tahun: filterTahun.label,
      cantumkanBenefit: cantumkanBenefit,
    );
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'laporan excel payroll ${current.nama} berhasil dibuat. silakan periksa directory Download anda (${hasil.message})',
        warna:  Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat excel. [${hasil.message}]');
    }
  }

  Future<void> dowloadPayrollPeriode({bool cantumkanBenefit = false}) async {
    AFwidget.loading();
    var hasil = await _repo.excelPayrollPeriode(
      id: current.id,
      tahunAwal: payrollTahunAwal.value,
      bulanAwal: payrollBulanAwal.value,
      tahunAkhir: payrollTahunAkhir.value,
      bulanAkhir: payrollBulanAkhir.value,
      cantumkanBenefit: cantumkanBenefit,
    );
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'laporan excel payroll ${current.nama} berhasil dibuat. silakan periksa directory Download anda (${hasil.message})',
        warna:  Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat excel. [${hasil.message}]');
    }
  }

  Future<void> dowloadPayrollPdf({bool cantumkanBenefit = false}) async {
    AFwidget.loading();
    var hasil = await _repo.pdfPayroll(
      id: current.id,
      tahun: filterTahun.label,
      cantumkanBenefit: cantumkanBenefit,
    );
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'Laporan PDF payroll ${current.nama} berhasil dibuat. Silakan periksa directory Download anda (${hasil.message})',
        warna:  Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat pdf. [${hasil.message}]');
    }
  }

  Future<void> dowloadPayrollPeriodePdf({bool cantumkanBenefit = false}) async {
    AFwidget.loading();
    var hasil = await _repo.pdfPayrollPeriode(
      id: current.id,
      tahunAwal: payrollTahunAwal.value,
      bulanAwal: payrollBulanAwal.value,
      tahunAkhir: payrollTahunAkhir.value,
      bulanAkhir: payrollBulanAkhir.value,
      cantumkanBenefit: cantumkanBenefit,
    );
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'Laporan PDF payroll ${current.nama} berhasil dibuat. Silakan periksa directory Download anda (${hasil.message})',
        warna:  Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat pdf. [${hasil.message}]');
    }
  }

  Future<void> downloadListCuti() async {
    AFwidget.loading();
    var hasil = await _repo.excelListCuti(id: current.id, tahun: filterTahun.label);
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'Laporan excel list cuti ${current.nama} berhasil dibuat. Silakan periksa directory Download anda (${hasil.message})',
        warna:  Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat excel. [${hasil.message}]');
    }
  }

  Future<void> downloadPdfListCuti() async {
    AFwidget.loading();
    var hasil = await _repo.pdfListCuti(id: current.id, tahun: filterTahun.label);
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'Laporan pdf list cuti ${current.nama} berhasil dibuat. Silakan periksa directory Download anda (${hasil.message})',
        warna:  Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat pdf. [${hasil.message}]');
    }
  }

    Future<void> downloadPdfBiodata(String id) async {
    AFwidget.loading();
    var hasil = await _repo.pdfBiodataKaryawan(id: id);
    Get.back();
    if (hasil.success) {
      AFwidget.formWarning(
        label: 'Biodata Karyawan (PDF) telah berhasil dibuat. silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat PDF biodata. [${hasil.message}]');
    }
  }

  Future<void> downloadBiodata(String id) async {
    AFwidget.loading();
    var hasil = await _repo.excelBiodataKaryawan(id: id);
    Get.back();
    if (hasil.success) {
      AFwidget.formWarning(
        label: 'Biodata Karyawan telah berhasil dibuat. silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat excel biodata. [${hasil.message}]');
    }
  }

  Future<void> downloadSlipGaji() async {
    AFwidget.loading();
    List<int> selected = bulanTerpilih.entries
    .where((entry) => entry.value)
    .map((entry) => entry.key)
    .toList();
    var bulans = selected.join('-');
    var hasil = await _repo.excelSlipGaji(id: current.id, tahun: filterTahun.value, bulans: bulans);
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'slip gaji ${current.nama} berhasil dibuat. silakan periksa directory Download anda (${hasil.message})',
        warna:  Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat excel. [${hasil.message}]');
    }
  }

  Future<void> downloadExcelSlipPhk({String? phkId}) async {
    AFwidget.loading();
    var hasil = await _repo.excelSlipPhk(id: current.id, phkId: phkId);
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'Slip PHK ${current.nama} berhasil dibuat. silakan periksa directory Download anda (${hasil.message})',
        warna:  Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat excel. [${hasil.message}]');
    }
  }

  Future<void> downloadPdfSlipPhk({String? phkId}) async {
    AFwidget.loading();
    var hasil = await _repo.pdfSlipPhk(id: current.id, phkId: phkId);
    Get.back();
    if (hasil.success) {
      AFwidget.formWarning(
        label: 'Slip PHK (PDF) ${current.nama} berhasil dibuat. silakan periksa directory Download anda (${hasil.message})',
        warna: Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat PDF slip PHK. [${hasil.message}]');
    }
  }

  Future<void> downloadPdfSlipGaji() async {
    AFwidget.loading();
    List<int> selected = bulanTerpilih.entries
    .where((entry) => entry.value)
    .map((entry) => entry.key)
    .toList();
    var bulans = selected.join('-');
    var hasil = await _repo.pdfSlipGaji(id: current.id, tahun: filterTahun.value, bulans: bulans);
    Get.back();
    if(hasil.success) {
      AFwidget.formWarning(
        label: 'PDF slip gaji ${current.nama} berhasil dibuat. silakan periksa directory Download anda (${hasil.message})',
        warna:  Colors.green,
        ikon: Icons.info,
      );
    } else {
      AFwidget.formWarning(label: 'Gagal membuat PDF. [${hasil.message}]');
    }
  }

  String getKelompokUsia(DateTime? birthDate) {
    if (birthDate == null) return "0";

    final now = DateTime.now();
    int age = now.year - birthDate.year;

    // Koreksi jika belum ulang tahun tahun ini
    if (now.month < birthDate.month || (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }

    if (age < 20) return "< 20";
    if (age <= 25) return "20–25";
    if (age <= 30) return "26–30";
    if (age <= 35) return "31–35";
    if (age <= 40) return "36–40";
    if (age <= 45) return "41–45";
    if (age <= 50) return "46–50";
    if (age <= 55) return "51–55";
    return "56+";
  }

  @override
  void onInit() {
    filterTahun = Opsi(value: '${_now.year}', label: '${_now.year}');
    listTahun = getListTahun();
    payrollTahunAwal = Opsi(value: '${_now.year}', label: '${_now.year}');
    payrollTahunAkhir = Opsi(value: '${_now.year}', label: '${_now.year}');
    
    txtGaji = TextEditingController();
    txtUangMakan = TextEditingController();
    txtId = TextEditingController();
    txtNama = TextEditingController();
    txtNik = TextEditingController();
    txtTanggalMasuk = TextEditingController();
    txtTanggalKeluar = TextEditingController();
    txtNomorKk = TextEditingController();
    txtNomorKtp = TextEditingController();
    txtNomorPaspor = TextEditingController();
    txtNomorPwp = TextEditingController();
    txtTempatLahir = TextEditingController();
    txtTanggalLahir = TextEditingController();
    txtAlamatKtp = TextEditingController();
    txtAlamatTinggal = TextEditingController();
    txtTelepon = TextEditingController();
    txtEmail = TextEditingController();
    txtPendidikanAlmamater = TextEditingController();
    txtPendidikanJurusan = TextEditingController();
    txtKeluargaId = TextEditingController();
    txtKeluargaNama = TextEditingController();
    txtKeluargaNomorKtp = TextEditingController();
    txtKeluargaTempatLahir = TextEditingController();
    txtKeluargaTanggalLahir = TextEditingController();
    txtKeluargaTelepon = TextEditingController();
    txtKeluargaEmail = TextEditingController();
    txtKontakId = TextEditingController();
    txtKontakNama = TextEditingController();
    txtKontakTelepon = TextEditingController();
    txtKontakEmail = TextEditingController();
    txtPerjanjianId = TextEditingController();
    txtPerjanjianNomor = TextEditingController();
    txtPerjanjianTglAwal = TextEditingController();
    txtPerjanjianTglAkhir = TextEditingController();
    txtTrainingKaryawanId = TextEditingController();
    txtTrainingKaryawanTanggalAwal = TextEditingController();
    txtTrainingKaryawanTanggalAkhir = TextEditingController();
    txtTrainingKaryawanKeterangan = TextEditingController();
    txtPhkKeterangan = TextEditingController();
    txtKompensasi = TextEditingController();
    txtKetKompensasi = TextEditingController();
    txtUangPisah = TextEditingController();
    txtKetUangPisah = TextEditingController();
    txtPesangon = TextEditingController();
    txtKetPesangon = TextEditingController();
    txtMasaKerja = TextEditingController();
    txtKetMasaKerja = TextEditingController();
    txtSisaCutiHari = TextEditingController();
    txtSisaCutiJumlah = TextEditingController();
    txtLain = TextEditingController();
    txtPotKas = TextEditingController();
    txtPotCicilan = TextEditingController();
    txtPotCutiHari = TextEditingController();
    txtPotCutiJumlah = TextEditingController();
    txtPotLain = TextEditingController();
    txtKetLain = TextEditingController();
    txtKetPotLain = TextEditingController();
    txtPayrollPhkGaji = TextEditingController();
    txtPayrollPhkKenaikanGaji = TextEditingController();
    txtPayrollPhkHariMakan = TextEditingController();
    txtPayrollPhkUangMakanHarian = TextEditingController();
    txtPayrollPhkUangMakanJumlah = TextEditingController();
    txtPayrollPhkOvertimeFjg = TextEditingController();
    txtPayrollPhkOvertimeCus = TextEditingController();
    txtPayrollPhkMedical = TextEditingController();
    txtPayrollPhkThr = TextEditingController();
    txtPayrollPhkBonus = TextEditingController();
    txtPayrollPhkInsentif = TextEditingController();
    txtPayrollPhkTelkomsel = TextEditingController();
    txtPayrollPhkLain = TextEditingController();
    txtPayrollPhkPot25hari = TextEditingController();
    txtPayrollPhkPot25jumlah = TextEditingController();
    txtPayrollPhkPotTelepon = TextEditingController();
    txtPayrollPhkPotBensin = TextEditingController();
    txtPayrollPhkPotKas = TextEditingController();
    txtPayrollPhkPotCicilan = TextEditingController();
    txtPayrollPhkPotBpjs = TextEditingController();
    txtPayrollPhkPotCutiHari = TextEditingController();
    txtPayrollPhkPotCutiJumlah = TextEditingController();
    txtPayrollPhkPotLain = TextEditingController();
    txtPayrollPhkPotKompensasiJam = TextEditingController();
    txtPayrollPhkPotKompensasiJumlah = TextEditingController();
    txtPayrollPhkTotalDiterima = TextEditingController();
    txtPayrollPhkKeterangan = TextEditingController();
    txtPayrollPhkTglAwal = TextEditingController();
    txtPayrollPhkTglAkhir = TextEditingController();
    txtPayrollPhkTglGajiAwal = TextEditingController();
    txtPayrollPhkTglGajiAkhir = TextEditingController();
    tahunPhk = Opsi(value: '${_now.year}', label: '${_now.year}');
    bulanPhk = Opsi(value: '${_now.month}', label: mapBulan[_now.month]!);
    loadDataBeranda();
    loadStartupMasterData();
    _workers.add(ever(authControl.karyawanUpdateTrigger, (_) {
      isDemografiLoaded = false;
      isCalonLoaded = false;
      isMantanLoaded = false;
      loadDataBeranda();
    }));
    _workers.add(ever(authControl.masterDataUpdateTrigger, (_) => loadAllData()));
    super.onInit();
  }

  @override
  void onClose() {
    for (final w in _workers) {
      w.dispose();
    }
    _workers.clear();
    _clearPayrollPhkForms();
    gridStateManager = null;
    gridCalonStateManager = null;
    gridMantanStateManager = null;
    isCalonLoaded = false;
    isMantanLoaded = false;
    txtGaji.dispose();
    txtUangMakan.dispose();
    txtId.dispose();
    txtNama.dispose();
    txtNik.dispose();
    txtTanggalMasuk.dispose();
    txtTanggalKeluar.dispose();
    txtNomorKk.dispose();
    txtNomorKtp.dispose();
    txtNomorPaspor.dispose();
    txtNomorPwp.dispose();
    txtTempatLahir.dispose();
    txtTanggalLahir.dispose();
    txtAlamatKtp.dispose();
    txtAlamatTinggal.dispose();
    txtTelepon.dispose();
    txtEmail.dispose();
    txtPendidikanAlmamater.dispose();
    txtPendidikanJurusan.dispose();
    txtKeluargaId.dispose();
    txtKeluargaNama.dispose();
    txtKeluargaNomorKtp.dispose();
    txtKeluargaTempatLahir.dispose();
    txtKeluargaTanggalLahir.dispose();
    txtKeluargaTelepon.dispose();
    txtKeluargaEmail.dispose();
    txtKontakId.dispose();
    txtKontakNama.dispose();
    txtKontakTelepon.dispose();
    txtKontakEmail.dispose();
    txtPerjanjianId.dispose();
    txtPerjanjianNomor.dispose();
    txtPerjanjianTglAwal.dispose();
    txtPerjanjianTglAkhir.dispose();
    txtTrainingKaryawanId.dispose();
    txtTrainingKaryawanTanggalAwal.dispose();
    txtTrainingKaryawanTanggalAkhir.dispose();
    txtTrainingKaryawanKeterangan.dispose();
    txtPhkKeterangan.dispose();
    txtKompensasi.dispose();
    txtKetKompensasi.dispose();
    txtUangPisah.dispose();
    txtKetUangPisah.dispose();
    txtPesangon.dispose();
    txtKetPesangon.dispose();
    txtMasaKerja.dispose();
    txtKetMasaKerja.dispose();
    txtSisaCutiHari.dispose();
    txtSisaCutiJumlah.dispose();
    txtLain.dispose();
    txtPotKas.dispose();
    txtPotCicilan.dispose();
    txtPotCutiHari.dispose();
    txtPotCutiJumlah.dispose();
    txtPotLain.dispose();
    txtKetLain.dispose();
    txtKetPotLain.dispose();
    txtPayrollPhkGaji.dispose();
    txtPayrollPhkKenaikanGaji.dispose();
    txtPayrollPhkHariMakan.dispose();
    txtPayrollPhkUangMakanHarian.dispose();
    txtPayrollPhkUangMakanJumlah.dispose();
    txtPayrollPhkOvertimeFjg.dispose();
    txtPayrollPhkOvertimeCus.dispose();
    txtPayrollPhkMedical.dispose();
    txtPayrollPhkThr.dispose();
    txtPayrollPhkBonus.dispose();
    txtPayrollPhkInsentif.dispose();
    txtPayrollPhkTelkomsel.dispose();
    txtPayrollPhkLain.dispose();
    txtPayrollPhkPot25hari.dispose();
    txtPayrollPhkPot25jumlah.dispose();
    txtPayrollPhkPotTelepon.dispose();
    txtPayrollPhkPotBensin.dispose();
    txtPayrollPhkPotKas.dispose();
    txtPayrollPhkPotCicilan.dispose();
    txtPayrollPhkPotBpjs.dispose();
    txtPayrollPhkPotCutiHari.dispose();
    txtPayrollPhkPotCutiJumlah.dispose();
    txtPayrollPhkPotLain.dispose();
    txtPayrollPhkPotKompensasiJam.dispose();
    txtPayrollPhkPotKompensasiJumlah.dispose();
    txtPayrollPhkTotalDiterima.dispose();
    txtPayrollPhkKeterangan.dispose();
    txtPayrollPhkTglAwal.dispose();
    txtPayrollPhkTglAkhir.dispose();
    txtPayrollPhkTglGajiAwal.dispose();
    txtPayrollPhkTglGajiAkhir.dispose();
    scrollFormLeft.dispose();
    scrollFormRight.dispose();
    scrollPayroll.dispose();
    super.onClose();
  }
}
