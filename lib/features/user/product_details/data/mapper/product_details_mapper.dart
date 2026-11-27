import 'package:app_mobile/core/extensions/extensions.dart';
import '../response/product_details_response.dart';
import '../../domain/model/product_details_model.dart';

extension ProductDetailsResponseMapper on ProductDetailsResponse {
  ProductDetailsModel toDomain() {
    final d = data;
    return ProductDetailsModel(
      id: d?.id.onNull() ?? '',
      shopId: d?.shopId.onNull() ?? '',
      shopName: d?.shopName.onNull() ?? '',
      name: d?.name.onNull() ?? '',
      description: d?.description,
      category: d?.category != null
          ? ProductCategoryModel(
              id: d!.category!.id.onNull(),
              name: d.category!.name.onNull(),
            )
          : null,
      price: d?.price ?? 0.0,
      priceBeforeDiscount: d?.priceBeforeDiscount,
      careInstructions: d?.careInstructions ?? [],
      features: d?.features ?? [],
      deliveryTimeMin: d?.deliveryTimeMin ?? 0,
      deliveryTimeMax: d?.deliveryTimeMax ?? 0,
      status: d?.status,
      isAvailable: d?.isAvailable ?? false,
      images: ((d?.images ?? [])
            ..sort((a, b) => (a.sortOrder ?? 0).compareTo(b.sortOrder ?? 0)))
          .map((i) => i.imageUrl.onNull())
          .where((url) => url.isNotEmpty)
          .toList(),
      variants: d?.variants?.map((v) => v.toDomain()).toList() ?? [],
      rating: d?.rating ?? 0.0,
      ratersCount: d?.ratersCount ?? 0,
      isBestSelling: d?.isBestSelling ?? false,
      createdAt: d?.createdAt,
      sizeChartUrl: d?.sizeChartUrl,
      colorSizeCharts: () {
        final raw = d?.colorSizeCharts;
        if (raw == null || raw.isEmpty) return <String, String>{};
        final out = <String, String>{};
        raw.forEach((key, value) {
          final color = key.trim();
          final url = value?.toString().trim() ?? '';
          if (color.isNotEmpty && url.isNotEmpty) out[color] = url;
        });
        return out;
      }(),
      measurementFields:
          d?.measurementFields?.map((f) => f.toDomain()).toList() ?? [],
      standardSizeChart:
          d?.standardSizeChart?.map((r) => r.toDomain()).toList() ?? [],
    );
  }
}

extension ProductMeasurementFieldResponseMapper
    on ProductMeasurementFieldResponse {
  ProductMeasurementFieldModel toDomain() => ProductMeasurementFieldModel(
        key: key.onNull(),
        label: label.onNull(),
        labelEn: labelEn.onNull(),
        labelAr: labelAr.onNull(),
      );
}

extension ProductStandardSizeRowResponseMapper on ProductStandardSizeRowResponse {
  ProductStandardSizeRowModel toDomain() => ProductStandardSizeRowModel(
        size: size.onNull(),
        chest: chest?.toDouble() ?? 0,
        waist: waist?.toDouble() ?? 0,
        hip: hip?.toDouble() ?? 0,
      );
}

extension ProductVariantResponseMapper on ProductVariantResponse {
  ProductVariantModel toDomain() => ProductVariantModel(
        id: id.onNull(),
        color: color,
        size: size,
        quantity: quantity ?? 0,
      );
}
