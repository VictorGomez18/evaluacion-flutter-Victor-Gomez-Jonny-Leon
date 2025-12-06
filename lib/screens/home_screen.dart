import 'package:flutter/material.dart';
import '../models/exchange_rate.dart';
import '../services/api_service.dart';
import '../widgets/currency_card.dart';
import '../widgets/loading_widget.dart';
import '../widgets/error_widget.dart';
import '../utils/constants.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  late ApiService _apiService;
  String _baseCurrency = 'EUR';
  late Future<ExchangeRate> _exchangeRates;

  @override
  void initState() {
    super.initState();
    _apiService = ApiService();
    _exchangeRates = _apiService.getLatestRates(_baseCurrency);
  }

  void _refreshData() {
    setState(() {
      _exchangeRates = _apiService.getLatestRates(_baseCurrency);
    });
  }

  void _changeBaseCurrency(String? newCurrency) {
    if (newCurrency != null && newCurrency != _baseCurrency) {
      setState(() {
        _baseCurrency = newCurrency;
        _exchangeRates = _apiService.getLatestRates(_baseCurrency);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(AppConstants.backgroundColor),
      appBar: AppBar(
        title: const Text(
          'CurrencyXchange',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        backgroundColor: const Color(AppConstants.primaryColor),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshData,
            tooltip: 'Actualizar datos',
          ),
        ],
      ),
      body: Column(
        children: [
          _buildCurrencySelector(),
          Expanded(
            child: FutureBuilder<ExchangeRate>(
              future: _exchangeRates,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LoadingWidget();
                } else if (snapshot.hasError) {
                  return CustomErrorWidget(
                    message: snapshot.error.toString(),
                    onRetry: _refreshData,
                  );
                } else if (snapshot.hasData) {
                  return _buildCurrencyList(snapshot.data!);
                } else {
                  return const Center(
                    child: Text('No hay datos disponibles'),
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrencySelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Moneda Base:',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          DropdownButton<String>(
            value: _baseCurrency,
            icon: const Icon(Icons.arrow_drop_down),
            elevation: 16,
            style: const TextStyle(
              color: Color(AppConstants.primaryColor),
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
            underline: Container(
              height: 2,
              color: const Color(AppConstants.primaryColor),
            ),
            onChanged: _changeBaseCurrency,
            items: AppConstants.majorCurrencies
                .map<DropdownMenuItem<String>>((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(value),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrencyList(ExchangeRate exchangeRate) {
    final sortedRates = exchangeRate.rates.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    return RefreshIndicator(
      onRefresh: () async {
        _refreshData();
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: sortedRates.length,
        itemBuilder: (context, index) {
          final entry = sortedRates[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: CurrencyCard(
              currencyCode: entry.key,
              rate: entry.value,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DetailScreen(
                      baseCurrency: _baseCurrency,
                      targetCurrency: entry.key,
                      currentRate: entry.value,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}