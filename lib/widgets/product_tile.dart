import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/product.dart';
import '../cubit/shop_cubit.dart';
import '../l10n/strings.dart';
import '../models/review.dart';

String price(double value) {
  final digits = value.toStringAsFixed(0);
  final grouped = digits.replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
    (match) => '${match[1]}\u00a0',
  );
  return '$grouped ₸';
}

class ProductImage extends StatelessWidget {
  final Product product;
  const ProductImage(this.product, {super.key});
  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(18)),
        padding: const EdgeInsets.all(10),
        child: product.thumbnail.isEmpty
            ? const Center(child: Icon(Icons.devices_other_rounded, size: 58))
            : Image.network(product.thumbnail,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Center(
                    child: Icon(Icons.devices_other_rounded, size: 58)),
                loadingBuilder: (context, child, event) => event == null
                    ? child
                    : const Center(
                        child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2)))),
      );
}

class ProductGallery extends StatefulWidget {
  final Product product;
  const ProductGallery(this.product, {super.key});
  @override
  State<ProductGallery> createState() => _ProductGalleryState();
}

class _ProductGalleryState extends State<ProductGallery> {
  int index = 0;
  @override
  Widget build(BuildContext context) {
    final images = <String>{
      widget.product.thumbnail,
      ...widget.product.images,
    }.where((image) => image.isNotEmpty).toList();

    if (images.length <= 1) return ProductImage(widget.product);

    return Column(
      children: [
        Expanded(
          child: PageView.builder(
            itemCount: images.length,
            onPageChanged: (value) => setState(() => index = value),
            itemBuilder: (context, imageIndex) => Hero(
              tag: '${widget.product.id}_gallery_$imageIndex',
              child: GestureDetector(
                onTap: () => showDialog<void>(
                  context: context,
                  builder: (dialogContext) => Dialog.fullscreen(
                    child: Stack(children: [
                      Positioned.fill(
                          child: InteractiveViewer(
                        minScale: .8,
                        maxScale: 5,
                        child: Image.network(images[imageIndex],
                            fit: BoxFit.contain),
                      )),
                      SafeArea(
                          child: IconButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        icon: const Icon(Icons.close),
                      )),
                    ]),
                  ),
                ),
                child: Image.network(
                  images[imageIndex],
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.devices_other_rounded, size: 72),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < images.length; i++)
              Container(
                width: i == index ? 18 : 6,
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: i == index
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

void addToCart(BuildContext context, Product product) {
  final shop = context.read<ShopCubit>();
  shop.add(product);
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(SnackBar(
      content: Text(tr('added', shop.state.language)),
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 1)));
}

class ProductTile extends StatelessWidget {
  final Product product;
  final String heroPrefix;
  const ProductTile(this.product, {required this.heroPrefix, super.key});
  @override
  Widget build(BuildContext context) {
    final state = context.watch<ShopCubit>().state;
    final scheme = Theme.of(context).colorScheme;
    final heroTag = '${heroPrefix}_${product.id}';
    return Material(
      color: scheme.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: .5)),
      ),
      child: InkWell(
          onTap: () {
            context.read<ShopCubit>().recordView(product);
            Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => ProductDetails(product, heroTag: heroTag)));
          },
          child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                        child: Stack(children: [
                      Positioned.fill(
                          child:
                              Hero(tag: heroTag, child: ProductImage(product))),
                      Positioned(
                          top: 4,
                          right: 4,
                          child: Material(
                              color: scheme.surface,
                              shape: const CircleBorder(),
                              child: IconButton(
                                  icon: Icon(
                                      state.isFavorite(product.id)
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      color: state.isFavorite(product.id)
                                          ? Colors.redAccent
                                          : null),
                                  onPressed: () => context
                                      .read<ShopCubit>()
                                      .toggleFavorite(product)))),
                    ])),
                    const SizedBox(height: 8),
                    Text(price(product.price),
                        style: TextStyle(
                            color: scheme.primary,
                            fontSize: 17,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 3),
                    Text(product.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Row(children: [
                      const Icon(Icons.star_rounded,
                          color: Colors.amber, size: 16),
                      Text(product.rating.toStringAsFixed(1),
                          style: const TextStyle(fontSize: 12))
                    ]),
                    Row(children: [
                      IconButton(
                          onPressed: () => context
                              .read<ShopCubit>()
                              .toggleComparison(product),
                          icon: Icon(Icons.compare_arrows,
                              color: state.comparison
                                      .any((p) => p.id == product.id)
                                  ? scheme.primary
                                  : scheme.onSurfaceVariant)),
                      const Spacer(),
                      IconButton.filled(
                          onPressed: () => addToCart(context, product),
                          icon: const Icon(Icons.add_shopping_cart, size: 19),
                          tooltip: tr('add', state.language)),
                    ]),
                  ]))),
    );
  }
}

class ProductDetails extends StatelessWidget {
  final Product product;
  final String heroTag;
  const ProductDetails(this.product, {required this.heroTag, super.key});
  @override
  Widget build(BuildContext context) {
    final state = context.watch<ShopCubit>().state;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('TechShop'), actions: [
        IconButton(
            tooltip: 'Сравнить',
            onPressed: () =>
                context.read<ShopCubit>().toggleComparison(product),
            icon: Icon(state.comparison.any((p) => p.id == product.id)
                ? Icons.compare_arrows
                : Icons.compare_arrows_outlined)),
        IconButton(
            onPressed: () => context.read<ShopCubit>().toggleFavorite(product),
            icon: Icon(
                state.isFavorite(product.id)
                    ? Icons.favorite
                    : Icons.favorite_border,
                color: state.isFavorite(product.id) ? Colors.redAccent : null)),
      ]),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        SizedBox(height: 320, child: ProductGallery(product)),
        const SizedBox(height: 24),
        Text(tr(product.category, state.language),
            style:
                TextStyle(color: scheme.primary, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Text(product.title,
            style: Theme.of(context)
                .textTheme
                .headlineMedium
                ?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        Row(children: [
          const Icon(Icons.star_rounded, color: Colors.amber),
          Text(product.rating.toStringAsFixed(1)),
          const SizedBox(width: 12),
          const Icon(Icons.check_circle_outline, size: 18, color: Colors.green),
          const SizedBox(width: 4),
          Text(product.stock == 0
              ? (state.language == 'kk'
                  ? 'Қоймада жоқ'
                  : state.language == 'en'
                      ? 'Out of stock'
                      : 'Нет в наличии')
              : product.stock < 0
                  ? (state.language == 'kk'
                      ? 'Қолжетімділігін нақтылаңыз'
                      : state.language == 'en'
                          ? 'Check availability'
                          : 'Уточните наличие')
                  : (state.language == 'kk'
                      ? 'Қоймада бар'
                      : state.language == 'en'
                          ? 'In stock'
                          : 'В наличии'))
        ]),
        const SizedBox(height: 20),
        Text('Характеристики',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Card(
            elevation: 0,
            child: Column(children: [
              _specRow(
                  context, 'Категория', tr(product.category, state.language)),
              _specRow(context, 'Рейтинг', product.rating.toStringAsFixed(1)),
              _specRow(context, 'Цена', price(product.price)),
            ])),
        const SizedBox(height: 20),
        Text(tr('description', state.language),
            style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(product.description, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 28),
        _Reviews(productId: product.id),
      ]),
      bottomNavigationBar: SafeArea(
          child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                Expanded(
                    child: Text(price(product.price),
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800))),
                FilledButton.icon(
                    onPressed: () => addToCart(context, product),
                    icon: const Icon(Icons.shopping_bag_outlined),
                    label: Text(tr('add', state.language))),
              ]))),
    );
  }

  Widget _specRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _Reviews extends StatefulWidget {
  final int productId;
  const _Reviews({required this.productId});
  @override
  State<_Reviews> createState() => _ReviewsState();
}

class _ReviewsState extends State<_Reviews> {
  late Future<List<ProductReview>> future;
  int rating = 5;
  final text = TextEditingController();
  @override
  void initState() {
    super.initState();
    final remote = context.read<ShopCubit>().remote;
    future = remote?.loadReviews(widget.productId) ?? Future.value(const []);
  }

  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Отзывы',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        FutureBuilder<List<ProductReview>>(
            future: future,
            builder: (context, snapshot) {
              final reviews = snapshot.data ?? const <ProductReview>[];
              if (reviews.isEmpty) return const Text('Пока нет отзывов');
              return Column(
                  children: reviews
                      .map((review) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const CircleAvatar(
                              child: Icon(Icons.person_outline)),
                          title: Text(
                              '${review.author}  ${'★' * review.rating}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text(review.text)))
                      .toList());
            }),
        const SizedBox(height: 8),
        ExpansionTile(title: const Text('Оставить отзыв'), children: [
          Padding(
              padding: const EdgeInsets.all(12),
              child: Column(children: [
                Row(children: [
                  const Text('Оценка: '),
                  for (var i = 1; i <= 5; i++)
                    IconButton(
                        onPressed: () => setState(() => rating = i),
                        icon: Icon(i <= rating ? Icons.star : Icons.star_border,
                            color: Colors.amber))
                ]),
                TextField(
                    controller: text,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Ваш отзыв')),
                const SizedBox(height: 10),
                Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton(
                        onPressed: () async {
                          try {
                            await context.read<ShopCubit>().remote?.addReview(
                                productId: widget.productId,
                                rating: rating,
                                text: text.text);
                            if (mounted) {
                              setState(() {
                                future = context
                                        .read<ShopCubit>()
                                        .remote
                                        ?.loadReviews(widget.productId) ??
                                    Future.value(const []);
                                text.clear();
                              });
                            }
                          } catch (e) {
                            if (mounted)
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(SnackBar(content: Text('$e')));
                          }
                        },
                        child: const Text('Опубликовать')))
              ]))
        ]),
      ]);
}
