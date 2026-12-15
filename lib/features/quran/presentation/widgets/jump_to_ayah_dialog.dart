import 'package:material_ui/material_ui.dart';
import 'package:nurani/app/l10n.dart';
import 'package:nurani/features/quran/domain/jump_to_ayah_validator.dart';
import 'package:nurani/features/quran/domain/quran_models.dart';

class JumpTarget {
  const JumpTarget({
    required this.surahId,
    required this.ayahNumber,
  });

  final int surahId;
  final int ayahNumber;
}

/// Dialog Q-04: pilih surah lalu nomor ayat; nomor di luar rentang ditolak dengan pesan.
Future<JumpTarget?> showJumpToAyahDialog({
  required BuildContext context,
  required List<Surah> surahs,
  int? initialSurahId,
}) {
  return showDialog<JumpTarget>(
    context: context,
    builder: (context) => _JumpToAyahDialog(
      surahs: surahs,
      initialSurahId: initialSurahId,
    ),
  );
}

class _JumpToAyahDialog extends StatefulWidget {
  const _JumpToAyahDialog({
    required this.surahs,
    this.initialSurahId,
  });

  final List<Surah> surahs;
  final int? initialSurahId;

  @override
  State<_JumpToAyahDialog> createState() => _JumpToAyahDialogState();
}

class _JumpToAyahDialogState extends State<_JumpToAyahDialog> {
  late Surah _selectedSurah;
  final TextEditingController _ayahController = TextEditingController();
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _selectedSurah = widget.surahs.firstWhere(
      (s) => s.id == widget.initialSurahId,
      orElse: () => widget.surahs.first,
    );
  }

  @override
  void dispose() {
    _ayahController.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = context.l10n;
    final result = validateJumpToAyah(
      surah: _selectedSurah,
      rawAyahInput: _ayahController.text,
    );
    if (!result.isValid) {
      setState(() {
        _errorText = switch (result.error!) {
          JumpValidationError.empty => l10n.jumpErrorEmpty,
          JumpValidationError.invalidNumber => l10n.jumpErrorInvalid,
          JumpValidationError.outOfRange =>
            l10n.jumpErrorOutOfRange(_selectedSurah.ayahCount),
        };
      });
      return;
    }

    Navigator.of(context).pop(
      JumpTarget(
        surahId: _selectedSurah.id,
        ayahNumber: result.ayahNumber!,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AlertDialog(
      title: Text(l10n.jumpToAyahTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<int>(
            initialValue: _selectedSurah.id,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: l10n.selectSurahLabel,
              border: const OutlineInputBorder(),
            ),
            items: [
              for (final surah in widget.surahs)
                DropdownMenuItem<int>(
                  value: surah.id,
                  child: Text(
                    '${surah.id}. ${surah.nameLatin} (${surah.ayahCount})',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (value) {
              if (value == null) return;
              setState(() {
                _selectedSurah = widget.surahs.firstWhere((s) => s.id == value);
                _errorText = null;
              });
            },
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _ayahController,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            onChanged: (_) {
              if (_errorText != null) {
                setState(() => _errorText = null);
              }
            },
            decoration: InputDecoration(
              labelText: l10n.ayahNumberLabel,
              hintText: l10n.ayahRangeHint(_selectedSurah.ayahCount),
              errorText: _errorText,
              border: const OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancelAction),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(l10n.jumpAction),
        ),
      ],
    );
  }
}
