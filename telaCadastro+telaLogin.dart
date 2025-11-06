import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Necessário para a máscara de CPF

// -------------------------------------------------------------------
// ETAPA 1: DEFINIR OS ESTADOS DE TELA POSSÍVEIS
// -------------------------------------------------------------------
// Usa um enumerador (enum)
// para gerenciar nossas 3 telas.
enum AppScreen {
  registration,
  login,
  home,
}

void main() {
  runApp(const MyApp());
}

// -------------------------------------------------------------------
// WIDGET PAI (Controlador de Navegação / Máquina de Estado)
// -------------------------------------------------------------------
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // O estado agora controla qual tela está visível
  // Começamos na tela de Cadastro.
  AppScreen _currentScreen = AppScreen.registration;

  // Método que será usado para "navegar"
  void _navigateTo(AppScreen screen) {
    setState(() {
      _currentScreen = screen;
    });
  }

  // Este método decide qual widget construir com base no estado atual
  Widget _buildCurrentScreen() {
    switch (_currentScreen) {
      case AppScreen.registration:
        // Passa para a tela de cadastro a função
        // que a leva para a tela de login.
        return RegistrationScreen(
          onNavigateToLogin: () => _navigateTo(AppScreen.login),
        );
      case AppScreen.login:
        // Passa para a tela de login as duas funções
        // que ela pode executar.
        return LoginScreen(
          onNavigateToRegistration: () => _navigateTo(AppScreen.registration),
          onLoginSuccess: () => _navigateTo(AppScreen.home),
        );
      case AppScreen.home:
        // Passa para a tela de home a função de "logout"
        // que a leva de volta para a tela de login.
        return HomeScreen(
          onLogout: () => _navigateTo(AppScreen.login),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.teal,
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.teal.shade700,
        ),
      ),
      // O corpo do app agora é decidido pela máquina de estado
      home: Scaffold(
        backgroundColor: const Color(0xFFF5F5F5),
        body: _buildCurrentScreen(),
      ),
    );
  }
}

// -------------------------------------------------------------------
// TELA 1: CADASTRO (RegistrationScreen)
// -------------------------------------------------------------------
class RegistrationScreen extends StatefulWidget {
  // Recebe a função de "navegar" do widget pai
  final VoidCallback onNavigateToLogin;

  const RegistrationScreen({super.key, required this.onNavigateToLogin});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dateController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isPasswordObscured = true;
  bool _isConfirmPasswordObscured = true;
  String _nome = '', _cpf = '', _email = '', _senha = '';

  @override
  void dispose() {
    _dateController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }
  
  void _clearForm() {
      _formKey.currentState!.reset();
      _dateController.clear();
      _passwordController.clear();
      _confirmPasswordController.clear();
      setState(() {
         _isPasswordObscured = true;
         _isConfirmPasswordObscured = true;
      });
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context, initialDate: DateTime.now(),
      firstDate: DateTime(1900), lastDate: DateTime.now(),
    );
    if (picked != null) {
      String formattedDate = "${picked.day.toString().padLeft(2, '0')}/"
                           "${picked.month.toString().padLeft(2, '0')}/"
                           "${picked.year}";
      setState(() { _dateController.text = formattedDate; });
    }
  }
  
  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Usuário cadastrado com sucesso!'),
          backgroundColor: Colors.green, duration: Duration(seconds: 3),
        ),
      );
      _clearForm(); 
    } else {
       ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor, corrija os erros no formulário.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      if (_passwordController.text != _confirmPasswordController.text) {
         _passwordController.clear();
         _confirmPasswordController.clear();
      }
    }
  }

  // --- MÉTODOS DE VALIDAÇÃO ---
  String? _validateNome(String? value) {
    if (value == null || value.isEmpty) { return 'Por favor, digite seu nome completo'; }
    final parts = value.trim().split(' ');
    if (parts.length < 2 || parts[1].isEmpty) { return 'Por favor, digite seu nome e sobrenome'; }
    return null;
  }
  String? _validateDataNascimento(String? value) {
     if (value == null || value.isEmpty) { return 'Por favor, selecione sua data de nascimento'; }
    return null;
  }
  String? _validateCPF(String? value) {
     if (value == null || value.isEmpty) { return 'Por favor, digite seu CPF'; }
    final digitsOnly = value.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.length != 11) { return 'O CPF deve conter 11 dígitos'; }
    return null;
  }
  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) { return 'Por favor, digite seu e-mail'; }
    final regExp = RegExp(r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+");
    if (!regExp.hasMatch(value)) { return 'Formato de e-mail inválido (ex: nome@dominio.com)'; }
    return null;
  }
  String? _validateSenha(String? value) {
     if (value == null || value.isEmpty) { return 'Por favor, digite uma senha'; }
    if (value.length < 6) { return 'A senha deve ter no mínimo 6 caracteres'; }
    return null;
  }
  String? _validateConfirmarSenha(String? value) {
     if (value == null || value.isEmpty) { return 'Por favor, confirme sua senha'; }
    if (value != _passwordController.text) { return 'As senhas não conferem'; }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Formulário para Cadastro", style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 500),
            margin: const EdgeInsets.all(24.0),
            padding: const EdgeInsets.all(24.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(26), // Fixed: Replaced withOpacity with withAlpha
                  blurRadius: 10, offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // --- Campos (1-6) ---
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Nome Completo'),
                    validator: _validateNome, onSaved: (value) => _nome = value!,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _dateController,
                    decoration: const InputDecoration(labelText: 'Data de Nascimento', suffixIcon: Icon(Icons.calendar_today)),
                    readOnly: true, onTap: () => _selectDate(context),
                    validator: _validateDataNascimento,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'CPF'),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly, CpfInputFormatter()],
                    validator: _validateCPF, onSaved: (value) => _cpf = value!,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'E-mail'),
                    keyboardType: TextInputType.emailAddress,
                    validator: _validateEmail, onSaved: (value) => _email = value!,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _isPasswordObscured,
                    decoration: InputDecoration(
                      labelText: 'Senha',
                      suffixIcon: IconButton(
                        icon: Icon(_isPasswordObscured ? Icons.visibility_off : Icons.visibility),
                        onPressed: () { setState(() { _isPasswordObscured = !_isPasswordObscured; }); },
                      ),
                    ),
                    validator: _validateSenha, onSaved: (value) => _senha = value!,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _confirmPasswordController,
                    obscureText: _isConfirmPasswordObscured,
                    decoration: InputDecoration(
                      labelText: 'Confirmar Senha',
                       suffixIcon: IconButton(
                        icon: Icon(_isConfirmPasswordObscured ? Icons.visibility_off : Icons.visibility),
                        onPressed: () { setState(() { _isConfirmPasswordObscured = !_isConfirmPasswordObscured; }); },
                      ),
                    ),
                    validator: _validateConfirmarSenha,
                  ),
                  const SizedBox(height: 24),
                  
                  // --- Botões Cadastrar e Cancelar ---
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton( 
                          onPressed: _clearForm, 
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            backgroundColor: Colors.red.shade700, 
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Cancelar', style: TextStyle(fontSize: 18)),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _submitForm,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: const Text('Cadastrar', style: TextStyle(fontSize: 18)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // --- Botão de Ir para Login ---
                  TextButton(
                    onPressed: widget.onNavigateToLogin, // Chama a navegação
                    child: const Text('Já tem uma conta? Faça login'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// -------------------------------------------------------------------
// TELA 2: LOGIN (LoginScreen)
// -------------------------------------------------------------------
class LoginScreen extends StatefulWidget {
  // Recebe as duas funções de navegação
  final VoidCallback onNavigateToRegistration;
  final VoidCallback onLoginSuccess;

  const LoginScreen({
    super.key, 
    required this.onNavigateToRegistration,
    required this.onLoginSuccess,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isPasswordObscured = true;
  String _email = '';
  String _senha = '';

  // Validador de E-mail
  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) { return 'Por favor, digite seu e-mail'; }
    final regExp = RegExp(r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+");
    if (!regExp.hasMatch(value)) { return 'Formato de e-mail inválido'; }
    return null;
  }
  
  // Validador de Senha
  String? _validateSenha(String? value) {
     if (value == null || value.isEmpty) { return 'Por favor, digite uma senha'; }
    return null;
  }
  
  // Lógica de submit do login
  void _submitLogin() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      
      // Simulação de verificação
      if (_email == 'aluno@unex.com' && _senha == '123456') {
        // SUCESSO
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Login efetuado! Bem-vindo!'),
            backgroundColor: Colors.green,
          ),
        );
        // Navega para a tela HOME
        widget.onLoginSuccess();
        
      } else {
        // FALHA
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('E-mail ou senha inválidos.'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Login", style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400), // Container menor
            margin: const EdgeInsets.all(24.0),
            padding: const EdgeInsets.all(24.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10, offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'E-mail'),
                    keyboardType: TextInputType.emailAddress,
                    validator: _validateEmail,
                    onSaved: (value) => _email = value!,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    obscureText: _isPasswordObscured,
                    decoration: InputDecoration(
                      labelText: 'Senha',
                      suffixIcon: IconButton(
                        icon: Icon(_isPasswordObscured ? Icons.visibility_off : Icons.visibility),
                        onPressed: () {
                          setState(() { _isPasswordObscured = !_isPasswordObscured; });
                        },
                      ),
                    ),
                    validator: _validateSenha,
                    onSaved: (value) => _senha = value!,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _submitLogin, // Chama a lógica de login
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('Entrar', style: TextStyle(fontSize: 18)),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: widget.onNavigateToRegistration, // Navega para Cadastro
                    child: const Text('Se não tem cadastro, Faça aqui.'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// -------------------------------------------------------------------
// TELA 3: TELA EM BRANCO (HomeScreen)
// -------------------------------------------------------------------
class HomeScreen extends StatelessWidget {
  // Recebe a função de "logout"
  final VoidCallback onLogout;

  const HomeScreen({super.key, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Página Principal', style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: onLogout, // Chama a função de logout
          ),
        ],
      ),
      body: const Center(
        child: Text(
          'Login Efetuado',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.teal,
          ),
        ),
      ),
    );
  }
}

// -------------------------------------------------------------------
// CLASSE DE MÁSCARA (para o CPF)
// -------------------------------------------------------------------
class CpfInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final newText = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (newText.isEmpty) {
      return newValue.copyWith(text: '');
    }
    final buffer = StringBuffer();
    int offset = 0;
    for (int i = 0; i < newText.length; i++) {
      if (i == 3 || i == 6) {
        buffer.write('.');
      } else if (i == 9) {
        buffer.write('-');
      }
      buffer.write(newText[i]);
    }
    String maskedText = buffer.toString();
    if (maskedText.length > 14) {
      maskedText = maskedText.substring(0, 14);
    }
    offset = maskedText.length;
    return newValue.copyWith(
      text: maskedText,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}
