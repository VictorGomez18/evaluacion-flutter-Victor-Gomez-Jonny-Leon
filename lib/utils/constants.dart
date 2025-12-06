class AppConstants {
  static const String apiBaseUrl = 'https://api.frankfurter.app';
  static const String appName = 'CurrencyXchange';
  
  static const primaryColor = 0xFF4361EE;     // Azul vibrante
  static const secondaryColor = 0xFF3A0CA3;   // Azul oscuro
  static const accentColor = 0xFF4CC9F0;      // Azul claro/ciano
  static const backgroundColor = 0xFFF8F9FA;  // Gris muy claro
  static const cardColor = 0xFFFFFFFF;        // Blanco
  static const textPrimary = 0xFF212529;      // Gris oscuro
  static const textSecondary = 0xFF6C757D;    // Gris medio
  
  static const successColor = 0xFF28A745;     // Verde
  static const warningColor = 0xFFFFC107;     // Amarillo
  static const errorColor = 0xFFDC3545;       // Rojo
  static const infoColor = 0xFF17A2B8;        // Azul información
  
  static const List<String> majorCurrencies = [
    'USD', // Dólar Estadounidense
    'EUR', // Euro
    'GBP', // Libra Esterlina
    'JPY', // Yen Japonés
    'CAD', // Dólar Canadiense
    'AUD', // Dólar Australiano
    'CHF', // Franco Suizo
    'CNY', // Yuan Chino
    'SEK', // Corona Sueca
    'NZD', // Dólar Neozelandés
    'MXN', // Peso Mexicano
    'BRL', // Real Brasileño
    'INR', // Rupia India
    'ZAR', // Rand Sudafricano
  ];
  
  static Map<String, String> get currencyNames => {
    'USD': 'Dólar Estadounidense',
    'EUR': 'Euro',
    'GBP': 'Libra Esterlina',
    'JPY': 'Yen Japonés',
    'CAD': 'Dólar Canadiense',
    'AUD': 'Dólar Australiano',
    'CHF': 'Franco Suizo',
    'CNY': 'Yuan Chino',
    'SEK': 'Corona Sueca',
    'NZD': 'Dólar Neozelandés',
    'MXN': 'Peso Mexicano',
    'BRL': 'Real Brasileño',
    'INR': 'Rupia India',
    'ZAR': 'Rand Sudafricano',
  };
  
  static const List<int> chartPeriods = [7, 30, 60];
  static const Map<int, String> periodLabels = {
    7: '7 días',
    30: '30 días',
    60: '60 días',
  };
  
  static const int decimalDigits = 4;
  static const int converterDecimalDigits = 2;
  
  static const String appDescription = 'Conversor de divisas con tasas en tiempo real';
  static const String apiCredit = 'Datos proporcionados por Frankfurter.app';
}