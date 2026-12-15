import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:dio_fluter/model/contact_model.dart';

class ApiServices {
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: 'https://ulbi.herokuapp.com', // Sesuaikan dengan baseUrl API kamu
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  // GET semua kontak
  Future<Iterable<ContactsModel>?> getAllContact() async {
    try {
      final response = await dio.get('/contacts');
      if (response.statusCode == 200) {
        final contactList = (response.data['data'] as List)
            .map((contact) => ContactsModel.fromJson(contact))
            .toList();
        return contactList;
      }
      return null;
    } on DioException catch (e) {
      debugPrint('Dio error (getAllContact): ${e.response?.statusCode} - ${e.message}');
      return null;
    }
  }

  // GET satu kontak berdasarkan ID
  Future<ContactsModel?> getSingleContact(String id) async {
    try {
      final response = await dio.get('/contacts/$id');
      if (response.statusCode == 200) {
        final data = response.data['data'];
        return ContactsModel.fromJson(data);
      }
      return null;
    } on DioException catch (e) {
      debugPrint('Dio error (getSingleContact): ${e.response?.statusCode} - ${e.message}');
      return null;
    }
  }

  // POST tambah kontak baru
  Future<ContactResponse?> postContact(ContactInput ct) async {
    try {
      final response = await dio.post('/insert', data: ct.toJson());
      if (response.statusCode == 201) {
        return ContactResponse.fromJson(response.data);
      }
      return null;
    } on DioException catch (e) {
      debugPrint('Dio error: ${e.response?.statusCode} - ${e.message}');
      return null;
    }
  }

  // PUT update kontak
  Future<ContactResponse?> putContact(String id, ContactInput ct) async {
    try {
      final response = await dio.put(
        '/update/$id',
        data: ct.toJson(),
      );
      if (response.statusCode == 200) {
        return ContactResponse.fromJson(response.data);
      }
      return null;
    } on DioException catch (e) {
      debugPrint('Dio error (putContact): ${e.response?.statusCode} - ${e.message}');
      return null;
    }
  }

  // DELETE hapus kontak
  Future<ContactResponse?> deleteContact(String id) async {
    try {
      final response = await dio.delete('/delete/$id');
      if (response.statusCode == 200) {
        return ContactResponse.fromJson(response.data);
      }
      return null;
    } on DioException catch (e) {
      debugPrint('Dio error (deleteContact): ${e.response?.statusCode} - ${e.message}');
      return null;
    }
  }
}