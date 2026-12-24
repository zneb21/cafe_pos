/// An amount of Philippine pesos stored as whole centavos.
///
/// Money is never held as a floating point number: every price, discount
/// and tax amount in the POS goes through this type.
final class Money implements Comparable<Money> {
  const Money(this.centavos);

  /// Creates an amount from whole pesos, e.g. `Money.pesos(175)`.
  const Money.pesos(int pesos) : centavos = pesos * 100;

  static const zero = Money(0);

  final int centavos;

  bool get isZero => centavos == 0;
  bool get isNegative => centavos < 0;

  Money operator +(Money other) => Money(centavos + other.centavos);
  Money operator -(Money other) => Money(centavos - other.centavos);
  Money operator -() => Money(-centavos);
  Money operator *(int times) => Money(centavos * times);

  bool operator <(Money other) => centavos < other.centavos;
  bool operator <=(Money other) => centavos <= other.centavos;
  bool operator >(Money other) => centavos > other.centavos;
  bool operator >=(Money other) => centavos >= other.centavos;

  /// Multiplies by `numerator / denominator`, rounding half away from zero
  /// to the nearest centavo.
  Money scale(int numerator, int denominator) {
    if (denominator == 0) {
      throw ArgumentError.value(denominator, 'denominator', 'must not be 0');
    }
    return Money(_divideRounded(centavos * numerator, denominator));
  }

  /// Applies a percentage given in basis points (2000 = 20%).
  Money percent(int basisPoints) => scale(basisPoints, 10000);

  /// Splits this amount into [parts] shares that add back up exactly.
  /// The leftover centavos go to the first shares.
  List<Money> split(int parts) {
    if (parts <= 0) {
      throw ArgumentError.value(parts, 'parts', 'must be positive');
    }
    final base = centavos ~/ parts;
    final remainder = centavos - base * parts;
    return [
      for (var i = 0; i < parts; i++) Money(base + (i < remainder ? 1 : 0)),
    ];
  }

  static Money sum(Iterable<Money> amounts) =>
      amounts.fold(Money.zero, (total, amount) => total + amount);

  /// Formats as `₱1,234.50`.
  String format({bool symbol = true}) {
    final negative = centavos < 0;
    final abs = centavos.abs();
    final pesos = abs ~/ 100;
    final cents = (abs % 100).toString().padLeft(2, '0');
    final grouped = pesos.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
    return '${negative ? '-' : ''}${symbol ? '₱' : ''}$grouped.$cents';
  }

  /// Shortest form, for menus: `175`, or `175.50` when there are centavos.
  String formatShort() {
    final s = format(symbol: false);
    return s.endsWith('.00') ? s.substring(0, s.length - 3) : s;
  }

  @override
  int compareTo(Money other) => centavos.compareTo(other.centavos);

  @override
  bool operator ==(Object other) =>
      other is Money && other.centavos == centavos;

  @override
  int get hashCode => centavos.hashCode;

  @override
  String toString() => format();
}

int _divideRounded(int value, int divisor) {
  final negative = (value < 0) != (divisor < 0);
  final a = value.abs();
  final b = divisor.abs();
  final rounded = (a * 2 + b) ~/ (b * 2);
  return negative ? -rounded : rounded;
}
