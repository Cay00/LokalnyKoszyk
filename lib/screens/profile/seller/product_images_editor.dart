import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lokalny_koszyk/core/themes/app_theme.dart';
import 'package:lokalny_koszyk/widgets/common/app_notification.dart';
import 'package:lokalny_koszyk/widgets/common/product_photo.dart';

class ProductImageDraft {
  const ProductImageDraft.saved(String this.path)
    : bytes = null,
      extension = null;

  const ProductImageDraft.local({
    required Uint8List this.bytes,
    required String this.extension,
  }) : path = null;

  final String? path;
  final Uint8List? bytes;
  final String? extension;

  bool get isLocal => bytes != null;
}

class ProductImagesEditor extends StatelessWidget {
  const ProductImagesEditor({
    super.key,
    required this.images,
    required this.onChanged,
    this.maxImages = 3,
    this.enabled = true,
  });

  final List<ProductImageDraft> images;
  final ValueChanged<List<ProductImageDraft>> onChanged;
  final int maxImages;
  final bool enabled;

  static const double _tileSize = 96;

  Future<void> _add(BuildContext context) async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Wybierz z galerii'),
              onTap: () => Navigator.of(sheetContext).pop('gallery'),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Zrób zdjęcie'),
              onTap: () => Navigator.of(sheetContext).pop('camera'),
            ),
            ListTile(
              leading: const Icon(Icons.link),
              title: const Text('Wklej adres URL zdjęcia'),
              onTap: () => Navigator.of(sheetContext).pop('url'),
            ),
          ],
        ),
      ),
    );
    if (choice == null || !context.mounted) return;
    if (choice == 'url') {
      final url = await _askForUrl(context);
      if (url == null || !context.mounted) return;
      onChanged(<ProductImageDraft>[...images, ProductImageDraft.saved(url)]);
      return;
    }
    try {
      final file = await ImagePicker().pickImage(
        source: choice == 'camera' ? ImageSource.camera : ImageSource.gallery,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 82,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!context.mounted) return;
      final name = file.name.toLowerCase();
      final dot = name.lastIndexOf('.');
      final ext = dot >= 0 ? name.substring(dot + 1) : 'jpg';
      onChanged(<ProductImageDraft>[
        ...images,
        ProductImageDraft.local(bytes: bytes, extension: ext),
      ]);
    } catch (e) {
      if (!context.mounted) return;
      showAppNotification(context, 'Nie udało się wczytać zdjęcia: $e');
    }
  }

  Future<String?> _askForUrl(BuildContext context) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Adres URL zdjęcia'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(hintText: 'https://…'),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Anuluj'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: const Text('Dodaj'),
          ),
        ],
      ),
    );
    controller.dispose();
    final url = result?.trim() ?? '';
    final uri = Uri.tryParse(url);
    if (uri == null || !(uri.scheme == 'http' || uri.scheme == 'https')) {
      if (url.isNotEmpty && context.mounted) {
        showAppNotification(context, 'Podaj poprawny adres zaczynający się od https://');
      }
      return null;
    }
    return url;
  }

  Future<void> _openActions(BuildContext context, int index) async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (index != 0)
              ListTile(
                leading: const Icon(Icons.star_outline),
                title: const Text('Ustaw jako główne'),
                onTap: () => Navigator.of(sheetContext).pop('main'),
              ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: const Text('Usuń zdjęcie'),
              onTap: () => Navigator.of(sheetContext).pop('delete'),
            ),
          ],
        ),
      ),
    );
    if (choice == null) return;
    final next = <ProductImageDraft>[...images];
    final item = next.removeAt(index);
    if (choice == 'main') next.insert(0, item);
    onChanged(next);
  }

  Widget _thumb(ProductImageDraft draft) {
    if (draft.bytes != null) {
      return Image.memory(draft.bytes!, fit: BoxFit.cover);
    }
    return ProductPhoto(path: draft.path, cacheWidth: 300);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text('Zdjęcia (${images.length}/$maxImages)', style: AppTypography.caption),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (int i = 0; i < images.length; i++)
              Semantics(
                button: true,
                label: i == 0 ? 'Zdjęcie główne' : 'Zdjęcie ${i + 1}',
                child: GestureDetector(
                  onTap: enabled ? () => _openActions(context, i) : null,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: SizedBox(
                      width: _tileSize,
                      height: _tileSize,
                      child: Stack(
                        fit: StackFit.expand,
                        children: <Widget>[
                          _thumb(images[i]),
                          if (i == 0)
                            Positioned(
                              left: 4,
                              top: 4,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.accent,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  'Główne',
                                  style: AppTypography.tinyCaptionDark,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            if (images.length < maxImages)
              Semantics(
                button: true,
                label: 'Dodaj zdjęcie',
                child: InkWell(
                  onTap: enabled ? () => _add(context) : null,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: Container(
                    width: _tileSize,
                    height: _tileSize,
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: AppColors.textTertiary),
                    ),
                    child: const Icon(
                      Icons.add_a_photo_outlined,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Pierwsze zdjęcie jest główne. Dotknij zdjęcia, aby je usunąć lub ustawić jako główne.',
          style: AppTypography.caption,
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}
