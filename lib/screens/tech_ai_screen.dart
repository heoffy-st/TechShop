import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/catalog_cubit.dart';
import '../services/tech_ai_service.dart';

class TechAiScreen extends StatefulWidget {
  const TechAiScreen({super.key});

  @override
  State<TechAiScreen> createState() => _TechAiScreenState();
}

class _TechAiScreenState extends State<TechAiScreen> {
  final input = TextEditingController();
  final messages = <({String text, bool user, bool automatic})>[];
  bool loading = false;

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('TechAI'),
            Text('Консультант TechShop', style: TextStyle(fontSize: 12)),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: messages.isEmpty
                ? _welcome()
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final message = messages[index];
                      return Align(
                        alignment: message.user
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 360),
                          child: Card(
                            color: message.user
                                ? Theme.of(context)
                                    .colorScheme
                                    .primaryContainer
                                : null,
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(message.text),
                                  if (message.automatic)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 8),
                                      child: Text(
                                        'Автоматический подбор, не ответ ИИ',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          if (loading) const LinearProgressIndicator(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: input,
                      minLines: 1,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        hintText: 'Например: ноутбук до 400 000 ₸',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: loading ? null : _send,
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _welcome() {
    const questions = [
      'Смартфон до 200 000 ₸',
      'Ноутбук для работы',
      'Сравни подходящие товары',
    ];
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Icon(Icons.auto_awesome, size: 42),
        const SizedBox(height: 12),
        const Text(
          'Подберём технику под ваши задачи и бюджет.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 20),
        for (final question in questions)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: OutlinedButton(
              onPressed: () {
                input.text = question;
                _send();
              },
              child: Text(question),
            ),
          ),
      ],
    );
  }

  Future<void> _send() async {
    final text = input.text.trim();
    if (text.isEmpty) return;
    setState(() {
      messages.add((text: text, user: true, automatic: false));
      input.clear();
      loading = true;
    });
    final answer = await TechAiService().ask(
      text,
      context.read<CatalogCubit>().state.products,
    );
    if (!mounted) return;
    setState(() {
      messages.add((
        text: answer.text,
        user: false,
        automatic: answer.isAutomatic,
      ));
      loading = false;
    });
  }
}
