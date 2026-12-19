import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/cat_fact_model.dart';

class AuthResult {
  final bool isSuccess;
  final String message;

  const AuthResult({
    required this.isSuccess,
    required this.message,
  });
}

class ApiService {
  static const String _catFactUrl = 'https://catfact.ninja/fact';
  static const String _baseAuthUrl =
      'http://restapi.adequateshop.com/api/authaccount';
  static const Duration _timeout = Duration(seconds: 15);

  // Bước 1: Gửi GET lấy fact ngẫu nhiên và giải mã JSON
  static Future<String?> getRandomFact() async {
    try {
      final Uri url = Uri.parse(_catFactUrl);
      final http.Response response = await http.get(url).timeout(_timeout);

      if (response.statusCode == 200) {
        final dynamic decoded = jsonDecode(response.body);
        if (decoded is! Map<String, dynamic>) {
          throw const FormatException();
        }
        final CatFactModel catFact = CatFactModel.fromJson(decoded);
        return catFact.fact.isNotEmpty ? catFact.fact : null;
      }

      throw Exception('Máy chủ trả về lỗi HTTP ${response.statusCode}');
    } on SocketException {
      throw Exception('Không có kết nối Internet. Vui lòng kiểm tra lại mạng.');
    } on TimeoutException {
      throw Exception('Quá thời gian chờ phản hồi từ máy chủ.');
    } on FormatException {
      throw Exception('Dữ liệu JSON trả về không hợp lệ.');
    }
  }

  // Bước 3: Gửi POST Đăng ký
  static Future<AuthResult> registerAPI({
    required String name,
    required String email,
    required String password,
  }) {
    return _postAuth(
      endpoint: '$_baseAuthUrl/registration',
      body: {
        'name': name,
        'email': email,
        'password': password,
      },
      defaultSuccessMessage: 'Đăng ký tài khoản thành công.',
    );
  }

  // Bước 3: Gửi POST Đăng nhập
  static Future<AuthResult> loginAPI({
    required String email,
    required String password,
  }) {
    return _postAuth(
      endpoint: '$_baseAuthUrl/login',
      body: {
        'email': email,
        'password': password,
      },
      defaultSuccessMessage: 'Đăng nhập thành công.',
    );
  }

  static Future<AuthResult> _postAuth({
    required String endpoint,
    required Map<String, dynamic> body,
    required String defaultSuccessMessage,
  }) async {
    try {
      final Uri url = Uri.parse(endpoint);
      final http.Response response = await http
          .post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      )
          .timeout(_timeout);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final dynamic decoded = jsonDecode(response.body);
        if (decoded is! Map<String, dynamic>) {
          throw const FormatException();
        }
        final int? code = int.tryParse(decoded['code']?.toString() ?? '');
        final String message =
            decoded['message']?.toString() ?? defaultSuccessMessage;

        if (code == 0) {
          return AuthResult(isSuccess: true, message: message);
        }
        return AuthResult(
          isSuccess: false,
          message: message.isNotEmpty ? message : 'Thao tác thất bại.',
        );
      }

      return AuthResult(
        isSuccess: false,
        message: 'Lỗi máy chủ (HTTP ${response.statusCode}).',
      );
    } on SocketException {
      return const AuthResult(
        isSuccess: false,
        message: 'Không thể kết nối máy chủ. Kiểm tra lại mạng Internet.',
      );
    } on TimeoutException {
      return const AuthResult(
        isSuccess: false,
        message: 'Quá thời gian chờ phản hồi từ máy chủ API.',
      );
    } on FormatException {
      return const AuthResult(
        isSuccess: false,
        message: 'Phản hồi từ máy chủ không đúng định dạng JSON.',
      );
    } catch (e) {
      return AuthResult(
        isSuccess: false,
        message: 'Đã xảy ra lỗi: $e',
      );
    }
  }
}