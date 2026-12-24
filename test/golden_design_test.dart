import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _TechShopDesignSample extends StatelessWidget {
  const _TechShopDesignSample();

  @override
  Widget build(BuildContext context) => MaterialApp(
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff1456d9)),
          scaffoldBackgroundColor: const Color(0xfff5f7fb),
        ),
        home: Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: const Color(0xff1456d9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.bolt, color: Colors.white),
                      ),
                      const SizedBox(width: 10),
                      const Text('TechShop',
                          style: TextStyle(
                              fontSize: 22, fontWeight: FontWeight.w800)),
                      const Spacer(),
                      IconButton(
                          onPressed: () {}, icon: const Icon(Icons.shopping_bag)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const TextField(
                    decoration: InputDecoration(
                      hintText: 'Найти электронику',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    height: 156,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xff0b2b63),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Новая коллекция',
                            style: TextStyle(color: Color(0xffb9d0ff))),
                        SizedBox(height: 8),
                        Text('Техника для следующего шага',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text('Популярное',
                      style:
                          TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: _ProductCard(title: 'Smartphone X')),
                      const SizedBox(width: 10),
                      Expanded(child: _ProductCard(title: 'Laptop Pro')),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

class _ProductCard extends StatelessWidget {
  final String title;
  const _ProductCard({required this.title});

  @override
  Widget build(BuildContext context) => Card(
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 112,
                color: const Color(0xffe9eef8),
                child: const Center(
                    child: Icon(Icons.devices_other,
                        size: 50, color: Color(0xff1456d9))),
              ),
              const SizedBox(height: 8),
              Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              const Text('от 299 990 ₸',
                  style: TextStyle(fontWeight: FontWeight.w800)),
            ],
          ),
        ),
      );
}

void main() {
  testWidgets('design adapts to a compact mobile viewport', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const _TechShopDesignSample());

    expect(find.text('TechShop'), findsOneWidget);
    expect(find.text('Популярное'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('light design golden at 393 pixels', (tester) async {
    await tester.binding.setSurfaceSize(const Size(393, 873));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const _TechShopDesignSample());
    await expectLater(
        find.byType(_TechShopDesignSample),
        matchesGoldenFile('goldens/techshop_home_393.png'));
  });
}
