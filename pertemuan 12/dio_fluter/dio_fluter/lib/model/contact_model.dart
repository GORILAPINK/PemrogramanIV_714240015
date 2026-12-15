// Model untuk mengambil / menampilkan data kontak (GET)
class ContactsModel {
  final String id;
  final String namaKontak;
  final String nomorHp;

  ContactsModel({
    required this.id,
    required this.namaKontak,
    required this.nomorHp,
  });

  factory ContactsModel.fromJson(Map<String, dynamic> json) {
    return ContactsModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      namaKontak: (json['nama_kontak'] ?? json['namaKontak'] ?? '').toString(),
      nomorHp: (json['nomor_hp'] ?? json['nomorHp'] ?? '').toString(),
    );
  }
}

// Model untuk mengirim data kontak saat tambah / edit (POST & PUT)
class ContactInput {
  final String namaKontak;
  final String nomorHp;

  ContactInput({
    required this.namaKontak,
    required this.nomorHp,
  });

  Map<String, dynamic> toJson() {
    return {
      'nama_kontak': namaKontak,
      'nomor_hp': nomorHp,
    };
  }
}

// Model untuk menampung respons API setelah POST, PUT, atau DELETE
class ContactResponse {
  final String? insertedId;
  final String message;
  final int status;

  ContactResponse({
    this.insertedId,
    required this.message,
    required this.status,
  });

  factory ContactResponse.fromJson(Map<String, dynamic> json) {
    return ContactResponse(
      insertedId:
          (json['inserted_id'] ?? json['insertedId'] ?? json['id'])?.toString(),
      message: (json['message'] ?? '').toString(),
      status: json['status'] is int
          ? json['status'] as int
          : int.tryParse(json['status']?.toString() ?? '') ?? 200,
    );
  }
}