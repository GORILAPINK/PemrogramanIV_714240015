import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';

class DataService {
  static const String _baseUrl = 'https://reqres.in/api';
  static const Map<String, String> _headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'x-api-key': 'reqres_bbca121c38f748198e21e44314b34e2b',
  };

  Future<_ApiResponse?> _request(
    String method,
    String path, {
    Map<String, dynamic>? data,
  }) async {
    final client = HttpClient();
    try {
      final request = await client.openUrl(method, Uri.parse('$_baseUrl$path'));
      _headers.forEach(request.headers.set);
      if (data != null) request.write(jsonEncode(data));
      final response = await request.close();
      final body = await response.transform(utf8.decoder).join();
      return _ApiResponse(
        response.statusCode,
        body.isEmpty ? null : jsonDecode(body),
      );
    } catch (e) {
      debugPrint('ERROR: $e');
      return null;
    } finally {
      client.close();
    }
  }

  // GET raw response
  Future<dynamic> getUsers() async {
    final response = await _request('GET', '/users');
    debugPrint('STATUS: ${response?.statusCode}');
    debugPrint('DATA  : ${response?.data}');
    return response?.data;
  }

  // POST menggunakan model UserUpdate
  Future<dynamic> postUser(dynamic user) async {
    final response = await _request('POST', '/users', data: user.toMap());
    debugPrint('STATUS: ${response?.statusCode}');
    debugPrint('DATA  : ${response?.data}');
    if (response?.statusCode == 201) {
      return response!.data;
    }
    return null;
  }

  // PUT menggunakan model UserUpdate (Challenge)
  Future<dynamic> putUser(String idUser, dynamic user) async {
    final response =
        await _request('PUT', '/users/$idUser', data: user.toMap());
    debugPrint('STATUS: ${response?.statusCode}');
    debugPrint('DATA  : ${response?.data}');
    if (response?.statusCode == 200) {
      return response!.data;
    }
    return null;
  }

  // DELETE user
  Future<dynamic> deleteUser(String idUser) async {
    final response = await _request('DELETE', '/users/$idUser');
    debugPrint('STATUS: ${response?.statusCode}');
    debugPrint('DATA  : ${response?.data}');
    if (response?.statusCode == 204) return 'Delete user success';
    return null;
  }

  // GET menggunakan model User
  Future<Iterable<Map<String, dynamic>>?> getUserModel() async {
    final response = await _request('GET', '/users');
    if (response?.statusCode == 200) {
      return (response!.data['data'] as List)
          .map((user) => Map<String, dynamic>.from(user as Map))
          .toList();
    }
    return null;
  }
}

class _ApiResponse {
  const _ApiResponse(this.statusCode, this.data);

  final int statusCode;
  final dynamic data;
}