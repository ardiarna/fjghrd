import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fjghrd/controllers/auth_control.dart';
import 'package:fjghrd/utils/hasil.dart';
// import 'package:flutter/foundation.dart';
import 'package:get/get.dart' hide MultipartFile, FormData, Response;
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:dio/dio.dart';

enum MethodeRequest {
  get,
  post,
  put,
  delete,
  multipartRequest,
}

abstract class AFdatabase {
  static final AuthControl _authControl = Get.find();
  static const String _api = "http://localhost/apifjghrd/public/";

  // Create a singleton Dio instance with interceptors
  static final Dio _dio = _createDio();
  static Completer<bool>? _refreshCompleter;

  static Dio _createDio() {
    Dio dio = Dio(BaseOptions(
      baseUrl: _api,
      connectTimeout: const Duration(seconds: 60),
      receiveTimeout: const Duration(seconds: 120),
    ));

    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        if (_authControl.user.tokenJWT != "") {
          options.headers['Authorization'] = 'Bearer ${_authControl.user.tokenJWT}';
        }
        return handler.next(options);
      },
      onResponse: (response, handler) {
        return handler.next(response);
      },
      onError: (DioException e, handler) async {
        final reqPath = e.requestOptions.path;
        final isAuthPath = reqPath == 'login' ||
            reqPath == 'register' ||
            reqPath == 'refresh' ||
            reqPath == 'auth/refresh' ||
            reqPath.endsWith('/login') ||
            reqPath.endsWith('/auth/refresh');
        final alreadyRetried = e.requestOptions.extra['_retried'] == true;

        if (e.response?.statusCode == 401 && !isAuthPath && !alreadyRetried) {
          bool refreshed = false;
          if (_refreshCompleter != null) {
            refreshed = await _refreshCompleter!.future;
          } else {
            _refreshCompleter = Completer<bool>();
            try {
              refreshed = await _authControl.refreshToken();
              _refreshCompleter!.complete(refreshed);
            } catch (_) {
              _refreshCompleter!.complete(false);
            } finally {
              _refreshCompleter = null;
            }
          }

          if (refreshed) {
            try {
              final newHeaders = Map<String, dynamic>.from(e.requestOptions.headers);
              newHeaders['Authorization'] = 'Bearer ${_authControl.user.tokenJWT}';
              final newExtra = Map<String, dynamic>.from(e.requestOptions.extra);
              newExtra['_retried'] = true;

              var retryResponse = await dio.request(
                e.requestOptions.path,
                data: e.requestOptions.data,
                queryParameters: e.requestOptions.queryParameters,
                options: Options(
                  method: e.requestOptions.method,
                  headers: newHeaders,
                  responseType: e.requestOptions.responseType,
                  contentType: e.requestOptions.contentType,
                  extra: newExtra,
                  validateStatus: e.requestOptions.validateStatus,
                  receiveTimeout: e.requestOptions.receiveTimeout,
                  sendTimeout: e.requestOptions.sendTimeout,
                ),
              );
              return handler.resolve(retryResponse);
            } catch (retryError) {
              return handler.next(e);
            }
          } else {
            await _authControl.sessionEnd(showDialog: true);
            e = e.copyWith(message: 'Session anda telah berakhir, anda akan ter-logout. Silakan login kembali.');
          }
        }
        return handler.next(e);
      },
    ));

    return dio;
  }

  static Future<Hasil> send({
    required String url,
    MethodeRequest methodeRequest = MethodeRequest.get,
    Map<String, dynamic>? body,
    Map<String, String>? filePaths,
    Map<String, List<int>>? fileBytes,
    bool defaultAPI = true,
    bool contentIsJson = false,
  }) async {
    String rute = defaultAPI ? url : url; // Dio baseUrl handles the prefix if it's a relative URL
    if (!defaultAPI && !rute.startsWith('http')) {
        // Just in case defaultAPI is false but it's not a full URL
        rute = _api + rute;
    }
    var hasil = Hasil();
    try {
      Options options = Options();
      if (contentIsJson) {
        options.headers = {'Content-Type': 'application/json'};
      } else {
        options.headers = {'Content-Type': 'application/x-www-form-urlencoded'};
      }

      dynamic requestData = body;
      
      if (methodeRequest == MethodeRequest.multipartRequest) {
        Map<String, dynamic> formDataMap = body != null ? Map.from(body) : {};
        
        if (filePaths != null) {
          for (var entry in filePaths.entries) {
            formDataMap[entry.key] = await MultipartFile.fromFile(entry.value);
          }
        }
        if (fileBytes != null) {
          for (var entry in fileBytes.entries) {
            formDataMap[entry.key] = MultipartFile.fromBytes(entry.value, filename: entry.key);
          }
        }
        requestData = FormData.fromMap(formDataMap);
        methodeRequest = MethodeRequest.post;
      }

      Response response;
      String methodString = methodeRequest.name.toUpperCase();
      
      response = await _dio.request(
        rute,
        data: (methodeRequest == MethodeRequest.get || methodeRequest == MethodeRequest.delete) ? null : requestData,
        queryParameters: (methodeRequest == MethodeRequest.get || methodeRequest == MethodeRequest.delete) ? (body?.map((k, v) => MapEntry(k, v.toString()))) : null,
        options: options.copyWith(method: methodString),
      );

      // debugPrint('--- API REQUEST (Dio) ---');
      // debugPrint('URL: $rute');
      // debugPrint('Method: $methodString');
      // if (body != null) debugPrint('Body: $body');
      // debugPrint('--- API RESPONSE ---');
      // debugPrint('Status: ${response.statusCode}');
      // debugPrint('Response: ${response.data}');
      // debugPrint('--------------------');

      int statusCode = response.statusCode ?? 0;
      if (statusCode >= 200 && statusCode <= 206) {
        var a = response.data;
        if (a is String) {
            try { a = jsonDecode(a); } catch(_) {}
        }
        if (a is Map) {
          if (a["status"] == "success" || a["status"] == true) {
            hasil.success = true;
            hasil.message = a["message"] ?? 'Success';
            if (a["data"] is Map) {
              hasil.data = a["data"];
            }
            if (a["data"] is List) {
              hasil.daftar = a["data"];
            }
            for (final entry in a.entries) {
              final k = entry.key.toString();
              if (k != 'status' && k != 'message' && k != 'data') {
                hasil.meta[k] = entry.value;
              }
            }
          } else {
            hasil.message = a["message"] ?? "Terjadi kesalahan";
          }
        }
      } else {
          var a = response.data;
          hasil.message = (a is Map && a["message"] != null) ? a["message"] : "HTTP ${response.statusCode}";
      }

    } on DioException catch (e) {
      // debugPrint('--- API ERROR (Dio) ---');
      // debugPrint('URL: $url');
      // debugPrint('Error: ${e.message}');
      
      if (e.response != null) {
          // debugPrint('Response: ${e.response?.data}');
          var a = e.response?.data;
          if (a is String) {
              try { a = jsonDecode(a); } catch(_) {}
          }
          if (a is Map && a["message"] != null) {
              hasil.message = a["message"];
          } else if (e.message != null && e.message!.contains('Session anda telah berakhir')) {
              hasil.message = e.message!;
          } else {
              hasil.message = "Mohon maaf, terjadi kesalahan. HTTP ${e.response?.statusCode}";
          }
      } else {
          hasil.message = e.message ?? "Tidak dapat terhubung ke server";
      }
    } catch (err) {
      hasil.message = "Mohon maaf, sistem sedang maintenance [err $err]";
    }
    return hasil;
  }

  static Future<Hasil> download({
    required String url,
    bool defaultAPI = true,
  }) async {
    try {
      String rute = defaultAPI ? url : url;
      if (!defaultAPI && !rute.startsWith('http')) {
          rute = _api + rute;
      }
      final downloadsDir = await getDownloadsDirectory();
      if (downloadsDir == null) {
        return Hasil(message: 'Tidak bisa akses folder Downloads');
      }
      
      String savePath = '${downloadsDir.path}/file_download.bin';
      String? headerFilename;

      final response = await _dio.download(
        rute,
        (Headers responseHeaders) {
          final disposition = responseHeaders.value('content-disposition');
          if (disposition != null && disposition.contains('filename=')) {
            String rawName = disposition.split('filename=').last.replaceAll('"', '').trim();
            // Sanitasi karakter path agar tidak keluar dari folder Downloads
            rawName = rawName.split('/').last.split('\\').last;
            if (rawName.isNotEmpty) {
              headerFilename = rawName;
            }
          }
          if (headerFilename != null) {
            savePath = '${downloadsDir.path}/$headerFilename';
          } else if (rute.toLowerCase().contains('pdf')) {
            savePath = '${downloadsDir.path}/file_download.pdf';
          } else {
            savePath = '${downloadsDir.path}/file_download.xlsx';
          }
          return savePath;
        },
        deleteOnError: true,
      );

      if (response.statusCode == 200) {
        final file = File(savePath);
        final Uri uri = Uri.file(file.path);
        if (await file.exists()) {
          await launchUrl(uri);
        }
        return Hasil(
          success: true,
          message: file.path,
        );
      } else {
        return Hasil(message: 'HTTP ${response.statusCode}');
      }
    } catch (e) {
      return Hasil(message: e.toString());
    }
  }

  /// Unduh laporan berat lewat antrean backend (`POST export/async` -> polling status ->
  /// `GET export/download/{id}`). Bila backend belum mendukung / gagal memulai job,
  /// otomatis fallback ke [fallbackUrl] (endpoint lama) sehingga perilaku tidak berubah.
  static Future<Hasil> downloadReport({
    required String report,
    required Map<String, String> params,
    required String fallbackUrl,
    Duration pollInterval = const Duration(seconds: 2),
    Duration timeout = const Duration(minutes: 10),
  }) async {
    final start = await send(
      url: 'export/async',
      methodeRequest: MethodeRequest.post,
      body: {'report': report, 'params': params},
      contentIsJson: true,
    );
    final jobId = start.data['job_id']?.toString() ?? '';
    if (!start.success || jobId.isEmpty) {
      return download(url: fallbackUrl);
    }

    final deadline = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(deadline)) {
      await Future.delayed(pollInterval);
      final st = await send(url: 'export/status/$jobId');
      if (!st.success) {
        return Hasil(message: st.message);
      }
      final status = st.data['status']?.toString() ?? '';
      if (status == 'completed') {
        return download(url: 'export/download/$jobId');
      }
      if (status == 'failed') {
        return Hasil(message: st.data['error']?.toString() ?? 'Pembuatan laporan gagal');
      }
    }
    return Hasil(message: 'Pembuatan laporan melebihi batas waktu');
  }
}
