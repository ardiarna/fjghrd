import 'package:fjghrd/controllers/home_control.dart';
import 'package:fjghrd/controllers/karyawan_control.dart';
import 'package:fjghrd/models/karyawan.dart';
import 'package:fjghrd/utils/af_plutogrid.dart';
import 'package:fjghrd/utils/af_plutogrid_config.dart';
import 'package:fjghrd/utils/af_convert.dart';
import 'package:fjghrd/utils/af_widget.dart';
import 'package:fjghrd/views/karyawan_view.dart';
import 'package:flutter/material.dart';
import 'package:fjghrd/models/durasi_tanggal.dart';
import 'package:get/get.dart';
import 'package:pluto_grid/pluto_grid.dart';

class CalonKaryawanView extends StatelessWidget {
  CalonKaryawanView({super.key}) {
    if (!controller.isCalonLoaded) {
      controller.loadCalonKaryawans();
    }
  }

  final KaryawanControl controller = Get.isRegistered<KaryawanControl>()
      ? Get.find<KaryawanControl>()
      : Get.put(KaryawanControl());
  final homeControl = Get.find<HomeControl>();

  List<PlutoRow> _buildRows(List<Karyawan> rowData) {
    var now = DateTime.now();
    return List.generate(
      rowData.length,
          (index) {
        Duration d = now.difference(rowData[index].tanggalMasuk ?? now);
        int tahun = d.inDays ~/ 365;
        int bulan = (d.inDays % 365) ~/ 30;
        return PlutoRow(
          cells: {
            'urutan': PlutoCell(value: index+1),
            'area': PlutoCell(value: rowData[index].area.nama),
            'id': PlutoCell(value: rowData[index].id),
            'nama': PlutoCell(value: rowData[index].nama),
            'nik': PlutoCell(value: rowData[index].nik),
            'tanggal_masuk': PlutoCell(value: AFconvert.matDate(rowData[index].tanggalMasuk)),
            'masa_kerja': PlutoCell(value: '${tahun>0 ? '$tahun tahun' : ''} ${bulan>0 ? '$bulan bulan' : ''}'),
            'usia': PlutoCell(value: DurasiTanggal.diff(rowData[index].tanggalLahir ?? now, now).tahun),
            'agama': PlutoCell(value: rowData[index].agama.nama),
            'divisi': PlutoCell(value: rowData[index].divisi.nama),
            'jabatan': PlutoCell(value: rowData[index].jabatan.nama),
            'nomor_kk': PlutoCell(value: rowData[index].nomorKk),
            'nomor_ktp': PlutoCell(value: rowData[index].nomorKtp),
            'nomor_paspor': PlutoCell(value: rowData[index].nomorPaspor),
            'nomor_pwp': PlutoCell(value: rowData[index].nomorPwp),
            'ttl': PlutoCell(value: '${rowData[index].tempatLahir} ${AFconvert.matDate(rowData[index].tanggalLahir)}'),
            'alamat_ktp': PlutoCell(value: rowData[index].alamatKtp),
            'alamat_tinggal': PlutoCell(value: rowData[index].alamatTinggal),
            'telepon': PlutoCell(value: rowData[index].telepon),
            'kawin': PlutoCell(value: '${rowData[index].kawin == 'Y' ? 'Kawin' : (rowData[index].kawin == 'N' ? 'Single' : 'Single Parent')} ${ rowData[index].jumlahAnak > 0 ? '/ ${rowData[index].jumlahAnak}' : ''}'),
            'pendidikan': PlutoCell(value: '${rowData[index].pendidikan.nama} ${rowData[index].pendidikanAlmamater} ${rowData[index].pendidikanJurusan != '' ? ', Jurusan: ${rowData[index].pendidikanJurusan}' : ''}'),
            'email': PlutoCell(value: rowData[index].email),
            'status_kerja': PlutoCell(value: rowData[index].statusKerja.nama),
            'status_kerja_id': PlutoCell(value: rowData[index].statusKerja.id),
            'ptkp': PlutoCell(value: rowData[index].ptkp.kode),
          },
        );
      },
    );
  }

  final List<PlutoColumnGroup> columnGroups = [
    PlutoColumnGroup(
      title: 'MASA KERJA',
      fields: ['tanggal_masuk', 'masa_kerja'],
      expandedColumn: false,
      backgroundColor: Colors.brown.shade100,
    ),
    PlutoColumnGroup(
      title: 'DOKUMEN KARYAWAN',
      fields: ['nomor_kk', 'nomor_ktp', 'nomor_paspor', 'nomor_pwp', 'ttl'],
      expandedColumn: false,
      backgroundColor: Colors.brown.shade100,
    ),
    PlutoColumnGroup(
      title: 'ALAMAT',
      fields: ['alamat_ktp', 'alamat_tinggal'],
      expandedColumn: false,
      backgroundColor: Colors.brown.shade100,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final List<PlutoColumn> columns = [
      PlutoColumn(
        title: '',
        field: 'id',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 100,
        backgroundColor: Colors.brown.shade100,
        enableFilterMenuItem: false,
        enableContextMenu: false,
        enableDropToResize: false,
        frozen: PlutoColumnFrozen.start,
        renderer: (rdrCtx) {
          if(rdrCtx.row.cells['id']!.value == null) {
            return const Text('');
          }
          return IconButton(
            onPressed: () {
              controller.ubahForm(rdrCtx.row.cells['id']!.value, 'P');
            },
            icon: const Icon(
              Icons.edit_square,
            ),
            iconSize: 18,
            color: Colors.green,
            padding: const EdgeInsets.all(0),
          );
        },
      ),
      PlutoColumn(
        title: 'NO',
        field: 'urutan',
        type: PlutoColumnType.number(),
        readOnly: true,
        width: 70,
        backgroundColor: Colors.brown.shade100,
        textAlign: PlutoColumnTextAlign.center,
        frozen: PlutoColumnFrozen.start,
      ),
      PlutoColumn(
        title: 'NAMA',
        field: 'nama',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 200,
        minWidth: 200,
        backgroundColor: Colors.brown.shade100,
        frozen: PlutoColumnFrozen.start,
      ),
      PlutoColumn(
        title: 'AREA',
        field: 'area',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 230,
        minWidth: 230,
        backgroundColor: Colors.brown.shade100,
        enableFilterMenuItem: false,
      ),
      PlutoColumn(
        title: 'NIK',
        field: 'nik',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 120,
        minWidth: 120,
        backgroundColor: Colors.brown.shade100,
        textAlign: PlutoColumnTextAlign.center,
      ),
      PlutoColumn(
        title: 'TANGGAL',
        field: 'tanggal_masuk',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 150,
        minWidth: 150,
        backgroundColor: Colors.brown.shade100,
        textAlign: PlutoColumnTextAlign.center,
        titleTextAlign: PlutoColumnTextAlign.center,
      ),
      PlutoColumn(
        title: 'DURASI',
        field: 'masa_kerja',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 150,
        minWidth: 150,
        backgroundColor: Colors.brown.shade100,
        textAlign: PlutoColumnTextAlign.center,
        titleTextAlign: PlutoColumnTextAlign.center,
      ),
      PlutoColumn(
        title: 'USIA',
        field: 'usia',
        type: PlutoColumnType.number(),
        readOnly: true,
        width: 100,
        minWidth: 90,
        backgroundColor: Colors.brown.shade100,
        textAlign: PlutoColumnTextAlign.center,
        titleTextAlign: PlutoColumnTextAlign.center,
      ),
      PlutoColumn(
        title: 'AGAMA',
        field: 'agama',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 120,
        minWidth: 120,
        backgroundColor: Colors.brown.shade100,
      ),
      PlutoColumn(
        title: 'DIVISI',
        field: 'divisi',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 150,
        minWidth: 150,
        backgroundColor: Colors.brown.shade100,
      ),
      PlutoColumn(
        title: 'JABATAN',
        field: 'jabatan',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 150,
        minWidth: 150,
        backgroundColor: Colors.brown.shade100,
      ),
      PlutoColumn(
        title: 'NOMOR KK',
        field: 'nomor_kk',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 170,
        minWidth: 170,
        backgroundColor: Colors.brown.shade100,
      ),
      PlutoColumn(
        title: 'NOMOR KTP',
        field: 'nomor_ktp',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 170,
        minWidth: 170,
        backgroundColor: Colors.brown.shade100,
      ),
      PlutoColumn(
        title: 'NOMOR PASPOR',
        field: 'nomor_paspor',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 170,
        minWidth: 170,
        backgroundColor: Colors.brown.shade100,
      ),
      PlutoColumn(
        title: 'NPWP',
        field: 'nomor_pwp',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 170,
        minWidth: 170,
        backgroundColor: Colors.brown.shade100,
      ),
      PlutoColumn(
        title: 'TEMPAT & TGL LAHIR',
        field: 'ttl',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 200,
        minWidth: 200,
        backgroundColor: Colors.brown.shade100,
      ),
      PlutoColumn(
        title: 'SESUAI KTP',
        field: 'alamat_ktp',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 200,
        minWidth: 200,
        backgroundColor: Colors.brown.shade100,
      ),
      PlutoColumn(
        title: 'TINGGAL SEKARANG',
        field: 'alamat_tinggal',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 200,
        minWidth: 200,
        backgroundColor: Colors.brown.shade100,
      ),
      PlutoColumn(
        title: 'NO. TLP',
        field: 'telepon',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 150,
        minWidth: 150,
        backgroundColor: Colors.brown.shade100,
      ),
      PlutoColumn(
        title: 'STATUS',
        field: 'kawin',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 110,
        minWidth: 100,
        backgroundColor: Colors.brown.shade100,
      ),
      PlutoColumn(
        title: 'PENDIDIKAN TERAKHIR',
        field: 'pendidikan',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 230,
        minWidth: 230,
        backgroundColor: Colors.brown.shade100,
      ),
      PlutoColumn(
        title: 'EMAIL',
        field: 'email',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 150,
        minWidth: 100,
        backgroundColor: Colors.brown.shade100,
      ),
      PlutoColumn(
        title: 'STATUS KARYAWAN',
        field: 'status_kerja',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 180,
        minWidth: 180,
        backgroundColor: Colors.brown.shade100,
      ),
      PlutoColumn(
        title: '',
        field: 'status_kerja_id',
        type: PlutoColumnType.text(),
        readOnly: true,
        backgroundColor: Colors.brown.shade100,
        hide: true,
      ),
    ];
    return Column(
      children: [
        AFwidget.pageHeader(
          onBack: () {
            final hc = Get.find<HomeControl>();
            hc.kontener = KaryawanView();
            hc.update();
          },
          title: 'CALON KARYAWAN',
          icon: Icons.person_add_alt_1,
          children: [
            const Spacer(),
            const SizedBox(width: 20),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: SizedBox(
                  width: 200,
                  child: GetBuilder<KaryawanControl>(
                    builder: (_) {
                      return AFwidget.comboField(
                        value: controller.filterStaf.label,
                        label: '',
                      warna: Colors.white,
                      warnaBackground: Colors.white.withValues(alpha: 0.1),
                        onTap: () async {
                          var a = await controller.pilihStaf(value: controller.filterStaf.value);
                          if(a != null && a.value != controller.filterStaf.value) {
                            controller.filterStaf = a;
                            controller.loadCalonKaryawans();
                          }
                        },
                      );
                    },
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 10, 0),
                child: Text('Area: ',
                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: SizedBox(
                  width: 300,
                  child: GetBuilder<KaryawanControl>(
                    builder: (_) {
                      return AFwidget.comboField(
                        value: controller.filterArea.label,
                        label: '',
                      warna: Colors.white,
                      warnaBackground: Colors.white.withValues(alpha: 0.1),
                        onTap: () async {
                          var a = await controller.pilihArea(value: controller.filterArea.value, withSemua: true);
                          if(a != null && a.value != controller.filterArea.value) {
                            controller.filterArea = a;
                            controller.loadCalonKaryawans();
                          }
                        },
                      );
                    },
                  ),
                ),
              ),
          ],
        ),
        Expanded(
          child: Obx(() {
              return AFPlutoGrid(
                columns: columns,
                rows: _buildRows(controller.listCalonKaryawan),
                columnGroups: columnGroups,
                isLoading: controller.isLoadingCalon.value,
                onChanged: (PlutoGridOnChangedEvent event) {},
                onLoaded: (PlutoGridOnLoadedEvent event) {
                  controller.gridCalonStateManager = event.stateManager;
                  event.stateManager.setShowColumnFilter(true);
                },
                rowColorCallback: (rtx) {
                  switch(rtx.row.cells['status_kerja_id']!.value) {
                    case '2':
                      return Colors.blue.shade100;
                    case '3':
                      return Colors.orange.shade200;
                    case '4':
                      return Colors.purpleAccent.shade100;
                    default:
                      return Colors.white;
                  }
                },
                configuration: AFplutogridConfig.configSatu(),
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
          width: double.infinity,
          decoration: const BoxDecoration(
            color: Colors.white,
          ),
          child: GetBuilder<KaryawanControl>(
            id: 'summary_calon',
            builder: (_) {
              return Wrap(
                spacing: 15,
                runSpacing: 5,
                alignment: WrapAlignment.end,
                children: controller.totalCalonKaryawanPerArea.entries.map((e) {
                  return Text(
                    '💫${e.key}: ${e.value}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: e.key == 'TOTAL KARYAWAN' ? FontWeight.bold : FontWeight.normal,
                      color: e.key == 'TOTAL KARYAWAN' ? Colors.blue : Colors.black54,
                    ),
                  );
                }).toList(),
              );
            },
          ),
        )
      ],
    );
  }
}
