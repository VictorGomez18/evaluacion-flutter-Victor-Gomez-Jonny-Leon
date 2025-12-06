import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/exchange_rate.dart';
import '../models/historical_rate.dart';
import '../utils/constants.dart';

class ApiService {
  final http.Client client = http.Client();

  Future<ExchangeRate> getLatestRates(String baseCurrency) async {
    final response = await client.get(
      Uri.parse('${AppConstants.apiBaseUrl}/latest?from=$baseCurrency'),
    );

    if (response.statusCode == 200) {
      return ExchangeRate.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load exchange rates: ${response.statusCode}');
    }
  }

  Future<HistoricalRate> getHistoricalRates(
    String baseCurrency,
    String targetCurrency,
    int days,
  ) async {
    try {
      final endDate = DateTime.now();
      final startDate = endDate.subtract(Duration(days: days));

      final formattedStartDate = _formatDate(startDate);
      final formattedEndDate = _formatDate(endDate);

      final response = await client.get(
        Uri.parse(
          '${AppConstants.apiBaseUrl}/$formattedStartDate..$formattedEndDate?from=$baseCurrency&to=$targetCurrency',
        ),
      );

      if (response.statusCode == 200) {
        return HistoricalRate.fromJson(json.decode(response.body));
      } else if (response.statusCode == 404) {
        throw Exception('No se encontraron datos para el período seleccionado');
      } else {
        throw Exception('Error al cargar datos históricos: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  Future<Map<String, dynamic>> convertCurrency(
    double amount,
    String from,
    String to,
  ) async {
    try {
      final response = await client.get(
        Uri.parse('${AppConstants.apiBaseUrl}/latest?amount=$amount&from=$from&to=$to'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        final returnedAmount = (data['amount'] as num).toDouble();
        final rawResult = (data['rates'][to] as num).toDouble();

        final unitRate = rawResult / returnedAmount;

        return {
          'amount': returnedAmount,
          'base': data['base'],
          'date': data['date'],
          'result': rawResult,
          'unitRate': unitRate,
          'rate': unitRate,
        };
      } else if (response.statusCode == 404) {
        throw Exception('No se encontró la tasa de cambio para $from a $to');
      } else {
        throw Exception('Error al convertir: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  void dispose() {
    client.close();
  }
}
