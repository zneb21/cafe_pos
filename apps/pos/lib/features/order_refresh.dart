import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'cakes/cake_providers.dart';
import 'customers/customer_providers.dart';
import 'shelf/shelf_providers.dart';
import 'day/day_providers.dart';
import 'history/history_providers.dart';
import 'money/money_providers.dart';
import 'payments/payment_photos.dart';
import 'queue/queue_providers.dart';
import 'register/checkout.dart';
import 'register/quick_picks.dart';
import 'reports/report_providers.dart';
import 'stock/stock_providers.dart';
import 'tables/table_providers.dart';

/// Reloads every screen that shows orders or money, after a sale, a
/// payment, a void, a refund or a table change.
void refreshAfterOrderChange(Ref ref) {
  ref.invalidate(nextOrderNumberProvider);
  ref.invalidate(popularNowProvider);
  ref.invalidate(lastOrderProvider);
  ref.invalidate(unpaidOrdersProvider);
  ref.invalidate(paymentPhotosProvider);
  ref.invalidate(moneySummaryProvider);
  ref.invalidate(dayMoneyProvider);
  ref.invalidate(uncheckedPaymentsProvider);
  ref.invalidate(historyOrdersProvider);
  ref.invalidate(orderDetailProvider);
  ref.invalidate(prepQueueProvider);
  ref.invalidate(tableStatusesProvider);
  ref.invalidate(reportProvider);
  ref.invalidate(openCakesProvider);
  ref.invalidate(pastCakesProvider);
  ref.invalidate(shelfProvider);
  ref.invalidate(booksOutProvider);
  ref.invalidate(customersProvider);
  ref.invalidate(customerCardProvider);
  ref.invalidate(customerOrdersProvider);
  ref.invalidate(vouchersProvider);
  ref.invalidate(creditProvider);
  refreshStock(ref);
}
