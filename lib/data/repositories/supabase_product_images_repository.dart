import 'dart:typed_data';

import 'package:lokalny_koszyk/core/media/product_image_url.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProductImageRow {
  const ProductImageRow({
    required this.id,
    required this.path,
    required this.isMain,
    required this.position,
  });

  final String id;
  final String path;
  final bool isMain;
  final int position;
}

class SupabaseProductImagesRepository {
  const SupabaseProductImagesRepository(this._supabase);

  static const int maxImages = 3;

  final SupabaseClient _supabase;

  Future<List<ProductImageRow>> listForProduct(String productId) async {
    final rows = await _supabase
        .from('product_images')
        .select('id, path, is_main, position')
        .eq('product_id', productId)
        .order('position');
    final list = (rows as List<dynamic>)
        .whereType<Map>()
        .map(
          (Map r) => ProductImageRow(
            id: (r['id'] ?? '').toString(),
            path: (r['path'] ?? '').toString(),
            isMain: r['is_main'] == true,
            position: (r['position'] as num?)?.toInt() ?? 0,
          ),
        )
        .where((ProductImageRow r) => r.path.trim().isNotEmpty)
        .toList();
    list.sort((ProductImageRow a, ProductImageRow b) {
      if (a.isMain != b.isMain) return a.isMain ? -1 : 1;
      return a.position - b.position;
    });
    return list;
  }

  Future<String> upload({
    required String sellerId,
    required String productId,
    required Uint8List bytes,
    required String extension,
  }) async {
    final ext = _normalizeExtension(extension);
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final path = '$sellerId/$productId/$stamp.$ext';
    await _supabase.storage
        .from(productImagesBucket)
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(
            contentType: ext == 'png'
                ? 'image/png'
                : ext == 'webp'
                ? 'image/webp'
                : 'image/jpeg',
            upsert: false,
          ),
        );
    return path;
  }

  Future<void> replaceAll(String productId, List<String> orderedPaths) async {
    final paths = orderedPaths
        .map((String p) => p.trim())
        .where((String p) => p.isNotEmpty)
        .take(maxImages)
        .toList();
    await _supabase.from('product_images').delete().eq('product_id', productId);
    if (paths.isEmpty) return;
    await _supabase.from('product_images').insert(<Map<String, dynamic>>[
      for (int i = 0; i < paths.length; i++)
        <String, dynamic>{
          'product_id': productId,
          'path': paths[i],
          'is_main': i == 0,
          'position': i,
        },
    ]);
  }

  Future<void> removeFromStorage(Iterable<String> paths) async {
    final storagePaths = paths.where(isStorageImagePath).toList();
    if (storagePaths.isEmpty) return;
    try {
      await _supabase.storage.from(productImagesBucket).remove(storagePaths);
    } catch (_) {}
  }

  static String _normalizeExtension(String raw) {
    final ext = raw.toLowerCase().replaceAll('.', '').trim();
    if (ext == 'jpeg' || ext == 'jpg' || ext.isEmpty) return 'jpg';
    if (ext == 'png' || ext == 'webp') return ext;
    return 'jpg';
  }
}
