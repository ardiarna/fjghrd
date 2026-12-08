import 'package:fjghrd/utils/af_constant.dart';
import 'package:fjghrd/controllers/home_control.dart';
import 'package:fjghrd/controllers/karyawan_control.dart';
import 'package:fjghrd/repositories/cuti_repository.dart';
import 'package:fjghrd/repositories/payroll_repository.dart';
import 'package:fjghrd/utils/af_convert.dart';
import 'package:fjghrd/utils/af_widget.dart';
import 'package:fjghrd/views/demografi_view.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BerandaView extends StatefulWidget {
  const BerandaView({super.key});

  @override
  State<BerandaView> createState() => _BerandaViewState();
}

class RekapPayrollData {
  final Map<int, double> payrolls;
  final Map<double, double> overtimes;
  final Map<double, double> medicals;

  const RekapPayrollData({
    required this.payrolls,
    required this.overtimes,
    required this.medicals,
  });

  factory RekapPayrollData.empty() => const RekapPayrollData(
        payrolls: {},
        overtimes: {},
        medicals: {},
      );
}

class _BerandaViewState extends State<BerandaView> {
  final KaryawanControl karyawanControl = Get.isRegistered<KaryawanControl>()
      ? Get.find<KaryawanControl>()
      : Get.put(KaryawanControl());
  final HomeControl homeControl = Get.find<HomeControl>();

  DateTime _now = DateTime.now();
  bool _isRefreshing = false;

  late Future<List<Map<String, dynamic>>> _cutiHariIniFuture;
  late Future<RekapPayrollData> _rekapPayrollFuture;

  @override
  void initState() {
    super.initState();
    _cutiHariIniFuture = _loadCutiHariIni();
    _rekapPayrollFuture = _loadRekapPayroll();
  }

  Future<void> _refreshBeranda() async {
    if (_isRefreshing) return;
    setState(() {
      _isRefreshing = true;
      _now = DateTime.now();
      _cutiHariIniFuture = _loadCutiHariIni();
      _rekapPayrollFuture = _loadRekapPayroll();
    });

    try {
      await Future.wait([
        _cutiHariIniFuture,
        _rekapPayrollFuture,
        karyawanControl.loadDataBeranda(),
      ]);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Data Beranda berhasil diperbarui'),
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memperbarui data: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isRefreshing = false;
        });
      }
    }
  }

  Future<List<Map<String, dynamic>>> _loadCutiHariIni() async {
    List<Map<String, dynamic>> list = [];
    final CutiRepository cutiRepo = CutiRepository();
    var hasil = await cutiRepo.fetchHariIni(tanggal: AFconvert.matYMD(_now));
    if (hasil.success) {
      var sourceList = hasil.daftar.isNotEmpty
          ? hasil.daftar
          : (hasil.data['data'] is List ? (hasil.data['data'] as List) : []);
      for (var item in sourceList) {
        if (item is Map) {
          list.add(Map<String, dynamic>.from(item));
        }
      }
    }
    return list;
  }

  Future<RekapPayrollData> _loadRekapPayroll() async {
    if (homeControl.authControl.user.role == 'user') {
      return RekapPayrollData.empty();
    }
    final PayrollRepository payrollRepo = PayrollRepository();
    var hasil = await payrollRepo.reportRekap(tahun: _now.year.toString());
    if (hasil.success) {
      var data = hasil.data;
      Map<int, double> payrolls = {};
      Map<double, double> overtimes = {};
      Map<double, double> medicals = {};

      if (data['payrolls'] is Map) {
        (data['payrolls'] as Map).forEach((key, value) {
          payrolls[AFconvert.keInt(key)] = AFconvert.keDouble(value) / 1000000;
        });
      }
      if (data['overtimes'] is Map) {
        (data['overtimes'] as Map).forEach((key, value) {
          overtimes[AFconvert.keDouble(key)] = AFconvert.keDouble(value) / 1000000;
        });
      }
      if (data['medicals'] is Map) {
        (data['medicals'] as Map).forEach((key, value) {
          medicals[AFconvert.keDouble(key)] = AFconvert.keDouble(value) / 1000000;
        });
      }
      return RekapPayrollData(
        payrolls: payrolls,
        overtimes: overtimes,
        medicals: medicals,
      );
    }
    return RekapPayrollData.empty();
  }

  @override
  Widget build(BuildContext context) {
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
              const Icon(Icons.home_outlined, color: Colors.white, size: 28),
              const SizedBox(width: 12),
              const Text(
                'BERANDA',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Refresh Data Beranda',
                onPressed: _isRefreshing ? null : _refreshBeranda,
                icon: _isRefreshing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(
                        Icons.refresh,
                        color: Colors.white,
                        size: 22,
                      ),
              ),
              const Spacer(),
              Image.asset('assets/images/logo_white.png', height: 40),
            ],
          ),
        ),
        Expanded(
          child: Container(
            decoration: const BoxDecoration(
              image: bgLineBlue,
            ),
            child: Column(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: CustomScrollView(
                          slivers: [
                            SliverFillRemaining(
                              hasScrollBody: false,
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                    20, 10, 20, 10),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.center,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                        ElevatedButton(
                                          onPressed: () {
                                            karyawanControl.loadDemografi();
                                            homeControl.tabId = 0;
                                            homeControl.kontener =
                                                DemografiView();
                                            homeControl.update();
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors
                                                .black, // Warna latar tombol
                                            foregroundColor:
                                                Colors.white, // Warna teks
                                          ),
                                          child: const Text(
                                              'LIHAT DEMOGRAFI KARYAWAN'),
                                        ),
                                        FutureBuilder<
                                            List<Map<String, dynamic>>>(
                                          future: _cutiHariIniFuture,
                                          builder: (_, snap) {
                                            bool isLoading =
                                                snap.connectionState ==
                                                    ConnectionState.waiting;
                                            List<Map<String, dynamic>>
                                                listCuti = snap.data ?? [];

                                            return Container(
                                              width: double.infinity,
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 8),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 15,
                                                vertical: 10,
                                              ),
                                              decoration: BoxDecoration(
                                                color: Colors.white
                                                    .withValues(alpha: 0.7),
                                                borderRadius:
                                                    const BorderRadius.all(
                                                        Radius.circular(15)),
                                                boxShadow: const [
                                                  BoxShadow(
                                                    color: Colors.blue,
                                                    blurRadius: 1,
                                                    blurStyle: BlurStyle.outer,
                                                    offset: Offset(1, 1),
                                                  ),
                                                ],
                                              ),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .center,
                                                    children: [
                                                      Text(
                                                        'KARYAWAN CUTI HARI INI: ',
                                                        style: TextStyle(
                                                          fontSize: 13,
                                                          color: Colors
                                                              .blue.shade300,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),
                                                      if (!isLoading)
                                                        Container(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                  horizontal: 8,
                                                                  vertical: 2),
                                                          decoration:
                                                              BoxDecoration(
                                                            color: listCuti
                                                                    .isNotEmpty
                                                                ? Colors.blue
                                                                    .shade100
                                                                : Colors.grey
                                                                    .shade200,
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        10),
                                                          ),
                                                          child: Text(
                                                            '${listCuti.length} Karyawan',
                                                            style: TextStyle(
                                                              fontSize: 11,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              color: listCuti
                                                                      .isNotEmpty
                                                                  ? Colors.blue
                                                                      .shade800
                                                                  : Colors.grey
                                                                      .shade700,
                                                            ),
                                                          ),
                                                        ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 5),
                                                  if (isLoading)
                                                    const Center(
                                                      child: Padding(
                                                        padding:
                                                            EdgeInsets.symmetric(
                                                                vertical: 4),
                                                        child: SizedBox(
                                                          width: 18,
                                                          height: 18,
                                                          child:
                                                              CircularProgressIndicator(
                                                            strokeWidth: 2,
                                                            color: Colors.blue,
                                                          ),
                                                        ),
                                                      ),
                                                    )
                                                  else if (listCuti.isEmpty)
                                                    Text(
                                                      'Tidak ada yang mengambil cuti hari ini',
                                                      style: TextStyle(
                                                        fontSize: 13,
                                                        color: Colors
                                                            .grey.shade600,
                                                        fontStyle:
                                                            FontStyle.italic,
                                                      ),
                                                    )
                                                  else
                                                    Wrap(
                                                      spacing: 15,
                                                      runSpacing: 4,
                                                      children:
                                                          listCuti.map((e) {
                                                        String label =
                                                            '🏖️ ${e['nama']}';
                                                        String kat =
                                                            e['kategori']
                                                                    ?.toString() ??
                                                                '';
                                                        if (kat.isNotEmpty) {
                                                          label += ' ($kat)';
                                                        }
                                                        return Text(
                                                          label,
                                                          style: TextStyle(
                                                            fontSize: 13,
                                                            color: Colors
                                                                .blue.shade600,
                                                          ),
                                                        );
                                                      }).toList(),
                                                    ),
                                                ],
                                              ),
                                            );
                                          },
                                        ),
                                        GetBuilder<KaryawanControl>(
                                          id: 'beranda',
                                          builder: (_) {
                                            return Container(
                                              width: double.infinity,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 15,
                                                vertical: 10,
                                              ),
                                              decoration: BoxDecoration(
                                                color: Colors.white
                                                    .withValues(alpha: 0.7),
                                                borderRadius:
                                                    const BorderRadius.all(
                                                        Radius.circular(15)),
                                                boxShadow: const [
                                                  BoxShadow(
                                                    color: Colors.green,
                                                    blurRadius: 1,
                                                    blurStyle: BlurStyle.outer,
                                                    offset: Offset(1, 1),
                                                  ),
                                                ],
                                              ),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .center,
                                                    children: [
                                                      Text(
                                                        'BERULANG TAHUN BULAN INI: ',
                                                        style: TextStyle(
                                                          fontSize: 13,
                                                          color: Colors
                                                              .green.shade300,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),
                                                      if (!karyawanControl
                                                          .isLoadingBeranda)
                                                        Builder(
                                                          builder: (_) {
                                                            final int totalBulanIni = karyawanControl.listUlangTahun.length;
                                                            final int totalHariIni = karyawanControl.listUlangTahun.where((k) => k.isUltahHariIni).length;
                                                            String label = '$totalBulanIni Karyawan';
                                                            if (totalHariIni > 0) {
                                                              label += ' ($totalHariIni Hari Ini)';
                                                            }
                                                            return Container(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .symmetric(
                                                                      horizontal: 8,
                                                                      vertical: 2),
                                                              decoration:
                                                                  BoxDecoration(
                                                                color: totalBulanIni > 0
                                                                    ? Colors.green
                                                                        .shade100
                                                                    : Colors.grey
                                                                        .shade200,
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            10),
                                                              ),
                                                              child: Text(
                                                                label,
                                                                style: TextStyle(
                                                                  fontSize: 11,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  color: totalBulanIni > 0
                                                                      ? Colors.green
                                                                          .shade800
                                                                      : Colors.grey
                                                                          .shade700,
                                                                ),
                                                              ),
                                                            );
                                                          },
                                                        ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 5),
                                                  if (karyawanControl
                                                      .isLoadingBeranda)
                                                    const Center(
                                                      child: Padding(
                                                        padding:
                                                            EdgeInsets.symmetric(
                                                                vertical: 4),
                                                        child: SizedBox(
                                                          width: 18,
                                                          height: 18,
                                                          child:
                                                              CircularProgressIndicator(
                                                            strokeWidth: 2,
                                                            color: Colors.green,
                                                          ),
                                                        ),
                                                      ),
                                                    )
                                                  else if (karyawanControl
                                                      .listUlangTahun.isEmpty)
                                                    Text(
                                                      'Tidak ada yang berulang tahun bulan ini',
                                                      style: TextStyle(
                                                        fontSize: 13,
                                                        color:
                                                            Colors.grey.shade600,
                                                        fontStyle:
                                                            FontStyle.italic,
                                                      ),
                                                    )
                                                  else
                                                    Wrap(
                                                      spacing: 12,
                                                      runSpacing: 6,
                                                      crossAxisAlignment:
                                                          WrapCrossAlignment
                                                              .center,
                                                      children: karyawanControl
                                                          .listUlangTahun
                                                          .map((e) {
                                                        if (e.isUltahHariIni) {
                                                          return Container(
                                                            padding:
                                                                const EdgeInsets
                                                                    .symmetric(
                                                                    horizontal: 8,
                                                                    vertical: 3),
                                                            decoration:
                                                                BoxDecoration(
                                                              color: Colors
                                                                  .amber.shade100,
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          8),
                                                              border: Border.all(
                                                                color: Colors
                                                                    .amber
                                                                    .shade600,
                                                                width: 1.2,
                                                              ),
                                                              boxShadow: [
                                                                BoxShadow(
                                                                  color: Colors
                                                                      .amber
                                                                      .withValues(
                                                                          alpha:
                                                                              0.3),
                                                                  blurRadius: 4,
                                                                  offset:
                                                                      const Offset(
                                                                          0, 1),
                                                                ),
                                                              ],
                                                            ),
                                                            child: Row(
                                                              mainAxisSize:
                                                                  MainAxisSize
                                                                      .min,
                                                              children: [
                                                                const Text(
                                                                  '🎉 ',
                                                                  style: TextStyle(
                                                                      fontSize:
                                                                          13),
                                                                ),
                                                                Text(
                                                                  '${e.nama} (${AFconvert.matDate(e.tanggalLahir)})',
                                                                  style:
                                                                      TextStyle(
                                                                    fontSize: 13,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .bold,
                                                                    color: Colors
                                                                        .amber
                                                                        .shade900,
                                                                  ),
                                                                ),
                                                                const SizedBox(
                                                                    width: 6),
                                                                Container(
                                                                  padding:
                                                                      const EdgeInsets
                                                                          .symmetric(
                                                                          horizontal:
                                                                              5,
                                                                          vertical:
                                                                              1.5),
                                                                  decoration:
                                                                      BoxDecoration(
                                                                    color: Colors
                                                                        .red
                                                                        .shade600,
                                                                    borderRadius:
                                                                        BorderRadius
                                                                            .circular(
                                                                                4),
                                                                  ),
                                                                  child:
                                                                      const Text(
                                                                    'HARI INI',
                                                                    style:
                                                                        TextStyle(
                                                                      fontSize: 9,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .bold,
                                                                      color: Colors
                                                                          .white,
                                                                      letterSpacing:
                                                                          0.5,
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
                                                            color: Colors
                                                                .green.shade500,
                                                          ),
                                                        );
                                                      }).toList(),
                                                    ),
                                                ],
                                              ),
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(0, 10, 30, 10),
                          child: Column(
                            children: [
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(10, 10, 10, 30),
                                child: Text(
                                  'OVERTIME ${_now.year}',
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: FutureBuilder<RekapPayrollData>(
                                  future: _rekapPayrollFuture,
                                  builder: (_, snap) {
                                    if (snap.hasData &&
                                        snap.data != null &&
                                        snap.data!.overtimes.isNotEmpty) {
                                      var spots =
                                          snap.data!.overtimes.entries.map((e) {
                                        return FlSpot(e.key, e.value);
                                      }).toList();
                                      return LineChart(
                                            LineChartData(
                                              lineBarsData: [
                                                LineChartBarData(
                                                  spots: spots,
                                                  isCurved: false,
                                                  color: Colors.green,
                                                  barWidth: 5,
                                                  isStrokeCapRound: true,
                                                  dotData: const FlDotData(
                                                    show: true,
                                                  ),
                                                  belowBarData: BarAreaData(
                                                    show: true,
                                                    gradient: LinearGradient(
                                                      colors: [
                                                        Colors.green.withValues(
                                                            alpha: 0.3),
                                                        Colors.green.withValues(
                                                            alpha: 0.1),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ],
                                              gridData: const FlGridData(
                                                show: true,
                                              ),
                                              titlesData: FlTitlesData(
                                                show: true,
                                                rightTitles: const AxisTitles(
                                                  sideTitles: SideTitles(
                                                      showTitles: false),
                                                ),
                                                topTitles: const AxisTitles(
                                                  sideTitles: SideTitles(
                                                      showTitles: false),
                                                ),
                                                bottomTitles: AxisTitles(
                                                  sideTitles: SideTitles(
                                                    showTitles: true,
                                                    interval: 1,
                                                    getTitlesWidget:
                                                        bottomTitleWidgetsOvertime,
                                                  ),
                                                ),
                                                leftTitles: AxisTitles(
                                                  sideTitles: SideTitles(
                                                    showTitles: true,
                                                    reservedSize: 100,
                                                    getTitlesWidget:
                                                        leftTitleWidgetsOvertime,
                                                  ),
                                                ),
                                              ),
                                              borderData: FlBorderData(
                                                show: true,
                                                border: Border.all(
                                                    color:
                                                        Colors.grey.shade300),
                                              ),
                                              minX: 1,
                                              maxX: 12,
                                            ),
                                          );
                                        }
                                    if (snap.connectionState ==
                                        ConnectionState.waiting) {
                                      return AFwidget.circularProgress();
                                    }
                                    return const Center(
                                      child: Text(
                                        'Belum ada data overtime tahun ini',
                                        style: TextStyle(color: Colors.grey),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(0, 10, 30, 10),
                          child: Column(
                            children: [
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(10, 10, 10, 30),
                                child: Text(
                                  'PAYROLL ${_now.year}',
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: FutureBuilder<RekapPayrollData>(
                                  future: _rekapPayrollFuture,
                                  builder: (_, snap) {
                                    if (snap.hasData &&
                                        snap.data != null &&
                                        snap.data!.payrolls.isNotEmpty) {
                                      var payrolls = snap.data!.payrolls;
                                      var barGroups =
                                          payrolls.entries.map((e) {
                                        return BarChartGroupData(
                                          x: e.key,
                                          barRods: [
                                            BarChartRodData(
                                              toY: e.value,
                                              color: Colors.blue,
                                              width: 12,
                                              borderRadius:
                                                  BorderRadius.zero,
                                            )
                                          ],
                                        );
                                      }).toList();
                                      return Column(
                                        children: [
                                          Expanded(
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.fromLTRB(
                                                      20, 0, 10, 0),
                                              child: BarChart(
                                                BarChartData(
                                                  barGroups: barGroups,
                                                  gridData:
                                                      const FlGridData(
                                                    drawVerticalLine: false,
                                                    // horizontalInterval: 1,
                                                    // verticalInterval: 1,
                                                  ),
                                                  titlesData: FlTitlesData(
                                                    show: true,
                                                    rightTitles:
                                                        const AxisTitles(
                                                      sideTitles:
                                                          SideTitles(
                                                              showTitles:
                                                                  false),
                                                    ),
                                                    topTitles:
                                                        const AxisTitles(
                                                      sideTitles:
                                                          SideTitles(
                                                              showTitles:
                                                                  false),
                                                    ),
                                                    bottomTitles:
                                                        AxisTitles(
                                                      sideTitles:
                                                          SideTitles(
                                                        showTitles: true,
                                                        interval: 1,
                                                        getTitlesWidget:
                                                            bottomTitleWidgetsPayroll,
                                                      ),
                                                    ),
                                                    leftTitles: AxisTitles(
                                                      sideTitles:
                                                          SideTitles(
                                                        showTitles: false,
                                                        reservedSize: 100,
                                                      ),
                                                    ),
                                                  ),
                                                  borderData: FlBorderData(
                                                    show: true,
                                                    border: const Border(
                                                      bottom: BorderSide(
                                                        color: Colors
                                                            .lightBlue,
                                                        width: 0.5,
                                                      ),
                                                      left: BorderSide(
                                                        color: Colors
                                                            .lightBlue,
                                                        width: 0.5,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 15),
                                          Wrap(
                                            alignment: WrapAlignment.start,
                                            spacing: 25,
                                            runSpacing: 5,
                                            children: payrolls.entries
                                                .map((entry) {
                                              return Row(
                                                mainAxisSize:
                                                    MainAxisSize.min,
                                                children: [
                                                  Container(
                                                    width: 5,
                                                    height: 5,
                                                    margin: const EdgeInsets
                                                        .only(right: 3),
                                                    decoration:
                                                        const BoxDecoration(
                                                      color: Colors.blue,
                                                    ),
                                                  ),
                                                  Text(
                                                    '${mapBulan[entry.key]} : ${AFconvert.matNumber(entry.value * 1000000)}',
                                                    style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      color: Colors.blue,
                                                    ),
                                                  ),
                                                ],
                                              );
                                            }).toList(),
                                          ),
                                        ],
                                      );
                                    }
                                    if (snap.connectionState ==
                                        ConnectionState.waiting) {
                                      return AFwidget.circularProgress();
                                    }
                                    return const Center(
                                      child: Text(
                                        'Belum ada data payroll tahun ini',
                                        style: TextStyle(color: Colors.grey),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(0, 10, 30, 10),
                          child: Column(
                            children: [
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(10, 10, 10, 30),
                                child: Text(
                                  'MEDICAL ${_now.year}',
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.red,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: FutureBuilder<RekapPayrollData>(
                                  future: _rekapPayrollFuture,
                                  builder: (_, snap) {
                                    if (snap.hasData &&
                                        snap.data != null &&
                                        snap.data!.medicals.isNotEmpty) {
                                      var spots =
                                          snap.data!.medicals.entries.map((e) {
                                        return FlSpot(e.key, e.value);
                                      }).toList();
                                      return LineChart(
                                        LineChartData(
                                          lineBarsData: [
                                            LineChartBarData(
                                              spots: spots,
                                              color: Colors.red,
                                              isCurved: false,
                                              barWidth: 5,
                                              isStrokeCapRound: true,
                                              dotData: const FlDotData(
                                                show: true,
                                              ),
                                              belowBarData: BarAreaData(
                                                show: true,
                                                gradient: LinearGradient(
                                                  colors: [
                                                    Colors.red.withValues(
                                                        alpha: 0.3),
                                                    Colors.orange
                                                        .withValues(
                                                            alpha: 0.3),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                          gridData: const FlGridData(
                                            show: true,
                                          ),
                                          titlesData: FlTitlesData(
                                            show: true,
                                            rightTitles: const AxisTitles(
                                              sideTitles: SideTitles(
                                                  showTitles: false),
                                            ),
                                            topTitles: const AxisTitles(
                                              sideTitles: SideTitles(
                                                  showTitles: false),
                                            ),
                                            bottomTitles: AxisTitles(
                                              sideTitles: SideTitles(
                                                showTitles: true,
                                                interval: 1,
                                                getTitlesWidget:
                                                    bottomTitleWidgetsMedical,
                                              ),
                                            ),
                                            leftTitles: AxisTitles(
                                              sideTitles: SideTitles(
                                                showTitles: true,
                                                reservedSize: 100,
                                                getTitlesWidget:
                                                    leftTitleWidgetsMedical,
                                              ),
                                            ),
                                          ),
                                          borderData: FlBorderData(
                                            show: true,
                                            border: Border.all(
                                                color:
                                                    Colors.grey.shade300),
                                          ),
                                          minX: 1,
                                          maxX: 12,
                                        ),
                                      );
                                    }
                                    if (snap.connectionState ==
                                        ConnectionState.waiting) {
                                      return AFwidget.circularProgress();
                                    }
                                    return const Center(
                                      child: Text(
                                        'Belum ada data medical tahun ini',
                                        style: TextStyle(color: Colors.grey),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget bottomTitleWidgetsPayroll(double value, TitleMeta meta) {
    String text = mapBulan[value.toInt()] ?? '';

    return SideTitleWidget(
      meta: meta,
      space: 4,
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.blue,
        ),
      ),
    );
  }

  Widget bottomTitleWidgetsOvertime(double value, TitleMeta meta) {
    String text = mapBulan[value.toInt()] ?? '';

    return SideTitleWidget(
      meta: meta,
      space: 4,
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.green,
        ),
      ),
    );
  }

  Widget bottomTitleWidgetsMedical(double value, TitleMeta meta) {
    String text = mapBulan[value.toInt()] ?? '';

    return SideTitleWidget(
      meta: meta,
      space: 4,
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.red,
        ),
      ),
    );
  }

  Widget leftTitleWidgetsOvertime(double value, TitleMeta meta) {
    return SideTitleWidget(
      meta: meta,
      child: Text(
        '${AFconvert.matNumberWithDecimal(value)} juta',
        style: const TextStyle(
          fontSize: 14,
          color: Colors.green,
        ),
      ),
    );
  }

  Widget leftTitleWidgetsMedical(double value, TitleMeta meta) {
    return SideTitleWidget(
      meta: meta,
      child: Text(
        '${AFconvert.matNumberWithDecimal(value)} juta',
        style: const TextStyle(
          fontSize: 14,
          color: Colors.red,
        ),
      ),
    );
  }

  final Map<int, String> mapBulan = {
    1: 'Jan',
    2: 'Feb',
    3: 'Mar',
    4: 'Apr',
    5: 'Mei',
    6: 'Jun',
    7: 'Jul',
    8: 'Agu',
    9: 'Sep',
    10: 'Okt',
    11: 'Nov',
    12: 'Des',
  };
}
