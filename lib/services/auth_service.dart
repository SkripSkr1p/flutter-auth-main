class AuthService {
  String? _currentUserEmail;

  String? get currentUserEmail => _currentUserEmail;

  bool get isLoggedIn => _currentUserEmail != null;

  Future<void> signIn(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      throw Exception('Заполните все поля');
    }

    // Имитация сетевого запроса
    await Future.delayed(const Duration(seconds: 1));

    // TODO: заменить на FirebaseAuth.instance.signInWithEmailAndPassword()
    _currentUserEmail = email;
  }

  Future<void> signOut() async {
    await Future.delayed(const Duration(milliseconds: 300));
    _currentUserEmail = null;
  }
}
