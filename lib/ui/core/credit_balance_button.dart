import 'package:flutter/material.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';

class CreditBalanceButton extends StatefulWidget {
  const CreditBalanceButton({super.key});

  @override
  State<CreditBalanceButton> createState() => _CreditBalanceButtonState();
}

class _CreditBalanceButtonState extends State<CreditBalanceButton> {
  int? _balance;
  bool _loading = true;
  bool _unavailable = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    try {
      await Purchases.invalidateVirtualCurrenciesCache();
      final currencies = await Purchases.getVirtualCurrencies();
      final currency = currencies.all['CRD'];
      if (currency == null) throw StateError('Credit balance is unavailable');
      if (mounted) {
        setState(() {
          _balance = currency.balance;
          _unavailable = false;
          _loading = false;
        });
      }
    } catch (error) {
      debugPrint('Could not fetch credit balance: $error');
      if (mounted) {
        setState(() {
          _unavailable = true;
          _loading = false;
        });
      }
    }
  }

  Future<void> _showPaywall() async {
    try {
      final offerings = await Purchases.getOfferings();
      final offering = offerings.getOffering('credits');
      if (offering == null) throw StateError('Credits offering is unavailable');
      await RevenueCatUI.presentPaywall(offering: offering);
      await _refresh();
    } catch (error) {
      debugPrint('Could not show credit paywall: $error');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not load credits. Try again.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: _showPaywall,
    style: TextButton.styleFrom(
      foregroundColor: Theme.of(context).colorScheme.onSurface,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      minimumSize: const Size(0, 48),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset('assets/credit-icon.png', height: 24, width: 24),
        const SizedBox(width: 4),
        if (_loading)
          const SizedBox(
            height: 16,
            width: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        else
          Text(_unavailable ? '—' : '$_balance'),
      ],
    ),
  );
}
