import 'package:fjghrd/models/karyawan.dart';
import 'package:fjghrd/models/payroll_phk.dart';
import 'package:fjghrd/models/uang_phk_2.dart';
import 'package:fjghrd/utils/af_combobox.dart';
import 'package:fjghrd/utils/af_constant.dart';
import 'package:fjghrd/utils/af_convert.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PayrollPhkFormItem {
  String existingId;
  RxBool isSelected = true.obs;
  RxBool isExpanded = true.obs;
  RxString labelPeriode = ''.obs;
  RxInt totalPenghasilan = 0.obs;
  RxInt totalPotongan = 0.obs;

  late Opsi tahunPhk;
  late Opsi bulanPhk;
  bool makanHarian;

  final TextEditingController txtTglAwal = TextEditingController();
  final TextEditingController txtTglAkhir = TextEditingController();
  final TextEditingController txtTglGajiAwal = TextEditingController();
  final TextEditingController txtTglGajiAkhir = TextEditingController();
  final TextEditingController txtGaji = TextEditingController();
  final TextEditingController txtKenaikanGaji = TextEditingController();
  final TextEditingController txtHariMakan = TextEditingController();
  final TextEditingController txtUangMakanHarian = TextEditingController();
  final TextEditingController txtUangMakanJumlah = TextEditingController();
  final TextEditingController txtOvertimeFjg = TextEditingController();
  final TextEditingController txtOvertimeCus = TextEditingController();
  final TextEditingController txtMedical = TextEditingController();
  final TextEditingController txtThr = TextEditingController();
  final TextEditingController txtBonus = TextEditingController();
  final TextEditingController txtInsentif = TextEditingController();
  final TextEditingController txtTelkomsel = TextEditingController();
  final TextEditingController txtLain = TextEditingController();
  final TextEditingController txtPot25hari = TextEditingController();
  final TextEditingController txtPot25jumlah = TextEditingController();
  final TextEditingController txtPotTelepon = TextEditingController();
  final TextEditingController txtPotBensin = TextEditingController();
  final TextEditingController txtPotKas = TextEditingController();
  final TextEditingController txtPotCicilan = TextEditingController();
  final TextEditingController txtPotBpjs = TextEditingController();
  final TextEditingController txtPotCutiHari = TextEditingController();
  final TextEditingController txtPotCutiJumlah = TextEditingController();
  final TextEditingController txtPotKompensasiJam = TextEditingController();
  final TextEditingController txtPotKompensasiJumlah = TextEditingController();
  final TextEditingController txtPotLain = TextEditingController();
  final TextEditingController txtTotalDiterima = TextEditingController();
  final TextEditingController txtKeterangan = TextEditingController();

  PayrollPhkFormItem({
    this.existingId = '',
    this.makanHarian = true,
  });

  factory PayrollPhkFormItem.fromPayrollPhk(
    PayrollPhk item,
    Karyawan current, {
    UangPhk2? uangPhkFallback,
  }) {
    final f = PayrollPhkFormItem(
      existingId: item.id,
      makanHarian: item.id.isNotEmpty ? item.makanHarian : current.upah.makanHarian,
    );
    f.txtGaji.text = AFconvert.matNumber(item.gaji);
    f.txtKenaikanGaji.text = AFconvert.matNumber(item.kenaikanGaji);
    f.txtHariMakan.text = AFconvert.matNumber(item.hariMakan);
    f.txtUangMakanHarian.text = AFconvert.matNumber(
      item.uangMakanHarian > 0 ? item.uangMakanHarian : current.upah.uangMakan,
    );
    f.txtUangMakanJumlah.text = AFconvert.matNumber(item.uangMakanJumlah);
    f.txtOvertimeFjg.text = AFconvert.matNumber(item.overtimeFjg);
    f.txtOvertimeCus.text = AFconvert.matNumber(item.overtimeCus);
    f.txtMedical.text = AFconvert.matNumber(item.medical);
    f.txtThr.text = AFconvert.matNumber(item.thr);
    f.txtBonus.text = AFconvert.matNumber(item.bonus);
    f.txtInsentif.text = AFconvert.matNumber(item.insentif);
    f.txtTelkomsel.text = AFconvert.matNumber(item.telkomsel);
    f.txtLain.text = AFconvert.matNumber(
      item.lain != 0 ? item.lain : (uangPhkFallback?.lain ?? 0),
    );
    f.txtPot25hari.text = AFconvert.matNumber(item.pot25hari);
    f.txtPot25jumlah.text = AFconvert.matNumber(item.pot25jumlah);
    f.txtPotTelepon.text = AFconvert.matNumber(item.potTelepon);
    f.txtPotBensin.text = AFconvert.matNumber(item.potBensin);
    f.txtPotKas.text = AFconvert.matNumber(
      item.potKas != 0 ? item.potKas : (uangPhkFallback?.potKas ?? 0),
    );
    f.txtPotCicilan.text = AFconvert.matNumber(
      item.potCicilan != 0 ? item.potCicilan : (uangPhkFallback?.potCicilan ?? 0),
    );
    f.txtPotBpjs.text = AFconvert.matNumber(item.potBpjs);
    f.txtPotCutiHari.text = AFconvert.matNumber(
      item.potCutiHari != 0 ? item.potCutiHari : (uangPhkFallback?.potCutiHari ?? 0),
    );
    f.txtPotCutiJumlah.text = AFconvert.matNumber(
      item.potCutiJumlah != 0 ? item.potCutiJumlah : (uangPhkFallback?.potCutiJumlah ?? 0),
    );
    f.txtPotKompensasiJam.text = AFconvert.matNumberWithDecimal(item.potKompensasiJam, decimal: 1);
    f.txtPotKompensasiJumlah.text = AFconvert.matNumber(item.potKompensasiJumlah);
    f.txtPotLain.text = AFconvert.matNumber(
      item.potLain != 0 ? item.potLain : (uangPhkFallback?.potLain ?? 0),
    );
    f.txtTotalDiterima.text = AFconvert.matNumber(item.totalDiterima);
    f.txtKeterangan.text = item.keterangan;

    int vTahun = item.tahun == 0 ? DateTime.now().year : item.tahun;
    int vBulan = item.bulan == 0 ? DateTime.now().month : item.bulan;
    int prevBulan = vBulan == 1 ? 12 : vBulan - 1;
    int prevTahun = vBulan == 1 ? vTahun - 1 : vTahun;

    f.txtTglAwal.text = item.tanggalAwal == null
        ? AFconvert.matYMD(DateTime(prevTahun, prevBulan, 19))
        : AFconvert.matYMD(item.tanggalAwal);
    f.txtTglAkhir.text = item.tanggalAkhir == null
        ? AFconvert.matYMD(DateTime(vTahun, vBulan, 18))
        : AFconvert.matYMD(item.tanggalAkhir);
    f.txtTglGajiAwal.text = item.tglGajiAwal == null
        ? AFconvert.matYMD(DateTime(prevTahun, prevBulan, 26))
        : AFconvert.matYMD(item.tglGajiAwal);
    f.txtTglGajiAkhir.text = item.tglGajiAkhir == null
        ? AFconvert.matYMD(DateTime(vTahun, vBulan, 25))
        : AFconvert.matYMD(item.tglGajiAkhir);

    f.tahunPhk = Opsi(value: '$vTahun', label: '$vTahun');
    f.bulanPhk = Opsi(value: '$vBulan', label: mapBulan[vBulan] ?? '$vBulan');
    f.updateLabelPeriode();
    f.hitungTotal();
    return f;
  }

  factory PayrollPhkFormItem.baru(
    Karyawan current, {
    int? tahun,
    int? bulan,
    bool gunakanFallbackUangPhk = false,
  }) {
    final now = DateTime.now();
    final vTahun = tahun ?? now.year;
    final vBulan = bulan ?? now.month;
    final prevBulan = vBulan == 1 ? 12 : vBulan - 1;
    final prevTahun = vBulan == 1 ? vTahun - 1 : vTahun;

    final f = PayrollPhkFormItem(
      existingId: '',
      makanHarian: current.upah.makanHarian,
    );
    f.txtGaji.text = AFconvert.matNumber(current.upah.gaji);
    f.txtKenaikanGaji.text = '0';
    f.txtHariMakan.text = '0';
    f.txtUangMakanHarian.text = AFconvert.matNumber(current.upah.uangMakan);
    f.txtUangMakanJumlah.text = current.upah.makanHarian ? '0' : AFconvert.matNumber(current.upah.uangMakan);
    f.txtOvertimeFjg.text = '0';
    f.txtOvertimeCus.text = '0';
    f.txtMedical.text = '0';
    f.txtThr.text = '0';
    f.txtBonus.text = '0';
    f.txtInsentif.text = '0';
    f.txtTelkomsel.text = '0';
    f.txtLain.text = gunakanFallbackUangPhk ? AFconvert.matNumber(current.uangPhk.lain) : '0';
    f.txtPot25hari.text = '0';
    f.txtPot25jumlah.text = '0';
    f.txtPotTelepon.text = '0';
    f.txtPotBensin.text = '0';
    f.txtPotKas.text = gunakanFallbackUangPhk ? AFconvert.matNumber(current.uangPhk.potKas) : '0';
    f.txtPotCicilan.text = gunakanFallbackUangPhk ? AFconvert.matNumber(current.uangPhk.potCicilan) : '0';
    f.txtPotBpjs.text = '0';
    f.txtPotCutiHari.text = gunakanFallbackUangPhk ? AFconvert.matNumber(current.uangPhk.potCutiHari) : '0';
    f.txtPotCutiJumlah.text = gunakanFallbackUangPhk ? AFconvert.matNumber(current.uangPhk.potCutiJumlah) : '0';
    f.txtPotKompensasiJam.text = '0';
    f.txtPotKompensasiJumlah.text = '0';
    f.txtPotLain.text = gunakanFallbackUangPhk ? AFconvert.matNumber(current.uangPhk.potLain) : '0';
    f.txtTotalDiterima.text = AFconvert.matNumber(current.upah.gaji);
    f.txtKeterangan.text = '';

    f.txtTglAwal.text = AFconvert.matYMD(DateTime(prevTahun, prevBulan, 19));
    f.txtTglAkhir.text = AFconvert.matYMD(DateTime(vTahun, vBulan, 18));
    f.txtTglGajiAwal.text = AFconvert.matYMD(DateTime(prevTahun, prevBulan, 26));
    f.txtTglGajiAkhir.text = AFconvert.matYMD(DateTime(vTahun, vBulan, 25));

    f.tahunPhk = Opsi(value: '$vTahun', label: '$vTahun');
    f.bulanPhk = Opsi(value: '$vBulan', label: mapBulan[vBulan] ?? '$vBulan');
    f.updateLabelPeriode();
    f.hitungTotal();
    return f;
  }

  void updateLabelPeriode() {
    labelPeriode.value = '${bulanPhk.label} ${tahunPhk.label}'.trim();
  }

  void applyPeriodeDates() {
    int vTahun = AFconvert.keInt(tahunPhk.value);
    int vBulan = AFconvert.keInt(bulanPhk.value);
    if (vTahun <= 0 || vBulan <= 0) return;
    int prevBulan = vBulan == 1 ? 12 : vBulan - 1;
    int prevTahun = vBulan == 1 ? vTahun - 1 : vTahun;
    txtTglAwal.text = AFconvert.matYMD(DateTime(prevTahun, prevBulan, 19));
    txtTglAkhir.text = AFconvert.matYMD(DateTime(vTahun, vBulan, 18));
    txtTglGajiAwal.text = AFconvert.matYMD(DateTime(prevTahun, prevBulan, 26));
    txtTglGajiAkhir.text = AFconvert.matYMD(DateTime(vTahun, vBulan, 25));
    updateLabelPeriode();
  }

  void hitungTotal() {
    int penghasilan = AFconvert.keInt(txtGaji.text) +
        AFconvert.keInt(txtKenaikanGaji.text) +
        AFconvert.keInt(txtUangMakanJumlah.text) +
        AFconvert.keInt(txtOvertimeFjg.text) +
        AFconvert.keInt(txtOvertimeCus.text) +
        AFconvert.keInt(txtMedical.text) +
        AFconvert.keInt(txtThr.text) +
        AFconvert.keInt(txtBonus.text) +
        AFconvert.keInt(txtInsentif.text) +
        AFconvert.keInt(txtTelkomsel.text) +
        AFconvert.keInt(txtLain.text);

    int potongan = AFconvert.keInt(txtPot25jumlah.text) +
        AFconvert.keInt(txtPotTelepon.text) +
        AFconvert.keInt(txtPotBensin.text) +
        AFconvert.keInt(txtPotKas.text) +
        AFconvert.keInt(txtPotCicilan.text) +
        AFconvert.keInt(txtPotBpjs.text) +
        AFconvert.keInt(txtPotCutiJumlah.text) +
        AFconvert.keInt(txtPotKompensasiJumlah.text) +
        AFconvert.keInt(txtPotLain.text);

    totalPenghasilan.value = penghasilan;
    totalPotongan.value = potongan;
    txtTotalDiterima.text = AFconvert.matNumber(penghasilan - potongan);
  }

  PayrollPhk toPayrollPhk(Karyawan current, {String phkId = ''}) {
    final c = PayrollPhk(
      id: existingId,
      karyawanId: current.id,
      phkId: phkId,
      tahun: AFconvert.keInt(tahunPhk.value),
      bulan: AFconvert.keInt(bulanPhk.value),
      tanggalAwal: txtTglAwal.text.isNotEmpty ? AFconvert.keTanggal('${txtTglAwal.text} 08:00:00') : null,
      tanggalAkhir: txtTglAkhir.text.isNotEmpty ? AFconvert.keTanggal('${txtTglAkhir.text} 08:00:00') : null,
      tglGajiAwal: txtTglGajiAwal.text.isNotEmpty ? AFconvert.keTanggal('${txtTglGajiAwal.text} 08:00:00') : null,
      tglGajiAkhir: txtTglGajiAkhir.text.isNotEmpty ? AFconvert.keTanggal('${txtTglGajiAkhir.text} 08:00:00') : null,
      makanHarian: makanHarian,
      gaji: AFconvert.keInt(txtGaji.text),
      kenaikanGaji: AFconvert.keInt(txtKenaikanGaji.text),
      hariMakan: AFconvert.keInt(txtHariMakan.text),
      uangMakanHarian: AFconvert.keInt(txtUangMakanHarian.text),
      uangMakanJumlah: AFconvert.keInt(txtUangMakanJumlah.text),
      overtimeFjg: AFconvert.keInt(txtOvertimeFjg.text),
      overtimeCus: AFconvert.keInt(txtOvertimeCus.text),
      medical: AFconvert.keInt(txtMedical.text),
      thr: AFconvert.keInt(txtThr.text),
      bonus: AFconvert.keInt(txtBonus.text),
      insentif: AFconvert.keInt(txtInsentif.text),
      telkomsel: AFconvert.keInt(txtTelkomsel.text),
      lain: AFconvert.keInt(txtLain.text),
      pot25hari: AFconvert.keInt(txtPot25hari.text),
      pot25jumlah: AFconvert.keInt(txtPot25jumlah.text),
      potTelepon: AFconvert.keInt(txtPotTelepon.text),
      potBensin: AFconvert.keInt(txtPotBensin.text),
      potKas: AFconvert.keInt(txtPotKas.text),
      potCicilan: AFconvert.keInt(txtPotCicilan.text),
      potBpjs: AFconvert.keInt(txtPotBpjs.text),
      potCutiHari: AFconvert.keInt(txtPotCutiHari.text),
      potCutiJumlah: AFconvert.keInt(txtPotCutiJumlah.text),
      potKompensasiJam: AFconvert.keDouble(txtPotKompensasiJam.text),
      potKompensasiJumlah: AFconvert.keInt(txtPotKompensasiJumlah.text),
      potLain: AFconvert.keInt(txtPotLain.text),
      totalDiterima: AFconvert.keInt(txtTotalDiterima.text),
      keterangan: txtKeterangan.text,
    );
    c.karyawan = current;
    return c;
  }

  void dispose() {
    txtTglAwal.dispose();
    txtTglAkhir.dispose();
    txtTglGajiAwal.dispose();
    txtTglGajiAkhir.dispose();
    txtGaji.dispose();
    txtKenaikanGaji.dispose();
    txtHariMakan.dispose();
    txtUangMakanHarian.dispose();
    txtUangMakanJumlah.dispose();
    txtOvertimeFjg.dispose();
    txtOvertimeCus.dispose();
    txtMedical.dispose();
    txtThr.dispose();
    txtBonus.dispose();
    txtInsentif.dispose();
    txtTelkomsel.dispose();
    txtLain.dispose();
    txtPot25hari.dispose();
    txtPot25jumlah.dispose();
    txtPotTelepon.dispose();
    txtPotBensin.dispose();
    txtPotKas.dispose();
    txtPotCicilan.dispose();
    txtPotBpjs.dispose();
    txtPotCutiHari.dispose();
    txtPotCutiJumlah.dispose();
    txtPotKompensasiJam.dispose();
    txtPotKompensasiJumlah.dispose();
    txtPotLain.dispose();
    txtTotalDiterima.dispose();
    txtKeterangan.dispose();
  }
}
