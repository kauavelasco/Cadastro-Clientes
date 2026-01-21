import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class TwoFactorService {
  final String _apiKey = dotenv.env['SENDGRID_API_KEY']!;
  final String _senderEmail = dotenv.env['SENDER_EMAIL']!;

  String? _currentCode;

  String generateCode() {
    final rand = Random();
    final numbers = <int>{};

    while (numbers.length < 5) {
      numbers.add(rand.nextInt(10));
    }

    _currentCode = numbers.join();
    print("Código 2FA gerado: $_currentCode");
    return _currentCode!;
  }

  bool verifyCode(String input) {
    if (_currentCode == null) return false;
    if (input.isEmpty) return false;
    return input == _currentCode;
  }

  Future<void> sendCodeByEmail(String email) async {
    if (_currentCode == null) throw Exception('Código não gerado');

    final url = Uri.parse('https://api.sendgrid.com/v3/mail/send');

    final body = {
      "personalizations": [
        {
          "to": [
            {"email": email}
          ],
          "subject": "Seu código de verificação 2FA"
        }
      ],
      "from": {"email": _senderEmail},
      "reply_to": {"email": _senderEmail},
      "content": [
        {
          "type": "text/plain",
          "value": "Seu código 2FA é: $_currentCode\nNão compartilhe este código com ninguém."
        }
      ]
    };

    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $_apiKey',
        'Content-Type': 'application/json'
      },
      body: jsonEncode(body),
    );

    if (response.statusCode != 202) {
      throw Exception('Erro ao enviar email: ${response.body}');
    }
  }
}