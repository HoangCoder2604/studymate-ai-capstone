import '../../core/l10n/study_localizations.dart';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/study_providers.dart';

class NoteImages extends ConsumerWidget {
  const NoteImages({super.key, required this.noteId});

  final String noteId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final images = ref.watch(noteImagesProvider(noteId)).valueOrNull;
    if (images == null || images.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr("Ảnh đính kèm"),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final image in images)
                NoteImageTile(
                  bytes: image.bytes,
                  caption: image.bytes == null
                      ? context.tr("Chờ tải ảnh")
                      : image.uploaded
                      ? context.tr("Đã lưu trên máy")
                      : context.tr("Chờ tải lên"),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class NoteImageTile extends StatelessWidget {
  const NoteImageTile({
    super.key,
    required this.bytes,
    this.caption,
    this.onRemove,
  });

  final Uint8List? bytes;
  final String? caption;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final data = bytes;
    return SizedBox(
      width: 140,
      child: Column(
        children: [
          Stack(
            children: [
              Material(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(10),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: data == null
                      ? null
                      : () => showDialog<void>(
                          context: context,
                          builder: (_) => Dialog(
                            child: InteractiveViewer(
                              child: Image.memory(data, fit: BoxFit.contain),
                            ),
                          ),
                        ),
                  child: SizedBox(
                    width: 140,
                    height: 100,
                    child: data == null
                        ? const Icon(Icons.image_outlined)
                        : Image.memory(
                            data,
                            fit: BoxFit.cover,
                            cacheWidth: 280,
                            semanticLabel: context.tr("Ảnh đính kèm"),
                            errorBuilder: (_, __, ___) =>
                                const Icon(Icons.broken_image_outlined),
                          ),
                  ),
                ),
              ),
              if (onRemove != null)
                Positioned(
                  top: 0,
                  right: 0,
                  child: IconButton.filled(
                    tooltip: context.tr("Bỏ ảnh đã chọn"),
                    onPressed: onRemove,
                    icon: const Icon(Icons.close, size: 18),
                  ),
                ),
            ],
          ),
          if (caption != null)
            Text(caption!, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
