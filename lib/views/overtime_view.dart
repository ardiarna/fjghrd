import 'package:fjghrd/controllers/home_control.dart';
import 'package:fjghrd/views/payroll_view.dart';
import 'package:fjghrd/controllers/overtime_control.dart';
import 'package:fjghrd/views/overtime_tambah_form.dart';
import 'package:fjghrd/views/overtime_ubah_form.dart';
import 'package:fjghrd/models/overtime.dart';
import 'package:fjghrd/utils/af_convert.dart';
import 'package:fjghrd/utils/af_constant.dart';
import 'package:fjghrd/utils/af_plutogrid.dart';
import 'package:fjghrd/utils/af_plutogrid_config.dart';
import 'package:fjghrd/utils/af_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pluto_grid/pluto_grid.dart';

class OvertimeView extends StatelessWidget {
  OvertimeView({super.key});

  final OvertimeControl controller = Get.isRegistered<OvertimeControl>()
      ? Get.find<OvertimeControl>()
      : Get.put(OvertimeControl());
  final DateTime now = DateTime.now();

  List<PlutoRow> _buildRows(List<Overtime> rowData) {
    return List.generate(
      rowData.length,
          (index) => PlutoRow(
        cells: {
          'id': PlutoCell(value: rowData[index].id),
          'karyawan_id': PlutoCell(value: rowData[index].karyawan.id),
          'jenis': PlutoCell(value: rowData[index].jenis == 'F' ? 'Fratekindo' : 'Customer'),
          'nama': PlutoCell(value: rowData[index].karyawan.nama),
          'area': PlutoCell(value: rowData[index].karyawan.area.kode),
          'periode': PlutoCell(value: '${mapBulanSingkat[rowData[index].bulan]?.toUpperCase()} \'${rowData[index].tahun.toString().substring(2)}'),
          'jabatan': PlutoCell(value: rowData[index].karyawan.jabatan.nama),
          'tanggal': PlutoCell(value: AFconvert.matDate(rowData[index].tanggal)),
          'bulan': PlutoCell(value: rowData[index].bulan),
          'tahun': PlutoCell(value: rowData[index].tahun),
          'jumlah': PlutoCell(value: rowData[index].jumlah),
          'keterangan': PlutoCell(value: rowData[index].keterangan),
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<PlutoColumn> columns = [
      PlutoColumn(
        title: '',
        field: 'id',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 70,
        backgroundColor: Colors.brown.shade100,
        enableFilterMenuItem: false,
        enableContextMenu: false,
        enableDropToResize: false,
        suppressedAutoSize: true,
        frozen: PlutoColumnFrozen.start,
        renderer: (rdrCtx) {
          if(rdrCtx.row.cells['id']!.value == null) {
            return const Text('');
          }
          return IconButton(
            onPressed: () {
              showOvertimeUbahForm(rdrCtx.row.cells['id']!.value, context);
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
        title: 'NAMA',
        field: 'nama',
        type: PlutoColumnType.text(),
        readOnly: true,
        minWidth: 200,
        backgroundColor: Colors.brown.shade100,
        frozen: PlutoColumnFrozen.start,
        titleTextAlign: PlutoColumnTextAlign.center,
        suppressedAutoSize: true,
      ),
      PlutoColumn(
        title: 'AREA',
        field: 'area',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 80,
        backgroundColor: Colors.brown.shade100,
        textAlign: PlutoColumnTextAlign.center,
        titleTextAlign: PlutoColumnTextAlign.center,
        suppressedAutoSize: true,
      ),
      PlutoColumn(
        title: 'JABATAN',
        field: 'jabatan',
        type: PlutoColumnType.text(),
        readOnly: true,
        minWidth: 200,
        backgroundColor: Colors.brown.shade100,
        titleTextAlign: PlutoColumnTextAlign.center,
        suppressedAutoSize: true,
      ),
      PlutoColumn(
        title: 'JENIS',
        field: 'jenis',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 120,
        backgroundColor: Colors.brown.shade100,
        textAlign: PlutoColumnTextAlign.center,
        suppressedAutoSize: true,
      ),
      // PlutoColumn(
      //   title: 'TANGGAL',
      //   field: 'tanggal',
      //   type: PlutoColumnType.text(),
      //   readOnly: true,
      //   width: 120,
      //   backgroundColor: Colors.brown.shade100,
      //   textAlign: PlutoColumnTextAlign.center,
      //   suppressedAutoSize: true,
      //   footerRenderer: (rendererContext) {
      //     return PlutoAggregateColumnFooter(
      //       rendererContext: rendererContext,
      //       type: PlutoAggregateColumnType.count,
      //       alignment: Alignment.centerLeft,
      //       titleSpanBuilder: (text) {
      //         return [
      //           const TextSpan(text: 'TOTAL'),
      //         ];
      //       },
      //     );
      //   },
      // ),
      PlutoColumn(
        title: 'JUMLAH',
        field: 'jumlah',
        type: PlutoColumnType.number(),
        readOnly: true,
        width: 180,
        backgroundColor: Colors.brown.shade100,
        textAlign: PlutoColumnTextAlign.right,
        titleTextAlign: PlutoColumnTextAlign.center,
        suppressedAutoSize: true,
        footerRenderer: (rendererContext) {
          return PlutoAggregateColumnFooter(
            rendererContext: rendererContext,
            type: PlutoAggregateColumnType.sum,
            format: '#,###',
            alignment: Alignment.centerRight,
            titleSpanBuilder: (text) {
              return [
                TextSpan(text: text),
              ];
            },
          );
        },
      ),
      PlutoColumn(
        title: 'PERIODE',
        field: 'periode',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 130,
        backgroundColor: Colors.brown.shade100,
        textAlign: PlutoColumnTextAlign.center,
        titleTextAlign: PlutoColumnTextAlign.center,
        suppressedAutoSize: true,
        enableFilterMenuItem: false,
      ),
      PlutoColumn(
        title: 'KETERANGAN',
        field: 'keterangan',
        type: PlutoColumnType.text(),
        readOnly: true,
        minWidth: 180,
        backgroundColor: Colors.brown.shade100,
        titleTextAlign: PlutoColumnTextAlign.center,
      ),
    ];
    return Column(
      children: [
        AFwidget.pageHeader(
          onBack: () {
            final hc = Get.find<HomeControl>();
            hc.kontener = PayrollView();
            hc.update();
          },
          title: 'OVERTIME',
          icon: Icons.punch_clock_outlined,
          children: [
            const Spacer(),
            const SizedBox(width: 40),
              IconButton(
                onPressed: () {
                  showOvertimeTambahForm(context);
                },
                icon: const Icon(
                  Icons.add_circle,
                ),
                iconSize: 30,
                color: Colors.lightBlueAccent,
                padding: const EdgeInsets.all(0),
              ),
              const Spacer(),
              const Text('Jenis Overtime:  ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              Padding(

                padding: const EdgeInsets.symmetric(vertical: 10),

                child: SizedBox(
                width: 150,
                child: GetBuilder<OvertimeControl>(
                  id: 'filter_overtime',
                  builder: (_) {
                    return AFwidget.comboField(
                      value: controller.filterJenis.label,
                      label: '',
                      warna: Colors.white,
                      warnaBackground: Colors.white.withValues(alpha: 0.1),
                      onTap: () async {
                        var a = await controller.pilihJenis(value: controller.filterJenis.value);
                        if(a != null && a.value != controller.filterJenis.value) {
                          controller.filterJenis = a;
                          controller.update(['filter_overtime']);
                          controller.loadOvertimes();
                        }
                      },
                    );
                  },
                ),
              ),

              ),
              const SizedBox(width: 20),
              const Text('Periode:  ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              Padding(

                padding: const EdgeInsets.symmetric(vertical: 10),

                child: SizedBox(
                width: 150,
                child: GetBuilder<OvertimeControl>(
                  id: 'filter_overtime',
                  builder: (_) {
                    return AFwidget.comboField(
                      value: controller.filterBulan.label,
                      label: '',
                      warna: Colors.white,
                      warnaBackground: Colors.white.withValues(alpha: 0.1),
                      onTap: () async {
                        var a = await controller.pilihBulan(value: controller.filterBulan.value, includeSemua: true);
                        if(a != null && a.value != controller.filterBulan.value) {
                          controller.filterBulan = a;
                          controller.update(['filter_overtime']);
                          controller.loadOvertimes();
                        }
                      },
                    );
                  },
                ),
              ),

              ),
              const SizedBox(width: 10),
              Padding(

                padding: const EdgeInsets.symmetric(vertical: 10),

                child: SizedBox(
                width: 100,
                child: GetBuilder<OvertimeControl>(
                  id: 'filter_overtime',
                  builder: (_) {
                    return AFwidget.comboField(
                      value: controller.filterTahun.label,
                      label: '',
                      warna: Colors.white,
                      warnaBackground: Colors.white.withValues(alpha: 0.1),
                      onTap: () async {
                        var a = await controller.pilihTahun(value: controller.filterTahun.value);
                        if(a != null && a.value != controller.filterTahun.value) {
                          controller.filterTahun = a;
                          controller.update(['filter_overtime']);
                          controller.loadOvertimes();
                        }
                      },
                    );
                  },
                ),
              ),

              ),
              const SizedBox(width: 100),
              IconButton(
                onPressed: () {
                  AFwidget.formHapus(
                    label: '${controller.filterJenis.label} overtime pada bulan ${controller.filterBulan.label} ${controller.filterTahun.label} ',
                    aksi: controller.hapusBanyakData,
                  );
                },
                icon: const Icon(Icons.delete_forever),
                iconSize: 30,
                color: Colors.red,
                padding: const EdgeInsets.all(0),
              ),
          ],
        ),
        Expanded(
          child: Container(
            decoration: const BoxDecoration(
              image: bgLineBlue,
            ),
            child: Obx(
              () {
                return AFPlutoGrid(
                  columns: columns,
                  rows: _buildRows(controller.listOvertime),
                  isLoading: controller.isLoading.value,
                  onChanged: (PlutoGridOnChangedEvent event) {},
                  onLoaded: (PlutoGridOnLoadedEvent event) {
                    event.stateManager.setShowColumnFilter(true);
                    event.stateManager.autoFitColumn(context, columns[1]);
                    event.stateManager.autoFitColumn(context, columns[2]);
                    event.stateManager.autoFitColumn(context, columns[3]);
                  },
                  configuration: AFplutogridConfig.configDua(),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
