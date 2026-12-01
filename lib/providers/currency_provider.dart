import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CurrencyInfo {
  final String code;
  final String symbol;
  final String name;
  final double rateFromUsd; // 1 USD = X units of this currency

  const CurrencyInfo({
    required this.code,
    required this.symbol,
    required this.name,
    required this.rateFromUsd,
  });
}

class CurrencyProvider extends ChangeNotifier {
  static const _prefKey = 'currency_code';

  static const List<CurrencyInfo> supported = [
    CurrencyInfo(code: 'USD', symbol: r'$',  name: 'US Dollar',        rateFromUsd: 1.0),
    CurrencyInfo(code: 'EUR', symbol: '€',   name: 'Euro',             rateFromUsd: 0.92),
    CurrencyInfo(code: 'GBP', symbol: '£',   name: 'British Pound',    rateFromUsd: 0.79),
    CurrencyInfo(code: 'INR', symbol: '₹',   name: 'Indian Rupee',     rateFromUsd: 83.5),
    CurrencyInfo(code: 'CAD', symbol: 'CA\$', name: 'Canadian Dollar', rateFromUsd: 1.36),
    CurrencyInfo(code: 'AUD', symbol: 'A\$', name: 'Australian Dollar',rateFromUsd: 1.53),
    CurrencyInfo(code: 'JPY', symbol: '¥',   name: 'Japanese Yen',     rateFromUsd: 149.5),
    CurrencyInfo(code: 'BRL', symbol: 'R\$', name: 'Brazilian Real',   rateFromUsd: 4.97),
    CurrencyInfo(code: 'MXN', symbol: 'MX\$',name: 'Mexican Peso',     rateFromUsd: 17.2),
    CurrencyInfo(code: 'SGD', symbol: 'S\$', name: 'Singapore Dollar', rateFromUsd: 1.34),
    CurrencyInfo(code: 'AED', symbol: 'د.إ', name: 'UAE Dirham',       rateFromUsd: 3.67),
    CurrencyInfo(code: 'PKR', symbol: '₨',   name: 'Pakistani Rupee',  rateFromUsd: 278.0),
  ];

  CurrencyInfo _current = supported.first; // default USD
  CurrencyInfo get current => _current;

  CurrencyProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefKey);
    if (saved != null) {
      final found = supported.where((c) => c.code == saved).firstOrNull;
      if (found != null) {
        _current = found;
        notifyListeners();
      }
    }
  }

  Future<void> setCurrency(CurrencyInfo info) async {
    _current = info;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, info.code);
    notifyListeners();
  }

  /// Convert a USD amount to the currently selected currency.
  double convert(double usdAmount) => usdAmount * _current.rateFromUsd;

  /// Format a USD amount into the selected currency string.
  String format(double usdAmount, {bool showDecimals = true}) {
    final converted = convert(usdAmount);
    // For currencies with large rates (JPY, INR, PKR) skip decimals
    final noDecimals = _current.rateFromUsd >= 50 || !showDecimals;
    final formatted = noDecimals
        ? converted.round().toString()
        : converted.toStringAsFixed(2);
    return '${_current.symbol}$formatted';
  }

  /// Format a budget range "min – max" in selected currency.
  String formatRange(double usdMin, double usdMax) {
    return '${format(usdMin)} – ${format(usdMax)}';
  }
}
