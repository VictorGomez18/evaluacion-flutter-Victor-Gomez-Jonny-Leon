class ExchangeRate {
  final double amount;
  final String base;
  final String date;
  final Map<String, double> rates;

  ExchangeRate({
    required this.amount,
    required this.base,
    required this.date,
    required this.rates,
  });

  factory ExchangeRate.fromJson(Map<String, dynamic> json) {
    final ratesMap = json['rates'] as Map<String, dynamic>;
    final rates = ratesMap.map((key, value) => 
        MapEntry(key, (value as num).toDouble()));
    
    return ExchangeRate(
      amount: (json['amount'] as num).toDouble(),
      base: json['base'] as String,
      date: json['date'] as String,
      rates: rates,
    );
  }

  Map<String, dynamic> toJson() => {
    'amount': amount,
    'base': base,
    'date': date,
    'rates': rates,
  };
}