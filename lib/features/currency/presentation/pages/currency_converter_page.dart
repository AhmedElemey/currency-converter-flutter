import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../bloc/currency_converter/currency_converter_bloc.dart';
import '../bloc/currency_converter/currency_converter_event.dart';
import '../bloc/currency_converter/currency_converter_state.dart';
import '../bloc/currency_list/currency_list_bloc.dart';
import '../bloc/currency_list/currency_list_state.dart';
import '../widgets/currency_flag_widget.dart';
import '../widgets/currency_selection_sheet.dart';
import '../../domain/entities/currency.dart';

class CurrencyConverterPage extends StatefulWidget {
  const CurrencyConverterPage({super.key});

  @override
  State<CurrencyConverterPage> createState() => _CurrencyConverterPageState();
}

class _CurrencyConverterPageState extends State<CurrencyConverterPage> {
  final TextEditingController _amountController = TextEditingController();
  Currency? _fromCurrency;
  Currency? _toCurrency;
  static const String _prefFromCurrency = 'converter_from_currency';
  static const String _prefToCurrency = 'converter_to_currency';
  static const String _prefAmount = 'converter_amount';

  @override
  void initState() {
    super.initState();
    _loadSavedCurrencies();
  }

  Future<void> _loadSavedCurrencies() async {
    final prefs = await SharedPreferences.getInstance();
    final savedFrom = prefs.getString(_prefFromCurrency);
    final savedTo = prefs.getString(_prefToCurrency);

    // Don't load saved amount - always start with empty field so hint is visible
    // User can type their own amount

    // Load saved currencies when currencies are available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final currencyListState = context.read<CurrencyListBloc>().state;
      if (currencyListState is CurrencyListLoaded) {
        setState(() {
          if (savedFrom != null) {
            try {
              _fromCurrency = currencyListState.currencies.firstWhere(
                (c) => c.id == savedFrom,
              );
            } catch (e) {
              // If saved currency not found, use default
              _setDefaultCurrencies(currencyListState.currencies);
            }
          } else {
            _setDefaultCurrencies(currencyListState.currencies);
          }

          if (savedTo != null) {
            try {
              _toCurrency = currencyListState.currencies.firstWhere(
                (c) => c.id == savedTo,
              );
            } catch (e) {
              // If saved currency not found, use default
              if (_toCurrency == null) {
                _setDefaultCurrencies(currencyListState.currencies);
              }
            }
          } else if (_toCurrency == null) {
            _setDefaultCurrencies(currencyListState.currencies);
          }
        });
        _convert();
      }
    });
  }

  void _setDefaultCurrencies(List<Currency> currencies) {
    if (_fromCurrency == null && currencies.isNotEmpty) {
      try {
        _fromCurrency = currencies.firstWhere((c) => c.id == 'USD');
      } catch (e) {
        _fromCurrency = currencies.first;
      }
    }
    if (_toCurrency == null && currencies.isNotEmpty) {
      try {
        _toCurrency = currencies.firstWhere((c) => c.id == 'EGP');
      } catch (e) {
        _toCurrency = currencies.length > 1 ? currencies[1] : currencies.first;
      }
    }
  }

  Future<void> _saveCurrencies() async {
    final prefs = await SharedPreferences.getInstance();
    if (_fromCurrency != null) {
      await prefs.setString(_prefFromCurrency, _fromCurrency!.id);
    }
    if (_toCurrency != null) {
      await prefs.setString(_prefToCurrency, _toCurrency!.id);
    }
    await prefs.setString(_prefAmount, _amountController.text);
  }

  @override
  void dispose() {
    _saveCurrencies();
    _amountController.dispose();
    super.dispose();
  }

  void _convert() {
    final fromCurrency = _fromCurrency;
    final toCurrency = _toCurrency;
    if (fromCurrency != null && toCurrency != null) {
      final amountText = _amountController.text.trim();
      if (amountText.isEmpty) {
        // Don't convert if amount is empty
        return;
      }
      final amount = double.tryParse(amountText) ?? 0.0;
      if (amount > 0) {
        context.read<CurrencyConverterBloc>().add(
              ConvertCurrency(
                from: fromCurrency.id,
                to: toCurrency.id,
                amount: amount,
              ),
            );
      }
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
          _saveCurrencies();
          Navigator.pop(context);
          _convert();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Currency Converter'),
        elevation: 0,
      ),
      body: BlocBuilder<CurrencyListBloc, CurrencyListState>(
        builder: (context, currencyListState) {
          if (currencyListState is CurrencyListLoaded) {
            // Set defaults only if currencies are not already loaded from preferences
            if (_fromCurrency == null && currencyListState.currencies.isNotEmpty) {
              _setDefaultCurrencies(currencyListState.currencies);
            }
            if (_toCurrency == null && currencyListState.currencies.isNotEmpty) {
              _setDefaultCurrencies(currencyListState.currencies);
            }
          }

          return BlocBuilder<CurrencyConverterBloc, CurrencyConverterState>(
            builder: (context, state) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // From Currency Card
                    Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'From',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 8),
                            InkWell(
                              onTap: () => _selectCurrency(true),
                              child: Row(
                                children: [
                                  if (_fromCurrency != null)
                                    CurrencyFlagWidget(
                                      countryCode: _fromCurrency!.countryCode,
                                    ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _fromCurrency?.id ?? 'Select Currency',
                                          style: const TextStyle(
                                            fontSize: 24,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          _fromCurrency?.currencyName ?? '',
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.arrow_drop_down),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextField(
                              controller: _amountController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                              ],
                              decoration: InputDecoration(
                                hintText: 'Enter amount to convert',
                                hintStyle: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 16,
                                ),
                                border: const OutlineInputBorder(),
                                prefixIcon: const Icon(Icons.attach_money),
                                filled: true,
                                fillColor: Colors.grey[50],
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                              ),
                              onChanged: (value) {
                                _saveCurrencies();
                                _convert();
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Swap Button
                    Center(
                      child: IconButton(
                        icon: const Icon(Icons.swap_vert, size: 32),
                        onPressed: () {
                          setState(() {
                            final temp = _fromCurrency;
                            _fromCurrency = _toCurrency;
                            _toCurrency = temp;
                          });
                          _saveCurrencies();
                          context.read<CurrencyConverterBloc>().add(const SwapCurrencies());
                          _convert();
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    // To Currency Card
                    Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'To',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 8),
                            InkWell(
                              onTap: () => _selectCurrency(false),
                              child: Row(
                                children: [
                                  if (_toCurrency != null)
                                    CurrencyFlagWidget(
                                      countryCode: _toCurrency!.countryCode,
                                    ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _toCurrency?.id ?? 'Select Currency',
                                          style: const TextStyle(
                                            fontSize: 24,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          _toCurrency?.currencyName ?? '',
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.arrow_drop_down),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            // Result Display
                            if (state is CurrencyConverterLoading)
                              const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(16),
                                  child: CircularProgressIndicator(),
                                ),
                              )
                            else if (state is CurrencyConverterError)
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.red[50],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  state.message,
                                  style: const TextStyle(color: Colors.red),
                                ),
                              )
                            else if (state is CurrencyConverterLoaded)
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.green[50],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${state.result.convertedAmount.toStringAsFixed(2)} ${state.result.toCurrency}',
                                      style: const TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Exchange Rate: 1 ${state.result.fromCurrency} = ${state.result.exchangeRate.toStringAsFixed(4)} ${state.result.toCurrency}',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

