import 'dart:convert';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// Picks one small JPEG or PNG and reports it with its picking state.
class PictureField extends StatefulWidget {
  const PictureField(this.onChanged, {super.key});
  final void Function(String? image, bool picking) onChanged;
  @override
  State<PictureField> createState() => _PictureFieldState();
}

class _PictureFieldState extends State<PictureField> {
  String? image;
  bool picking = false, imageError = false;

  Future<void> pick() async {
    setState(() => picking = true);
    widget.onChanged(image, true);
    try {
      final choice = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 720,
        maxHeight: 720,
        imageQuality: 60,
        requestFullMetadata: false,
      );
      if (choice == null) return;
      final data = await choice.readAsBytes();
      if (!mounted) return;
      final known =
          data.length > 8 &&
          (data[0] == 255 && data[1] == 216 || data[0] == 137 && data[1] == 80);
      imageError = data.length > 60000 || !known;
      image = imageError ? null : base64Encode(data);
    } catch (_) {
      imageError = true;
      image = null;
    } finally {
      if (mounted) {
        setState(() => picking = false);
        widget.onChanged(image, false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          onPressed: picking ? null : pick,
          icon: const Icon(Icons.image_outlined),
          label: Text(s.ddImage),
        ),
        if (imageError) Text(s.classImageError),
        if (image != null) ...[
          Image.memory(
            base64Decode(image!),
            height: 110,
            errorBuilder: (_, _, _) => Text(s.classImageError),
          ),
          TextButton(
            onPressed: () {
              setState(() => image = null);
              widget.onChanged(null, false);
            },
            child: Text(s.ddRemove),
          ),
        ],
      ],
    );
  }
}
