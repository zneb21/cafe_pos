import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../common/forms.dart';
import '../day/day_providers.dart';
import '../history/history_screen.dart';
import '../money/money_screen.dart';
import '../queue/queue_providers.dart';
import '../queue/queue_screen.dart';
import '../recovery/recovery.dart';
import '../register/register_screen.dart';
import '../settings/settings_providers.dart';
import '../staff/staff_providers.dart';
import '../tables/tables_screen.dart';
import '../register/checkout.dart';
import '../unpaid/unpaid_screen.dart';
import 'counter_navigator.dart';
import 'more_screen.dart';
import 'new_version.dart';

/// Screens at least this wide have the bar at the side; phones have it
/// along the bottom.
const double sideBarFrom = 760;
const double sideBarWidth = 80;

/// Where the bar can take you. The rest is one tap further, under More.
enum CounterPlace {
  sell('Sell', Icons.point_of_sale_outlined, Icons.point_of_sale),
  queue('Queue', Icons.coffee_maker_outlined, Icons.coffee_maker),
  unpaid('Unpaid', Icons.receipt_long_outlined, Icons.receipt_long),
  tables('Tables', Icons.table_restaurant_outlined, Icons.table_restaurant),
  orders('Orders', Icons.history, Icons.history),
  money('Money', Icons.payments_outlined, Icons.payments),
  more('More', Icons.apps_outlined, Icons.apps);

  const CounterPlace(this.label, this.icon, this.selectedIcon);

  final String label;
  final IconData icon;
  final IconData selectedIcon;

  /// What a phone has room for.
  static const onPhones = [sell, queue, unpaid, orders, more];

  Widget get screen => switch (this) {
    sell => const RegisterScreen(),
    queue => const QueueScreen(),
    unpaid => const UnpaidScreen(),
    tables => const TablesScreen(),
    orders => const HistoryScreen(),
    money => const MoneyScreen(),
    more => const MoreScreen(),
  };
}

/// True on a normal shift: signed in, set up, and the day open.
final _onShiftProvider = Provider<bool>((ref) {
  final me = ref.watch(currentStaffProvider);
  if (me == null) return false;
  if (me.role == StaffRole.owner) {
    final done = ref.watch(cafeSettingsProvider).value?.setupDone ?? false;
    if (!done || (ref.watch(offerCodeProvider).value ?? false)) return false;
  }
  final day = ref.watch(todayRowProvider).value;
  return day != null && day.closedAt == null;
});

/// The register with a bar that stays put on every screen, so any place is
/// one or two taps from any other.
class CounterShell extends ConsumerStatefulWidget {
  const CounterShell({super.key});

  @override
  ConsumerState<CounterShell> createState() => _CounterShellState();
}

class _CounterShellState extends ConsumerState<CounterShell> {
  late final _watcher = _PlaceWatcher(_moved);
  CounterPlace _place = CounterPlace.sell;

  void _moved(CounterPlace place) {
    if (place == _place) return;
    // Screens also come and go while a frame is being built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _place = _watcher.place);
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  Future<void> _go(CounterPlace place) async {
    if (_watcher.unsaved && !await askToLeave(context)) return;
    if (!mounted) return;
    final navigator = ref.read(counterNavigatorProvider).currentState!;
    if (place == CounterPlace.sell) {
      navigator.popUntil((r) => r.isFirst);
      return;
    }
    navigator.pushAndRemoveUntil(
      PageRouteBuilder<void>(
        settings: RouteSettings(name: place.name),
        transitionDuration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : NahumMotion.fast,
        reverseTransitionDuration: Duration.zero,
        pageBuilder: (_, _, _) => place.screen,
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
      (r) => r.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final onShift = ref.watch(_onShiftProvider);
    final side = onShift && media.size.width >= sideBarFrom;
    // The keyboard needs the room more than the bar does.
    final bottom =
        onShift &&
        !side &&
        media.viewInsets.bottom == 0 &&
        media.size.width > 0;

    final screens = NavigatorPopHandler<Object?>(
      onPopWithResult: (_) =>
          ref.read(counterNavigatorProvider).currentState?.maybePop(),
      child: Navigator(
        key: ref.watch(counterNavigatorProvider),
        observers: [_watcher],
        onGenerateRoute: (_) =>
            MaterialPageRoute<void>(builder: (_) => const RegisterScreen()),
      ),
    );

    // Screens lay themselves out for the space they really have.
    final fitted = Expanded(
      child: MediaQuery(
        data: media
            .removePadding(removeLeft: side, removeBottom: bottom)
            .copyWith(
              size: Size(
                media.size.width - (side ? sideBarWidth : 0),
                media.size.height,
              ),
            ),
        child: NewVersionNote(
          mayLeave: () async => !_watcher.unsaved || await askToLeave(context),
          child: screens,
        ),
      ),
    );

    return Material(
      color: NahumLook.of(context).board,
      child: side
          ? Row(
              children: [
                _SideBar(place: _place, onGo: _go),
                fitted,
              ],
            )
          : Column(
              children: [
                fitted,
                if (bottom) _BottomBar(place: _place, onGo: _go),
              ],
            ),
    );
  }
}

/// Knows which of the bar's places the open screens belong to.
class _PlaceWatcher extends NavigatorObserver {
  _PlaceWatcher(this.onMoved);

  final ValueChanged<CounterPlace> onMoved;
  final _open = <Route<Object?>>[];

  CounterPlace get place =>
      _open
          .map((r) => CounterPlace.values.asNameMap()[r.settings.name])
          .nonNulls
          .firstOrNull ??
      CounterPlace.sell;

  /// Whether an open screen has something typed in it that would be lost.
  bool get unsaved =>
      _open.any((r) => r.popDisposition == RoutePopDisposition.doNotPop);

  void _changed() => onMoved(place);

  @override
  void didPush(Route<Object?> route, Route<Object?>? previousRoute) {
    _open.add(route);
    _changed();
  }

  @override
  void didPop(Route<Object?> route, Route<Object?>? previousRoute) {
    _open.remove(route);
    _changed();
  }

  @override
  void didRemove(Route<Object?> route, Route<Object?>? previousRoute) {
    _open.remove(route);
    _changed();
  }

  @override
  void didReplace({Route<Object?>? newRoute, Route<Object?>? oldRoute}) {
    final at = oldRoute == null ? -1 : _open.indexOf(oldRoute);
    if (at >= 0) _open.removeAt(at);
    if (newRoute != null) _open.insert(at < 0 ? _open.length : at, newRoute);
    _changed();
  }
}

class _SideBar extends ConsumerWidget {
  const _SideBar({required this.place, required this.onGo});

  final CounterPlace place;
  final ValueChanged<CounterPlace> onGo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final look = NahumLook.of(context);
    final role = ref.watch(currentStaffProvider)?.role;
    return Container(
      width: sideBarWidth,
      decoration: BoxDecoration(
        color: look.board,
        border: Border(right: BorderSide(color: look.boardFrame)),
      ),
      child: SafeArea(
        right: false,
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    children: [
                      const SizedBox(height: NahumSpace.sm),
                      for (final p in CounterPlace.values)
                        if (p != CounterPlace.money ||
                            (role?.canSeeMoney ?? false))
                          _BarItem(
                            place: p,
                            selected: p == place,
                            onTap: () => onGo(p),
                          ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: NahumSpace.sm),
                    child: IconButton(
                      tooltip: 'Lock the register',
                      onPressed: ref.read(currentStaffProvider.notifier).lock,
                      icon: const Icon(Icons.lock_outline),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.place, required this.onGo});

  final CounterPlace place;
  final ValueChanged<CounterPlace> onGo;

  @override
  Widget build(BuildContext context) {
    final look = NahumLook.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: look.board,
        border: Border(top: BorderSide(color: look.boardFrame)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            for (final p in CounterPlace.onPhones)
              Expanded(
                child: _BarItem(
                  place: p,
                  selected:
                      p == place ||
                      // Places a phone keeps under More.
                      (p == CounterPlace.more &&
                          !CounterPlace.onPhones.contains(place)),
                  onTap: () => onGo(p),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BarItem extends ConsumerWidget {
  const _BarItem({
    required this.place,
    required this.selected,
    required this.onTap,
  });

  final CounterPlace place;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final waiting = switch (place) {
      CounterPlace.queue =>
        (ref.watch(prepQueueProvider).value ?? const <Order>[])
            .where((o) => o.prepStage != PrepStage.ready)
            .length,
      CounterPlace.unpaid =>
        (ref.watch(unpaidOrdersProvider).value ?? const <Order>[]).length,
      _ => 0,
    };
    final ink = selected ? scheme.onPrimary : scheme.onSurface;
    return Pressable(
      onTap: onTap,
      selected: selected,
      semanticLabel: waiting == 0
          ? place.label
          : '${place.label}, $waiting waiting',
      borderRadius: const BorderRadius.all(NahumRadius.small),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
        constraints: const BoxConstraints(minHeight: NahumTargets.register),
        decoration: BoxDecoration(
          color: selected ? scheme.primary : null,
          borderRadius: const BorderRadius.all(NahumRadius.small),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Badge(
              isLabelVisible: waiting > 0,
              backgroundColor: selected ? scheme.onPrimary : null,
              textColor: selected ? scheme.primary : null,
              label: Text('$waiting'),
              child: Icon(
                selected ? place.selectedIcon : place.icon,
                color: ink,
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                place.label,
                style: Theme.of(
                  context,
                ).textTheme.labelMedium!.copyWith(color: ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
