import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/catalog_cubit.dart';
import '../cubit/shop_cubit.dart';
import '../l10n/strings.dart';
import '../models/product.dart';
import '../repositories/product_repository.dart';
import '../widgets/product_tile.dart';
import '../models/order.dart';
import 'admin_screen.dart';
import 'tech_ai_screen.dart';

class _LegacyHomeScreen extends StatefulWidget {
  const _LegacyHomeScreen({super.key});
  @override
  State<_LegacyHomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<_LegacyHomeScreen> {
  int index = 0;
  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopCubit>().state;
    final lang = shop.language;
    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(12)),
              child: Icon(Icons.bolt_rounded,
                  color: Theme.of(context).colorScheme.onPrimary)),
          const SizedBox(width: 10),
          const Text('TechShop',
              style:
                  TextStyle(fontWeight: FontWeight.w900, letterSpacing: -.8)),
        ]),
        centerTitle: false,
        actions: [
          IconButton(
              onPressed: () => setState(() => index = 4),
              icon: const Icon(Icons.account_circle_outlined))
        ],
      ),
      body: SafeArea(
          top: false,
          bottom: false,
          child: IndexedStack(index: index, children: const [
            CatalogScreen(),
            FavoritesScreen(),
            CartScreen(),
            ProfileScreen(),
            TechAiScreen(),
          ])),
      bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (v) => setState(() => index = v),
          destinations: [
            NavigationDestination(
                icon: const Icon(Icons.grid_view_outlined),
                selectedIcon: const Icon(Icons.grid_view_rounded),
                label: tr('catalog', lang)),
            NavigationDestination(
                icon: const Icon(Icons.favorite_border),
                selectedIcon: const Icon(Icons.favorite),
                label: tr('favorites', lang)),
            NavigationDestination(
                icon: Badge(
                    isLabelVisible: shop.count > 0,
                    label: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child:
                            Text('${shop.count}', key: ValueKey(shop.count))),
                    child: const Icon(Icons.shopping_bag_outlined)),
                selectedIcon: const Icon(Icons.shopping_bag),
                label: tr('cart', lang)),
            NavigationDestination(
                icon: const Icon(Icons.person_outline),
                selectedIcon: const Icon(Icons.person),
                label: tr('profile', lang)),
            NavigationDestination(
                icon: const Icon(Icons.auto_awesome_outlined),
                selectedIcon: const Icon(Icons.auto_awesome),
                label: 'TechAI'),
          ]),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenStateV2();
}

class _HomeScreenStateV2 extends State<HomeScreen> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopCubit>().state;
    final lang = shop.language;
    final pages = <Widget>[
      const _NewCatalogScreen(),
      const FavoritesScreen(),
      const CartScreen(),
      const ProfileScreen(),
      const TechAiScreen(),
    ];
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(child: IndexedStack(index: tab, children: pages)),
      bottomNavigationBar: NavigationBar(
        height: 68,
        selectedIndex: tab,
        onDestinationSelected: (value) => setState(() => tab = value),
        destinations: [
          NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home),
              label: tr('catalog', lang)),
          NavigationDestination(
              icon: const Icon(Icons.favorite_border),
              selectedIcon: const Icon(Icons.favorite),
              label: tr('favorites', lang)),
          NavigationDestination(
              icon: Badge(
                  isLabelVisible: shop.count > 0,
                  label: Text('${shop.count}'),
                  child: const Icon(Icons.shopping_bag_outlined)),
              selectedIcon: const Icon(Icons.shopping_bag),
              label: tr('cart', lang)),
          NavigationDestination(
              icon: const Icon(Icons.person_outline),
              selectedIcon: const Icon(Icons.person),
              label: tr('profile', lang)),
          NavigationDestination(
              icon: const Icon(Icons.auto_awesome_outlined),
              selectedIcon: const Icon(Icons.auto_awesome),
              label: 'TechAI'),
        ],
      ),
    );
  }
}

class _NewCatalogScreen extends StatelessWidget {
  const _NewCatalogScreen();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CatalogCubit>().state;
    final lang = context.watch<ShopCubit>().state.language;
    final cubit = context.read<CatalogCubit>();
    final colors = Theme.of(context).colorScheme;
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          sliver: SliverList.list(children: [
            Row(children: [
              const Text('TechShop',
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -.7)),
              const Spacer(),
              IconButton(
                tooltip: tr('more', lang),
                onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => ComparisonScreen(
                            items:
                                context.read<ShopCubit>().state.comparison))),
                icon: const Icon(Icons.compare_arrows),
              ),
            ]),
            const SizedBox(height: 12),
            TextField(
              onChanged: cubit.search,
              decoration: InputDecoration(
                hintText: tr('search', lang),
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  tooltip: tr('sort', lang),
                  onPressed: () => const CatalogScreen()
                      ._showFilters(context, state, cubit, lang),
                  icon: const Icon(Icons.tune),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final category in <String?>[
                      null,
                      ...ProductRepository.categories
                    ])
                      Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(tr(category ?? 'all', lang)),
                            selected: state.category == category,
                            onSelected: (_) => cubit.category(category),
                          )),
                  ],
                )),
            if (state.products.isNotEmpty && state.query.isEmpty) ...[
              const SizedBox(height: 14),
              Material(
                color: const Color(0xff092554),
                borderRadius: BorderRadius.circular(12),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => ProductDetails(state.products.first,
                              heroTag: 'featured'))),
                  child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(children: [
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              const Text('TechShop',
                                  style: TextStyle(
                                      color: Color(0xff8bb7ff),
                                      fontWeight: FontWeight.w700)),
                              const SizedBox(height: 6),
                              Text(state.products.first.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800)),
                              const SizedBox(height: 8),
                              Text(price(state.products.first.price),
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700)),
                            ])),
                        const SizedBox(width: 12),
                        SizedBox(
                            width: 96,
                            height: 110,
                            child: ProductImage(state.products.first)),
                      ])),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final category
                    in state.products.map((p) => p.category).toSet().take(6))
                  ActionChip(
                      label: Text(tr(category, lang)),
                      onPressed: () => cubit.category(category)),
              ]),
            ],
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                  child: Text(tr('products', lang),
                      style: TextStyle(
                          color: colors.onSurface,
                          fontSize: 18,
                          fontWeight: FontWeight.w800))),
              PopupMenuButton<String>(
                onSelected: cubit.sort,
                icon: const Icon(Icons.sort),
                itemBuilder: (_) => ['default', 'low', 'high', 'rating']
                    .map((key) => PopupMenuItem(
                        value: key,
                        child: Text(tr(
                            key == 'default' ? 'defaultOption' : key, lang))))
                    .toList(),
              ),
            ]),
          ]),
        ),
        if (state.status == CatalogStatus.loading)
          const SliverToBoxAdapter(
              child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator())))
        else if (state.status == CatalogStatus.failure)
          SliverToBoxAdapter(
              child: Center(
                  child: TextButton.icon(
                      onPressed: cubit.load,
                      icon: const Icon(Icons.refresh),
                      label: Text(tr('retry', lang)))))
        else if (state.visible.isEmpty)
          SliverToBoxAdapter(
              child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(tr('empty', lang))))
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisExtent: 282,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10),
              itemCount: state.visible.length,
              itemBuilder: (_, index) =>
                  ProductTile(state.visible[index], heroPrefix: 'catalog-v2'),
            ),
          ),
      ],
    );
  }
}

class EmptyView extends StatelessWidget {
  final IconData icon;
  final String text;
  const EmptyView(this.icon, this.text, {super.key});
  @override
  Widget build(BuildContext context) => Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 48, color: Theme.of(context).colorScheme.outline),
        const SizedBox(height: 12),
        Text(text, textAlign: TextAlign.center)
      ]));
}

class ProductGrid extends StatelessWidget {
  final List<Product> items;
  final String prefix;
  const ProductGrid(this.items, this.prefix, {super.key});
  @override
  Widget build(BuildContext context) => GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 260,
          mainAxisExtent: 252,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12),
      itemCount: items.length,
      itemBuilder: (_, i) => ProductTile(items[i],
          heroPrefix: prefix, key: ValueKey(items[i].id)));
}

class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final lang = context.watch<ShopCubit>().state.language;
    final scheme = Theme.of(context).colorScheme;
    return BlocBuilder<CatalogCubit, CatalogState>(builder: (context, state) {
      final cubit = context.read<CatalogCubit>();
      final categories = ProductRepository.categories
          .where((c) => state.products.any((p) => p.category == c));
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
            child: Text(tr('catalog', lang),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w900, letterSpacing: -1))),
        Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(children: [
              Expanded(
                  child: TextField(
                      onChanged: cubit.search,
                      decoration: InputDecoration(
                          hintText: tr('search', lang),
                          prefixIcon: const Icon(Icons.search_rounded),
                          fillColor: scheme.surface))),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                  onPressed: () => _showFilters(context, state, cubit, lang),
                  icon: const Icon(Icons.tune_rounded),
                  tooltip: 'Filters'),
            ])),
        const SizedBox(height: 12),
        _HeroBanner(
            product: state.products.isEmpty ? null : state.products.first),
        if (state.products.isNotEmpty)
          RecommendationStrip(
              title: 'Рекомендуем вам',
              items:
                  state.products.where((p) => p.rating >= 4).take(8).toList()),
        SizedBox(
            height: 62,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final cat in <String?>[null, ...categories])
                  Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                          avatar: Icon(_categoryIcon(cat), size: 18),
                          label: Text(tr(cat ?? 'all', lang)),
                          selected: state.category == cat,
                          onSelected: (_) => cubit.category(cat)))
              ],
            )),
        Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(children: [
              Expanded(
                  child: Text(
                      '${tr('products', lang)} · ${state.visible.length}',
                      style: TextStyle(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600))),
              PopupMenuButton<String>(
                  tooltip: tr('sort', lang),
                  onSelected: cubit.sort,
                  itemBuilder: (_) => ['default', 'low', 'high', 'rating']
                      .map((s) => PopupMenuItem(
                          value: s,
                          child: Text(
                              tr(s == 'default' ? 'defaultOption' : s, lang))))
                      .toList(),
                  child: Row(children: [
                    Icon(Icons.sort, color: scheme.primary),
                    const SizedBox(width: 5),
                    Text(tr('sort', lang))
                  ])),
            ])),
        const SizedBox(height: 6),
        Expanded(
            child: switch (state.status) {
          CatalogStatus.loading => const CatalogSkeleton(),
          CatalogStatus.failure => Center(
              child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.cloud_off, size: 46),
                    const SizedBox(height: 10),
                    Text(tr('error', lang), textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                        onPressed: cubit.load,
                        icon: const Icon(Icons.refresh),
                        label: Text(tr('retry', lang))),
                  ]))),
          CatalogStatus.ready => state.visible.isEmpty
              ? EmptyView(Icons.search_off, tr('empty', lang))
              : ProductGrid(state.visible, 'catalog'),
        }),
      ]);
    });
  }

  IconData _categoryIcon(String? category) => switch (category) {
        'smartphones' => Icons.smartphone_rounded,
        'laptops' => Icons.laptop_mac_rounded,
        'tablets' => Icons.tablet_android_rounded,
        'mobile-accessories' => Icons.headphones_rounded,
        _ => Icons.apps_rounded
      };
  Future<void> _showFilters(BuildContext context, CatalogState state,
      CatalogCubit cubit, String lang) async {
    double? min = state.minPrice, max = state.maxPrice;
    String order = state.order;
    String? category = state.category;
    await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (context) => StatefulBuilder(
            builder: (context, setModalState) => Padding(
                padding: EdgeInsets.fromLTRB(
                    20, 8, 20, MediaQuery.of(context).viewInsets.bottom + 20),
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Filters',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String?>(
                          initialValue: category,
                          decoration:
                              const InputDecoration(labelText: 'Category'),
                          items: [
                            const DropdownMenuItem<String?>(
                                value: null, child: Text('All')),
                            for (final c in ProductRepository.categories)
                              DropdownMenuItem(
                                  value: c, child: Text(tr(c, lang)))
                          ],
                          onChanged: (v) => setModalState(() => category = v)),
                      const SizedBox(height: 12),
                      Text(
                          'Maximum price: ${max?.toStringAsFixed(0) ?? 'Any'}'),
                      Slider(
                          value: max ?? 500,
                          min: 0,
                          max: 500,
                          divisions: 20,
                          onChanged: (v) => setModalState(() => max = v)),
                      DropdownButtonFormField<String>(
                          initialValue: order,
                          decoration: const InputDecoration(labelText: 'Sort'),
                          items: const [
                            DropdownMenuItem(
                                value: 'default', child: Text('Default')),
                            DropdownMenuItem(
                                value: 'low', child: Text('Price: low first')),
                            DropdownMenuItem(
                                value: 'high',
                                child: Text('Price: high first')),
                            DropdownMenuItem(
                                value: 'rating', child: Text('Rating'))
                          ],
                          onChanged: (v) =>
                              setModalState(() => order = v ?? 'default')),
                      const SizedBox(height: 16),
                      Row(children: [
                        TextButton(
                            onPressed: () {
                              cubit.clearFilters();
                              Navigator.pop(context);
                            },
                            child: const Text('Reset')),
                        const Spacer(),
                        FilledButton(
                            onPressed: () {
                              cubit.filters(
                                  category: category,
                                  minPrice: min,
                                  maxPrice: max,
                                  order: order);
                              Navigator.pop(context);
                            },
                            child: const Text('Apply'))
                      ])
                    ]))));
  }
}

class _HeroBanner extends StatelessWidget {
  final Product? product;
  const _HeroBanner({this.product});
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
          height: 170,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                  colors: [Color(0xff081b3d), Color(0xff0057e7)])),
          child: Stack(children: [
            Positioned(
                right: -28,
                top: 8,
                bottom: 8,
                width: 210,
                child: product == null
                    ? const Icon(Icons.devices_other_rounded,
                        size: 120, color: Colors.white30)
                    : Opacity(opacity: .92, child: ProductImage(product!))),
            Padding(
                padding: const EdgeInsets.all(20),
                child: SizedBox(
                    width: 220,
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('TECHSHOP',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(
                                      color: const Color(0xff38bdf8),
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 1.4)),
                          const SizedBox(height: 8),
                          const Text('Технологии для вашего ритма',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  height: 1.05)),
                          const SizedBox(height: 8),
                          Text('Выбирайте проверенную технику в одном месте',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 12)),
                          const Spacer(),
                          FilledButton(
                              onPressed: null,
                              style: ButtonStyle(
                                  backgroundColor:
                                      WidgetStatePropertyAll(Colors.white)),
                              child: Text('Смотреть каталог',
                                  style: TextStyle(
                                      color: Color(0xff0057e7),
                                      fontWeight: FontWeight.w800)))
                        ])))
          ])));
}

class CatalogSkeleton extends StatelessWidget {
  const CatalogSkeleton({super.key});
  @override
  Widget build(BuildContext context) => GridView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 6,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 260,
          mainAxisExtent: 252,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12),
      itemBuilder: (_, __) => Card(
          elevation: 0,
          child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                        child: Container(
                            decoration: BoxDecoration(
                                color: Theme.of(context)
                                    .colorScheme
                                    .surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(16)))),
                    const SizedBox(height: 12),
                    Container(
                        height: 12,
                        width: 100,
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest),
                    const SizedBox(height: 8),
                    Container(
                        height: 16,
                        width: 160,
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest),
                    const SizedBox(height: 12),
                    Container(
                        height: 20,
                        width: 90,
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest)
                  ]))));
}

class RecommendationStrip extends StatelessWidget {
  final String title;
  final List<Product> items;
  const RecommendationStrip(
      {required this.title, required this.items, super.key});
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Text(title,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800))),
        const SizedBox(height: 8),
        SizedBox(
            height: 170,
            child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, i) => _RecommendationCard(product: items[i])))
      ]));
}

class _RecommendationCard extends StatelessWidget {
  final Product product;
  const _RecommendationCard({required this.product});
  @override
  Widget build(BuildContext context) => SizedBox(
      width: 148,
      child: Card(
          elevation: 0,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => ProductDetails(product,
                      heroTag: 'recommend_${product.id}'))),
              child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: ProductImage(product)),
                        const SizedBox(height: 6),
                        Text(product.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 12)),
                        Text(price(product.price),
                            style: const TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 13))
                      ])))));
}

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<ShopCubit>().state;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
          padding: const EdgeInsets.all(18),
          child: Text(tr('favorites', s.language),
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w900))),
      Expanded(
          child: s.favorites.isEmpty
              ? EmptyView(
                  Icons.favorite_border, tr('emptyFavorites', s.language))
              : ProductGrid(s.favorites, 'favorite')),
    ]);
  }
}

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<ShopCubit>().state;
    final cubit = context.read<ShopCubit>();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
          padding: const EdgeInsets.all(18),
          child: Text(tr('cart', s.language),
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w900))),
      Expanded(
          child: s.cart.isEmpty
              ? EmptyView(
                  Icons.shopping_bag_outlined, tr('emptyCart', s.language))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: s.cart.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = s.cart[index];
                    return Card(
                        elevation: 0,
                        child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Row(children: [
                              SizedBox(
                                  width: 80,
                                  height: 90,
                                  child: ProductImage(item.product)),
                              const SizedBox(width: 12),
                              Expanded(
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                    Text(item.product.title,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w700)),
                                    Text(price(item.total),
                                        style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w800)),
                                    Row(children: [
                                      IconButton(
                                          tooltip: tr('remove', s.language),
                                          onPressed: () => cubit.setQuantity(
                                              item.product.id,
                                              item.quantity - 1),
                                          icon: const Icon(
                                              Icons.remove_circle_outline)),
                                      Text('${item.quantity}'),
                                      IconButton(
                                          onPressed: () => cubit.setQuantity(
                                              item.product.id,
                                              item.quantity + 1),
                                          icon: const Icon(
                                              Icons.add_circle_outline)),
                                    ]),
                                  ])),
                              IconButton(
                                  tooltip: tr('delete', s.language),
                                  onPressed: () =>
                                      cubit.setQuantity(item.product.id, 0),
                                  icon: const Icon(Icons.delete_outline)),
                            ])));
                  })),
      if (s.cart.isNotEmpty)
        Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
            child: Card(
                elevation: 0,
                child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(children: [
                      Row(children: [
                        Expanded(
                            child: Text(tr('total', s.language),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700))),
                        Text(price(s.total),
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w900))
                      ]),
                      const SizedBox(height: 8),
                      Text(tr('cartNote', s.language),
                          style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(height: 12),
                      SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                              onPressed: () => _checkout(context),
                              icon: const Icon(Icons.lock_outline),
                              label: const Text('Оформить заказ'))),
                    ])))),
    ]);
  }

  Future<void> _checkout(BuildContext context) async {
    final address = TextEditingController();
    final value = await showDialog<String>(
        context: context,
        builder: (dialogContext) => AlertDialog(
                title: const Text('Доставка'),
                content: TextField(
                    controller: address,
                    decoration:
                        const InputDecoration(labelText: 'Адрес доставки')),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      child: const Text('Отмена')),
                  FilledButton(
                      onPressed: () {
                        if (address.text.trim().isNotEmpty)
                          Navigator.pop(dialogContext, address.text.trim());
                      },
                      child: const Text('Продолжить'))
                ]));
    address.dispose();
    if (!context.mounted || value == null) return;
    try {
      final id = await context
          .read<ShopCubit>()
          .createOrder(address: value, delivery: 'courier');
      if (!context.mounted) return;
      if (id == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Войдите в аккаунт для оформления заказа')));
        return;
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Заказ №$id создан')));
    } catch (error) {
      if (context.mounted)
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Не удалось создать заказ: $error')));
    }
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController name, phone;
  @override
  void initState() {
    super.initState();
    final s = context.read<ShopCubit>().state;
    name = TextEditingController(text: s.name);
    phone = TextEditingController(text: s.phone);
  }

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ShopCubit>().state;
    final lang = state.language;
    final cubit = context.read<ShopCubit>();
    return ListView(padding: const EdgeInsets.all(18), children: [
      Text(tr('profile', lang),
          style: Theme.of(context)
              .textTheme
              .headlineMedium
              ?.copyWith(fontWeight: FontWeight.w900)),
      const SizedBox(height: 16),
      Card(
          elevation: 0,
          child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(children: [
                CircleAvatar(
                    radius: 30,
                    backgroundColor:
                        Theme.of(context).colorScheme.primaryContainer,
                    child: const Icon(Icons.person_outline, size: 32)),
                const SizedBox(height: 10),
                Text(state.name.isEmpty ? tr('guest', lang) : state.name,
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(tr('demo', lang),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 20),
                TextField(
                    controller: name,
                    decoration: InputDecoration(
                        labelText: tr('name', lang),
                        prefixIcon: const Icon(Icons.badge_outlined))),
                const SizedBox(height: 12),
                TextField(
                    controller: phone,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                        labelText: tr('phone', lang),
                        prefixIcon: const Icon(Icons.phone_outlined))),
                const SizedBox(height: 12),
                SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                        onPressed: () {
                          cubit.saveProfile(
                              name.text.trim(), phone.text.trim());
                          ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(tr('saved', lang))));
                        },
                        child: Text(tr('save', lang)))),
              ]))),
      if (cubit.remote != null)
        FutureBuilder<bool>(
            future: cubit.remote!.isAdmin,
            builder: (context, snapshot) => snapshot.data == true
                ? Card(
                    elevation: 0,
                    child: ListTile(
                        leading:
                            const Icon(Icons.admin_panel_settings_outlined),
                        title: const Text('Панель администратора'),
                        onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => const AdminScreen()))))
                : const SizedBox.shrink()),
      const SizedBox(height: 20),
      Text(tr('settings', lang),
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.bold)),
      Card(
          elevation: 0,
          child: Column(children: [
            ListTile(
                leading: const Icon(Icons.receipt_long_outlined),
                title: const Text('Мои заказы'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const OrdersScreen()))),
            ListTile(
                leading: const Icon(Icons.compare_arrows_outlined),
                title: const Text('Сравнение товаров'),
                subtitle: Text('${state.comparison.length}/3'),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) =>
                        ComparisonScreen(items: state.comparison)))),
            if (state.recentlyViewed.isNotEmpty)
              ListTile(
                  leading: const Icon(Icons.history),
                  title: const Text('Недавно просмотренные'),
                  subtitle: Text('${state.recentlyViewed.length} товаров')),
            ListTile(
                leading: const Icon(Icons.language),
                title: Text(tr('language', lang)),
                trailing: DropdownButton<String>(
                    value: lang,
                    onChanged: (v) {
                      if (v != null) cubit.setLanguage(v);
                    },
                    items: const [
                      DropdownMenuItem(value: 'ru', child: Text('Русский')),
                      DropdownMenuItem(value: 'kk', child: Text('Қазақша')),
                      DropdownMenuItem(value: 'en', child: Text('English'))
                    ])),
            SwitchListTile(
                secondary: const Icon(Icons.dark_mode_outlined),
                title: Text(tr('theme', lang)),
                value: state.dark,
                onChanged: cubit.setDark),
          ])),
    ]);
  }
}

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});
  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  late Future<List<ShopOrder>> future;
  @override
  void initState() {
    super.initState();
    future = context.read<ShopCubit>().remote?.loadOrders() ??
        Future.value(const []);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Мои заказы')),
        body: FutureBuilder<List<ShopOrder>>(
          future: future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done)
              return const Center(child: CircularProgressIndicator());
            final orders = snapshot.data ?? const <ShopOrder>[];
            if (orders.isEmpty)
              return const EmptyView(
                  Icons.receipt_long_outlined, 'Заказов пока нет');
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: orders.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final order = orders[index];
                return Card(
                    child: ListTile(
                  leading: CircleAvatar(child: Text('${index + 1}')),
                  title: Text(
                      'Заказ ${order.id.substring(0, order.id.length > 8 ? 8 : order.id.length)}'),
                  subtitle: Text(
                      '${order.items.length} поз. • ${order.address}\n${order.status}'),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => OrderDetailsScreen(order: order))),
                  trailing: Text(price(order.total),
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                ));
              },
            );
          },
        ),
      );
}

/* Legacy compact order widgets retained below for reference during migration.
class ComparisonScreen extends StatelessWidget {
  final List<Product> items;
  const ComparisonScreen({required this.items, super.key});
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Сравнение товаров')), body: items.isEmpty ? const EmptyView(Icons.compare_arrows_outlined, 'Добавьте до трёх товаров для сравнения') : ListView(padding: const EdgeInsets.all(16), children: [for (final p in items) Card(child: Padding(padding: const EdgeInsets.all(14), child: Row(children: [SizedBox(width: 72, height: 72, child: ProductImage(p)), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(p.title, style: const TextStyle(fontWeight: FontWeight.w800)), Text(tr(p.category, context.read<ShopCubit>().state.language)), Text(price(p.price), style: const TextStyle(fontWeight: FontWeight.w800)), Text('Рейтинг: ${p.rating.toStringAsFixed(1)}')]))]))])]);
}
*/

class ComparisonScreen extends StatelessWidget {
  final List<Product> items;
  const ComparisonScreen({required this.items, super.key});

  @override
  Widget build(BuildContext context) {
    final language = context.read<ShopCubit>().state.language;
    return Scaffold(
      appBar: AppBar(title: const Text('Сравнение товаров')),
      body: items.isEmpty
          ? const EmptyView(Icons.compare_arrows_outlined,
              'Добавьте до трёх товаров для сравнения')
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final product = items[index];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        SizedBox(
                            width: 72,
                            height: 72,
                            child: ProductImage(product)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(product.title,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800)),
                              Text(tr(product.category, language)),
                              Text(price(product.price),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800)),
                              Text(
                                  'Рейтинг: ${product.rating.toStringAsFixed(1)}'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

/*
class OrderDetailsScreen extends StatelessWidget {
  final ShopOrder order;
  const OrderDetailsScreen({required this.order, super.key});
  static const steps = ['pending_payment', 'processing', 'shipped', 'delivered'];

  @override
  Widget build(BuildContext context) {
    final canCancel = order.status == 'pending_payment' || order.status == 'processing';
    final currentIndex = steps.indexOf(order.status);
    return Scaffold(
      appBar: AppBar(title: Text('Заказ ${order.id.substring(0, order.id.length > 8 ? 8 : order.id.length)}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Статус доставки', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  for (var i = 0; i < steps.length; i++)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(i == currentIndex
                          ? Icons.radio_button_checked
                          : i < currentIndex
                              ? Icons.check_circle
                              : Icons.circle_outlined),
                      title: Text(steps[i]),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                for (final item in order.items)
                  ListTile(
                    title: Text(item.product.title),
                    subtitle: Text('Количество: ${item.quantity}'),
                    trailing: Text(price(item.total)),
                  ),
                ListTile(
                  title: const Text('Итого', style: TextStyle(fontWeight: FontWeight.w800)),
                  trailing: Text(price(order.total), style: const TextStyle(fontWeight: FontWeight.w800)),
                ),
              ],
            ),
          ),
          if (canCancel)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: OutlinedButton.icon(
                onPressed: () async {
                  await context.read<ShopCubit>().remote?.cancelOrder(order.id);
                  if (context.mounted) Navigator.pop(context);
                },
                icon: const Icon(Icons.close),
                label: const Text('Отменить заказ'),
              ),
            ),
        ],
      ),
    );
  }
}
*/

class OrderDetailsScreen extends StatelessWidget {
  final ShopOrder order;
  const OrderDetailsScreen({required this.order, super.key});
  static const steps = [
    'pending_payment',
    'processing',
    'shipped',
    'delivered'
  ];

  @override
  Widget build(BuildContext context) {
    final current = steps.indexOf(order.status);
    final cancellable =
        order.status == 'pending_payment' || order.status == 'processing';
    return Scaffold(
      appBar: AppBar(
          title: Text(
              'Заказ ${order.id.substring(0, order.id.length > 8 ? 8 : order.id.length)}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
              child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Статус доставки',
                            style: Theme.of(context).textTheme.titleLarge),
                        for (var i = 0; i < steps.length; i++)
                          ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Icon(i == current
                                  ? Icons.radio_button_checked
                                  : i < current
                                      ? Icons.check_circle
                                      : Icons.circle_outlined),
                              title: Text(steps[i])),
                      ]))),
          const SizedBox(height: 12),
          Card(
              child: Column(children: [
            for (final item in order.items)
              ListTile(
                  title: Text(item.product.title),
                  subtitle: Text('Количество: ${item.quantity}'),
                  trailing: Text(price(item.total))),
            ListTile(
                title: const Text('Итого',
                    style: TextStyle(fontWeight: FontWeight.w800)),
                trailing: Text(price(order.total),
                    style: const TextStyle(fontWeight: FontWeight.w800)))
          ])),
          if (cancellable)
            OutlinedButton.icon(
                onPressed: () async {
                  await context.read<ShopCubit>().remote?.cancelOrder(order.id);
                  if (context.mounted) Navigator.pop(context);
                },
                icon: const Icon(Icons.close),
                label: const Text('Отменить заказ')),
        ],
      ),
    );
  }
}

/*
class OrderDetailsScreen extends StatelessWidget {
  final ShopOrder order;
  const OrderDetailsScreen({required this.order, super.key});
  static const steps = ['pending_payment', 'processing', 'shipped', 'delivered'];
  @override Widget build(BuildContext context) { final canCancel = order.status == 'pending_payment' || order.status == 'processing'; return Scaffold(appBar: AppBar(title: Text('Заказ ${order.id.substring(0, order.id.length > 8 ? 8 : order.id.length)}')), body: ListView(padding: const EdgeInsets.all(16), children: [Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Статус доставки', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)), const SizedBox(height: 12), for (final step in steps) ListTile(contentPadding: EdgeInsets.zero, leading: Icon(step == order.status ? Icons.radio_button_checked : steps.indexOf(step) < steps.indexOf(order.status) ? Icons.check_circle : Icons.circle_outlined, color: step == order.status ? Theme.of(context).colorScheme.primary : null), title: Text(step),)]))), const SizedBox(height: 12), Card(child: Column(children: [for (final item in order.items) ListTile(title: Text(item.product.title), subtitle: Text('Количество: ${item.quantity}'), trailing: Text(price(item.total))), ListTile(title: const Text('Итого', style: TextStyle(fontWeight: FontWeight.w800)), trailing: Text(price(order.total), style: const TextStyle(fontWeight: FontWeight.w800)))])), if (canCancel) Padding(padding: const EdgeInsets.only(top: 12), child: OutlinedButton.icon(onPressed: () async { await context.read<ShopCubit>().remote?.cancelOrder(order.id); if (context.mounted) Navigator.pop(context); }, icon: const Icon(Icons.close), label: const Text('Отменить заказ'))) ])); }
}
*/
