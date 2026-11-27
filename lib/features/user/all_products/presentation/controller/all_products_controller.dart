import 'dart:async';

import 'package:app_mobile/core/network/dio_factory.dart';
import 'package:app_mobile/features/user/shops/utils/women_wear_visibility.dart';
import 'package:get/get.dart';
import '../../domain/model/product_list_item_model.dart';
import '../../domain/use_case/get_all_products_use_case.dart';

class CatalogFilterOption {
  final String id;
  final String label;

  const CatalogFilterOption({required this.id, required this.label});
}

class AllProductsController extends GetxController {
  final GetAllProductsUseCase _getAllProductsUseCase;

  AllProductsController(this._getAllProductsUseCase);

  static const int _perPage = 15;
  static const String allId = 'all';

  final RxList<ProductListItemModel> products = <ProductListItemModel>[].obs;
  final RxBool isLoading = true.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool hasMore = true.obs;
  final RxString errorMessage = ''.obs;
  final RxString searchQuery = ''.obs;

  final RxString selectedCategoryId = allId.obs;
  final RxString selectedTypeId = allId.obs;
  final RxList<CatalogFilterOption> categories = <CatalogFilterOption>[].obs;
  final RxMap<String, List<CatalogFilterOption>> typesByCategory =
      <String, List<CatalogFilterOption>>{}.obs;

  int _currentPage = 1;
  Timer? _debounce;

  List<CatalogFilterOption> get typesForSelectedCategory {
    if (selectedCategoryId.value == allId) return const [];
    return typesByCategory[selectedCategoryId.value] ?? const [];
  }

  @override
  void onInit() {
    super.onInit();
    fetchCategories();
    fetchProducts();
  }

  @override
  void onClose() {
    _debounce?.cancel();
    super.onClose();
  }

  void onSearchChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      searchQuery.value = value;
      fetchProducts();
    });
  }

  void selectCategory(String? categoryId) {
    selectedCategoryId.value = categoryId?.isNotEmpty == true
        ? categoryId!
        : allId;
    selectedTypeId.value = allId;
    fetchProducts();
  }

  void selectType(String? typeId) {
    selectedTypeId.value = typeId?.isNotEmpty == true ? typeId! : allId;
    fetchProducts();
  }

  Future<void> fetchCategories() async {
    try {
      final dio = await DioFactory().getDio();
      final response = await dio.get('/home/shop-categories');
      final data = response.data;
      final payload = data is Map ? data['data'] : null;
      final list = payload is Map ? payload['categories'] : null;
      if (list is! List) return;

      final nextCategories = <CatalogFilterOption>[];
      final nextTypes = <String, List<CatalogFilterOption>>{};

      for (final raw in list) {
        if (raw is! Map) continue;
        final id = raw['id']?.toString() ?? '';
        if (id.isEmpty) continue;
        final label = (raw['displayName'] ??
                raw['nameEn'] ??
                raw['nameAr'] ??
                '')
            .toString();
        nextCategories.add(CatalogFilterOption(id: id, label: label));

        final types = raw['types'];
        if (types is List) {
          final mapped = <CatalogFilterOption>[];
          for (final typeRaw in types) {
            if (typeRaw is! Map) continue;
            final typeId = typeRaw['id']?.toString() ?? '';
            if (typeId.isEmpty) continue;
            mapped.add(
              CatalogFilterOption(
                id: typeId,
                label: (typeRaw['displayName'] ??
                        typeRaw['nameEn'] ??
                        typeRaw['nameAr'] ??
                        '')
                    .toString(),
              ),
            );
          }
          nextTypes[id] = mapped;
        }
      }

      categories.assignAll(nextCategories);
      typesByCategory.assignAll(nextTypes);
    } catch (_) {
      // Filters stay empty; products list still works.
    }
  }

  Future<void> fetchProducts() async {
    _currentPage = 1;
    hasMore.value = true;
    errorMessage.value = '';
    isLoading.value = true;

    final result = await _getAllProductsUseCase.execute(
      page: _currentPage,
      perPage: _perPage,
      shopSearch: searchQuery.value.isEmpty ? null : searchQuery.value,
      categoryId:
          selectedCategoryId.value == allId ? null : selectedCategoryId.value,
      clothingTypeId:
          selectedTypeId.value == allId ? null : selectedTypeId.value,
    );

    result.fold(
      (failure) {
        errorMessage.value = failure.message;
        isLoading.value = false;
      },
      (data) {
        products.assignAll(
          data.items
              .where(
                (p) => WomenWearVisibility.isVisible(
                  name: p.name,
                  categoryName: p.categoryName,
                ),
              )
              .toList(),
        );
        hasMore.value = data.items.length >= _perPage;
        isLoading.value = false;
      },
    );
  }

  Future<void> loadMore() async {
    if (isLoadingMore.value || !hasMore.value) return;

    isLoadingMore.value = true;
    _currentPage++;

    final result = await _getAllProductsUseCase.execute(
      page: _currentPage,
      perPage: _perPage,
      shopSearch: searchQuery.value.isEmpty ? null : searchQuery.value,
      categoryId:
          selectedCategoryId.value == allId ? null : selectedCategoryId.value,
      clothingTypeId:
          selectedTypeId.value == allId ? null : selectedTypeId.value,
    );

    result.fold(
      (failure) {
        _currentPage--;
        isLoadingMore.value = false;
      },
      (data) {
        products.addAll(
          data.items
              .where(
                (p) => WomenWearVisibility.isVisible(
                  name: p.name,
                  categoryName: p.categoryName,
                ),
              )
              .toList(),
        );
        hasMore.value = data.items.length >= _perPage;
        isLoadingMore.value = false;
      },
    );
  }

  Future<void> refreshProducts() async {
    await fetchCategories();
    await fetchProducts();
  }
}
