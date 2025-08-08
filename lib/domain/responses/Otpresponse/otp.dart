class Otp {
  final String authToken;
  final String message;
  final int status;

  Otp({
    required this.authToken,
    required this.message,
    required this.status,
  });

  // Factory constructor to create Otp from JSON
  factory Otp.fromJson(Map<String, dynamic> json) {
    return Otp(
      authToken: json['authToken'],
      message: json['message'],
      status: json['status'],
    );
  }

  // Method to convert Otp instance to JSON
  Map<String, dynamic> toJson() {
    return {
      'authToken': authToken,
      'message': message,
      'status': status,
    };
  }
}
