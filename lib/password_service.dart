import 'package:material_ui/material_ui.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:traccar_client/l10n/app_localizations.dart';
import 'package:traccar_client/preferences.dart';

class PasswordService {
  static final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  static Future<void> migrate() async {
    final oldPassword = await _secureStorage.read(key: Preferences.password);
    if (oldPassword == null) return;
    await Preferences.instance.setString(Preferences.password, oldPassword);
    await _secureStorage.delete(key: Preferences.password);
  }

  static Future<bool> authenticate(BuildContext context) async {
    final storedPassword = Preferences.instance.getString(Preferences.password);
    if (storedPassword == null || storedPassword.isEmpty) return true;
    bool? result;
    if (context.mounted) {
      result = await showDialog<bool>(
        context: context,
        builder: (context) => _PasswordDialog(storedPassword: storedPassword),
      );
    }
    if (result == false && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.passwordError)),
      );
    }
    return result == true;
  }

  static Future<void> setPassword(String password) async {
    if (password.isNotEmpty) {
      await Preferences.instance.setString(Preferences.password, password);
    } else {
      await Preferences.instance.remove(Preferences.password);
    }
  }
}

class _PasswordDialog extends StatefulWidget {
  const _PasswordDialog({required this.storedPassword});

  final String storedPassword;

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      content: TextField(
        controller: _controller,
        autofocus: true,
        obscureText: true,
        decoration: InputDecoration(labelText: AppLocalizations.of(context)!.passwordLabel),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppLocalizations.of(context)!.cancelButton),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, widget.storedPassword == _controller.text),
          child: Text(AppLocalizations.of(context)!.okButton),
        ),
      ],
    );
  }
}
