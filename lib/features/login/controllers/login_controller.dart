import 'package:flutter/material.dart';
import 'package:flutter_application_1/shared/Analytics/App_Analytics.dart';
import '../service/user_post.dart';
import '../../../shared/exceptions/auth_exception.dart';

class LoginController extends ChangeNotifier {
  final RegExp _emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
  final RegExp _minimumLengthRegex = RegExp(r'^.{6,}$');
  final GlobalKey<FormState> key = GlobalKey<FormState>();
  bool isLoading = false;
  bool isActiveCheckbox = false;
  TextEditingController emailController = TextEditingController();
  TextEditingController senhaController = TextEditingController();
  String? errorMessage;
  LoginUser? user;

  bool get isEmailValid => _emailRegex.hasMatch(emailController.text.trim());

  bool get isSenhaValid =>
      _minimumLengthRegex.hasMatch(senhaController.text.trim());

  final AuthService _authService = AuthService();

  String? validateEmail(String? value) {
    if (_emailRegex.hasMatch(emailController.text)) {
      errorMessage = null;
      notifyListeners();
      return null;
    }
    errorMessage = 'E-mail inválido';
    notifyListeners();
    return errorMessage;
  }

  String? validateSenha(String? value) {
    if (senhaController.text.length >= 6) {
      errorMessage = null;
      notifyListeners();
      return null;
    }
    errorMessage = 'Senha inválida';
    notifyListeners();
    return errorMessage;
  }

  void changeActiveCheckBox() {
    isActiveCheckbox = !isActiveCheckbox;
    notifyListeners();
  }

  void changeIsLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  Future<void> handleLogin() async {
    if (!key.currentState!.validate()) {
      return;
    }

    changeIsLoading(true);
    errorMessage = null;
    notifyListeners();

    try {
      final response = await _authService.login(
        email: emailController.text.trim(),
        password: senhaController.text,
      );

      // Sucesso - response contém user e tokens
      user = response.user;
      print('Login realizado com sucesso: ${response.user.email}');
      print('Token: ${response.tokens.accessToken}');

      // TODO: Salvar token e navegar para home
      // Navigator.pushReplacementNamed(context, '/home');
    } on AuthException catch (e) {
      errorMessage = e.message;
      AppAnalytics.instance.logButtonClick('erro_login', screenName: 'login');
      notifyListeners();
    } catch (e) {
      errorMessage = 'Erro inesperado: $e';
      notifyListeners();
    } finally {
      changeIsLoading(false);
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    senhaController.dispose();
    super.dispose();
  }
}
