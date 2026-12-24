import 'package:firebase_ai/firebase_ai.dart';
import '../models/product.dart';

class TechAiService {
  static const systemPrompt = '''Ты — TechAI, профессиональный ИИ-консультант магазина электроники TechShop в Казахстане.
Помогай выбирать электронику, сравнивать товары, ориентироваться в каталоге и оформлять заказ.
Отвечай только по теме электроники, покупок и поддержки TechShop. Посторонние задания отклоняй.
Не выдумывай цены, характеристики, наличие, отзывы или статусы. Рекомендуй только товары из переданного каталога.
Перед рекомендацией учитывай бюджет, назначение и требования пользователя. Отвечай на языке пользователя.
Если подходящих товаров нет, честно сообщи об этом и предложи изменить условия поиска.''';
  GenerativeModel _model() => FirebaseAI.googleAI().generativeModel(model: 'gemini-2.0-flash', systemInstruction: Content.system(systemPrompt), generationConfig: GenerationConfig(temperature: 0.25, maxOutputTokens: 700));
  Future<String> ask(String question, List<Product> catalog) async {
    if (question.trim().isEmpty) return 'Напишите вопрос о технике или выборе товара.';
    final products = catalog.take(80).map((p) => '${p.id}|${p.title}|${p.category}|${p.price.toStringAsFixed(0)} KZT|rating ${p.rating}').join('\n');
    final prompt = '''Каталог (id|название|категория|цена|рейтинг):
$products

Вопрос пользователя: ${question.trim()}
Указывай productId только если рекомендуешь товар из каталога.''';
    final response = await _model().generateContent([Content.text(prompt)]);
    return response.text?.trim() ?? 'Не удалось получить ответ. Попробуйте ещё раз.';
  }
}
