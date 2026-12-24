import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../common/format.dart';
import '../../common/problem.dart';
import '../settings/settings_providers.dart';
import 'customer_editor.dart';
import 'customer_picker.dart';
import 'customer_providers.dart';
import 'customer_screen.dart';
import 'vouchers_screen.dart';

/// The regulars, found by name or number.
class CustomersScreen extends ConsumerStatefulWidget {
  const CustomersScreen({super.key});

  @override
  ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends ConsumerState<CustomersScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _open(Widget screen) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final customers = ref.watch(customersProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Customers'),
        actions: [
          BarAction(
            icon: Icons.card_giftcard,
            label: 'Gift vouchers',
            onPressed: () => _open(const VouchersScreen()),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _open(const CustomerEditor()),
        icon: const Icon(Icons.person_add_alt),
        label: const Text('Add a regular'),
      ),
      body: customers.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => LoadProblem(
          'Could not load the customers.',
          error: e,
          stack: s,
          onRetry: () => ref.invalidate(customersProvider),
        ),
        data: (all) => all.isEmpty
            ? const EmptyNote(
                title: 'No regulars yet',
                body:
                    'Save the people who come often, with their yes. Their '
                    'usual, their stamps and their allergies then show up by '
                    'themselves on the order.',
              )
            : _list(context, findCustomers(all, _search.text)),
      ),
    );
  }

  Widget _list(BuildContext context, List<CustomerCard> found) {
    final needed = ref.watch(cafeSettingsProvider).value?.stampsNeeded ?? 0;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(NahumSpace.md),
              child: TextField(
                controller: _search,
                decoration: const InputDecoration(
                  labelText: 'Name or phone number',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            Expanded(
              child: ListView.builder(
                // Room for the button floating over the list.
                padding: const EdgeInsets.only(bottom: 96),
                itemCount: found.isEmpty ? 1 : found.length,
                itemBuilder: (context, i) {
                  if (found.isEmpty) {
                    return const EmptyNote(title: 'Nobody by that name');
                  }
                  final c = found[i];
                  return ListTile(
                    title: Text(c.customer.name, style: text.titleMedium),
                    subtitle: Text(
                      [
                        if (c.lastVisit == null)
                          'No orders yet'
                        else
                          'Last here ${formatDay(c.lastVisit!)}',
                        if (needed > 0 && c.stamps > 0)
                          c.stamps >= needed
                              ? 'Free drink ready'
                              : '${c.stamps} of $needed stamps',
                        if (c.credit > Money.zero)
                          '${c.credit.format()} credit',
                      ].join('  ·  '),
                    ),
                    trailing: c.owed > Money.zero
                        ? Text(
                            'Owes ${c.owed.format()}',
                            style: text.titleSmall!.tabular.copyWith(
                              color: scheme.error,
                            ),
                          )
                        : const Icon(Icons.chevron_right),
                    onTap: () => _open(CustomerScreen(id: c.customer.id)),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
