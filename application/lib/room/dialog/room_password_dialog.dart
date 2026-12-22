import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../common/app_strings.dart';
import '../theme/room_theme.dart';
import 'room_dialog.dart';

class RoomPasswordDialog extends StatefulWidget {
  const RoomPasswordDialog({super.key, required this.theme, required this.wrongPassword});

  final RoomPreTheme theme;
  final bool wrongPassword;

  @override
  State<RoomPasswordDialog> createState() => _RoomPasswordDialogState();
}

class _RoomPasswordDialogState extends State<RoomPasswordDialog> {
  final TextEditingController _controller = TextEditingController();
  bool _obscure = true;
  bool _isEmpty = false;
  late bool _wrongPassword = widget.wrongPassword;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final value = _controller.text.trim();
    if (value.isEmpty) {
      setState(() => _isEmpty = true);
      return;
    }
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final error = _isEmpty
        ? AppStrings.of(context, 'roomPasswordHint')
        : _wrongPassword
            ? AppStrings.of(context, 'roomPasswordWrong')
            : null;
    final borderColor = error != null ? RoomPreTheme.danger : theme.border;

    return RoomDialog(
      theme: theme,
      title: AppStrings.of(context, 'roomPasswordTitle'),
      maxWidth: 420,
      bodyTopSpacing: 16,
      cancelText: AppStrings.of(context, 'cancel'),
      onCancel: () => Navigator.of(context).pop(),
      confirmText: AppStrings.of(context, 'roomJoinAction'),
      onConfirm: _submit,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 44,
            child: TextField(
              controller: _controller,
              autofocus: true,
              obscureText: _obscure,
              maxLength: 6,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: TextStyle(fontSize: 15, color: theme.foregroundPrimary),
              cursorColor: RoomPreTheme.accent,
              onChanged: (_) => setState(() {
                _isEmpty = false;
                _wrongPassword = false;
              }),
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                counterText: '',
                hintText: AppStrings.of(context, 'roomPasswordHint'),
                hintStyle: TextStyle(fontSize: 14, color: theme.foregroundTertiary),
                filled: true,
                fillColor: theme.isLight ? theme.surface : theme.surfaceSecondary,
                contentPadding: const EdgeInsets.symmetric(vertical: 11),
                prefixIcon: const SizedBox(width: 40),
                prefixIconConstraints: const BoxConstraints(minWidth: 40, maxWidth: 40),
                suffixIconConstraints: const BoxConstraints(minWidth: 40, maxWidth: 40),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: borderColor),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: borderColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: error != null ? RoomPreTheme.danger : RoomPreTheme.accent, width: 1.5),
                ),
                suffixIcon: IconButton(
                  padding: EdgeInsets.zero,
                  icon: Icon(
                    _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    size: 18,
                    color: theme.foregroundSecondary,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
            ),
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                error,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: RoomPreTheme.danger),
              ),
            ),
        ],
      ),
    );
  }
}
