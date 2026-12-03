class Cadastro {
  final String name;
  final String email;
  final String password;
  final String confirmPassword;
  final bool acceptedTerms;

  const Cadastro({
    required this.name,
    required this.email,
    required this.password,
    required this.confirmPassword,
    required this.acceptedTerms,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'password': password,
      'confirmPassword': confirmPassword,
      'acceptedTerms': acceptedTerms,
    };
  }

  factory Cadastro.fromJson(Map<String, dynamic> json) {
    return Cadastro(
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      password: json['password'] ?? '',
      confirmPassword: json['confirmPassword'] ?? '',
      acceptedTerms: json['acceptedTerms'] ?? false,
    );
  }
}

class RegisterResponse {
  final RegisterUser user;
  final RegisterTokens tokens;

  RegisterResponse({required this.user, required this.tokens});

  factory RegisterResponse.fromJson(Map<String, dynamic> json) {
    return RegisterResponse(
      user: RegisterUser.fromJson(json['user']),
      tokens: RegisterTokens.fromJson(json['tokens']),
    );
  }
}

class RegisterUser {
  final String id;
  final String name;
  final String email;
  final String createdAt;

  RegisterUser({
    required this.id,
    required this.name,
    required this.email,
    required this.createdAt,
  });

  factory RegisterUser.fromJson(Map<String, dynamic> json) {
    return RegisterUser(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      createdAt: json['createdAt'] ?? '',
    );
  }
}

class RegisterTokens {
  final String accessToken;
  final String tokenType;
  final int expiresIn;

  RegisterTokens({
    required this.accessToken,
    required this.tokenType,
    required this.expiresIn,
  });

  factory RegisterTokens.fromJson(Map<String, dynamic> json) {
    return RegisterTokens(
      accessToken: json['accessToken'] ?? '',
      tokenType: json['tokenType'] ?? '',
      expiresIn: json['expiresIn'] ?? 0,
    );
  }
}