import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/currency_list/currency_list_bloc.dart';
import '../bloc/currency_list/currency_list_event.dart';
import '../bloc/currency_list/currency_list_state.dart';
import '../widgets/currency_list_item.dart';
import '../../domain/entities/currency.dart';

class CurrencyListPage extends StatefulWidget {
  const CurrencyListPage({super.key});

  @override
  State<CurrencyListPage> createState() => _CurrencyListPageState();
}

class _CurrencyListPageState extends State<CurrencyListPage> {
  final TextEditingController _searchController = TextEditingController();
  List<Currency> _filteredCurrencies = [];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterCurrencies(List<Currency> currencies, String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredCurrencies = currencies;
      } else {
        _filteredCurrencies = currencies.where((currency) {
          return currency.id.toLowerCase().contains(query.toLowerCase()) ||
              currency.currencyName.toLowerCase().contains(query.toLowerCase());
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Supported Currencies'),
        elevation: 0,
      ),
      body: BlocBuilder<CurrencyListBloc, CurrencyListState>(
        builder: (context, state) {
          if (state is CurrencyListLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is CurrencyListError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      state.message,
                      style: const TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<CurrencyListBloc>().add(const LoadCurrencies());
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          } else if (state is CurrencyListLoaded) {
            if (state.currencies.isEmpty) {
              return const Center(
                child: Text('No currencies available'),
              );
            }

            // Update filtered list when currencies are loaded
            if (_filteredCurrencies.length != state.currencies.length || 
                _searchController.text.isEmpty) {
              _filteredCurrencies = state.currencies;
            }

            return Column(
              children: [
                // Search bar
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search currencies (e.g., USD, EGP, SAR)',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onChanged: (value) {
                      _filterCurrencies(state.currencies, value);
                    },
                  ),
                ),
                // Currency count
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    '${_filteredCurrencies.length} currencies found',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                const SizedBox(height: 8),
                // Currency list with pull to refresh
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      context.read<CurrencyListBloc>().add(const LoadCurrencies());
                      // Wait a bit for the state to update
                      await Future.delayed(const Duration(milliseconds: 500));
                    },
                    child: ListView.builder(
                      itemCount: _filteredCurrencies.length,
                      itemBuilder: (context, index) {
                        final currency = _filteredCurrencies[index];
                        return CurrencyListItem(currency: currency);
                      },
                    ),
                  ),
                ),
              ],
            );
          }

          return const Center(
            child: CircularProgressIndicator(),
          );
        },
      ),
    );
  }
}

