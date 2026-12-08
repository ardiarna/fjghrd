import 'package:fjghrd/controllers/home_control.dart';
import 'package:fjghrd/models/user.dart';
import 'package:fjghrd/repositories/login_repository.dart';
import 'package:fjghrd/repositories/user_repository.dart';
import 'package:fjghrd/utils/af_constant.dart';
import 'package:fjghrd/utils/af_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthControl extends GetxController {
  
  User user = User();
  RxInt karyawanUpdateTrigger = 0.obs;
  RxInt masterDataUpdateTrigger = 0.obs;
  RxInt customerUpdateTrigger = 0.obs;
  RxInt cicKaryawanUpdateTrigger = 0.obs;
  RxInt cicMasterDataUpdateTrigger = 0.obs;
  final UserRepository _userRepository = UserRepository();

  Future<void> getSession() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    user.tokenJWT = pref.getString('tokenjwt') ?? '';
    user.email = pref.getString('email') ?? '';
    user.role = pref.getString('role') ?? '';
    user.password = '';
    if (pref.containsKey('password')) {
      await pref.remove('password');
    }
  }

  Future<void> loadUser() async {
    if(user.email == '') {
      await getSession();
    }
    if(user.email != '') {
      var hasil = await _userRepository.find();
      if(hasil.success) {
        String j = user.tokenJWT;
        user = User.fromMap(hasil.data);
        user.tokenJWT = j;
        user.password = '';
        SharedPreferences pref = await SharedPreferences.getInstance();
        await pref.setString('role', user.role);
      } else {
        await logout();
        Get.offAllNamed(Rute.login);
      }
      update();
      if (Get.isRegistered<HomeControl>()) {
        Get.find<HomeControl>().update();
      }
    }
  }

  Future<bool> logout() async {
    _userRepository.logout();
    SharedPreferences pref = await SharedPreferences.getInstance();
    var a = await pref.clear();
    user = User();
    return a;
  }

  Future<void> updateEmail(String email) async {
    user.email = email;
    SharedPreferences pref = await SharedPreferences.getInstance();
    await pref.setString('email', email);
    update();
  }

  Future<void> updatePassword(String password) async {
    // Password tidak lagi disimpan dalam plaintext di local storage maupun RAM
    user.password = '';
    SharedPreferences pref = await SharedPreferences.getInstance();
    await pref.remove('password');
  }

  Future<void> sessionEnd({bool showDialog = false}) async {
    if(user.email != '') {
      await logout();
      Get.offAllNamed(Rute.login);
      if(showDialog) {
        AFwidget.dialog(
          const Text('Session anda telah berakhir, anda akan ter-logout. Silakan login kembali.'),
        );
      }
    }
  }

  Future<bool> refreshToken() async {
    if (user.tokenJWT.isEmpty) return false;
    final LoginRepository loginRepo = LoginRepository();
    var hasil = await loginRepo.refresh();
    if(hasil.success && hasil.data['access_token'] != null) {
      SharedPreferences pref = await SharedPreferences.getInstance();
      user.tokenJWT = hasil.data['access_token'];
      await pref.setString('tokenjwt', user.tokenJWT);
      update();
      return true;
    }
    return false;
  }

  Future<bool> relogin() => refreshToken();

  Future<bool> seTokenFCM(String token) async {
    var hasil = await _userRepository.seTokenFCM(token);
    return hasil.success;
  }

}
