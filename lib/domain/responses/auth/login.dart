class LoginResponse {
  final int statusCode;
  final String message;
  final UserEntity entity;

  LoginResponse({
    required this.statusCode,
    required this.message,
    required this.entity,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      statusCode: json['status'],
      message: json['message'],
      entity: UserEntity.fromJson(json['user']),
    );
  }
}

class UserEntity {
  final int id;
  final String email;
  final String firstName;
  final int  firstLogin;
  String district;
  String village;
  String community;
  final String lastName;
  final String token;
  final List<Role> roles;

  UserEntity({
    required this.id,
    required this.email,
    required this.district,
    required this.firstName,
    required this.village,
    required this.community,
    required this.lastName,
    required this.firstLogin,
    required this.token,
    required this.roles,
  });

  factory UserEntity.fromJson(Map<String, dynamic> json) {
    return UserEntity(
      id: json['id'],
      email: json['email'] ?? '',
      firstName: json['firstName'] ?? '',
      firstLogin: json['firstLogin'] ?? 0,
      district: json['district'] ?? '',
      village: json['villageName'] ?? '',
      lastName: json['lastName'] ?? '',
      community: json['community'] ?? '',
      token: json['token'] ?? '',
      roles: (json['roles'] as List)
          .map((roleJson) => Role.fromJson(roleJson))
          .toList(),
    );
  }
}

class Role {
  final String name;
  final List<AccessRight> accessRights;

  Role({
    required this.name,
    required this.accessRights,
  });

  factory Role.fromJson(Map<String, dynamic> json) {
    return Role(
      name: json['name'],
      accessRights: (json['accessRights'] as List)
          .map((ar) => AccessRight.fromJson(ar))
          .toList(),
    );
  }
}

class AccessRight {
  final String code;
  final String name;
  final String flag;
  final String feature;

  AccessRight({
    required this.code,
    required this.name,
    required this.flag,
    required this.feature,
  });

  factory AccessRight.fromJson(Map<String, dynamic> json) {
    return AccessRight(
      code: json['code'],
      name: json['name'],
      flag: json['flag'],
      feature: json['feature'],
    );
  }
}
