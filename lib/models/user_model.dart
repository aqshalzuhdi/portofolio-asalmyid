part of 'model.dart';

class UserModel extends Equatable {
  final int? id;
  final String? name;
  final String? username;
  final String? password;
  final String? email;
  final String? createdAt;
  final String? updatedAt;

  const UserModel({
    this.id,
    this.name,
    this.username,
    this.password,
    this.email,
    this.createdAt,
    this.updatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> data) => UserModel(
    id: Utils.toIntSafe(data['id']),
    name: Utils.toStringSafe(data['name']),
    username: Utils.toStringSafe(data['username']),
    email: Utils.toStringSafe(data['email']),
    createdAt: Utils.toStringSafe(data['created_at']),
    updatedAt: Utils.toStringSafe(data['updated_at']),
  );

  UserModel copyWith({
    int? id,
    String? name,
    String? username,
    String? password,
    String? email,
    String? createdAt,
    String? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      username: username ?? this.username,
      password: password ?? this.password,
      email: email ?? this.email,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'username': username,
      'email': email,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  @override
  List<Object?> get props => [
    id,
    name,
    username,
    password,
    email,
    createdAt,
    updatedAt,
  ];
}
