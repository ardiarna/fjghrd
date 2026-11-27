import 'package:fjghrd/controllers/auth_control.dart';
import 'package:fjghrd/models/training.dart';
import 'package:fjghrd/repositories/training_repository.dart';
import 'package:fjghrd/utils/af_convert.dart';
import 'package:fjghrd/utils/af_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fjghrd/utils/validation_exception.dart';

class TrainingControl extends GetxController {
  final authControl = Get.find<AuthControl>();
  final TrainingRepository _repo = TrainingRepository();

  RxList<Training> listTraining = <Training>[].obs;
  RxBool isLoading = false.obs;

  late TextEditingController txtId, txtNama, txtUrutan;

  Future<void> loadTrainings() async {
    isLoading.value = true;
    try {
      var hasil = await _repo.findAll();
      if (hasil.success) {
        listTraining.assignAll(hasil.daftar.map<Training>((data) => Training.fromMap(data)).toList());
      }
    } finally {
      isLoading.value = false;
    }
  }

  

  

  Future<void> simpanData() async {
    try {
      if(txtNama.text.isEmpty) {
        throw ValidationException('Nama harus diisi');
      }
      if(txtUrutan.text.isEmpty) {
        throw ValidationException('Urutan harus diisi');
      }

      var a = Training(
        id: txtId.text,
        nama: txtNama.text,
        urutan: AFconvert.keInt(txtUrutan.text),
      );

      AFwidget.loading();
      var hasil = a.id == ''
          ? await _repo.create(a.toMap())
          : await _repo.update(a.id, a.toMap());
      Get.back();
      if(hasil.success) {
        loadTrainings();
        Get.back();
        authControl.masterDataUpdateTrigger.value++;
        AFwidget.snackbar(hasil.message);
      } else {
        AFwidget.formWarning(label: hasil.message);
      }
    } catch (er) {
      AFwidget.formWarning(label: '$er');
    }
  }

  Future<void> hapusData(String id) async {
    try {
      if(id == '') {
        throw ValidationException('ID Training null');
      }
      AFwidget.loading();
      var hasil = await _repo.delete(id);
      Get.back();
      if(hasil.success) {
        loadTrainings();
        Get.back();
        Get.back();
        authControl.masterDataUpdateTrigger.value++;
        AFwidget.snackbar(hasil.message);
      } else {
        AFwidget.formWarning(label: hasil.message);
      }
    } catch (er) {
      AFwidget.formWarning(label: '$er');
    }
  }

  @override
  void onInit() {
    txtId = TextEditingController();
    txtNama = TextEditingController();
    txtUrutan = TextEditingController();
    loadTrainings();
    super.onInit();
  }

  @override
  void onClose() {
    txtId.dispose();
    txtNama.dispose();
    txtUrutan.dispose();
    super.onClose();
  }
}
