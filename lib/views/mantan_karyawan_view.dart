import 'package:fjghrd/controllers/home_control.dart';
import 'package:fjghrd/controllers/karyawan_control.dart';
import 'package:fjghrd/models/karyawan.dart';
import 'package:fjghrd/utils/af_convert.dart';
import 'package:fjghrd/utils/af_plutogrid.dart';
import 'package:fjghrd/utils/af_plutogrid_config.dart';
import 'package:fjghrd/utils/af_widget.dart';
import 'package:fjghrd/views/karyawan_view.dart';
import 'package:flutter/material.dart';
import 'package:fjghrd/models/durasi_tanggal.dart';
import 'package:get/get.dart';
import 'package:pluto_grid/pluto_grid.dart';

class MantanKaryawanView extends StatelessWidget {
  MantanKaryawanView({super.key}) {
    if (!controller.isMantanLoaded) {
      controller.loadMantanKaryawans();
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
          (index) => PlutoRow(
        cells: {
          'area': PlutoCell(value: rowData[index].area.nama),
          'id': PlutoCell(value: rowData[index].id),
          'nama': PlutoCell(value: rowData[index].nama),
          'tahun': PlutoCell(value: rowData[index].tanggalKeluar?.year ?? 0),
          'tanggal_masuk': PlutoCell(value: '${AFconvert.matDate(rowData[index].tanggalMasuk)} s/d ${AFconvert.matDate(rowData[index].tanggalKeluar)}'),
          'usia': PlutoCell(value: DurasiTanggal.diff(rowData[index].tanggalLahir ?? now, now).tahun),
            'agama': PlutoCell(value: rowData[index].agama.nama),
          'divisi': PlutoCell(value: rowData[index].divisi.nama),
          'jabatan': PlutoCell(value: rowData[index].jabatan.nama),
          'nomor_kk': PlutoCell(value: rowData[index].nomorKk),
          'nomor_ktp': PlutoCell(value: rowData[index].nomorKtp),
          'nomor_paspor': PlutoCell(value: rowData[index].nomorPaspor),
          'ttl': PlutoCell(value: '${rowData[index].tempatLahir} ${AFconvert.matDate(rowData[index].tanggalLahir)}'),
          'alamat_ktp': PlutoCell(value: rowData[index].alamatKtp),
          'alamat_tinggal': PlutoCell(value: rowData[index].alamatTinggal),
          'telepon': PlutoCell(value: rowData[index].telepon),
          'kawin': PlutoCell(value: '${rowData[index].kawin == 'Y' ? 'Kawin' : (rowData[index].kawin == 'N' ? 'Single' : 'Single Parent')} ${ rowData[index].jumlahAnak > 0 ? '/ ${rowData[index].jumlahAnak}' : ''}'),
          'pendidikan': PlutoCell(value: '${rowData[index].pendidikan.nama} ${rowData[index].pendidikanAlmamater} ${rowData[index].pendidikanJurusan != '' ? ', Jurusan: ${rowData[index].pendidikanJurusan}' : ''}'),
          'email': PlutoCell(value: rowData[index].email),
          'status_kerja': PlutoCell(value: rowData[index].statusKerja.nama),
          'status_phk': PlutoCell(value: rowData[index].phk.statusPhk.nama),
          'keterangan_phk': PlutoCell(value: rowData[index].phk.keterangan),
        },
      ),
    );
  }

  final List<PlutoColumnGroup> columnGroups = [
    PlutoColumnGroup(
      title: 'DOKUMEN KARYAWAN',
      fields: ['nomor_kk', 'nomor_ktp', 'nomor_paspor', 'ttl'],
      expandedColumn: false,
      backgroundColor: Colors.red.shade100,
    ),
    PlutoColumnGroup(
      title: 'ALAMAT',
      fields: ['alamat_ktp', 'alamat_tinggal'],
      expandedColumn: false,
      backgroundColor: Colors.red.shade100,
    ),
  ];

  void _expandAllGroups(PlutoGridStateManager sm) {
    for (final row in [...sm.iterateAllMainRowGroup]) {
      if (row.type.isGroup && !row.type.group.expanded) {
        sm.toggleExpandedRowGroup(
          rowGroup: row,
          notify: false,
        );
      }
    }
    sm.notifyListeners();
  }

  @override
  Widget build(BuildContext context) {
    final List<PlutoColumn> columns = [
      PlutoColumn(
        title: 'AREA',
        field: 'area',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 270,
        backgroundColor: Colors.red.shade100,
        enableFilterMenuItem: false,
        enableContextMenu: false,
        enableDropToResize: false,
        frozen: PlutoColumnFrozen.start,
      ),
      PlutoColumn(
        title: '',
        field: 'id',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 100,
        backgroundColor: Colors.red.shade100,
        enableFilterMenuItem: false,
        enableContextMenu: false,
        enableDropToResize: false,
        frozen: PlutoColumnFrozen.start,
        renderer: (rdrCtx) {
          if(rdrCtx.row.cells['id']!.value == null) {
            return const Text('');
          }
          return Row(
            children: [
              IconButton(
                onPressed: () {
                  controller.ubahForm(rdrCtx.row.cells['id']!.value, 'N');
                },
                icon: const Icon(
                  Icons.edit_square,
                ),
                iconSize: 18,
                color: Colors.green,
                padding: const EdgeInsets.all(0),
              ),
              IconButton(
                onPressed: () {
                  controller.payrollView(rdrCtx.row.cells['id']!.value);
                },
                icon: const Icon(
                  Icons.assignment_outlined,
                ),
                iconSize: 18,
                color: Colors.lightBlueAccent,
                padding: const EdgeInsets.all(0),
              ),
            ],
          );
        },
      ),
      PlutoColumn(
        title: 'NAMA',
        field: 'nama',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 200,
        minWidth: 200,
        backgroundColor: Colors.red.shade100,
        frozen: PlutoColumnFrozen.start,
      ),
      PlutoColumn(
        title: 'TAHUN',
        field: 'tahun',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 100,
        backgroundColor: Colors.red.shade100,
      ),
      PlutoColumn(
        title: 'MASA KERJA',
        field: 'tanggal_masuk',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 150,
        backgroundColor: Colors.red.shade100,
      ),
      PlutoColumn(
        title: 'USIA\n(THN)',
        field: 'usia',
        type: PlutoColumnType.number(),
        readOnly: true,
        minWidth: 90,
        width: 100,
        backgroundColor: Colors.brown.shade100,
        textAlign: PlutoColumnTextAlign.center,
        titleTextAlign: PlutoColumnTextAlign.center,
      ),
      PlutoColumn(
        title: 'AGAMA',
        field: 'agama',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 150,
        backgroundColor: Colors.red.shade100,
      ),
      PlutoColumn(
        title: 'DIVISI',
        field: 'divisi',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 150,
        backgroundColor: Colors.red.shade100,
      ),
      PlutoColumn(
        title: 'JABATAN',
        field: 'jabatan',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 150,
        backgroundColor: Colors.red.shade100,
      ),
      PlutoColumn(
        title: 'NOMOR KK',
        field: 'nomor_kk',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 170,
        minWidth: 170,
        backgroundColor: Colors.red.shade100,
      ),
      PlutoColumn(
        title: 'NOMOR KTP',
        field: 'nomor_ktp',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 170,
        minWidth: 170,
        backgroundColor: Colors.red.shade100,
      ),
      PlutoColumn(
        title: 'NOMOR PASPOR',
        field: 'nomor_paspor',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 170,
        minWidth: 170,
        backgroundColor: Colors.red.shade100,
      ),
      PlutoColumn(
        title: 'TEMPAT & TGL LAHIR',
        field: 'ttl',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 200,
        minWidth: 200,
        backgroundColor: Colors.red.shade100,
      ),
      PlutoColumn(
        title: 'SESUAI KTP',
        field: 'alamat_ktp',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 200,
        minWidth: 200,
        backgroundColor: Colors.red.shade100,
      ),
      PlutoColumn(
        title: 'TINGGAL SEKARANG',
        field: 'alamat_tinggal',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 200,
        minWidth: 200,
        backgroundColor: Colors.red.shade100,
      ),
      PlutoColumn(
        title: 'NO. TLP',
        field: 'telepon',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 150,
        backgroundColor: Colors.red.shade100,
      ),
      PlutoColumn(
        title: 'STATUS',
        field: 'kawin',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 110,
        minWidth: 100,
        backgroundColor: Colors.red.shade100,
      ),
      PlutoColumn(
        title: 'PENDIDIKAN TERAKHIR',
        field: 'pendidikan',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 230,
        minWidth: 230,
        backgroundColor: Colors.red.shade100,
      ),
      PlutoColumn(
        title: 'EMAIL',
        field: 'email',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 150,
        minWidth: 100,
        backgroundColor: Colors.red.shade100,
      ),
      PlutoColumn(
        title: 'STATUS KARYAWAN',
        field: 'status_kerja',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 180,
        minWidth: 180,
        backgroundColor: Colors.red.shade100,
      ),
      PlutoColumn(
        title: 'STATUS PHK',
        field: 'status_phk',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 180,
        minWidth: 180,
        backgroundColor: Colors.red.shade100,
      ),
      PlutoColumn(
        title: 'KETERANGAN PHK',
        field: 'keterangan_phk',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 200,
        minWidth: 200,
        backgroundColor: Colors.red.shade100,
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
          title: 'EX KARYAWAN',
          icon: Icons.person_off_outlined,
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
                            controller.loadMantanKaryawans();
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
                rows: _buildRows(controller.listMantanKaryawan),
                columnGroups: columnGroups,
                isLoading: controller.isLoadingMantan.value,
                onChanged: (PlutoGridOnChangedEvent event) {},
                onLoaded: (PlutoGridOnLoadedEvent event) {
                  controller.gridMantanStateManager = event.stateManager;
                  event.stateManager.setShowColumnFilter(true);
                  event.stateManager.setRowGroup(
                    PlutoRowGroupByColumnDelegate(
                      columns: [
                        columns[0],
                      ],
                    ),
                  );
                  _expandAllGroups(event.stateManager);
                },
                onRowsUpdated: (stateManager) {
                  _expandAllGroups(stateManager);
                },
                configuration: AFplutogridConfig.configSatu(),
              );
            },
          ),
        ),
      ],
    );
  }
}
