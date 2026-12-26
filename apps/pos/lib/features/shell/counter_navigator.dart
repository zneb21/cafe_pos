import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The screens beside the side bar. Dialogs and sheets lie over everything
/// on the app's own navigator instead.
final counterNavigatorProvider = Provider((_) => GlobalKey<NavigatorState>());

NavigatorState counterNavigator(BuildContext context, WidgetRef ref) =>
    ref.read(counterNavigatorProvider).currentState ?? Navigator.of(context);

/// Closes everything on top of the register.
void backToRegister(BuildContext context, WidgetRef ref) {
  Navigator.of(context, rootNavigator: true).popUntil((r) => r.isFirst);
  ref.read(counterNavigatorProvider).currentState?.popUntil((r) => r.isFirst);
}

/// Whether nothing lies on top of the screen [context] is on: no other
/// screen, and no dialog or sheet.
bool isOnTop(BuildContext context) {
  if (!(ModalRoute.of(context)?.isCurrent ?? true)) return false;
  final outer = Navigator.maybeOf(context)?.context;
  return outer == null || (ModalRoute.of(outer)?.isCurrent ?? true);
}
