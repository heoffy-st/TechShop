import 'dart:io';
import 'package:firebase_ai/firebase_ai.dart';
import '../config/app_config.dart';
import '../models/product.dart';

class TechAiAnswer {
  final String text;
  final bool isAutomatic;
  final String? errorCode;
  const TechAiAnswer(this.text, {this.isAutomatic = false, this.errorCode});
}

class TechAiService {
  static const systemPrompt =
      '''Ты — TechAI, профессиональный ИИ-консультант магазина электроники TechShop в Казахстане.
Помогай выбирать электронику, сравнивать товары, ориентироваться в каталоге и оформлять заказ.
Отвечай только по теме электроники, покупок и поддержки TechShop. Посторонние задания отклоняй.
Не выдумывай цены, характеристики, наличие, отзывы или статусы. Рекомендуй только товары из переданного каталога.
Перед рекомендацией учитывай бюджет, назначение и требования пользователя. Отвечай на языке пользователя.
Если подходящих товаров нет, честно сообщи об этом и предложи изменить условия поиска.''';

  GenerativeModel _model() => FirebaseAI.googleAI().generativeModel(
        model: AppConfig.techAiModel,
        systemInstruction: Content.system(systemPrompt),
        generationConfig: GenerationConfig(maxOutputTokens: 700),
      );

  Future<TechAiAnswer> ask(String question, List<Product> catalog) async {
    final fallback = _localMatch(question, catalog);
    if (question.trim().isEmpty) return fallback;
    try {
      final products = catalog
          .take(80)
          .map((p) =>
              '${p.id}|${p.title}|${p.category}|${p.price.toStringAsFixed(0)} KZT|rating ${p.rating}')
          .join('\n');
      final prompt = '''Каталог (id|название|категория|цена|рейтинг):
$products

Вопрос пользователя: ${question.trim()}
Указывай productId только если рекомендуешь товар из каталога.''';
      final response = await _model().generateContent([Content.text(prompt)]);
      return TechAiAnswer(response.text?.trim() ?? fallback.text);
    } on FirebaseAIException catch (error) {
      return _errorFallback(error.message, fallback);
    } on SocketException {
      return _errorFallback('internet', fallback);
    } catch (error) {
      return _errorFallback(error.toString(), fallback);
    }
  }

  TechAiAnswer _errorFallback(String? message, TechAiAnswer fallback) {
    final value = (message ?? '').toLowerCase();
    final code = value.contains('403') ||
            value.contains('permission') ||
            value.contains('app check')
        ? '403'
        : value.contains('404') || value.contains('not found')
            ? '404'
            : value.contains('429') || value.contains('quota')
                ? '429'
                : value.contains('503') || value.contains('unavailable')
                    ? '503'
                    : value.contains('internet') || value.contains('network')
                        ? 'network'
                        : 'unknown';
    final note = switch (code) {
      '403' => 'App Check или доступ Gemini не подтверждён.',
      '404' => 'Модель Gemini недоступна в текущем проекте.',
      '429' => 'Бесплатная квота Gemini временно исчерпана.',
      '503' => 'Сервис Gemini временно недоступен.',
      'network' => 'Нет подключения к интернету.',
      _ => 'Gemini временно недоступен.'
    };
    return TechAiAnswer(
        'Автоматический подбор по каталогу. $note\n\n${fallback.text}',
        isAutomatic: true,
        errorCode: code);
  }

  TechAiAnswer _localMatch(String question, List<Product> catalog) {
    final q = question.toLowerCase();
    final budget =
        RegExp(r'(\d[\d\s]{3,})').firstMatch(q)?.group(1)?.replaceAll(' ', '');
    final max = budget == null
        ? double.infinity
        : double.tryParse(budget) ?? double.infinity;
    final matches = catalog
        .where((p) =>
            p.price <= max &&
            (q.isEmpty ||
                q.contains(p.category) ||
                p.title.toLowerCase().split(' ').any(q.contains) ||
                p.description.toLowerCase().split(' ').any(q.contains)))
        .toList()
      ..sort((a, b) => b.rating.compareTo(a.rating));
    final selected = (matches.isEmpty
            ? (catalog.toList()..sort((a, b) => b.rating.compareTo(a.rating)))
            : matches)
        .take(3)
        .toList();
    if (selected.isEmpty)
      return const TechAiAnswer('В каталоге пока нет подходящих товаров.',
          isAutomatic: true);
    return TechAiAnswer(
        'Подходящие товары из текущего каталога:\n${selected.map((p) => '• ${p.title} — ${p.price.toStringAsFixed(0)} ₸, рейтинг ${p.rating.toStringAsFixed(1)}').join('\n')}',
        isAutomatic: true);
  }
}
