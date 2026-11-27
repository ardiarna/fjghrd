import 'package:fjghrd/utils/af_constant.dart';
import 'package:fjghrd/controllers/hari_libur_control.dart';
import 'package:fjghrd/views/hari_libur_form.dart';
import 'package:fjghrd/models/hari_libur.dart';
import 'package:fjghrd/utils/af_convert.dart';
import 'package:fjghrd/utils/af_plutogrid.dart';
import 'package:fjghrd/utils/af_plutogrid_config.dart';
import 'package:fjghrd/utils/af_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pluto_grid/pluto_grid.dart';

class HariLiburView extends StatelessWidget {
  HariLiburView({super.key});

  final HariLiburControl controller = Get.isRegistered<HariLiburControl>()
      ? Get.find<HariLiburControl>()
      : Get.put(HariLiburControl());

  List<PlutoRow> _buildRows(List<HariLibur> rowData) {
    return List.generate(
      rowData.length,
          (index) => PlutoRow(
        cells: {
          'id': PlutoCell(value: rowData[index].id),
          'nama': PlutoCell(value: rowData[index].nama),
          'tanggal': PlutoCell(value: AFconvert.matDate(rowData[index].tanggal)),
          'iscutber': PlutoCell(value: rowData[index].iscutber),
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<PlutoColumn> columns = [
      PlutoColumn(
        title: 'ID',
        field: 'id',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 70,
        backgroundColor: Colors.brown.shade100,
        enableFilterMenuItem: false,
        enableContextMenu: false,
        enableDropToResize: false,
        renderer: (rdrCtx) {
          return IconButton(
            onPressed: () {
              showHariLiburForm(rdrCtx.row.cells['id']!.value);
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
        title: 'Tanggal',
        field: 'tanggal',
        type: PlutoColumnType.text(),
        readOnly: true,
        width: 150,
        backgroundColor: Colors.brown.shade100,
        textAlign: PlutoColumnTextAlign.center,
      ),
      PlutoColumn(
        title: 'Nama',
        field: 'nama',
        type: PlutoColumnType.text(),
        readOnly: true,
        minWidth: 150,
        backgroundColor: Colors.brown.shade100,
      ),

    ];
    return Column(
      children: [
        AFwidget.pageHeader(
          title: 'HARI LIBUR',
          icon: Icons.calendar_month,
          children: [
            const Spacer(),
            const SizedBox(width: 20),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: SizedBox(
                width: 200,
                child: Obx(() {
                    return AFwidget.comboField(
                      value: controller.filterTahun.value.label,
                      label: '',
                      warna: Colors.white,
                      warnaBackground: Colors.white.withValues(alpha: 0.1),
                      onTap: () async {
                        var a = await controller.pilihTahun(value: controller.filterTahun.value.value);
                        if(a != null && a.value != controller.filterTahun.value.value) {
                          controller.filterTahun.value = a;
                          controller.loadHariLiburs();
                        }
                      },
                    );
                  },
                ),
              ),
            ),
              const SizedBox(width: 40),
              IconButton(
                onPressed: () {
                  showHariLiburForm('');
                },
                icon: const Icon(
                  Icons.add_circle,
                ),
                iconSize: 30,
                color: Colors.lightBlueAccent,
                padding: const EdgeInsets.all(0),
              ),
          ],
        ),
        Expanded(
          child: Container(
            decoration: const BoxDecoration(
              image: bgLineBlue,
            ),
            child: Obx(() {
                return AFPlutoGrid(
                  columns: columns,
                  rows: _buildRows(controller.listHariLibur),
                  isLoading: controller.isLoading.value,
                  onChanged: (PlutoGridOnChangedEvent event) {},
                  onLoaded: (PlutoGridOnLoadedEvent event) {
                    event.stateManager.setShowColumnFilter(true);
                    event.stateManager.autoFitColumn(context, columns[2]);
                  },
                  rowColorCallback: (rowColorContext) {
                    if (rowColorContext.row.cells['iscutber']?.value == 'Y') {
                      return Colors.lightGreen.withAlpha(75);
                    }
                    return Colors.white;
                  },
                  configuration: AFplutogridConfig.configSatu(),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
