import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/firebase_service.dart';
import '../widgets/product_tile.dart';

class AdminScreen extends StatefulWidget { const AdminScreen({super.key}); @override State<AdminScreen> createState() => _AdminScreenState(); }
class _AdminScreenState extends State<AdminScreen> {
  final service = FirebaseService(); late Future<List<Product>> future;
  @override void initState() { super.initState(); future = service.loadManagedProducts(); }
  void refresh() => setState(() => future = service.loadManagedProducts());
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Администрирование'), actions: [IconButton(onPressed: refresh, icon: const Icon(Icons.refresh))]),
    floatingActionButton: FloatingActionButton.extended(onPressed: () => _edit(), icon: const Icon(Icons.add), label: const Text('Товар')),
    body: FutureBuilder<List<Product>>(future: future, builder: (context, snap) {
      if (!snap.hasData) return const Center(child: CircularProgressIndicator());
      final items = snap.data!;
      if (items.isEmpty) return const Center(child: Text('В Firestore пока нет товаров'));
      return ListView.separated(padding: const EdgeInsets.all(16), itemCount: items.length, separatorBuilder: (_, __) => const SizedBox(height: 8), itemBuilder: (_, i) {
        final p = items[i]; return Card(child: ListTile(leading: SizedBox(width: 52, height: 52, child: ProductImage(p)), title: Text(p.title), subtitle: Text('${price(p.price)} • ${p.category} • Остаток: ${p.stock < 0 ? 'не указан' : p.stock}'), trailing: PopupMenuButton<String>(onSelected: (v) async { if (v == 'edit') await _edit(p); if (v == 'delete') { await service.deleteManagedProduct(p.id); refresh(); } }, itemBuilder: (_) => const [PopupMenuItem(value: 'edit', child: Text('Изменить')), PopupMenuItem(value: 'delete', child: Text('Удалить'))])));
      });
    }),
  );
  Future<void> _edit([Product? product]) async {
    final title = TextEditingController(text: product?.title), priceCtl = TextEditingController(text: product?.price.toStringAsFixed(0)), stock = TextEditingController(text: product?.stock.toString() ?? '0'), category = TextEditingController(text: product?.category ?? 'smartphones'), image = TextEditingController(text: product?.thumbnail), description = TextEditingController(text: product?.description);
    final ok = await showDialog<bool>(context: context, builder: (context) => AlertDialog(title: Text(product == null ? 'Новый товар' : 'Изменить товар'), content: SingleChildScrollView(child: Column(children: [TextField(controller: title, decoration: const InputDecoration(labelText: 'Название')), TextField(controller: priceCtl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Цена, ₸')), TextField(controller: stock, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Остаток')), TextField(controller: category, decoration: const InputDecoration(labelText: 'Категория')), TextField(controller: image, decoration: const InputDecoration(labelText: 'URL изображения')), TextField(controller: description, maxLines: 3, decoration: const InputDecoration(labelText: 'Описание'))])), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Отмена')), FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Сохранить'))]));
    if (ok == true && title.text.trim().isNotEmpty) { await service.saveManagedProduct(Product(id: product?.id ?? DateTime.now().millisecondsSinceEpoch, title: title.text.trim(), description: description.text.trim(), category: category.text.trim(), thumbnail: image.text.trim(), price: double.tryParse(priceCtl.text) ?? 0, rating: product?.rating ?? 0, stock: int.tryParse(stock.text) ?? 0)); refresh(); }
    for (final c in [title, priceCtl, stock, category, image, description]) { c.dispose(); }
  }
}
