class HistoricalRate {
  final String base;
  final Map<String, Map<String, double>> rates;
  final String startDate;
  final String endDate;

  HistoricalRate({
    required this.base,
    required this.rates,
    required this.startDate,
    required this.endDate,
  });

  factory HistoricalRate.fromJson(Map<String, dynamic> json) {
    final ratesMap = <String, Map<String, double>>{};

    (json['rates'] as Map<String, dynamic>).forEach((date, currencies) {
      final currencyMap = <String, double>{};
      (currencies as Map<String, dynamic>).forEach((key, value) {
        currencyMap[key] = (value as num).toDouble();
      });
      ratesMap[date] = currencyMap;
    });

    return HistoricalRate(
      base: json['base'] as String,
      rates: ratesMap,
      startDate: json['start_date'] as String,
      endDate: json['end_date'] as String,
    );
  }

  double? getPercentageChange(String currencyCode) {
    if (rates.isEmpty) return null;

    final dateList = rates.keys.toList()
      ..sort((a, b) => DateTime.parse(a).compareTo(DateTime.parse(b)));

    double? firstRate;
    double? lastRate;

    for (final d in dateList) {
      final val = rates[d]?[currencyCode];
      if (val != null) {
        firstRate = val;
        break;
      }
    }

    for (final d in dateList.reversed) {
      final val = rates[d]?[currencyCode];
      if (val != null) {
        lastRate = val;
        break;
      }
    }

    if (firstRate == null || lastRate == null || firstRate == 0) return null;

    return ((lastRate - firstRate) / firstRate) * 100;
  }

  Map<String, dynamic> toJson() => {
        'base': base,
        'rates': rates,
        'start_date': startDate,
        'end_date': endDate,
      };
}
