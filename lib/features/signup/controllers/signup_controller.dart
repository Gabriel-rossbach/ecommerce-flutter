import 'package:flutter/material.dart';
import 'package:flutter_application_1/shared/Analytics/App_Analytics.dart';
import '../model/cadastro.dart';
import '../service/cadastro.dart';
import '../../../shared/exceptions/auth_exception.dart';

class SignupController extends ChangeNotifier {
  final RegExp _minimumLengthRegex = RegExp(r'^.{6,}$');
  final RegExp _uppercaseRegex = RegExp(r'^(?=.*[A-Z]).+$');
  final RegExp _lowercaseRegex = RegExp(r'^(?=.*[a-z]).+$');
  final RegExp _specialCharacterRegex = RegExp(
    r'^(?=.*[!@#$%^&*(),.?":{}|<>]).+$',
  );
  final RegExp _emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

  bool isActiveButton = false;
  bool isActiveCheckBox = false;
  bool isLoading = false;
  String? errorMessage;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController nomeController = TextEditingController();
  final TextEditingController senhaController = TextEditingController();
  final TextEditingController senhaConfirmarController =
      TextEditingController();

  final GlobalKey<FormState> key = GlobalKey<FormState>();

  final CadastroService _cadastroService = CadastroService();

  bool get isSenhaMinLength =>
      _minimumLengthRegex.hasMatch(senhaController.text);

  bool get isSenhaUppercase => _uppercaseRegex.hasMatch(senhaController.text);

  bool get isSenhaLowercase => _lowercaseRegex.hasMatch(senhaController.text);

  bool get isSenhaSpecialCharacter =>
      _specialCharacterRegex.hasMatch(senhaController.text);

  bool get isSenhaCorrect =>
      senhaController.text.isNotEmpty &&
      senhaController.text == senhaConfirmarController.text;

  void changeActiveButton() {
    isActiveButton =
        _uppercaseRegex.hasMatch(senhaController.text) &&
        _lowercaseRegex.hasMatch(senhaController.text) &&
        _specialCharacterRegex.hasMatch(senhaController.text) &&
        isSenhaMinLength &&
        isSenhaCorrect;
    notifyListeners();
  }

  void changeActiveCheckBox() {
    isActiveCheckBox = !isActiveCheckBox;
    notifyListeners();
  }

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

  String? validateNome(String? value) {
    if (nomeController.text.isNotEmpty) {
      errorMessage = null;
      notifyListeners();
      return null;
    }
    errorMessage = 'Nome inválido';
    notifyListeners();
    return errorMessage;
  }

  String? validateSenha(String? value) {
    if (isSenhaMinLength &&
        isSenhaSpecialCharacter &&
        isSenhaUppercase &&
        isSenhaLowercase) {
      errorMessage = null;
      notifyListeners();
      return null;
    }
    errorMessage = 'Senha não atende aos requisitos';
    notifyListeners();
    return errorMessage;
  }

  String? validateConfirmarSenha(String? value) {
    if (isSenhaCorrect) {
      errorMessage = null;
      notifyListeners();
      return null;
    }
    errorMessage = 'As senhas não coincidem';
    notifyListeners();
    return errorMessage;
  }

  Future<void> handleSignup() async {
    if (!isActiveCheckBox) {
      errorMessage = 'Você deve aceitar os termos de uso';
      notifyListeners();
      return;
    }

    if (key.currentState!.validate()) {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      try {
        final cadastro = Cadastro(
          name: nomeController.text.trim(),
          email: emailController.text.trim(),
          password: senhaController.text,
          confirmPassword: senhaConfirmarController.text,
          acceptedTerms: isActiveCheckBox,
        );

        final response = await _cadastroService.register(cadastro);

        // Sucesso - response contém user e tokens
        print('Cadastro realizado com sucesso: ${response.user.email}');
        print('Token: ${response.tokens.accessToken}');

        // TODO: Navegar para home ou login
        // Navigator.pushReplacementNamed(context, '/home');
      } on AuthException catch (e) {
        errorMessage = e.message;
        AppAnalytics.instance.logButtonClick(
          'erro_signup',
          screenName: 'signup',
        );
      } catch (e) {
        errorMessage = 'Erro inesperado: $e';
      } finally {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    nomeController.dispose();
    senhaController.dispose();
    senhaConfirmarController.dispose();
    super.dispose();
  }
}
