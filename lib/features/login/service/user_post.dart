import 'package:dio/dio.dart';
import '../../../shared/exceptions/auth_exception.dart';

class AuthService {
  final Dio _dio = Dio();

  AuthService() {
    _dio.options.baseUrl = 'https://api-production-c0289.up.railway.app/api/v1';
    _dio.options.connectTimeout = const Duration(seconds: 10);
    _dio.options.receiveTimeout = const Duration(seconds: 10);
    _dio.options.headers['Content-Type'] = 'application/json';
  }

  Future<LoginResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '/auth/login',
        data: {
          'email': email,
          'password': password,
        },
        options: Options(
          validateStatus: (status) {
            return status != null && status < 500;
          },
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return LoginResponse.fromJson(response.data);
      }

      // Erros 4xx
      final errorData = response.data;
      if (errorData is Map<String, dynamic>) {
        final code = errorData['code'] ?? 'UNKNOWN_ERROR';
        final message = errorData['message'] ?? 'Erro desconhecido';
        final details = errorData['details'] as List<dynamic>?;

        String detailedMessage = message;
        if (details != null && details.isNotEmpty) {
          final messages = details
              .map((d) => '${d['field']}: ${d['message']}')
              .join(', ');
          detailedMessage = '$message ($messages)';
        }

        throw AuthException(code: code, message: detailedMessage);
      }

      throw AuthException(
        code: 'HTTP_ERROR',
        message: 'Erro no servidor: ${response.statusCode}',
      );
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw AuthException(
          code: 'TIMEOUT',
          message: 'Tempo de conexão esgotado. Tente novamente.',
        );
      }
      if (e.type == DioExceptionType.connectionError) {
        throw AuthException(
          code: 'NETWORK_ERROR',
          message: 'Sem conexão com a internet. Verifique sua rede.',
        );
      }
      if (e.response?.data != null) {
        final data = e.response!.data;
        if (data is Map<String, dynamic>) {
          final code = data['code'] ?? 'SERVER_ERROR';
          final message = data['message'] ?? 'Erro no servidor';
          throw AuthException(code: code, message: message);
        }
      }
      throw AuthException(
        code: 'NETWORK_ERROR',
        message: 'Erro de conexão: ${e.message}',
      );
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException(
        code: 'UNKNOWN_ERROR',
        message: 'Erro inesperado: $e',
      );
    }
  }

  Future<RegisterResponse> register({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
    required bool acceptedTerms,
  }) async {
    try {
      final response = await _dio.post(
        '/auth/register',
        data: {
          'name': name,
          'email': email,
          'password': password,
          'confirmPassword': confirmPassword,
          'acceptedTerms': acceptedTerms,
        },
        options: Options(
          validateStatus: (status) {
            return status != null && status < 500;
          },
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return RegisterResponse.fromJson(response.data);
      }

      final errorData = response.data;
      if (errorData is Map<String, dynamic>) {
        final code = errorData['code'] ?? 'UNKNOWN_ERROR';
        final message = errorData['message'] ?? 'Erro desconhecido';
        final details = errorData['details'] as List<dynamic>?;

        String detailedMessage = message;
        if (details != null && details.isNotEmpty) {
          final messages = details
              .map((d) => '${d['field']}: ${d['message']}')
              .join(', ');
          detailedMessage = '$message ($messages)';
        }

        throw AuthException(code: code, message: detailedMessage);
      }

      throw AuthException(
        code: 'HTTP_ERROR',
        message: 'Erro no servidor: ${response.statusCode}',
      );
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw AuthException(
          code: 'TIMEOUT',
          message: 'Tempo de conexão esgotado. Tente novamente.',
        );
      }
      if (e.type == DioExceptionType.connectionError) {
        throw AuthException(
          code: 'NETWORK_ERROR',
          message: 'Sem conexão com a internet. Verifique sua rede.',
        );
      }
      if (e.response?.data != null) {
        final data = e.response!.data;
        if (data is Map<String, dynamic>) {
          final code = data['code'] ?? 'SERVER_ERROR';
          final message = data['message'] ?? 'Erro no servidor';
          throw AuthException(code: code, message: message);
        }
      }
      throw AuthException(
        code: 'NETWORK_ERROR',
        message: 'Erro de conexão: ${e.message}',
      );
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException(
        code: 'UNKNOWN_ERROR',
        message: 'Erro inesperado: $e',
      );
    }
  }
}

class LoginResponse {
  final LoginUser user;
  final LoginTokens tokens;

  LoginResponse({required this.user, required this.tokens});

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      user: LoginUser.fromJson(json['user']),
      tokens: LoginTokens.fromJson(json['tokens']),
    );
  }
}

class LoginUser {
  final String id;
  final String name;
  final String email;
  final String createdAt;

  LoginUser({
    required this.id,
    required this.name,
    required this.email,
    required this.createdAt,
  });

  factory LoginUser.fromJson(Map<String, dynamic> json) {
    return LoginUser(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      createdAt: json['createdAt'] ?? '',
    );
  }
}

class LoginTokens {
  final String accessToken;
  final String tokenType;
  final int expiresIn;

  LoginTokens({
    required this.accessToken,
    required this.tokenType,
    required this.expiresIn,
  });

  factory LoginTokens.fromJson(Map<String, dynamic> json) {
    return LoginTokens(
      accessToken: json['accessToken'] ?? '',
      tokenType: json['tokenType'] ?? '',
      expiresIn: json['expiresIn'] ?? 0,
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