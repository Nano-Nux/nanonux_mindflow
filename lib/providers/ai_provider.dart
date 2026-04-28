import '../models/ai_model.dart';
import '../models/model_response.dart';
import '../models/message.dart';

abstract class AIProvider {
  String get id;
  String get name;

  Future<List<AiModel>> fetchModels(String apiKey, {String? baseUrl});
  
  Future<ModelResponse> sendMessage(
    List<Message> messages,
    AiModel model,
    String apiKey, {
    String? baseUrl,
  });
}
