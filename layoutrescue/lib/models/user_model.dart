class UserModel {
  final dynamic id;
  final String namaLengkap;
  final String kelas;
  final String email;
  final String sekolah;

  const UserModel({
    this.id,
    required this.namaLengkap,
    required this.kelas,
    required this.email,
    required this.sekolah,
  });

  bool get isLoggedIn =>
      (id != null && id.toString().isNotEmpty && id != 0) ||
      email.trim().isNotEmpty ||
      namaLengkap.trim().isNotEmpty;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      namaLengkap: json['nama_lengkap']?.toString() ?? '',
      kelas: json['kelas']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      sekolah: json['sekolah']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'nama_lengkap': namaLengkap,
      'kelas': kelas,
      'email': email,
      'sekolah': sekolah,
    };
  }

  UserModel copyWith({
    dynamic id,
    String? namaLengkap,
    String? kelas,
    String? email,
    String? sekolah,
  }) {
    return UserModel(
      id: id ?? this.id,
      namaLengkap: namaLengkap ?? this.namaLengkap,
      kelas: kelas ?? this.kelas,
      email: email ?? this.email,
      sekolah: sekolah ?? this.sekolah,
    );
  }

  static UserModel currentUser = emptyUser;

  static const UserModel emptyUser = UserModel(
    id: null,
    namaLengkap: '',
    kelas: '',
    email: '',
    sekolah: '',
  );

  static void clear() {
    currentUser = emptyUser;
  }
}
