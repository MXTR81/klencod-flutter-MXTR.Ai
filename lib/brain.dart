
import 'api_service.dart';
import 'memory.dart';
import 'settings.dart';

class NXTRBrain {
  final NXTRMemory memory = NXTRMemory();

  late final NXTRApiService api = NXTRApiService(
    apiUrl: NXTRSettings.apiUrl,
    apiKey: '',
    model: NXTRSettings.model,
  );

  Future<String> respond(String message) async {
    final messages = await memory.load();

    messages.add({
      'role': 'user',
      'content': message,
    });

    final reply = await api.sendMessage(messages);

    messages.add({
      'role': 'assistant',
      'content': reply,
    });

    await memory.save(messages);

    return reply;
  }
}
