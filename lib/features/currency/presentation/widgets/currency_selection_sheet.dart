import 'package:flutter/material.dart';
import '../../domain/entities/currency.dart';
import 'currency_flag_widget.dart';

class CurrencySelectionSheet extends StatefulWidget {
  final List<Currency> currencies;
  final Function(Currency) onCurrencySelected;

  const CurrencySelectionSheet({
    super.key,
    required this.currencies,
    required this.onCurrencySelected,
  });

  @override
  State<CurrencySelectionSheet> createState() => _CurrencySelectionSheetState();
}

class _CurrencySelectionSheetState extends State<CurrencySelectionSheet> {
  final TextEditingController _searchController = TextEditingController();
  List<Currency> _filteredCurrencies = [];

  @override
  void initState() {
    super.initState();
    _filteredCurrencies = widget.currencies;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterCurrencies(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredCurrencies = widget.currencies;
      } else {
        _filteredCurrencies = widget.currencies.where((currency) {
          return currency.id.toLowerCase().contains(query.toLowerCase()) ||
              currency.currencyName.toLowerCase().contains(query.toLowerCase());
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text(
            'Select Currency',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          // Search bar
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search (e.g., EGP, SAR, USD)',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onChanged: _filterCurrencies,
          ),
          const SizedBox(height: 8),
          Text(
            '${_filteredCurrencies.length} currencies',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _filteredCurrencies.isEmpty
                ? const Center(
                    child: Text('No currencies found'),
                  )
                : ListView.builder(
                    itemCount: _filteredCurrencies.length,
                    itemBuilder: (context, index) {
                      final currency = _filteredCurrencies[index];
                      return ListTile(
                        leading: CurrencyFlagWidget(countryCode: currency.countryCode),
                        title: Text(currency.currencyName),
                        subtitle: Text('${currency.id} - ${currency.currencySymbol}'),
                        onTap: () => widget.onCurrencySelected(currency),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

