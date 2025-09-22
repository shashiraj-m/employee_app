import 'dart:io';
import 'package:dio/dio.dart';
import '../models/api_user_model.dart';

class NoInternetException implements Exception {
  final String message;
  NoInternetException([this.message = "No Internet Connection"]);
  @override
  String toString() => message;
}

class UserApiService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: "https://reqres.in/api",
      headers: {"x-api-key": "reqres-free-v1"},
    ),
  );

  Future<Map<String, dynamic>> getUsers(int page) async {
    try {
      final response = await _dio.get(
        "/users",
        queryParameters: {"page": page},
      );
      final data = response.data['data'] as List;
      final users = data.map((e) => ApiUserModel.fromJson(e)).toList();

      return {
        "users": users,
        "currentPage": response.data['page'],
        "totalPages": response.data['total_pages'],
      };
    } on DioError catch (e) {
      if (e.error is SocketException) {
        throw NoInternetException();
      }
      rethrow;
    }
  }

  Future<ApiUserModel> fetchUserDetail(int id) async {
    try {
      final response = await _dio.get(
        '/users/$id',
        options: Options(headers: {"x-api-key": "reqres-free-v1"}),
      );

      if (response.statusCode == 200) {
        return ApiUserModel.fromJson(response.data["data"]);
      } else {
        throw Exception("Failed to load user detail");
      }
    } on DioError catch (e) {
      if (e.error is SocketException) {
        throw NoInternetException();
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> createUser(String name, String job) async {
    try {
      final response = await _dio.post(
        "/users",
        data: {"name": name, "job": job},
      );
      return response.data;
    } on DioError catch (e) {
      if (e.error is SocketException) {
        throw NoInternetException();
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateUser(
    int id,
    String name,
    String job,
  ) async {
    try {
      final response = await _dio.put(
        "/users/$id",
        data: {"name": name, "job": job},
      );
      return response.data;
    } on DioError catch (e) {
      if (e.error is SocketException) {
        throw NoInternetException();
      }
      rethrow;
    }
  }

  Future<bool> deleteUser(int id) async {
    try {
      final response = await _dio.delete("/users/$id");
      return response.statusCode == 204;
    } on DioError catch (e) {
      if (e.error is SocketException) {
        throw NoInternetException();
      }
      rethrow;
    }
  }
}
