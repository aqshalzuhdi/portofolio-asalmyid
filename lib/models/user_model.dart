part of 'model.dart';

class UserModel extends Equatable {
  final int? id;
  final String? session;
  final String? sessionExpiresAt;
  final String? name;
  final String? username;
  final String? email;
  final String? createdAt;
  final String? updatedAt;
  final String? deletedAt;

  const UserModel({
    this.id,
    this.session,
    this.sessionExpiresAt,
    this.name,
    this.username,
    this.email,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> data) {
    return UserModel(
      id: Utils.toIntSafe(data['id']),
      session: Utils.toStringSafe(data['session']),
      sessionExpiresAt: Utils.toStringSafe(data['session_expires_at']),
      name: Utils.toStringSafe(data['name']),
      username: Utils.toStringSafe(data['username']),
      email: Utils.toStringSafe(data['email']),
      createdAt: Utils.toStringSafe(data['created_at']),
      updatedAt: Utils.toStringSafe(data['updated_at']),
      deletedAt: Utils.toStringSafe(data['deleted_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'session': session,
      'session_expires_at': sessionExpiresAt,
      'name': name,
      'username': username,
      'email': email,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'deleted_at': deletedAt,
    };
  }

  Map<String, dynamic> toPayload({String? password}) {
    final trimmedPassword = password?.trim() ?? '';
    return {
      'name': name ?? '',
      'username': username ?? '',
      'email': email ?? '',
      if (trimmedPassword.isNotEmpty) 'password': trimmedPassword,
    };
  }

  UserModel copyWith({
    int? id,
    String? session,
    String? sessionExpiresAt,
    String? name,
    String? username,
    String? email,
    String? createdAt,
    String? updatedAt,
    String? deletedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      session: session ?? this.session,
      sessionExpiresAt: sessionExpiresAt ?? this.sessionExpiresAt,
      name: name ?? this.name,
      username: username ?? this.username,
      email: email ?? this.email,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    session,
    sessionExpiresAt,
    name,
    username,
    email,
    createdAt,
    updatedAt,
    deletedAt,
  ];
}