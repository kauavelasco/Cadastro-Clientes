import 'package:flutter/material.dart';
import '../services/two_factor_service.dart';
import 'home_screen.dart';

class Verify2FAScreen extends StatefulWidget {
  final String userEmail;
  const Verify2FAScreen({required this.userEmail, Key? key}) : super(key: key);

  @override
  _Verify2FAScreenState createState() => _Verify2FAScreenState();
}

class _Verify2FAScreenState extends State<Verify2FAScreen> {
  final _codeController = TextEditingController();
  final TwoFactorService _twoFA = TwoFactorService();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _sendCode();
  }

  void _sendCode() async {
    setState(() => _loading = true);
    try {
      _twoFA.generateCode();
      await _twoFA.sendCodeByEmail(widget.userEmail);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Código enviado para ${widget.userEmail}')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao enviar código: $e')),
      );
    }
    setState(() => _loading = false);
  }

  void _verify() {
    final input = _codeController.text.trim();
    if (input.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Digite o código')));
      return;
    }

    if (_twoFA.verifyCode(input)) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => HomeScreen()),
      );
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Código inválido')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verificação 2FA')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text('Um código foi enviado para seu email.'),
            const SizedBox(height: 10),
            TextField(
              controller: _codeController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Código',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            _loading
                ? const CircularProgressIndicator()
                : ElevatedButton(
              onPressed: _verify,
              child: const Text('Verificar'),
            ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: _sendCode,
              child: const Text('Reenviar código'),
            ),
          ],
        ),
      ),
    );
  }
}