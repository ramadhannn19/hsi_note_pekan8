import 'package:dio/dio.dart';
import 'package:hsinote/exception/server_exception.dart';
import 'package:hsinote/model/user_model.dart';
import 'package:hsinote/service/user/user_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Ini service buat user, login, register, logout
class TugasUserApi implements UserService {
  TugasUserApi();

  // bikin dio client biar bisa ngobrol sama api
  Future<Dio> _dioClient() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token'); // cek ada token ga

    final dio = Dio();
    dio.options.baseUrl = 'https://hsinote.donisaputra.com/api';
    dio.options.headers = {
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };

    // biar keliatan apa aja yang dikirim sama diterima
    dio.interceptors.add(LogInterceptor(responseBody: true));

    return dio;
  }

  // login user
  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final dio = await _dioClient();

      final response = await dio.post(
        '/login',
        data: {'email': email, 'password': password},
      );

      // kalo sukses, simpen token
      if (response.statusCode == 200 || response.statusCode == 201) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', response.data['data']['token']);
        return UserModel.fromJson(response.data['data']['user']);
      } else {
        throw ServerException(response.data['meta']['message']);
      }
    } on DioException catch (e) {
      throw ServerException(e.response?.data['meta']['message'] ?? e.message);
    }
  }

  // register user baru
  @override
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final dio = await _dioClient();
      final response = await dio.post(
        '/register',
        data: {'name': name, 'email': email, 'password': password},
      );

      // kalo berhasil, simpen token juga
      if (response.statusCode == 200 || response.statusCode == 201) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', response.data['data']['token']);
        return UserModel.fromJson(response.data['data']['user']);
      } else {
        throw ServerException(response.data['meta']['message']);
      }
    } on DioException catch (e) {
      throw ServerException(e.response?.data['meta']['message'] ?? e.message);
    }
  }

  // ambil user yang lagi login
  @override
  Future<UserModel?> user() async {
    try {
      final dio = await _dioClient();
      final response = await dio.get('/user');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return UserModel.fromJson(response.data['data']);
      } else {
        throw ServerException(response.data['meta']['message']);
      }
    } on DioException catch (e) {
      throw ServerException(e.response?.data['meta']['message'] ?? e.message);
    }
  }

  // logout user
  @override
  Future<bool> logout() async {
    try {
      final dio = await _dioClient();
      await dio.post('/logout'); // bilang ke api kalo logout

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('token'); // hapus token

      return true;
    } on DioException catch (e) {
      throw ServerException(e.response?.data['meta']['message'] ?? e.message);
    }
  }
}
