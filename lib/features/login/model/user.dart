class User {
  final String nome;
  final String password;

  const User({required this.nome, required this.password});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(nome: json['nome'] ?? '', password: json['password'] ?? '');
  }
}
