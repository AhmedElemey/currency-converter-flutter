import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../bloc/historical_data/historical_data_bloc.dart';
import '../bloc/historical_data/historical_data_event.dart';
import '../bloc/historical_data/historical_data_state.dart';
import '../bloc/currency_list/currency_list_bloc.dart';
import '../bloc/currency_list/currency_list_state.dart';
import '../widgets/currency_flag_widget.dart';
import '../widgets/currency_selection_sheet.dart';
import '../../domain/entities/currency.dart';

class HistoricalDataPage extends StatefulWidget {
  const HistoricalDataPage({super.key});

  @override
  State<HistoricalDataPage> createState() => _HistoricalDataPageState();
}

class _HistoricalDataPageState extends State<HistoricalDataPage> {
  Currency? _fromCurrency;
  Currency? _toCurrency;

  @override
  void initState() {
    super.initState();
    // Default to USD to EGP (Egyptian Pound)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final currencyListState = context.read<CurrencyListBloc>().state;
      if (currencyListState is CurrencyListLoaded) {
        setState(() {
          try {
            _fromCurrency = currencyListState.currencies.firstWhere(
              (c) => c.id == 'USD',
            );
          } catch (e) {
            _fromCurrency = currencyListState.currencies.first;
          }
          
          try {
            _toCurrency = currencyListState.currencies.firstWhere(
              (c) => c.id == 'EGP',
            );
          } catch (e) {
            _toCurrency = currencyListState.currencies.length > 1
                ? currencyListState.currencies[1]
                : currencyListState.currencies.first;
          }
        });
        _loadHistoricalData();
      }
    });
  }

  void _loadHistoricalData() {
    final fromCurrency = _fromCurrency;
    final toCurrency = _toCurrency;
    if (fromCurrency != null && toCurrency != null) {
      context.read<HistoricalDataBloc>().add(
            LoadHistoricalData(
              from: fromCurrency.id,
              to: toCurrency.id,
              days: 7,
            ),
          );
    }
  }

  void _selectCurrency(bool isFrom) {
    final currencyListState = context.read<CurrencyListBloc>().state;
    if (currencyListState is! CurrencyListLoaded) return;

    showModalBottomSheet(
      context: context,
      builder: (context) => CurrencySelectionSheet(
        currencies: currencyListState.currencies,
        onCurrencySelected: (currency) {
          setState(() {
            if (isFrom) {
              _fromCurrency = currency;
            } else {
              _toCurrency = currency;
            }
          });
          Navigator.pop(context);
          _loadHistoricalData();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historical Data'),
        elevation: 0,
      ),
      body: BlocBuilder<CurrencyListBloc, CurrencyListState>(
        builder: (context, currencyListState) {
          if (currencyListState is! CurrencyListLoaded) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              // Currency Selection
              Card(
                margin: const EdgeInsets.all(16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => _selectCurrency(true),
                          child: Column(
                            children: [
                              if (_fromCurrency != null)
                                CurrencyFlagWidget(
                                  countryCode: _fromCurrency!.countryCode,
                                ),
                              const SizedBox(height: 8),
                              Text(
                                _fromCurrency?.id ?? 'Select',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Icon(Icons.arrow_forward, size: 32),
                      Expanded(
                        child: InkWell(
                          onTap: () => _selectCurrency(false),
                          child: Column(
                            children: [
                              if (_toCurrency != null)
                                CurrencyFlagWidget(
                                  countryCode: _toCurrency!.countryCode,
                                ),
                              const SizedBox(height: 8),
                              Text(
                                _toCurrency?.id ?? 'Select',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Historical Data
              Expanded(
                child: BlocBuilder<HistoricalDataBloc, HistoricalDataState>(
                  builder: (context, state) {
                    if (state is HistoricalDataLoading) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (state is HistoricalDataError) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.error_outline, size: 64, color: Colors.red),
                            const SizedBox(height: 16),
                            Text(
                              state.message,
                              style: const TextStyle(color: Colors.red),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _loadHistoricalData,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      );
                    } else if (state is HistoricalDataLoaded) {
                      if (state.data.isEmpty) {
                        return const Center(
                          child: Text('No historical data available'),
                        );
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: state.data.length,
                        itemBuilder: (context, index) {
                          final data = state.data[index];
                          final dateFormat = DateFormat('MMM dd, yyyy');
                          
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: const Icon(Icons.trending_up),
                              title: Text(dateFormat.format(data.date)),
                              trailing: Text(
                                data.rate.toStringAsFixed(4),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text('1 ${_fromCurrency?.id} = ${data.rate.toStringAsFixed(4)} ${_toCurrency?.id}'),
                            ),
                          );
                        },
                      );
                    }

                    return const Center(
                      child: Text('Select currencies to view historical data'),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

