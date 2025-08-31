import 'package:dio/dio.dart';
import 'package:hsinote/exception/server_exception.dart';
import 'package:hsinote/model/note_model.dart';
import 'package:hsinote/service/note/note_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NoteApiServiceImpl implements NoteService {
  // fungsi buat bikin instance Dio, sekalian masukin token dari login
  Future<Dio> get _dio async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token'); // ambil token dari storage

    // bikin Dio
    final dio = Dio()
      ..options = BaseOptions(
        baseUrl: 'https://hsinote.donisaputra.com/api',
        headers: {
          if (token != null)
            'AUTHORIZATION': 'Bearer $token', // kalau ada token, masukin
          'Accept': 'application/json', // biar server ngerti kita mau json
        },
      );

    // tambahin interceptor biar bisa liat log di console (optional tapi berguna buat debug)
    dio.interceptors.add(LogInterceptor(responseBody: true));

    return dio;
  }

  // CREATE NOTE baru
  @override
  Future<bool> create({required String title, required String content}) async {
    try {
      final dio = await _dio; // ambil Dio yg udah siap sama token

      // post data ke server
      final response = await dio.post(
        '/notes',
        data: {'title': title, 'content': content}, // title & content note
      );

      // kalo status 200 atau 201, berarti berhasil
      return response.statusCode == 200 || response.statusCode == 201;
    } on DioException catch (e) {
      // kalo Dio error, ambil message dari server
      throw ServerException(e.response?.data['meta']['message']);
    } catch (e) {
      // kalo error lain
      throw ServerException(e.toString());
    }
  }

  // GET semua note
  @override
  Future<List<NoteModel>> notes() async {
    try {
      final dio = await _dio;

      final response = await dio.get('/notes'); // request ke endpoint notes

      // ambil data note dari response
      final datas = List.from(response.data['data']);

      // ubah tiap element jadi NoteModel
      return datas.map((e) => NoteModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw ServerException(e.response?.data['meta']['message']);
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  // UPDATE note
  @override
  Future<bool> update({
    required String id,
    required String title,
    required String content,
  }) async {
    try {
      final dio = await _dio;

      // put request ke server sesuai id note
      final response = await dio.put(
        '/notes/$id',
        data: {'title': title, 'content': content},
      );

      return response.statusCode == 200 || response.statusCode == 201;
    } on DioException catch (e) {
      throw ServerException(e.response?.data['meta']['message']);
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  // DELETE note
  @override
  Future<bool> delete(String id) async {
    try {
      final dio = await _dio;

      final response = await dio.delete('/notes/$id');

      return response.statusCode == 200 || response.statusCode == 201;
    } on DioException catch (e) {
      throw ServerException(e.response?.data['meta']['message']);
    } catch (e) {
      throw ServerException(e.toString());
    }
  }
}
