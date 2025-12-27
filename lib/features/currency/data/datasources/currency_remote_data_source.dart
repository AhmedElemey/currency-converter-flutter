import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/failures.dart';
import '../models/currency_model.dart';
import '../models/conversion_result_model.dart';
import '../models/historical_data_model.dart';

abstract class CurrencyRemoteDataSource {
  Future<List<CurrencyModel>> getCurrencies();
  Future<ConversionResultModel> convertCurrency({
    required String from,
    required String to,
    required double amount,
  });
  Future<List<HistoricalDataModel>> getHistoricalData({
    required String from,
    required String to,
    required int days,
  });
}

class CurrencyRemoteDataSourceImpl implements CurrencyRemoteDataSource {
  final Dio dio;

  CurrencyRemoteDataSourceImpl(this.dio);

  @override
  Future<List<CurrencyModel>> getCurrencies() async {
    try {
      final response = await dio.get(
        '${ApiConstants.baseUrl}${ApiConstants.currenciesEndpoint}',
      );

      if (response.statusCode == 200) {
        final responseData = response.data;
        
        // exchangerate-api.com format: { "rates": { "EUR": 0.85, "GBP": 0.73, ... }, "base": "USD", "date": "2024-01-01" }
        Map<String, dynamic> ratesData;
        if (responseData is Map<String, dynamic> && responseData.containsKey('rates')) {
          ratesData = responseData['rates'] as Map<String, dynamic>;
        } else {
          throw ServerFailure('Unexpected response format');
        }

        final List<CurrencyModel> currencies = [];
        final Set<String> addedCurrencies = {}; // Track added currencies to avoid duplicates

        // Add all currencies from rates (USD is included in rates)
        ratesData.forEach((key, value) {
          if (!addedCurrencies.contains(key)) {
            currencies.add(CurrencyModel(
              id: key,
              currencyName: _getCurrencyName(key),
              currencySymbol: _getCurrencySymbol(key),
              countryCode: _getCountryCodeFromCurrencyId(key),
            ));
            addedCurrencies.add(key);
          }
        });

        // Sort currencies alphabetically by code for better UX
        currencies.sort((a, b) => a.id.compareTo(b.id));

        return currencies;
      } else {
        throw ServerFailure('Failed to load currencies: Status ${response.statusCode}');
      }
    } catch (e) {
      if (e is DioException) {
        final errorMessage = e.response?.data?.toString() ?? e.message ?? 'Network error occurred';
        if (e.response?.statusCode == 400) {
          throw ServerFailure('Bad request: $errorMessage. Please check API endpoint.');
        }
        throw NetworkFailure(errorMessage);
      }
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<ConversionResultModel> convertCurrency({
    required String from,
    required String to,
    required double amount,
  }) async {
    try {
      // exchangerate-api.com format: /latest/{from} returns rates based on {from}
      final response = await dio.get(
        '${ApiConstants.baseUrl}/latest/$from',
      );

      if (response.statusCode == 200) {
        final responseData = response.data;
        double rate;
        double convertedAmount;
        
        if (responseData is Map<String, dynamic>) {
          if (responseData.containsKey('rates') && responseData['rates'] is Map) {
            // exchangerate-api.com returns: { "rates": { "EUR": 0.85, "GBP": 0.73, ... }, "base": "USD", "date": "2024-01-01" }
            final rates = responseData['rates'] as Map<String, dynamic>;
            if (rates.containsKey(to)) {
              rate = (rates[to] as num).toDouble();
              convertedAmount = amount * rate;
            } else {
              throw ServerFailure('Rate not found for currency: $to');
            }
          } else {
            throw ServerFailure('Unexpected conversion response format');
          }
        } else {
          throw ServerFailure('Unexpected conversion response format');
        }
        
        return ConversionResultModel(
          fromCurrency: from,
          toCurrency: to,
          amount: amount,
          convertedAmount: convertedAmount,
          exchangeRate: rate,
        );
      } else {
        throw ServerFailure('Failed to convert currency');
      }
    } catch (e) {
      if (e is DioException) {
        throw NetworkFailure(e.message ?? 'Network error occurred');
      }
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<List<HistoricalDataModel>> getHistoricalData({
    required String from,
    required String to,
    required int days,
  }) async {
    try {
      final query = '${from}_$to';
      final List<HistoricalDataModel> historicalData = [];
      final now = DateTime.now();

      // exchangerate-api.com format: /history/{base}/{date} for historical data
      // We'll fetch individual dates
      for (int i = 0; i < days; i++) {
        final date = now.subtract(Duration(days: i));
        final dateStr = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

        try {
          final response = await dio.get(
            '${ApiConstants.baseUrl}/history/$from/$dateStr',
          );

          if (response.statusCode == 200) {
            final responseData = response.data;
            if (responseData is Map<String, dynamic> && responseData.containsKey('rates')) {
              final rates = responseData['rates'] as Map<String, dynamic>;
              if (rates.containsKey(to)) {
                final rate = (rates[to] as num).toDouble();
                historicalData.add(HistoricalDataModel(
                  currencyPair: query,
                  date: date,
                  rate: rate,
                ));
              }
            }
          }
        } catch (e) {
          // Continue with next date if one fails
          continue;
        }
      }

      // Sort by date descending
      historicalData.sort((a, b) => b.date.compareTo(a.date));
      return historicalData;
    } catch (e) {
      if (e is DioException) {
        throw NetworkFailure(e.message ?? 'Network error occurred');
      }
      throw ServerFailure(e.toString());
    }
  }

  String _getCurrencyName(String currencyId) {
    // Comprehensive currency name mapping
    final Map<String, String> currencyNames = {
      'USD': 'United States Dollar',
      'EUR': 'Euro',
      'GBP': 'British Pound',
      'JPY': 'Japanese Yen',
      'AUD': 'Australian Dollar',
      'CAD': 'Canadian Dollar',
      'CHF': 'Swiss Franc',
      'CNY': 'Chinese Yuan',
      'INR': 'Indian Rupee',
      'BRL': 'Brazilian Real',
      'ZAR': 'South African Rand',
      'MXN': 'Mexican Peso',
      'SGD': 'Singapore Dollar',
      'HKD': 'Hong Kong Dollar',
      'NOK': 'Norwegian Krone',
      'SEK': 'Swedish Krona',
      'DKK': 'Danish Krone',
      'PLN': 'Polish Złoty',
      'TRY': 'Turkish Lira',
      'RUB': 'Russian Ruble',
      'KRW': 'South Korean Won',
      'NZD': 'New Zealand Dollar',
      'AED': 'UAE Dirham',
      'SAR': 'Saudi Riyal',
      'EGP': 'Egyptian Pound',
      'ILS': 'Israeli Shekel',
      'THB': 'Thai Baht',
      'MYR': 'Malaysian Ringgit',
      'IDR': 'Indonesian Rupiah',
      'PHP': 'Philippine Peso',
      'VND': 'Vietnamese Dong',
      'BGN': 'Bulgarian Lev',
      'CZK': 'Czech Koruna',
      'HUF': 'Hungarian Forint',
      'RON': 'Romanian Leu',
      'ISK': 'Icelandic Króna',
      'JOD': 'Jordanian Dinar',
      'KWD': 'Kuwaiti Dinar',
      'BHD': 'Bahraini Dinar',
      'OMR': 'Omani Rial',
      'QAR': 'Qatari Riyal',
      'IQD': 'Iraqi Dinar',
      'LBP': 'Lebanese Pound',
      'IRR': 'Iranian Rial',
      'TWD': 'Taiwan Dollar',
      'ARS': 'Argentine Peso',
      'CLP': 'Chilean Peso',
      'COP': 'Colombian Peso',
      'PEN': 'Peruvian Sol',
      'UAH': 'Ukrainian Hryvnia',
    };
    return currencyNames[currencyId.toUpperCase()] ?? currencyId;
  }

  String _getCurrencySymbol(String currencyId) {
    // Map currency codes to symbols
    final Map<String, String> currencySymbols = {
      'USD': '\$',
      'EUR': '€',
      'GBP': '£',
      'JPY': '¥',
      'AUD': 'A\$',
      'CAD': 'C\$',
      'CHF': 'CHF',
      'CNY': '¥',
      'INR': '₹',
      'BRL': 'R\$',
      'ZAR': 'R',
      'MXN': '\$',
      'SGD': 'S\$',
      'HKD': 'HK\$',
      'NOK': 'kr',
      'SEK': 'kr',
      'DKK': 'kr',
      'PLN': 'zł',
      'TRY': '₺',
      'RUB': '₽',
      'KRW': '₩',
      'NZD': 'NZ\$',
      'AED': 'د.إ',
      'SAR': '﷼',
      'EGP': 'E£',
      'ILS': '₪',
      'THB': '฿',
      'MYR': 'RM',
      'IDR': 'Rp',
      'PHP': '₱',
      'VND': '₫',
      'BGN': 'лв',
      'CZK': 'Kč',
      'HUF': 'Ft',
      'RON': 'lei',
      'ISK': 'kr',
      'JOD': 'JD',
      'KWD': 'KD',
      'BHD': 'BD',
      'OMR': 'ر.ع.',
      'QAR': 'QR',
      'IQD': 'ع.د',
      'LBP': 'ل.ل',
      'IRR': '﷼',
      'TWD': 'NT\$',
      'ARS': '\$',
      'CLP': '\$',
      'COP': '\$',
      'PEN': 'S/',
      'UAH': '₴',
    };
    return currencySymbols[currencyId.toUpperCase()] ?? currencyId;
  }

  String _getCountryCodeFromCurrencyId(String currencyId) {
    // Map currency codes to country codes (expanded mapping)
    final Map<String, String> currencyToCountry = {
      // Major currencies
      'USD': 'us',
      'EUR': 'eu',
      'GBP': 'gb',
      'JPY': 'jp',
      'AUD': 'au',
      'CAD': 'ca',
      'CHF': 'ch',
      'CNY': 'cn',
      'INR': 'in',
      'BRL': 'br',
      'ZAR': 'za',
      'MXN': 'mx',
      'SGD': 'sg',
      'HKD': 'hk',
      'NOK': 'no',
      'SEK': 'se',
      'DKK': 'dk',
      'PLN': 'pl',
      'TRY': 'tr',
      'RUB': 'ru',
      'KRW': 'kr',
      'NZD': 'nz',
      // Middle East
      'AED': 'ae',
      'SAR': 'sa',
      'EGP': 'eg',
      'ILS': 'il',
      'JOD': 'jo',
      'KWD': 'kw',
      'BHD': 'bh',
      'OMR': 'om',
      'QAR': 'qa',
      'IQD': 'iq',
      'LBP': 'lb',
      'IRR': 'ir',
      // Asia
      'THB': 'th',
      'MYR': 'my',
      'IDR': 'id',
      'PHP': 'ph',
      'VND': 'vn',
      'TWD': 'tw',
      // Europe
      'BGN': 'bg',
      'CZK': 'cz',
      'HUF': 'hu',
      'RON': 'ro',
      'ISK': 'is',
      // Others
      'ARS': 'ar',
      'CLP': 'cl',
      'COP': 'co',
      'PEN': 'pe',
      'UAH': 'ua',
    };

    return currencyToCountry[currencyId.toUpperCase()] ?? currencyId.toLowerCase().substring(0, 2);
  }
}

