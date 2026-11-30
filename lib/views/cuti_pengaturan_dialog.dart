import 'package:fjghrd/utils/af_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

void showPengaturanCutiMasalDialog({
  required String title,
  required bool initialValue,
  required Future<void> Function(bool potongJatah) onSave,
}) {
  bool isPotongJatah = initialValue;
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
              AFwidget.formHeader(title, icon: Icons.settings),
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
                      onPressed: () => onSave(isPotongJatah),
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
