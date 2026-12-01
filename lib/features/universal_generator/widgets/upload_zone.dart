import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// A picked PDF file with its raw bytes for web upload.
class PdfFileEntry {
  final String name;
  final int size;
  final Uint8List bytes;

  const PdfFileEntry({
    required this.name,
    required this.size,
    required this.bytes,
  });
}

/// Drag-and-drop styled upload zone for selecting PDF files.
///
/// Mirrors the `.upload-zone` component from the original HTML.
class UploadZone extends StatefulWidget {
  final List<PdfFileEntry> files;
  final ValueChanged<List<PdfFileEntry>> onFilesChanged;

  const UploadZone({
    super.key,
    required this.files,
    required this.onFilesChanged,
  });

  @override
  State<UploadZone> createState() => _UploadZoneState();
}

class _UploadZoneState extends State<UploadZone> {
  bool _isDragging = false;

  Future<void> _pickFiles() async {
    // 1. Updated method call (removes .platform, allowMultiple, and withData)
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    // 2. Result is now directly a List<PlatformFile>, so we check isEmpty
    if (result.isEmpty) return;

    final newFiles = <PdfFileEntry>[];
    
    // 3. Iterate directly over the result list
    // for (final file in result) {
    //   // 4. Asynchronously read the bytes (replaces withData: true)
    //   final bytes = await file.readAsBytes();
      
    //   // Avoid duplicates by name
    //   final alreadyExists =
    //       widget.files.any((existing) => existing.name == file.name);
          
    //   if (!alreadyExists) {
    //     newFiles.add(PdfFileEntry(
    //       name: file.name,
    //       size: file.size,
    //       bytes: bytes, // Use the bytes we awaited above
    //     ));
    //   }
    // }

    for (final file in result) {
      final bytes = await file.readAsBytes();
      
      // Avoid duplicates by name
      final alreadyExists =
          widget.files.any((existing) => existing.name == file.name);
          
      if (!alreadyExists) {
        newFiles.add(PdfFileEntry(
          name: file.name,
          size: await file.length(), // <--- CHANGED FROM file.size
          bytes: bytes, 
        ));
      }
    }

    if (newFiles.isNotEmpty) {
      widget.onFilesChanged([...widget.files, ...newFiles]);
    }
  }

  void _removeFile(int index) {
    final updated = List<PdfFileEntry>.from(widget.files)..removeAt(index);
    widget.onFilesChanged(updated);
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1048576) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / 1048576).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Drop zone
        MouseRegion(
          onEnter: (_) => setState(() => _isDragging = true),
          onExit: (_) => setState(() => _isDragging = false),
          child: GestureDetector(
            onTap: _pickFiles,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
              decoration: BoxDecoration(
                border: Border.all(
                  color: _isDragging ? AppColors.accent : AppColors.border,
                  width: 1.5,
                  strokeAlign: BorderSide.strokeAlignInside,
                ),
                borderRadius: BorderRadius.circular(10),
                color: _isDragging
                    ? AppColors.accent.withValues(alpha: 0.05)
                    : Colors.transparent,
                boxShadow: _isDragging
                    ? [
                        BoxShadow(
                          color: AppColors.accentGlow,
                          blurRadius: 16,
                          spreadRadius: 0,
                        ),
                      ]
                    : null,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('📄', style: TextStyle(fontSize: 22)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RichText(
                          text: TextSpan(
                            style: TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textSecondary,
                              fontFamily:
                                  Theme.of(context).textTheme.bodyMedium?.fontFamily,
                            ),
                            children: const [
                              TextSpan(text: 'Drop PDF here, or '),
                              TextSpan(
                                text: 'browse',
                                style: TextStyle(
                                  color: AppColors.accentLight,
                                  fontWeight: FontWeight.w600,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Supports any PDF • Max 50MB',
                          style: TextStyle(
                            fontSize: 10.5,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // File list
        if (widget.files.isNotEmpty) ...[
          const SizedBox(height: 8),
          ...List.generate(widget.files.length, (i) {
            final file = widget.files[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: _FileItem(
                name: file.name,
                size: _formatSize(file.size),
                onRemove: () => _removeFile(i),
              ),
            );
          }),
        ],
      ],
    );
  }
}

/// A single file entry row in the uploaded files list.
class _FileItem extends StatelessWidget {
  final String name;
  final String size;
  final VoidCallback onRemove;

  const _FileItem({
    required this.name,
    required this.size,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.06),
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.12),
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Text('📄', style: TextStyle(fontSize: 14)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              name,
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.textPrimary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            size,
            style: const TextStyle(
              fontSize: 10.5,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(width: 6),
          InkWell(
            onTap: onRemove,
            borderRadius: BorderRadius.circular(4),
            child: const Padding(
              padding: EdgeInsets.all(2),
              child: Text(
                '✕',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
