import 'package:fjghrd/controllers/home_control.dart';
import 'package:fjghrd/controllers/karyawan_control.dart';
import 'package:fjghrd/views/karyawan_tambah_form.dart';
import 'package:fjghrd/models/durasi_tanggal.dart';
import 'package:fjghrd/models/karyawan.dart';
import 'package:fjghrd/models/opsi.dart';
import 'package:fjghrd/utils/af_plutogrid.dart';
import 'package:fjghrd/utils/af_plutogrid_config.dart';
import 'package:fjghrd/views/calon_karyawan_view.dart';
import 'package:fjghrd/views/mantan_karyawan_view.dart';
import 'package:fjghrd/utils/af_convert.dart';
import 'package:fjghrd/utils/af_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pluto_grid/pluto_grid.dart';

class KaryawanView extends StatefulWidget {
  const KaryawanView({super.key});

  @override
  State<KaryawanView> createState() => _KaryawanViewState();
}

class _KaryawanViewState extends State<KaryawanView> {
  final KaryawanControl controller = Get.isRegistered<KaryawanControl>()
      ? Get.find<KaryawanControl>()
      : Get.put(KaryawanControl());
  final homeControl = Get.find<HomeControl>();

  List<PlutoRow> _cachedRows = const [];
  int _lastKaryawanVersion = -1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!controller.isKaryawanLoaded) {
        controller.loadKaryawans();
      }
      if (controller.listStatusKerja.isEmpty) {
        controller.loadStatusKerjas();
      }
    });
  }

  List<PlutoRow> _buildRows(List<Karyawan> rowData) {
    var now = DateTime.now();
    return List.generate(
      rowData.length,
      (index) {
        var a = rowData[index].tanggalMasuk ?? now;
        var b = rowData[index].tanggalKeluar ?? now;
        DurasiTanggal durasi = DurasiTanggal.diff(a, b);
        return PlutoRow(
          cells: {
            'urutan': PlutoCell(value: index+1),
            'area': PlutoCell(value: rowData[index].area.nama),
            'id': PlutoCell(value: rowData[index].id),
            'nama': PlutoCell(value: rowData[index].nama),
            'nik': PlutoCell(value: rowData[index].nik),
            'tanggal_masuk': PlutoCell(value: AFconvert.matDate(rowData[index].tanggalMasuk)),
            'masa_kerja': PlutoCell(value: durasi.cetakSingkat()),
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
          return Row(
            children: [
              IconButton(
                onPressed: () {
                  controller.ubahForm(rdrCtx.row.cells['id']!.value, 'Y');
                },
                icon: const Icon(
                  Icons.edit_square,
                ),
                iconSize: 18,
                color: Colors.green,
                padding: const EdgeInsets.all(0),
              ),
              if (controller.authControl.user.role != 'user')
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
        title: 'NO',
        field: 'urutan',
        type: PlutoColumnType.number(),
        readOnly: true,
        width: 70,
        backgroundColor: Colors.brown.shade100,
        textAlign: PlutoColumnTextAlign.center,
        frozen: PlutoColumnFrozen.start,
        enableFilterMenuItem: false,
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
        enableFilterMenuItem: false,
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
        Container(
          height: 65,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF334155), Color(0xFF475569)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(Icons.people_alt_outlined, color: Colors.white, size: 28),
              const SizedBox(width: 12),
              const Text('KARYAWAN',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 20),
              IconButton(
                onPressed: () {
                  showKaryawanTambahForm(context);
                },
                icon: const Icon(
                  Icons.add_circle,
                ),
                iconSize: 30,
                color: Colors.lightBlueAccent,
                padding: const EdgeInsets.all(0),
              ),
              const SizedBox(width: 20),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: SizedBox(
                  width: 190,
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
                            controller.update();
                            controller.loadKaryawans();
                          }
                        },
                      );
                    },
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 0, 0),
                child: Text('Area: ',
                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: SizedBox(
                  width: 250,
                  child: GetBuilder<KaryawanControl>(
                    id: 'filter_karyawan',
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
                            controller.update(['filter_karyawan']);
                            controller.loadKaryawans();
                          }
                        },
                      );
                    },
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 0, 0),
                child: Text('Status: ',
                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: SizedBox(
                  width: 200,
                  child: GetBuilder<KaryawanControl>(
                    id: 'filter_karyawan',
                    builder: (_) {
                      return AFwidget.comboField(
                        value: controller.filterStatusKerja.label,
                        label: '',
                        warna: Colors.white,
                        warnaBackground: Colors.white.withValues(alpha: 0.1),
                        onTap: () async {
                          var a = await controller.pilihStatusKerja(value: controller.filterStatusKerja.value, withSemua: true);
                          if(a != null && a.value != controller.filterStatusKerja.value) {
                            controller.filterStatusKerja = a;
                            controller.update(['filter_karyawan']);
                            controller.loadKaryawans();
                          }
                        },
                      );
                    },
                  ),
                ),
              ),
              const Spacer(),
              OutlinedButton.icon(
                style: ButtonStyle(
                  side: WidgetStateProperty.all<BorderSide>(BorderSide(color: Colors.greenAccent.shade200)),
                  foregroundColor: WidgetStateProperty.all<Color>(Colors.greenAccent.shade200),
                  backgroundColor: WidgetStateProperty.all<Color>(Colors.transparent),
                ),
                onPressed: () {
                  homeControl.kontener = CalonKaryawanView();
                  homeControl.update();
                },
                icon: const Icon(Icons.person_add_alt_1),
                label: const Text('CALON'),
              ),
              const SizedBox(width: 20),
              OutlinedButton.icon(
                style: ButtonStyle(
                  side: WidgetStateProperty.all<BorderSide>(BorderSide(color: Colors.redAccent.shade200)),
                  foregroundColor: WidgetStateProperty.all<Color>(Colors.redAccent.shade200),
                  backgroundColor: WidgetStateProperty.all<Color>(Colors.transparent),
                ),
                onPressed: () {
                  homeControl.kontener = MantanKaryawanView();
                  homeControl.update();
                },
                icon: const Icon(Icons.person_off_outlined),
                label: const Text('EX KARYAWAN'),
              ),
            ],
          ),
        ),
        Expanded(
          child: Obx(() {
              final ver = controller.karyawanVersion.value;
              if (ver != _lastKaryawanVersion) {
                _lastKaryawanVersion = ver;
                _cachedRows = _buildRows(controller.listKaryawan);
              }
              return AFPlutoGrid(
                columns: columns,
                rows: _cachedRows,
                columnGroups: columnGroups,
                isLoading: controller.isLoadingKaryawan.value,
                onChanged: (PlutoGridOnChangedEvent event) {},
                onLoaded: (PlutoGridOnLoadedEvent event) {
                  controller.gridStateManager = event.stateManager;
                  event.stateManager.setShowColumnFilter(true);
                  // event.stateManager.setRowGroup(
                  //   PlutoRowGroupByColumnDelegate(
                  //     columns: [
                  //       columns[0],
                  //     ],
                  //   ),
                  // );
                },
                rowColorCallback: (rtx) {
                  return _getStatusColor(rtx.row.cells['status_kerja_id']!.value);
                },
                configuration: AFplutogridConfig.configSatu(),
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(20, 10, 0, 10),
          width: double.infinity,
          decoration: const BoxDecoration(
            color: Colors.white,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: GetBuilder<KaryawanControl>(
                  id: 'ulang_tahun',
                  builder: (_) {
                    if(controller.listUlangTahun.isEmpty) {
                      return Container();
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'BERULANG TAHUN BULAN INI: ',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.green.shade300,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Wrap(
                          spacing: 12,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: controller.listUlangTahun.map((e) {
                            if (e.isUltahHariIni) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Colors.amber.shade100,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.amber.shade600,
                                    width: 1.2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.amber.withValues(alpha: 0.3),
                                      blurRadius: 4,
                                      offset: const Offset(0, 1),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text(
                                      '🎉 ',
                                      style: TextStyle(fontSize: 13),
                                    ),
                                    Text(
                                      '${e.nama} (${AFconvert.matDate(e.tanggalLahir)})',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.amber.shade900,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 5, vertical: 1.5),
                                      decoration: BoxDecoration(
                                        color: Colors.red.shade600,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Text(
                                        'HARI INI',
                                        style: TextStyle(
                                          fontSize: 9,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }
                            return Text(
                              '🎂${e.nama} (${AFconvert.matDate(e.tanggalLahir)})',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.green.shade500,
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    );
                  },
                ),
              ),
              Container(
                margin: const EdgeInsets.only(left: 15),
                child: summaryInfo(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget summaryInfo() {
    return GetBuilder<KaryawanControl>(
      id: 'summary_karyawan',
      builder: (_) {
        List<Widget> widgets = [];
        List<Widget> areaWidgets = [];
        Map<String, int> listTotalPerStatusKerja = {};
        for(var opStatus in controller.listStatusKerja) {
          int nilaiTotal = 0;
          if(controller.totalKaryawanPerStatuskerjaPerArea[opStatus.label] != null) {
            nilaiTotal = controller.totalKaryawanPerStatuskerjaPerArea[opStatus.label]!['TOTAL KARYAWAN'] ?? 0;
          }
          listTotalPerStatusKerja[opStatus.label] = nilaiTotal;
          if(nilaiTotal > 0) {
            areaWidgets.add(
              textButton(
                label: opStatus.label,
                area: Opsi(value: '', label: 'SEMUA'),
                statusKerja: opStatus,
              ),
            );
          }
        }
        if(controller.filterStatusKerja.value == '') {
          areaWidgets.add(
            Padding(
              padding: const EdgeInsets.only(top: 5),
              child: textButton(
                label: 'TOTAL KARYAWAN',
                area: Opsi(value: '', label: 'SEMUA'),
                statusKerja: Opsi(value: '', label: 'SEMUA'),
              ),
            ),
          );
        }
        widgets.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 0, 15, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: areaWidgets,
            ),
          ),
        );
        areaWidgets = [];
        for(var opStatus in controller.listStatusKerja) {
          int nilaiTotal = listTotalPerStatusKerja[opStatus.label] ?? 0;
          if (nilaiTotal > 0) {
            Color bgColor = _getStatusColor(opStatus.value);
            Color textColor = bgColor == Colors.transparent ? Colors.black : bgColor;
            areaWidgets.add(
              Text('= $nilaiTotal',
                style: TextStyle(
                  fontSize: 13,
                  color: textColor,
                ),
              ),
            );
          }
        }
        if(controller.filterStatusKerja.value == '') {
          areaWidgets.add(
            Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Text('= ${controller.totalKaryawanPerArea['TOTAL KARYAWAN'] ?? 0}',
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        }
        widgets.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 0, 35, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: areaWidgets,
            ),
          ),
        );

        for (var opArea in controller.listArea) {
          areaWidgets = [];
          String kodeArea = opArea.data!['kode'];
          int totalKaryawanPerArea = controller.totalKaryawanPerArea[kodeArea] ?? 0;
          if(totalKaryawanPerArea > 0 ) {
            for(var opStatus in controller.listStatusKerja) {
              int nilaiTotal = listTotalPerStatusKerja[opStatus.label] ?? 0;
              if(nilaiTotal > 0) {
                int nilai = 0;
                if(controller.totalKaryawanPerStatuskerjaPerArea[opStatus.label] != null) {
                  nilai = controller.totalKaryawanPerStatuskerjaPerArea[opStatus.label]![kodeArea] ?? 0;
                }
                areaWidgets.add(
                  textButton(
                    label: '$kodeArea: $nilai',
                    area: opArea,
                    statusKerja: opStatus,
                  ),
                );
              }
            }
            if(controller.filterStatusKerja.value == '') {
              areaWidgets.add(
                Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: textButton(
                    label: '$kodeArea: $totalKaryawanPerArea',
                    area: opArea,
                    statusKerja: Opsi(value: '', label: 'SEMUA'),
                  ),
                ),
              );
            }
            widgets.add(
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 0, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: areaWidgets,
                ),
              ),
            );
          }
        }
        return Row(
          children: widgets,
        );
      },
    );
  }

  Color _getStatusColor(String id) {
    switch (id) {
      case '1':
        return Colors.transparent;
      case '2':
        return Colors.blue.shade100;
      case '3':
        return Colors.orange.shade200;
      case '4':
        return Colors.purpleAccent.shade100;
      case '5':
        return Colors.greenAccent.shade100;
      default:
        return Colors.red;
    }
  }

  Widget textButton({
    required String label,
    required Opsi area,
    required Opsi statusKerja,
  }) {
    Color bgColor = _getStatusColor(statusKerja.value);
    Color textColor = bgColor == Colors.transparent ? Colors.black : bgColor;
    return TextButton(
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: const Size(0, 0),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
        ),
      ),
      onPressed: () {
        controller.filterArea = area;
        controller.filterStatusKerja = statusKerja;
        controller.loadKaryawans();
      },
      child: Text(label,
        style: TextStyle(
          fontSize: 13,
          color: textColor,
        ),
      ),
    );
  }
}
