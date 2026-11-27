import 'package:fjghrd/controllers/cic_cuti_masal_control.dart';
import 'package:fjghrd/utils/af_widget.dart';
import 'package:fjghrd/utils/af_convert.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class CicCutiMasalView extends StatelessWidget {
  const CicCutiMasalView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CicCutiMasalControl>(
      init: CicCutiMasalControl(),
      builder: (controller) {
        return Scaffold(
          body: Column(
            children: [
              AFwidget.pageHeader(
                title: 'FORM CUTI MASAL CIC',
                icon: Icons.groups,
                onBack: () => Get.back(),
                children: [
                  const Spacer(),
                  IconButton(
                    onPressed: () => _showPengaturanDialog(context, controller),
                    icon: const Icon(Icons.settings, color: Colors.white),
                    tooltip: 'Pengaturan Cuti Masal',
                  ),
                ],
              ),
              _buildTopSection(context, controller),
              if (controller.isGenerated)
                Expanded(
                  child: _buildTableSection(context, controller),
                ),
              if (controller.isGenerated)
                _buildBottomAction(controller),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTopSection(BuildContext context, CicCutiMasalControl controller) {
    return Padding(
      padding: const EdgeInsets.all(15.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 1,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 11, 20, 0),
                  child: Row(
                    children: [
                      const SizedBox(width: 150, child: Text('Tahun Cuti')),
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            var a = await controller.pilihTahun(value: controller.filterTahun.value);
                            if(a != null) controller.ubahTahun(a);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(controller.filterTahun.label),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                AFwidget.barisText(
                  label: 'Keterangan',
                  controller: controller.txtKeperluan,
                  isTextArea: true,
                  onchanged: (v) => controller.update(),
                ),
                AFwidget.barisText(
                  label: 'Tgl Kembali',
                  controller: controller.txtTglKembali,
                  readOnly: true,
                  ontap: () async {
                    var a = await AFwidget.pickDate(context: context, 
                      initialDate: AFconvert.keTanggal(controller.txtTglKembali.text) ?? DateTime.now(),
                    );
                    if(a != null) {
                      controller.txtTglKembali.text = AFconvert.matYMD(a);
                      controller.update();
                    }
                  }
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            flex: 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AFwidget.barisText(
                  label: 'Lama Hari',
                  controller: controller.txtLamaHariGlobal,
                  isNumber: true,
                  onchanged: (v) => controller.update(),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 11, 20, 0),
                  child: Row(
                    children: [
                      const SizedBox(width: 150, child: Text('Tanggal Cuti')),
                      Expanded(
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            for (var tgl in controller.listTanggalGlobal)
                              Chip(
                                label: Text(DateFormat('dd-MM-yyyy').format(tgl)),
                                onDeleted: () {
                                  controller.listTanggalGlobal.remove(tgl);
                                  controller.update();
                                },
                              ),
                            if (controller.listTanggalGlobal.length < AFconvert.keInt(controller.txtLamaHariGlobal.text))
                              ActionChip(
                                label: const Text('Tambah Tanggal'),
                                avatar: const Icon(Icons.add, size: 16),
                                onPressed: () async {
                                  var a = await AFwidget.pickDate(context: context, initialDate: DateTime.now());
                                  if (a != null) {
                                    if(controller.listTanggalGlobal.any((e) => e.year == a.year && e.month == a.month && e.day == a.day)) {
                                      AFwidget.snackbar('Tanggal sudah dipilih');
                                      return;
                                    }
                                    controller.listTanggalGlobal.add(a);
                                    controller.update();
                                  }
                                },
                              )
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          controller.debugCanGenerateReason,
                          style: const TextStyle(color: Colors.red, fontSize: 12, fontStyle: FontStyle.italic),
                        ),
                      ),
                      ElevatedButton(
                        onPressed: controller.canGenerate ? controller.generateGlobal : null,
                        child: Text(controller.isGenerated ? 'Regenerate ke Semua Karyawan' : 'Generate ke Semua Karyawan'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableSection(BuildContext context, CicCutiMasalControl controller) {
    // Custom Table to support sticky header and auto-expanding rows
    return LayoutBuilder(
      builder: (context, constraints) {
        double minTblWidth = 1000;
        double extraWidth = constraints.maxWidth > minTblWidth ? constraints.maxWidth - minTblWidth : 0;
        double namaWidth = 150 + extraWidth;

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth > minTblWidth ? constraints.maxWidth : minTblWidth),
            child: Column(
              children: [
                // HEADER
                Container(
                  color: Colors.grey[200],
                  padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 0),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 50,
                        child: Checkbox(
                          value: controller.checkSemua,
                          onChanged: controller.toggleCheckSemua,
                        ),
                      ),
                      SizedBox(
                        width: namaWidth, 
                        child: Row(
                          children: [
                            Text('${controller.listKaryawan.where((e) => e.isChecked).length} / ${controller.listKaryawan.length} Karyawan', style: const TextStyle(fontWeight: FontWeight.bold)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: SizedBox(
                                height: 30,
                                child: TextField(
                                  controller: controller.txtCari,
                                  style: const TextStyle(fontSize: 13),
                                  decoration: InputDecoration(
                                    isDense: true,
                                    filled: true,
                                    fillColor: Colors.white,
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                                    hintText: 'Cari karyawan...',
                                    border: const OutlineInputBorder(),
                                    suffixIconConstraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                                    suffixIcon: controller.txtCari.text.isNotEmpty
                                        ? InkWell(
                                            onTap: () {
                                              controller.txtCari.clear();
                                            },
                                            child: const Icon(Icons.close, size: 16),
                                          )
                                        : const SizedBox(width: 30, height: 30),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                          ],
                        )
                      ),
                      const SizedBox(width: 130, child: Text('Jabatan', style: TextStyle(fontWeight: FontWeight.bold))),
                      const SizedBox(width: 150, child: Text('Kuota Info', style: TextStyle(fontWeight: FontWeight.bold))),
                      const SizedBox(width: 80, child: Text('Lama Hari', style: TextStyle(fontWeight: FontWeight.bold))),
                      const SizedBox(width: 280, child: Text('Tanggal Cuti', style: TextStyle(fontWeight: FontWeight.bold))),
                      const SizedBox(width: 160, child: Text('Alokasi & Sisa', style: TextStyle(fontWeight: FontWeight.bold))),
                    ],
                  ),
                ),
                const Divider(height: 1, thickness: 1),
                // BODY
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.vertical,
                    child: Column(
                      children: controller.listKaryawan.where((k) => k.nama.toLowerCase().contains(controller.txtCari.text.toLowerCase())).map((k) {
                        return Container(
                          decoration: BoxDecoration(
                            color: !k.isChecked ? Colors.grey.withValues(alpha: 0.1) : null,
                            border: const Border(bottom: BorderSide(color: Colors.black12)),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // Checkbox
                              SizedBox(
                                width: 50,
                                child: Checkbox(
                                  value: k.isChecked,
                                  onChanged: (val) => controller.checkKaryawan(k, val),
                                ),
                              ),
                              // Nama
                              SizedBox(
                                width: namaWidth,
                                child: Opacity(
                                  opacity: k.isChecked ? 1.0 : 0.4,
                                  child: Text(k.nama),
                                ),
                              ),
                              // Jabatan
                              SizedBox(
                                width: 130,
                                child: Opacity(
                                  opacity: k.isChecked ? 1.0 : 0.4,
                                  child: Text(k.jabatan),
                                ),
                              ),
                              // Kuota Info
                              SizedBox(
                                width: 150,
                                child: Opacity(
                                  opacity: k.isChecked ? 1.0 : 0.4,
                                  child: k.hasJatah
                                      ? Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text('Hak: ${k.totalHakCuti}, Sisa: ${k.belumDiambil}', style: const TextStyle(fontSize: 12)),
                                            Text('Diambil: ${k.sudahDiambil}, C.Masal: ${k.cutiMasalLama}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                          ],
                                        )
                                      : Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            const Text('Belum ada jatah', style: TextStyle(color: Colors.red, fontSize: 12)),
                                            InkWell(
                                              onTap: k.isChecked ? () => controller.inputJatahKaryawan(k) : null,
                                              child: const Text('Input Jatah', style: TextStyle(color: Colors.blue, fontSize: 12, decoration: TextDecoration.underline)),
                                            )
                                          ],
                                        ),
                                ),
                              ),
                              // Lama Hari
                              SizedBox(
                                width: 80,
                                child: Opacity(
                                  opacity: k.isChecked ? 1.0 : 0.4,
                                  child: Padding(
                                    padding: const EdgeInsets.only(right: 15),
                                    child: TextFormField(
                                      controller: k.txtLamaHari,
                                      enabled: k.isChecked,
                                      keyboardType: TextInputType.number,
                                      textAlign: TextAlign.center,
                                      decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.all(8)),
                                      onChanged: (v) => controller.update(),
                                    ),
                                  ),
                                ),
                              ),
                              // Tanggal Cuti
                              SizedBox(
                                width: 280,
                                child: Opacity(
                                  opacity: k.isChecked ? 1.0 : 0.4,
                                  child: Wrap(
                                    spacing: 5,
                                    runSpacing: 5,
                                    children: [
                                      for (var tgl in k.inputDates)
                                        Chip(
                                          label: Text(DateFormat('dd-MM').format(tgl), style: const TextStyle(fontSize: 11)),
                                          padding: const EdgeInsets.all(0),
                                          onDeleted: k.isChecked ? () {
                                            k.inputDates.remove(tgl);
                                            controller.update();
                                          } : null,
                                        ),
                                      if (k.inputDates.length < k.inputLamaHari && k.inputLamaHari <= AFconvert.keInt(controller.txtLamaHariGlobal.text))
                                        ActionChip(
                                          label: const Text('+', style: TextStyle(fontSize: 11)),
                                          padding: const EdgeInsets.all(0),
                                          onPressed: k.isChecked ? () async {
                                            var a = await controller.pilihTanggalKaryawan(k);
                                            if (a != null) {
                                              k.inputDates.add(a);
                                              controller.update();
                                            }
                                          } : null,
                                        )
                                    ],
                                  ),
                                ),
                              ),
                              // Alokasi & Sisa
                              SizedBox(
                                width: 160,
                                child: Opacity(
                                  opacity: k.isChecked ? 1.0 : 0.4,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      RichText(
                                        text: TextSpan(
                                          style: const TextStyle(fontSize: 12, color: Colors.black),
                                          children: [
                                            const TextSpan(text: 'Cuti Masal: '),
                                            TextSpan(text: '${k.splitCutiMasal}'),
                                            TextSpan(text: ' | Unpaid: ', style: TextStyle(color: k.splitUnpaid > 0 ? Colors.orange : Colors.black)),
                                            TextSpan(
                                              text: '${k.splitUnpaid}',
                                              style: TextStyle(color: k.splitUnpaid > 0 ? Colors.orange : Colors.black, fontWeight: k.splitUnpaid > 0 ? FontWeight.bold : FontWeight.normal),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      RichText(
                                        text: TextSpan(
                                          style: const TextStyle(fontSize: 12, color: Colors.black),
                                          children: [
                                            TextSpan(text: 'Sisa Akhir: ', style: TextStyle(color: k.sisaAkhir == 0 ? Colors.black : (k.sisaAkhir > 0 ? Colors.green : Colors.red))),
                                            TextSpan(
                                              text: '${k.sisaAkhir}',
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: k.sisaAkhir == 0 ? Colors.black : (k.sisaAkhir > 0 ? Colors.green : Colors.red),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (k.bolehMinus && (k.splitUnpaid > 0 || k.pindahKeMinus))
                                        Container(
                                          margin: const EdgeInsets.only(top: 4),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              SizedBox(
                                                width: 16,
                                                height: 16,
                                                child: Checkbox(
                                                  value: k.pindahKeMinus,
                                                  onChanged: (val) {
                                                    k.pindahKeMinus = val ?? false;
                                                    controller.update();
                                                  },
                                                ),
                                              ),
                                              const SizedBox(width: 4),
                                              const Text('Pindah ke Cuti Masal', style: TextStyle(fontSize: 10, color: Colors.blue)),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBottomAction(CicCutiMasalControl controller) {
    return Container(
      padding: const EdgeInsets.all(15),
      color: Colors.grey[100],
      child: GetBuilder<CicCutiMasalControl>(
        builder: (_) {
          bool isSubmittable = controller.canSubmit;
          return Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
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
                onPressed: isSubmittable ? controller.simpanData : null,
                minimumSize: const Size(120, 40),
              ),
            ],
          );
        }
      ),
    );
  }

  void _showPengaturanDialog(BuildContext context, CicCutiMasalControl controller) {
    bool isPotongJatah = controller.cutiMasalPotongJatah;
    AFwidget.dialog(
      barrierDismissible: false,
      contentPadding: EdgeInsets.zero,
      backgroundColor: Colors.transparent,
      Container(
        width: 460,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.all(Radius.circular(15)),
        ),
        child: StatefulBuilder(
          builder: (context, setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AFwidget.formHeader('Pengaturan Cuti Masal', icon: Icons.settings),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
                  child: CheckboxListTile(
                    value: isPotongJatah,
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Cuti masal mengurangi jatah cuti tahunan',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      isPotongJatah
                          ? 'Aktif: tanggal cuti masal memotong sisa hak cuti tahunan.'
                          : 'Nonaktif: cuti masal tidak mengurangi sisa hak cuti tahunan.',
                      style: const TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                    onChanged: (val) {
                      setState(() {
                        isPotongJatah = val ?? true;
                      });
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 15, 20, 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      AFwidget.tombol(
                        label: 'Batal',
                        color: Colors.orange,
                        onPressed: Get.back,
                        minimumSize: const Size(110, 40),
                      ),
                      const SizedBox(width: 20),
                      AFwidget.tombol(
                        label: 'Simpan',
                        color: Colors.blue,
                        onPressed: () => controller.simpanPengaturanCutiMasal(isPotongJatah),
                        minimumSize: const Size(110, 40),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
