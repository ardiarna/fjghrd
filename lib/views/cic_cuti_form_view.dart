import 'package:fjghrd/controllers/cic_cuti_control.dart';
import 'package:fjghrd/models/karyawan.dart';
import 'package:fjghrd/utils/af_convert.dart';
import 'package:fjghrd/utils/af_widget.dart';
import 'package:fjghrd/views/cic_jatah_cuti_tahunan_form.dart';
import 'package:flutter/material.dart';
import 'package:currency_text_input_formatter/currency_text_input_formatter.dart';
import 'package:get/get.dart';
import 'package:fjghrd/utils/af_database.dart';

class CicCutiFormView extends StatelessWidget {
  final String formType;
  CicCutiFormView({super.key, required this.formType});

  final CicCutiControl controller = Get.isRegistered<CicCutiControl>()
      ? Get.find<CicCutiControl>()
      : Get.put(CicCutiControl());

  @override
  Widget build(BuildContext context) {
    controller.formType = formType;
    String title = 'Form Cuti CIC ${controller.filterTahun.label}';
    if(formType == 'IJIN') title = 'Form Ijin CIC ${controller.filterTahun.label}';


    return Column(
      children: [
        AFwidget.formHeader('$title ${controller.filterTahun.label}'),
        Expanded(
          child: GetBuilder<CicCutiControl>(
            id: 'form_cuti',
            builder: (_) {
              return ListView(
                padding: const EdgeInsets.all(0),
                children: [
                  const SizedBox(height: 10),
                  _buildKaryawanSelector(),
                  if(controller.selectedKaryawan != null) ...[
                    _buildKaryawanInfo(),

                    if (controller.formType == 'CUTI' || controller.formType == 'IJIN')
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 11, 20, 0),
                        child: _buildDateSelector(context, 'Tgl Masuk Kembali', controller.tglKembaliMulti, max: 99, readOnly: controller.currentId != ''),
                      )
                    else
                      AFwidget.barisText(
                        controller: controller.txtTanggalKembali,
                        label: 'Tgl Masuk Kembali',
                        readOnly: true,
                        ontap: (controller.formType == 'CUTI_MASAL' || controller.currentId != '') ? null : () async {
                          DateTime? picked = await AFwidget.pickDate(
                            context: context,
                            initialDate: AFconvert.keTanggal(controller.txtTanggalKembali.text) ?? DateTime.now(),
                          );
                          if (picked != null) {
                            controller.txtTanggalKembali.text = AFconvert.matYMD(picked);
                            controller.update(['form_cuti']);
                          }
                        },
                      ),
                    const SizedBox(height: 20),
                    if(formType == 'CUTI_MASAL') ...[
                      _buildMasalChecklist(context),
                      _buildUnpaidChecklist(context),
                    ],
                    if(formType == 'CUTI' || formType == 'IJIN') ...[
                      _buildTahunanChecklist(context),
                      if(formType == 'CUTI') ...[
                        _buildKhususChecklist(context),
                      ]
                    ],
                    if(formType == 'CUTI') ...[
                        _buildUnpaidChecklist(context),
                        _buildGantiLiburChecklist(context),
                    ],
                  ],
                  const SizedBox(height: 30),
                ],
              );
            }
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 15, 20, 15),
          child: GetBuilder<CicCutiControl>(
            id: 'form_cuti',
            builder: (_) {
              bool isSubmittable = controller.canSubmit;
              return Row(
                children: [
                  if(controller.currentId != '') ...[
                    AFwidget.tombol(
                      label: 'Hapus',
                      color: Colors.red,
                      onPressed: () {
                          controller.hapusData(controller.currentId);
                      },
                      minimumSize: const Size(100, 40),
                    ),
                    if (controller.formType == 'CUTI') ...[
                      const SizedBox(width: 10),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.print, size: 16),
                        label: const Text('Cetak'),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.blueGrey, foregroundColor: Colors.white, minimumSize: const Size(100, 40)),
                        onPressed: () async {
                            AFwidget.loading();
                            var hasil = await AFdatabase.download(url: 'cic/cuti/excel/form/${controller.currentId}');
                            Get.back();
                            if(hasil.success) {
                              AFwidget.formWarning(
                                label: 'Form Cuti telah berhasil di-download. Silakan periksa direktori Download Anda (${hasil.message})',
                                warna: Colors.green,
                                ikon: Icons.info,
                              );
                            } else {
                              AFwidget.formWarning(label: 'Gagal men-download form cuti. [${hasil.message}]');
                            }
                        },
                      ),
                    ],
                    const SizedBox(width: 20),
                  ],
                  Expanded(
                    child: Text(
                      controller.debugCanSubmitReason, 
                      style: const TextStyle(color: Colors.red, fontSize: 12, fontStyle: FontStyle.italic),
                    ),
                  ),
                  AFwidget.tombol(
                    label: 'Batal',
                    color: Colors.orange,
                    onPressed: Get.back,
                    minimumSize: const Size(120, 40),
                  ),
                  const SizedBox(width: 20),
                  AFwidget.tombol(
                    label: 'Simpan',
                    color: isSubmittable ? Colors.blue : Colors.grey,
                    onPressed: isSubmittable ? () {
                        controller.submitForm();
                    } : null,
                    minimumSize: const Size(120, 40),
                  ),
                ],
              );
            }
          ),
        ),
      ],
    );
  }

  Widget _buildKaryawanSelector() {
    return Padding(
        padding: const EdgeInsets.fromLTRB(20, 11, 20, 0),
        child: Row(
            children: [
                SizedBox(width: 150, child: Text('Pilih Karyawan')),
                Expanded(
                    child: AFwidget.comboField(
                      value: controller.selectedKaryawan?.nama ?? '',
                      label: '',
                      warnaBackground: controller.currentId != '' ? Colors.grey.shade200 : null,
                      onTap: controller.currentId != '' ? null : () async {
                        var a = await controller.pilihKaryawan(value: controller.selectedKaryawan?.id ?? '');
                        if(a != null && a.value != controller.selectedKaryawan?.id) {
                          controller.setKaryawan(Karyawan.fromMap(a.data!));
                        }
                      },
                    ),
                ),
            ]
        )
    );
  }

  Widget _buildKaryawanInfo() {
    Karyawan k = controller.selectedKaryawan!;
    return Padding(
        padding: const EdgeInsets.fromLTRB(20, 11, 20, 0),
        child: Row(
            children: [
                SizedBox(width: 150),
                Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Table(
                        columnWidths: const {
                          0: IntrinsicColumnWidth(),
                          1: FixedColumnWidth(15),
                          2: FlexColumnWidth(),
                        },
                        children: [
                          TableRow(children: [const Padding(padding: EdgeInsets.only(right: 15), child: Text('Nama')), const Text(':'), Text(k.nama, style: const TextStyle(fontWeight: FontWeight.bold))]),
                          TableRow(children: [const Padding(padding: EdgeInsets.only(top: 5, right: 15), child: Text('Bagian')), const Padding(padding: EdgeInsets.only(top: 5), child: Text(':')), Padding(padding: const EdgeInsets.only(top: 5), child: Text(k.divisi.nama))]),
                          TableRow(children: [const Padding(padding: EdgeInsets.only(top: 5, right: 15), child: Text('Jabatan')), const Padding(padding: EdgeInsets.only(top: 5), child: Text(':')), Padding(padding: const EdgeInsets.only(top: 5), child: Text(k.jabatan.nama))]),
                          TableRow(children: [const Padding(padding: EdgeInsets.only(top: 5, right: 15), child: Text('NIK')), const Padding(padding: EdgeInsets.only(top: 5), child: Text(':')), Padding(padding: const EdgeInsets.only(top: 5), child: Text(k.nik))]),
                          TableRow(children: [const Padding(padding: EdgeInsets.only(top: 5, right: 15), child: Text('Status Karyawan')), const Padding(padding: EdgeInsets.only(top: 5), child: Text(':')), Padding(padding: const EdgeInsets.only(top: 5), child: Text(k.statusKerja.nama))]),
                          TableRow(children: [const Padding(padding: EdgeInsets.only(top: 5, right: 15), child: Text('Tanggal Mulai Masuk Kerja')), const Padding(padding: EdgeInsets.only(top: 5), child: Text(':')), Padding(padding: const EdgeInsets.only(top: 5), child: Text(AFconvert.matDate(k.tanggalMasuk)))]),
                        ],
                      ),
                    )
                )
            ]
        )
    );
  }

  
  Widget _buildMasalChecklist(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 11, 20, 0),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Checkbox(
                    value: controller.cekMasal,
                    onChanged: (controller.currentId != '') ? null : (val) {
                      controller.cekMasal = val ?? false;
                      controller.update(['form_cuti']);
                    },
                  ),
                  const Text('1. Cuti Masal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ],
              ),
              if (controller.cekMasal) ...[
                Padding(
                  padding: const EdgeInsets.only(left: 35, top: 10),
                  child: Column(
                    children: [
                      _infoRow('Hak cuti tahunan periode ${controller.filterTahun.label}', '${controller.totalHakCuti} Hari'),
                      _infoRow('Cuti Yang Sudah Diambil', '${controller.sudahDiambil} Hari'),
                      _infoRow('Cuti Masal; Idul Fitri/Natal/Bersama', '${controller.cutiMasal} Hari'),
                      _infoRow('Cuti Yang Belum Diambil', '${controller.belumDiambil} Hari'),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          children: [
                            const Expanded(child: Text('Cuti Masal Yang Akan Diambil')),
                            SizedBox(
                              width: 100,
                              child: AFwidget.textField(
                                controller: controller.txtLamaMasal, readOnly: controller.currentId != '',
                                keyboard: const TextInputType.numberWithOptions(decimal: true),
                                suffix: const Padding(padding: EdgeInsets.only(top: 15), child: Text('Hari')),
                                inputformatters: [
                                  CurrencyTextInputFormatter.currency(
                                    symbol: '',
                                    decimalDigits: 0,
                                  ),
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      (() {
                          int mx = AFconvert.keInt(controller.txtLamaMasal.text);
                          return _buildDateSelector(context, (controller.formType == 'IJIN' ? 'Tanggal Ijin' : 'Tanggal Cuti'), controller.tglMasal, max: mx, readOnly: controller.currentId != '');
                      })(),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                            SizedBox(width: 150, child: Text('Keterangan')),
                            Expanded(
                                child: AFwidget.textField(
                                  controller: controller.txtKetMasal,
                                  label: '',
                                  onchanged: (val) { controller.update(['form_cuti']); },
                                ),
                            )
                        ]
                      ),
                    ]
                  )
                )
              ]
            ]
          )
        )
      )
    );
  }

  Widget _buildTahunanChecklist(BuildContext context) {
    bool disableCheckbox = false;
    if (formType == 'IJIN' && controller.hasJatah) {
      disableCheckbox = true; // Cannot uncheck
    }
    if (!controller.hasJatah) {
      disableCheckbox = true; // Cannot check (both CUTI and IJIN)
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 11, 20, 0),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Checkbox(
                    value: controller.cekTahunan,
                    onChanged: (disableCheckbox || controller.currentId != '') ? null : (val) {
                      controller.cekTahunan = val ?? false;
                      controller.update(['form_cuti']);
                    },
                  ),
                  const Text('1. Cuti Tahunan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ],
              ),
              if (!controller.hasJatah && controller.selectedKaryawan != null) ...[
                Padding(
                  padding: const EdgeInsets.only(left: 45, top: 10, bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Jatah cuti tahunan periode ${controller.filterTahun.label} belum diinput untuk karyawan ini.',
                        style: const TextStyle(color: Colors.red),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: () {
                          showCicJatahCutiTahunanForm('', 
                            defaultKaryawanId: controller.selectedKaryawan?.id,
                            defaultKaryawanNama: controller.selectedKaryawan?.nama,
                            defaultTahun: controller.filterTahun.value,
                          );
                        },
                        child: const Text('Input Sekarang'),
                      ),
                    ],
                  ),
                ),
              ],
              if(controller.cekTahunan) ...[
                Padding(
                  padding: const EdgeInsets.only(left: 35),
                  child: Column(
                    children: [
                      _infoRow('Hak cuti tahunan periode ${controller.filterTahun.label}', '${controller.formatHari(controller.totalHakCuti)} Hari'),
                      _infoRow('Cuti Yang Sudah Diambil', '${controller.formatHari(controller.sudahDiambil)} Hari'),
                      _infoRow('Cuti Masal; Idul Fitri/Natal/Bersama', '${controller.formatHari(controller.cutiMasal)} Hari'),
                      _infoRow('Cuti Yang Belum Diambil', '${controller.formatHari(controller.belumDiambil)} Hari'),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          children: [
                            Expanded(child: Text(controller.formType == 'IJIN' ? 'Ijin Yang Akan Diambil' : 'Cuti Yang Akan Diambil')),
                            if (controller.formType == 'IJIN') ...[
                              Checkbox(
                                value: controller.cekIjinSetengah,
                                onChanged: (controller.currentId != '') ? null : (val) {
                                  controller.cekIjinSetengah = val ?? false;
                                  controller.syncIjinDatesAndSisa();
                                },
                              ),
                              const Text('Setengah Hari'),
                              const SizedBox(width: 12),
                              Checkbox(
                                value: controller.cekIjinFull,
                                onChanged: (controller.currentId != '') ? null : (val) {
                                  controller.cekIjinFull = val ?? false;
                                  if (!controller.cekIjinFull) {
                                    controller.txtAkanDiambil.clear();
                                  } else if (controller.txtAkanDiambil.text.isEmpty) {
                                    controller.txtAkanDiambil.text = '1';
                                  }
                                  controller.syncIjinDatesAndSisa();
                                },
                              ),
                              const Text('Full Hari'),
                              const SizedBox(width: 8),
                            ],
                            SizedBox(
                              width: 100,
                              child: AFwidget.textField(
                                controller: controller.txtAkanDiambil,
                                enabled: controller.formType != 'IJIN' ? (controller.currentId == '') : (controller.currentId == '' && controller.cekIjinFull),
                                readOnly: controller.currentId != '' || (controller.formType == 'IJIN' && !controller.cekIjinFull),
                                backgroudColor: (controller.formType == 'IJIN' && !controller.cekIjinFull) ? Colors.grey.shade200 : null,
                                keyboard: const TextInputType.numberWithOptions(decimal: true),
                                suffix: const Padding(padding: EdgeInsets.only(top: 15), child: Text('Hari')),
                                inputformatters: [
                                  CurrencyTextInputFormatter.currency(
                                    symbol: '',
                                    decimalDigits: 0,
                                  ),
                                ],
                                onchanged: (val) {
                                  controller.syncIjinDatesAndSisa();
                                },
                              ),
                            )
                          ],
                        ),
                      ),
                      _infoRow('Sisa Hak Cuti Tahunan', '${controller.formatHari(controller.sisaHakCuti)} Hari'),
                      const SizedBox(height: 10),
                      (() {
                        int mx = controller.expectedTglTahunanCount;
                        return _buildDateSelector(context, (controller.formType == 'IJIN' ? 'Tanggal Ijin' : 'Tanggal Cuti'), controller.tglTahunan, max: mx, readOnly: controller.currentId != '');
                      })(),
                      const SizedBox(height: 10),
                      Row(
                          children: [
                              SizedBox(width: 150, child: Text('Keterangan')),
                              Expanded(
                                  child: AFwidget.textField(
                                    controller: controller.txtKetTahunan,
                                    label: '',
                                  onchanged: (val) { controller.update(['form_cuti']); },
                                  ),
                              )
                          ]
                      )
                    ],
                  ),
                ),
              ]
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKhususChecklist(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 11, 20, 0),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Checkbox(
                    value: controller.cekKhusus,
                    onChanged: (controller.currentId != '') ? null : (val) {
                      controller.cekKhusus = val ?? false;
                      controller.update(['form_cuti']);
                    },
                  ),
                  const Text('2. Cuti Khusus Tanggungan Perusahaan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ],
              ),
              if(controller.cekKhusus) ...[
                Padding(
                  padding: const EdgeInsets.only(left: 35),
                  child: Column(
                    children: [
                      Row(
                        children: [
                            SizedBox(width: 150, child: Text('Jenis Cuti Khusus')),
                            Expanded(
                                child: AFwidget.comboField(
                                  value: controller.jenisKhusus?.label ?? '',
                                  label: '',
                                  warnaBackground: controller.currentId != '' ? Colors.grey.shade200 : null,
                                  onTap: controller.currentId != '' ? null : () async {
                                    var a = await controller.pilihJenisKhusus(value: controller.jenisKhusus?.value ?? '');
                                    if(a != null && a.value != controller.jenisKhusus?.value) {
                                      controller.jenisKhusus = a;
                                      var dbData = a.data;
                                      double lama = AFconvert.keDouble(dbData?['lama_hari']);
                                      controller.satuanKhusus = AFconvert.keString(dbData?['satuan']);
                                      controller.txtLamaKhusus.text = lama == 0 ? '' : (lama == lama.toInt() ? lama.toInt().toString() : lama.toString());
                                      controller.update(['form_cuti']);
                                    }
                                  },
                                ),
                            )
                        ]
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                            SizedBox(width: 150, child: Text(controller.satuanKhusus == 'bulan' ? 'Lama Cuti (Bulan)' : 'Lama Cuti (Hari)')),
                            Expanded(
                                child: AFwidget.textField(
                                  controller: controller.txtLamaKhusus, readOnly: controller.currentId != '',
                                  label: '',
                                  keyboard: const TextInputType.numberWithOptions(decimal: true),
                                  inputformatters: [
                                    CurrencyTextInputFormatter.currency(
                                      symbol: '',
                                      decimalDigits: controller.satuanKhusus == 'bulan' ? 2 : 0,
                                    ),
                                  ],
                                  onchanged: (val) {
                                    controller.update(['form_cuti']);
                                  }
                                ),
                            )
                        ]
                      ),
                      const SizedBox(height: 10),
                      (() {
                          double lm = AFconvert.keDouble(controller.txtLamaKhusus.text);
                          bool isRange = lm > 5 || controller.satuanKhusus == 'bulan';
                          if (isRange) {
                              return Column(
                                  children: [
                                      Row(
                                          children: [
                                              SizedBox(width: 150, child: Text('Tanggal Awal')),
                                              Expanded(
                                                  child: AFwidget.textField(
                                                      controller: controller.txtTglAwalKhusus,
                                                      label: '',
                                                      readOnly: true,
                                                      ontap: () async {
                                                          DateTime? picked = await AFwidget.pickDate(
                                                              context: context,
                                                              initialDate: AFconvert.keTanggal(controller.txtTglAwalKhusus.text) ?? DateTime.now(),
                                                          );
                                                          if(picked != null) {
                                                              if(controller.isTanggalDuplicate(picked, skipKategori: 'KHUSUS')) {
                                                                  AFwidget.snackbar('Sebagian tanggal bentrok dengan kategori lain');
                                                              } else {
                                                                  controller.txtTglAwalKhusus.text = AFconvert.matYMD(picked);
                                                                  controller.update(['form_cuti']);
                                                              }
                                                          }
                                                      }
                                                  )
                                              )
                                          ]
                                      ),
                                      const SizedBox(height: 10),
                                      Row(
                                          children: [
                                              SizedBox(width: 150, child: Text('Tanggal Akhir')),
                                              Expanded(
                                                  child: AFwidget.textField(
                                                      controller: controller.txtTglAkhirKhusus,
                                                      label: '',
                                                      readOnly: true,
                                                      ontap: () async {
                                                          DateTime? picked = await AFwidget.pickDate(
                                                              context: context,
                                                              initialDate: AFconvert.keTanggal(controller.txtTglAkhirKhusus.text) ?? DateTime.now(),
                                                          );
                                                          if(picked != null) {
                                                              if(controller.isTanggalDuplicate(picked, skipKategori: 'KHUSUS')) {
                                                                  AFwidget.snackbar('Sebagian tanggal bentrok dengan kategori lain');
                                                              } else {
                                                                  controller.txtTglAkhirKhusus.text = AFconvert.matYMD(picked);
                                                                  controller.update(['form_cuti']);
                                                              }
                                                          }
                                                      }
                                                  )
                                              )
                                          ]
                                      )
                                  ]
                              );
                          } else {
                              return _buildDateSelector(context, (controller.formType == 'IJIN' ? 'Tanggal Ijin' : 'Tanggal Cuti'), controller.tglKhusus, max: lm.toInt(), readOnly: controller.currentId != '');
                          }
                      })(),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                            SizedBox(width: 150, child: Text('Keterangan')),
                            Expanded(
                                child: AFwidget.textField(
                                  controller: controller.txtKetKhusus,
                                  label: '',
                                  onchanged: (val) { controller.update(['form_cuti']); },
                                ),
                            )
                        ]
                      )
                    ],
                  ),
                ),
              ]
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUnpaidChecklist(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 11, 20, 0),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Checkbox(
                    value: controller.cekUnpaid,
                    onChanged: (controller.currentId != '') ? null : (val) {
                      controller.cekUnpaid = val ?? false;
                      controller.update(['form_cuti']);
                    },
                  ),
                  const Text('3. Cuti Diluar Tanggungan Perusahaan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ],
              ),
              if(controller.cekUnpaid) ...[
                Padding(
                  padding: const EdgeInsets.only(left: 35),
                  child: Column(
                    children: [
                      Row(
                        children: [
                            SizedBox(width: 150, child: Text('Jenis Unpaid Leave')),
                            Expanded(
                                child: AFwidget.comboField(
                                  value: controller.jenisUnpaid?.label ?? '',
                                  label: '',
                                  warnaBackground: controller.currentId != '' ? Colors.grey.shade200 : null,
                                  onTap: controller.currentId != '' ? null : () async {
                                    var a = await controller.pilihJenisUnpaid(value: controller.jenisUnpaid?.value ?? '');
                                    if(a != null && a.value != controller.jenisUnpaid?.value) {
                                      controller.jenisUnpaid = a;
                                      controller.update(['form_cuti']);
                                    }
                                  },
                                ),
                            )
                        ]
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                            SizedBox(width: 150, child: Text('Lama Cuti (Hari)')),
                            Expanded(
                                child: AFwidget.textField(
                                  controller: controller.txtLamaUnpaid, readOnly: controller.currentId != '',
                                  label: '',
                                  keyboard: const TextInputType.numberWithOptions(decimal: true),
                                  inputformatters: [
                                    CurrencyTextInputFormatter.currency(
                                      symbol: '',
                                      decimalDigits: controller.satuanKhusus == 'bulan' ? 2 : 0,
                                    ),
                                  ],
                                  onchanged: (val) {
                                    controller.update(['form_cuti']);
                                  }
                                ),
                            )
                        ]
                      ),
                      const SizedBox(height: 10),
                      (() {
                          int mx = AFconvert.keInt(controller.txtLamaUnpaid.text);
                          return _buildDateSelector(context, (controller.formType == 'IJIN' ? 'Tanggal Ijin' : 'Tanggal Cuti'), controller.tglUnpaid, max: mx, readOnly: controller.currentId != '');
                      })(),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                            SizedBox(width: 150, child: Text('Keterangan')),
                            Expanded(
                                child: AFwidget.textField(
                                  controller: controller.txtKetUnpaid,
                                  label: '',
                                  onchanged: (val) { controller.update(['form_cuti']); },
                                ),
                            )
                        ]
                      )
                    ],
                  ),
                ),
              ]
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGantiLiburChecklist(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 11, 20, 0),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Checkbox(
                    value: controller.cekGantiLibur,
                    onChanged: (controller.currentId != '') ? null : (val) {
                      controller.cekGantiLibur = val ?? false;
                      controller.update(['form_cuti']);
                    },
                  ),
                  const Text('4. Penggantian Hari Libur', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ],
              ),
              if(controller.cekGantiLibur) ...[
                Padding(
                  padding: const EdgeInsets.only(left: 35),
                  child: Column(
                    children: [
                      Row(
                        children: [
                            SizedBox(width: 150, child: Text('Lama Cuti (Hari)')),
                            Expanded(
                                child: AFwidget.textField(
                                  controller: controller.txtLamaGantiLibur, readOnly: controller.currentId != '',
                                  label: '',
                                  keyboard: const TextInputType.numberWithOptions(decimal: true),
                                  inputformatters: [
                                    CurrencyTextInputFormatter.currency(
                                      symbol: '',
                                      decimalDigits: 0,
                                    ),
                                  ],
                                  onchanged: (val) {
                                    controller.update(['form_cuti']);
                                  }
                                ),
                            )
                        ]
                      ),
                      const SizedBox(height: 10),
                      (() {
                          int mx = AFconvert.keInt(controller.txtLamaGantiLibur.text);
                          return _buildDateSelector(context, 'Tanggal Penggantian', controller.tglGantiLibur, max: mx, readOnly: controller.currentId != '');
                      })(),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                            SizedBox(width: 150, child: Text('Keterangan')),
                            Expanded(
                                child: AFwidget.textField(
                                  controller: controller.txtKetGantiLibur,
                                  label: '',
                                  onchanged: (val) { controller.update(['form_cuti']); },
                                ),
                            )
                        ]
                      )
                    ],
                  ),
                ),
              ]
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildDateSelector(BuildContext context, String label, List<DateTime> dates, {int max = 0, bool readOnly = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 150,
          child: Padding(
            padding: const EdgeInsets.only(top: 10.0),
            child: Text(label),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if(dates.isNotEmpty)
                Wrap(
                  spacing: 10,
                  children: dates.map((d) => Chip(
                    label: Text(AFconvert.matDate(d)),
                    onDeleted: readOnly ? null : () {
                      dates.remove(d);
                      controller.update(['form_cuti']);
                    },
                  )).toList(),
                ),
              (readOnly || max <= 0 || dates.length >= max)
              ? const SizedBox()
              : Padding(
                  padding: dates.isNotEmpty ? const EdgeInsets.only(top: 10) : EdgeInsets.zero,
                  child: TextButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text('Tambah Tanggal'),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                      alignment: Alignment.centerLeft,
                    ),
                    onPressed: () async {
                      DateTime? picked = await AFwidget.pickDate(
                        context: context,
                        initialDate: DateTime.now(),
                      );
                      if(picked != null) {
                        bool exists = controller.isTanggalDuplicate(picked);
                        if(exists) {
                          AFwidget.snackbar('Tanggal tersebut sudah dipilih (termasuk di kategori lain)');
                        } else {
                          dates.add(picked);
                          controller.update(['form_cuti']);
                        }
                      }
                    },
                  ),
                ),
              if (label != 'Tgl Masuk Kembali' && max > 0 && dates.length < max)
                Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Text(
                    '⚠️ Jumlah tanggal cuti (${dates.length}) kurang dari lama cuti ($max hari).',
                    style: const TextStyle(color: Colors.orange, fontSize: 12),
                  ),
                ),
              if (dates.length > max)
                Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Text(
                    '⛔ Jumlah tanggal cuti (${dates.length}) melebihi lama cuti ($max hari). Silakan hapus tanggal berlebih.',
                    style: const TextStyle(color: Colors.red, fontSize: 12),
                  ),
                )
            ],
          ),
        )
      ],
    );
  }
}
