import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../secrets.dart';

//Error con un mensaje en español listo para mostrar al usuario
class ChatbotException implements Exception {
  final String message;
  ChatbotException(this.message);
  @override
  String toString() => message;
}

//Extra +6: asistente de compras con IA (Groq, API compatible con OpenAI).
//Le "inyectamos" el catálogo de Spring Boot como contexto para que
//responda preguntas en lenguaje natural sobre la tienda.
class AssistantService {
  static const String _url = 'https://api.groq.com/openai/v1/chat/completions';
  static const Duration _timeout = Duration(seconds: 30);

  //Si el modelo configurado ya no existe, probamos con estos
  static const List<String> _fallbackModels = [
    'llama-3.1-8b-instant',
    'openai/gpt-oss-20b',
  ];

  //Convierte la lista de productos en texto que la IA pueda leer
  static String _catalogContext(List<dynamic> products) {
    final lines = products.map((p) {
      final name = p['name'] ?? '';
      final category = p['category']?['category'] ?? 'Sin categoría';
      final price = (p['price'] ?? 0) as num;
      final stock = p['stock'] ?? 0;
      return '- $name | categoría: $category | precio: \$${price.toStringAsFixed(2)} MXN | stock: $stock';
    }).join('\n');
    return lines.isEmpty ? '(El catálogo está vacío)' : lines;
  }

  //history: [{'role': 'user'|'model', 'text': '...'}]
  static Future<String> ask(List<Map<String, String>> history, List<dynamic> products) async {
    if (groqApiKey.trim().isEmpty || groqApiKey.startsWith('PEGAR')) {
      throw ChatbotException('Falta la llave de la IA en lib/secrets.dart.');
    }

    final systemPrompt = '''
Eres el asistente gamer de G-Store, una tienda de videojuegos, consolas, accesorios y coleccionables.
Responde siempre en español, de forma breve, amable y con un toque gamer.
Usa ÚNICAMENTE el siguiente catálogo para responder. Los precios están en pesos mexicanos (MXN).
Si te preguntan por algo que no está en el catálogo, dilo con honestidad.
Cuando recomiendes productos, menciona nombre y precio.

CATÁLOGO:
${_catalogContext(products)}
''';

    //Formato OpenAI: system + historial (user / assistant)
    final messages = [
      {'role': 'system', 'content': systemPrompt},
      ...history
          .skip(history.length > 10 ? history.length - 10 : 0) //últimos 10 mensajes
          .map((m) => {
                'role': m['role'] == 'model' ? 'assistant' : 'user',
                'content': m['text'],
              }),
    ];

    final models = [groqModel, ..._fallbackModels.where((m) => m != groqModel)];
    int? lastStatus;

    for (final model in models) {
      http.Response res;
      try {
        res = await http
            .post(
              Uri.parse(_url),
              headers: {
                'Content-Type': 'application/json',
                'Authorization': 'Bearer ${groqApiKey.trim()}',
              },
              body: jsonEncode({
                'model': model,
                'messages': messages,
                'temperature': 0.3,
              }),
            )
            .timeout(_timeout);
      } on TimeoutException {
        throw ChatbotException('El asistente tardó demasiado en responder.');
      } catch (e) {
        throw ChatbotException('Sin conexión a internet.');
      }

      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes));
        final text = (data['choices']?[0]?['message']?['content'] ?? '').toString().trim();
        return text.isEmpty
            ? 'No tengo una respuesta para eso. ¿Puedes reformular la pregunta?'
            : text;
      }

      lastStatus = res.statusCode;
      debugPrint('Chatbot: $model -> ${res.statusCode} ${utf8.decode(res.bodyBytes)}');
      if (res.statusCode == 401 || res.statusCode == 403) {
        throw ChatbotException('La llave de la IA no es válida (código ${res.statusCode}).');
      }
      if (res.statusCode == 429) {
        throw ChatbotException('Se alcanzó el límite gratuito de la IA. Espera un minuto.');
      }
      //400/404: el modelo no existe o cambió → probamos el siguiente
    }

    throw ChatbotException('El asistente no está disponible (código $lastStatus).');
  }
}
