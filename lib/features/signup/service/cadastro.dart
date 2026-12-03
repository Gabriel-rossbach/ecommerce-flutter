import 'package:dio/dio.dart';
import '../model/cadastro.dart';
import '../../../shared/exceptions/auth_exception.dart';

class CadastroService {
  final Dio _dio = Dio();

  CadastroService() {
    _dio.options.baseUrl = 'https://api-production-c0289.up.railway.app/api/v1';
    _dio.options.connectTimeout = const Duration(seconds: 10);
    _dio.options.receiveTimeout = const Duration(seconds: 10);
    _dio.options.headers['Content-Type'] = 'application/json';
  }

  Future<RegisterResponse> register(Cadastro cadastro) async {
    try {
      final response = await _dio.post(
        '/auth/register',
        data: cadastro.toJson(),
        options: Options(
          validateStatus: (status) {
            return status != null && status < 500;
          },
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return RegisterResponse.fromJson(response.data);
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
}