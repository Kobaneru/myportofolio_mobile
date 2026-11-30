import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

/// Ensures the user is authenticated, pushing [LoginScreen] when needed.
Future<bool> ensureLoggedIn(BuildContext context) async {
  if (context.read<AuthState>().isLoggedIn) {
    return true;
  }
  final loggedIn = await Navigator.push<bool>(
    context,
    MaterialPageRoute<bool>(builder: (_) => const LoginScreen()),
  );

  return loggedIn ?? false;
}

Future<void> logoutAndNotify(BuildContext context) async {
  final auth = context.read<AuthState>();
  final message = auth.isLoggedIn
      ? await auth.logout()
            ? 'Berhasil logout!'
            : 'Sesi lokal dihapus. Logout di server belum terkonfirmasi.'
      : 'Kamu belum login.';
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
