import 'package:flutter/material.dart';

import 'cadastro_page.dart';
import 'calendario_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _senhaController = TextEditingController();

  bool _ocultarSenha = true;

  @override
  void dispose() {
    _emailController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  void _entrar() {
    FocusScope.of(context).unfocus();

    final formularioValido = _formKey.currentState?.validate() ?? false;

    if (!formularioValido) {
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            CalendarioPage(emailUsuario: _emailController.text.trim()),
      ),
    );
  }

  Future<void> _abrirCadastro() async {
    final emailCadastrado = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (context) => const CadastroPage()),
    );

    if (!mounted || emailCadastrado == null) {
      return;
    }

    _emailController.text = emailCadastrado;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Cadastro realizado! Agora informe sua senha para entrar.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF351080), Color(0xFF7A24FF), Color(0xFFFF4DB8)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 430),
                child: Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x33000000),
                        blurRadius: 30,
                        offset: Offset(0, 16),
                      ),
                    ],
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          width: 76,
                          height: 76,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [Color(0xFF7A3EFF), Color(0xFFFF4DB8)],
                            ),
                          ),
                          child: const Icon(
                            Icons.auto_awesome_rounded,
                            color: Colors.white,
                            size: 38,
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'Dia em Foco',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF26105E),
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Organize seus dias e transforme planos em conquistas.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF756C86),
                            fontSize: 15,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 32),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'E-mail',
                            hintText: 'exemplo@email.com',
                            prefixIcon: Icon(Icons.alternate_email_rounded),
                          ),
                          validator: (valor) {
                            final email = valor?.trim() ?? '';

                            if (email.isEmpty) {
                              return 'Informe seu e-mail.';
                            }

                            if (!email.contains('@') || !email.contains('.')) {
                              return 'Informe um e-mail válido.';
                            }

                            return null;
                          },
                        ),
                        const SizedBox(height: 18),
                        TextFormField(
                          controller: _senhaController,
                          obscureText: _ocultarSenha,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _entrar(),
                          decoration: InputDecoration(
                            labelText: 'Senha',
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                            suffixIcon: IconButton(
                              tooltip: _ocultarSenha
                                  ? 'Mostrar senha'
                                  : 'Ocultar senha',
                              onPressed: () {
                                setState(() {
                                  _ocultarSenha = !_ocultarSenha;
                                });
                              },
                              icon: Icon(
                                _ocultarSenha
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                              ),
                            ),
                          ),
                          validator: (valor) {
                            final senha = valor ?? '';

                            if (senha.isEmpty) {
                              return 'Informe sua senha.';
                            }

                            if (senha.length < 4) {
                              return 'A senha precisa ter pelo menos 4 caracteres.';
                            }

                            return null;
                          },
                        ),
                        const SizedBox(height: 26),
                        SizedBox(
                          height: 56,
                          child: FilledButton.icon(
                            onPressed: _entrar,
                            icon: const Icon(Icons.login_rounded),
                            label: const Text(
                              'Entrar',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF32106F),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'Ainda não possui conta?',
                              style: TextStyle(color: Color(0xFF756C86)),
                            ),
                            TextButton(
                              onPressed: _abrirCadastro,
                              child: const Text(
                                'Cadastre-se',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
