import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/product.dart';
import '../repositories/product_repository.dart';

enum CatalogStatus { loading, ready, failure }

class CatalogState {
  final CatalogStatus status;
  final List<Product> products;
  final String query, order;
  final String? category;
  final double? minPrice, maxPrice;
  const CatalogState(
      {this.status = CatalogStatus.loading,
      this.products = const [],
      this.query = '',
      this.category,
      this.order = 'default',
      this.minPrice,
      this.maxPrice});
  List<Product> get visible =>
      ProductRepository.filter(products, query, category, order)
          .where((p) =>
              (minPrice == null || p.price >= minPrice!) &&
              (maxPrice == null || p.price <= maxPrice!))
          .toList();
}

class CatalogCubit extends Cubit<CatalogState> {
  final ProductRepository repository;
  CatalogCubit(this.repository) : super(const CatalogState());
  Future<void> load() async {
    emit(_copy(status: CatalogStatus.loading));
    try {
      emit(_copy(
          status: CatalogStatus.ready, products: await repository.fetch()));
    } catch (_) {
      if (!isClosed)
        emit(_copy(status: CatalogStatus.failure, products: const []));
    }
  }

  CatalogState _copy(
          {CatalogStatus? status,
          List<Product>? products,
          String? query,
          String? category,
          bool clearCategory = false,
          String? order,
          double? minPrice,
          double? maxPrice,
          bool clearPrices = false}) =>
      CatalogState(
          status: status ?? state.status,
          products: products ?? state.products,
          query: query ?? state.query,
          category: clearCategory ? null : category ?? state.category,
          order: order ?? state.order,
          minPrice: clearPrices ? null : minPrice ?? state.minPrice,
          maxPrice: clearPrices ? null : maxPrice ?? state.maxPrice);
  void search(String value) => emit(_copy(query: value));
  void category(String? value) =>
      emit(_copy(category: value, clearCategory: value == null));
  void sort(String value) => emit(_copy(order: value));
  void filters(
          {String? category,
          double? minPrice,
          double? maxPrice,
          String? order}) =>
      emit(_copy(
          category: category,
          clearCategory: category == null,
          minPrice: minPrice,
          maxPrice: maxPrice,
          clearPrices: minPrice == null && maxPrice == null,
          order: order));
  void clearFilters() =>
      emit(_copy(clearCategory: true, clearPrices: true, order: 'default'));
}
