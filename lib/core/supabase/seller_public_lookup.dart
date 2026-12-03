import 'package:lokalny_koszyk/core/formatting/entity_keys.dart';
import 'package:lokalny_koszyk/core/supabase/supabase_client.dart';

/// Minimalne dane sprzedawcy do UI (klucz mapy = [normalizeUuidKey] na `sellers.id`).
class SellerPublicInfo {
  const SellerPublicInfo({
    required this.name,
    required this.isVerified,
    this.logoImage,
  });

  final String name;
  final bool isVerified;
  final String? logoImage;
}

/// Pobiera sprzedawców z `public.sellers`: najpierw [inFilter], potem pojedyncze [.eq]
/// dla brakujących (obejście problemów z listą UUID w PostgREST).
Future<Map<String, SellerPublicInfo>> fetchSellerPublicByIds(
  Set<String> rawSellerIds,
) async {
  final trimmed = rawSellerIds
      .map((String s) => s.trim())
      .where((String s) => s.isNotEmpty)
      .toSet();
  if (trimmed.isEmpty) return <String, SellerPublicInfo>{};

  final byNorm = <String, SellerPublicInfo>{};

  Future<void> absorbRows(dynamic rows) async {
    if (rows is! List<dynamic>) return;
    for (final dynamic r in rows) {
      final m = Map<String, dynamic>.from(r as Map);
      final k = normalizeUuidKey((m['id'] ?? '').toString());
      final n = (m['name'] ?? '').toString().trim();
      if (k.isEmpty || n.isEmpty) continue;
      byNorm[k] = SellerPublicInfo(
        name: n,
        isVerified: m['is_verified'] == true,
        logoImage: m['logo_image']?.toString(),
      );
    }
  }

  try {
    final batch = await supabase
        .from('sellers')
        .select('id, name, is_verified, logo_image')
        .inFilter('id', trimmed.toList())
        .isFilter('deleted_at', null);
    await absorbRows(batch);
  } catch (_) {}

  for (final String raw in trimmed) {
    final k = normalizeUuidKey(raw);
    if (k.isEmpty || byNorm.containsKey(k)) continue;
    try {
      final row = await supabase
          .from('sellers')
          .select('id, name, is_verified, logo_image')
          .eq('id', raw)
          .isFilter('deleted_at', null)
          .maybeSingle();
      if (row == null) continue;
      final m = Map<String, dynamic>.from(row as Map);
      final n = (m['name'] ?? '').toString().trim();
      if (n.isEmpty) continue;
      byNorm[k] = SellerPublicInfo(
        name: n,
        isVerified: m['is_verified'] == true,
        logoImage: m['logo_image']?.toString(),
      );
    } catch (_) {}
  }

  return byNorm;
}

/// Nazwa sprzedawcy, gdy etykieta na produkcie jest jeszcze placeholderem.
Future<String?> resolveSellerDisplayName({
  required String productId,
  required String? sellerId,
  required String currentProducerLabel,
}) async {
  final label = currentProducerLabel.trim();
  if (label.isNotEmpty &&
      label != 'Sprzedawca' &&
      !label.startsWith('Sprzedawca ·')) {
    return null;
  }

  var rawSid = sellerId?.trim() ?? '';
  if (rawSid.isEmpty) {
    final pid = productId.trim();
    if (pid.isEmpty) return null;
    try {
      final row = await supabase
          .from('products')
          .select('seller_id')
          .eq('product_id', pid)
          .maybeSingle();
      rawSid = (row?['seller_id'] ?? '').toString().trim();
    } catch (_) {
      return null;
    }
  }
  if (rawSid.isEmpty) return null;

  final byNorm = await fetchSellerPublicByIds({rawSid});
  final name = byNorm[normalizeUuidKey(rawSid)]?.name.trim() ?? '';
  return name.isEmpty ? null : name;
}
