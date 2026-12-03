import 'package:lokalny_koszyk/core/supabase/supabase_config.dart';

const String productImagesBucket = 'product-images';

enum ProductImageSource { none, asset, network }

bool isStorageImagePath(String? path) {
  final p = path?.trim() ?? '';
  return p.isNotEmpty && !p.startsWith('http') && !p.startsWith('assets/');
}

ProductImageSource productImageSource(String? path) {
  final p = path?.trim() ?? '';
  if (p.isEmpty) return ProductImageSource.none;
  if (p.startsWith('assets/')) return ProductImageSource.asset;
  return ProductImageSource.network;
}

String? resolveProductImageUrl(String? path) {
  final p = path?.trim() ?? '';
  if (p.isEmpty || p.startsWith('assets/')) return null;
  if (p.startsWith('http://') || p.startsWith('https://')) return p;
  final base = SupabaseConfig.projectUrl.replaceAll(RegExp(r'/+$'), '');
  final encoded = p.split('/').map(Uri.encodeComponent).join('/');
  return '$base/storage/v1/object/public/$productImagesBucket/$encoded';
}

String? pickMainImagePath(dynamic images) {
  if (images is! List) return null;
  final rows = images.whereType<Map>().toList();
  if (rows.isEmpty) return null;
  rows.sort((Map a, Map b) {
    final mainA = a['is_main'] == true ? 0 : 1;
    final mainB = b['is_main'] == true ? 0 : 1;
    if (mainA != mainB) return mainA - mainB;
    final posA = (a['position'] as num?)?.toInt() ?? 99;
    final posB = (b['position'] as num?)?.toInt() ?? 99;
    return posA - posB;
  });
  final path = (rows.first['path'] ?? '').toString().trim();
  return path.isEmpty ? null : path;
}
