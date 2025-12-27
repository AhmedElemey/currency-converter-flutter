class ApiConstants {
  // Using exchangerate-api.com (free tier, no API key required for basic usage)
  // Supports 166+ currencies including EGP, SAR, and many Middle Eastern currencies
  static const String baseUrl = 'https://api.exchangerate-api.com/v4';
  static const String flagBaseUrl = 'https://flagcdn.com/w40';
  static const String flagBaseUrl2x = 'https://flagcdn.com/w80';
  
  // API endpoints
  static const String currenciesEndpoint = '/latest/USD'; // Returns all currencies with rates
  static const String convertEndpoint = '/latest';
  static const String historicalEndpoint = '/history';
  
  // Database
  static const String databaseName = 'currency_converter.db';
  static const int databaseVersion = 1;
  
  // Table names
  static const String currenciesTable = 'currencies';
  static const String historicalDataTable = 'historical_data';
}

