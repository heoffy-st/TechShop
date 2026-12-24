import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/catalog_cubit.dart';
import '../services/tech_ai_service.dart';

class TechAiScreen extends StatefulWidget { const TechAiScreen({super.key}); @override State<TechAiScreen> createState() => _TechAiScreenState(); }
class _TechAiScreenState extends State<TechAiScreen> {
  final input = TextEditingController(); final messages = <Map<String, String>>[]; bool loading = false;
  @override void dispose() { input.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('TechAI')), body: Column(children: [Expanded(child: messages.isEmpty ? const Center(child: Text('Спросите о смартфонах, ноутбуках или другой электронике')) : ListView.builder(padding: const EdgeInsets.all(16), itemCount: messages.length, itemBuilder: (_, i) { final m = messages[i]; return Align(alignment: m['role'] == 'user' ? Alignment.centerRight : Alignment.centerLeft, child: Card(color: m['role'] == 'user' ? Theme.of(context).colorScheme.primaryContainer : null, child: Padding(padding: const EdgeInsets.all(12), child: Text(m['text']!)))); })), if (loading) const LinearProgressIndicator(), SafeArea(child: Padding(padding: const EdgeInsets.all(12), child: Row(children: [Expanded(child: TextField(controller: input, minLines: 1, maxLines: 4, decoration: const InputDecoration(hintText: 'Ваш вопрос'))), IconButton.filled(onPressed: loading ? null : _send, icon: const Icon(Icons.send))])))]));
  Future<void> _send() async { final text = input.text.trim(); if (text.isEmpty) return; setState(() { messages.add({'role': 'user', 'text': text}); input.clear(); loading = true; }); try { final answer = await TechAiService().ask(text, context.read<CatalogCubit>().state.products); if (mounted) setState(() { messages.add({'role': 'assistant', 'text': answer}); loading = false; }); } catch (_) { if (mounted) setState(() { messages.add({'role': 'assistant', 'text': 'TechAI временно недоступен. Проверьте подключение и настройки App Check.'}); loading = false; }); } }
}
