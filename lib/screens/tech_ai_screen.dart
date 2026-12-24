import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/catalog_cubit.dart';
import '../l10n/app_localizations.dart';
import '../models/product.dart';
import '../services/tech_ai_service.dart';
import '../widgets/product_tile.dart';

class TechAiScreen extends StatefulWidget {
  const TechAiScreen({super.key});
  @override
  State<TechAiScreen> createState() => _TechAiScreenState();
}

class _TechAiScreenState extends State<TechAiScreen> {
  final input = TextEditingController();
  final scroll = ScrollController();
  final service = TechAiService();
  final messages =
      <({String text, bool user, bool automatic, List<Product> products})>[];
  bool loading = false;

  @override
  void dispose() {
    input.dispose();
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('TechAI',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          Text(l.aiSubtitle,
              style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant)),
        ]),
      ),
      body: Column(children: [
        Expanded(
          child: messages.isEmpty
              ? ListView(padding: const EdgeInsets.all(16), children: [
                  const SizedBox(height: 24),
                  Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                            color: colors.primaryContainer,
                            borderRadius: BorderRadius.circular(12)),
                        child: Icon(Icons.auto_awesome_outlined,
                            color: colors.primary, size: 24),
                      )),
                  const SizedBox(height: 18),
                  Text(l.aiWelcome,
                      style: const TextStyle(
                          fontSize: 24, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Text(l.aiIntro,
                      style: TextStyle(color: colors.onSurfaceVariant)),
                  const SizedBox(height: 24),
                  for (final question in [l.aiPhone, l.aiLaptop, l.aiCompare])
                    Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: OutlinedButton(
                          onPressed: () {
                            input.text = question;
                            _send();
                          },
                          style: OutlinedButton.styleFrom(
                              alignment: Alignment.centerLeft,
                              padding: const EdgeInsets.all(14)),
                          child: Row(children: [
                            Expanded(child: Text(question)),
                            const Icon(Icons.arrow_outward, size: 18)
                          ]),
                        )),
                ])
              : ListView.builder(
                  controller: scroll,
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Column(
                          crossAxisAlignment: message.user
                              ? CrossAxisAlignment.end
                              : CrossAxisAlignment.start,
                          children: [
                            Container(
                              constraints: BoxConstraints(
                                  maxWidth:
                                      MediaQuery.sizeOf(context).width * .9),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: message.user
                                    ? colors.primary
                                    : colors.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: SelectableText(message.text,
                                  style: TextStyle(
                                      color: message.user
                                          ? colors.onPrimary
                                          : colors.onSurface,
                                      height: 1.5)),
                            ),
                            if (message.automatic)
                              Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(l.aiAutomatic,
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: colors.onSurfaceVariant))),
                            for (final product in message.products)
                              Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Material(
                                    color: colors.surface,
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        side: BorderSide(
                                            color: colors.outlineVariant)),
                                    child: ListTile(
                                      contentPadding: const EdgeInsets.all(10),
                                      leading: SizedBox(
                                          width: 56,
                                          height: 64,
                                          child: ProductImage(product)),
                                      title: Text(product.title,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600)),
                                      subtitle: Text(price(product.price),
                                          style: TextStyle(
                                              color: colors.primary,
                                              fontWeight: FontWeight.w800)),
                                      trailing: const Icon(Icons.chevron_right),
                                      onTap: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (_) => ProductDetails(
                                                  product,
                                                  heroTag:
                                                      'ai-${product.id}'))),
                                    ),
                                  )),
                          ]),
                    );
                  },
                ),
        ),
        if (loading) const LinearProgressIndicator(minHeight: 2),
        SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Expanded(
                    child: TextField(
                        controller: input,
                        minLines: 1,
                        maxLines: 4,
                        decoration: InputDecoration(hintText: l.aiHint))),
                const SizedBox(width: 8),
                IconButton.filled(
                    tooltip: l.sendMessage,
                    onPressed: loading ? null : _send,
                    icon: const Icon(Icons.arrow_upward)),
              ]),
            )),
      ]),
    );
  }

  Future<void> _send() async {
    final question = input.text.trim();
    if (question.isEmpty || loading) return;
    final catalog =
        List<Product>.of(context.read<CatalogCubit>().state.products);
    setState(() {
      messages.add((
        text: question,
        user: true,
        automatic: false,
        products: <Product>[]
      ));
      input.clear();
      loading = true;
    });
    try {
      final answer = await service.ask(question, catalog);
      if (!mounted) return;
      final recommendations = catalog
          .where(
              (p) => answer.text.toLowerCase().contains(p.title.toLowerCase()))
          .take(3)
          .toList();
      setState(() => messages.add((
            text: answer.text,
            user: false,
            automatic: answer.isAutomatic,
            products: recommendations
          )));
    } catch (_) {
      if (mounted) {
        setState(() => messages.add((
              text: AppLocalizations.of(context)!.error,
              user: false,
              automatic: true,
              products: <Product>[]
            )));
      }
    } finally {
      if (mounted) setState(() => loading = false);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && scroll.hasClients)
          scroll.animateTo(scroll.position.maxScrollExtent,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut);
      });
    }
  }
}
