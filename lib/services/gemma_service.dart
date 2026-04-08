import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_gemma/flutter_gemma.dart';

class GemmaService {
  static final GemmaService _instance = GemmaService._internal();
  factory GemmaService() => _instance;
  GemmaService._internal();

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;
  
  Completer<void>? _initCompleter;

  /// Initialize the Gemma local engine
  Future<void> init() async {
    if (_isInitialized) return;
    
    // Check if another initialization is already in progress
    final currentCompleter = _initCompleter;
    if (currentCompleter != null) return currentCompleter.future;
    
    final newCompleter = Completer<void>();
    _initCompleter = newCompleter;
    
    try {
      // 0.12.x requires explicit installation before getting the active model
      // We assume the model is placed in assets/model.bin as defined in pubspec.yaml
      await FlutterGemma.installModel(modelType: ModelType.gemmaIt)
          .fromAsset('assets/model.bin')
          .install();

      // Ensure FlutterGemma is ready and get instance
      final model = await FlutterGemma.getActiveModel();
      if (model == null) {
        throw Exception("Model instance is null. Please ensure assets/model.bin exists and is valid.");
      }
      
      _isInitialized = true;
      newCompleter.complete();
    } catch (e) {
      String errorMessage = e.toString();
      if (errorMessage.contains('Asset not found')) {
        debugPrint('CRITICAL: Gemma model file (assets/model.bin) is missing from assets.');
      }
      newCompleter.completeError(e);
      _isInitialized = false;
      _initCompleter = null;
    }
    return newCompleter.future;
  }

  /// Get a single response (non-streaming)
  Future<String> getResponse(String prompt) async {
    try {
      await init();
      final model = await FlutterGemma.getActiveModel();
      if (model == null) return "Error: AI Model instance is null. Check model file.";
      
      final chat = await model.createChat();
      await chat.addQueryChunk(Message.text(text: prompt, isUser: true));
      
      final response = await chat.generateChatResponse();
      
      if (response is TextResponse) {
        return response.token;
      } else if (response is ThinkingResponse) {
        return response.content;
      }
      return 'Error: Received unexpected response type from model.';
    } catch (e) {
      if (e.toString().contains("Null check operator")) {
        return "Error: AI engine failed to load. Please ensure the gemma model file is correctly placed in internal storage.";
      }
      return 'Error: $e';
    }
  }

  /// Send a message and get a stream of responses
  Stream<String> getResponseStream(String prompt) async* {
    try {
      await init();
      final model = await FlutterGemma.getActiveModel();
      if (model == null) {
        yield "Error: AI Model missing. Please sideload the .litertlm file.";
        return;
      }
      
      final chat = await model.createChat();
      await chat.addQueryChunk(Message.text(text: prompt, isUser: true));
      
      final response = await chat.generateChatResponse();
      if (response is TextResponse) {
        yield response.token;
      } else if (response is ThinkingResponse) {
        yield response.content;
      } else {
        yield "Error: No response generated.";
      }
    } catch (e) {
      if (e.toString().contains("Null check operator")) {
        yield "Error: AI engine is null. Ensure the model file is placed at /app_flutter/model.bin";
      } else {
        yield 'Error: $e';
      }
    }
  }
}
