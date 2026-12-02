import 'package:flutter/material.dart';
import '../theme/gstore_theme.dart';
import '../services/assistant_service.dart';

//Extra +6: pantalla del chatbot asistente de compras
class ChatScreen extends StatefulWidget {
  //Catálogo actual (viene de Spring Boot) para darle contexto a la IA
  final List<dynamic> products;

  const ChatScreen({super.key, required this.products});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  //Historial: {'role': 'user' | 'model', 'text': '...'}
  final List<Map<String, String>> _messages = [];
  bool _isThinking = false;

  //Preguntas de ejemplo para tocar rápido
  static const List<String> _suggestions = [
    '¿Cuál es el producto más barato?',
    'Recomiéndame 3 cosas que cuesten menos de \$500',
    '¿Qué productos tienen poco stock?',
  ];

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _inputCtrl.text).trim();
    if (text.isEmpty || _isThinking) return;

    setState(() {
      _messages.add({'role': 'user', 'text': text});
      _isThinking = true;
    });
    _inputCtrl.clear();
    _scrollToBottom();

    try {
      final answer = await AssistantService.ask(_messages, widget.products);
      if (!mounted) return;
      setState(() => _messages.add({'role': 'model', 'text': answer}));
    } catch (e) {
      debugPrint('Chatbot: $e');
      if (!mounted) return;
      //Quitamos la pregunta fallida del historial para no confundir a la IA
      setState(() {
        _messages.removeLast();
        _inputCtrl.text = text;
      });
      //Mostramos el motivo en español (ej. llave inválida, sin internet)
      final reason = e is ChatbotException ? e.message : 'El asistente no está disponible.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(reason),
        backgroundColor: Colors.redAccent,
      ));
    } finally {
      if (mounted) setState(() => _isThinking = false);
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  //La IA marca negritas con **texto**: las convertimos en negritas reales
  TextSpan _formatText(String text) {
    final spans = <TextSpan>[];
    final parts = text.split('**');
    for (var i = 0; i < parts.length; i++) {
      //Los pedazos en posición impar estaban entre ** **
      spans.add(TextSpan(
        text: parts[i].replaceAll('*', '•'),
        style: i.isOdd ? const TextStyle(fontWeight: FontWeight.bold) : null,
      ));
    }
    return TextSpan(children: spans);
  }

  Widget _bubble(Map<String, String> msg) {
    final isUser = msg['role'] == 'user';
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
        decoration: BoxDecoration(
          color: isUser ? GStoreColors.purple : GStoreColors.surface,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isUser ? 16 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 16),
          ),
        ),
        child: Text.rich(
          _formatText(msg['text'] ?? ''),
          style: const TextStyle(color: Colors.white, fontSize: 15),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.smart_toy),
            SizedBox(width: 8),
            Text('Asistente G-Store'),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: _messages.isEmpty
                  //Pantalla inicial con sugerencias
                  ? ListView(
                      padding: const EdgeInsets.all(24),
                      children: [
                        const SizedBox(height: 24),
                        const Icon(Icons.sports_esports, size: 64, color: GStoreColors.neon),
                        const SizedBox(height: 12),
                        Text(
                          '¡Hola, gamer! Soy el asistente de G-Store. Pregúntame lo que quieras sobre los ${widget.products.length} productos de la tienda.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 20),
                        for (final s in _suggestions)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: ActionChip(
                              avatar: const Icon(Icons.lightbulb_outline, size: 18),
                              label: Text(s),
                              onPressed: () => _send(s),
                            ),
                          ),
                      ],
                    )
                  : ListView.builder(
                      controller: _scrollCtrl,
                      padding: const EdgeInsets.all(12),
                      itemCount: _messages.length + (_isThinking ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == _messages.length) {
                          //Indicador "escribiendo..."
                          return const Align(
                            alignment: Alignment.centerLeft,
                            child: Padding(
                              padding: EdgeInsets.all(8),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(strokeWidth: 2)),
                                  SizedBox(width: 8),
                                  Text('Pensando...'),
                                ],
                              ),
                            ),
                          );
                        }
                        return _bubble(_messages[index]);
                      },
                    ),
            ),
            //Caja de texto para escribir
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _inputCtrl,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: 'Escribe tu pregunta...',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    style: IconButton.styleFrom(backgroundColor: GStoreColors.purple),
                    onPressed: _isThinking ? null : () => _send(),
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }
}
