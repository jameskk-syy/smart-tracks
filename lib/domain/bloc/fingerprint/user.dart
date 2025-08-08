class User {
  final String userId;

  // First name is required and must not exceed 100 characters
  final String firstName;

  // Last name must not exceed 100 characters
  final String? lastName;

  // Base64 encoded finger data
  final String? fingerDataBase64;

  User({
    required this.userId,
    required this.firstName,
    this.lastName,
    this.fingerDataBase64,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
        userId: json['userId'],
        firstName: json['firstName'],
        lastName: json['lastName'],
        fingerDataBase64: json['fingerDataBase64'],
      );

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'firstName': firstName,
        'lastName': lastName,
        'fingerDataBase64': fingerDataBase64,
      };
}
