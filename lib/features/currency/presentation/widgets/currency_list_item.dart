import 'package:flutter/material.dart';
import '../../domain/entities/currency.dart';
import 'currency_flag_widget.dart';

class CurrencyListItem extends StatelessWidget {
  final Currency currency;
  final VoidCallback? onTap;

  const CurrencyListItem({
    super.key,
    required this.currency,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CurrencyFlagWidget(countryCode: currency.countryCode),
      title: Text(
        currency.currencyName,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(currency.id),
      trailing: Text(
        currency.currencySymbol,
        style: Theme.of(context).textTheme.titleMedium,
      ),
      onTap: onTap,
    );
  }
}


