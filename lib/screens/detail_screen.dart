import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/api_service.dart';
import '../models/historical_rate.dart';
import '../utils/constants.dart';

class DetailScreen extends StatefulWidget {
  final String baseCurrency;
  final String targetCurrency;
  final double currentRate;

  const DetailScreen({
    super.key,
    required this.baseCurrency,
    required this.targetCurrency,
    required this.currentRate,
  });

  @override
  State<DetailScreen> createState() => DetailScreenState();
}

class DetailScreenState extends State<DetailScreen> {
  late ApiService _apiService;
  late Future<HistoricalRate> _historicalRates;
  double? _percentageChange;
  int _selectedDays = 7;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _apiService = ApiService();
    _loadHistoricalData();
  }

  void _loadHistoricalData() {
    setState(() {
      _isLoading = true;
    });

    _historicalRates = _apiService.getHistoricalRates(
      widget.baseCurrency,
      widget.targetCurrency,
      _selectedDays,
    ).then((value) {
      setState(() {
        _percentageChange = value.getPercentageChange(widget.targetCurrency);
        _isLoading = false;
      });
      return value;
    }).catchError((error) {
      setState(() {
        _isLoading = false;
      });
      throw error;
    });
  }

  void _changePeriod(int days) {
    if (_selectedDays != days) {
      setState(() {
        _selectedDays = days;
      });
      _loadHistoricalData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(AppConstants.backgroundColor),
      appBar: AppBar(
        title: Text('${widget.baseCurrency} → ${widget.targetCurrency}'),
        backgroundColor: const Color(AppConstants.primaryColor),
      ),
      body: FutureBuilder<HistoricalRate>(
        future: _historicalRates,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting || _isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error: ${snapshot.error}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.red,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadHistoricalData,
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          } else if (snapshot.hasData) {
            return _buildDetailContent(snapshot.data!);
          } else {
            return const Center(child: Text('No hay datos disponibles'));
          }
        },
      ),
    );
  }

  Widget _buildDetailContent(HistoricalRate historicalRate) {
    final dates = historicalRate.rates.keys.toList()..sort();
    final chartData = dates.map((date) {
      final rate = historicalRate.rates[date]?[widget.targetCurrency] ?? 0;
      return FlSpot(
        dates.indexOf(date).toDouble(),
        rate,
      );
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildRateCard(),
          const SizedBox(height: 24),
          _buildPeriodSelector(),
          const SizedBox(height: 16),
          _buildChart(chartData, dates),
          const SizedBox(height: 24),
          _buildHistoricalTable(historicalRate),
        ],
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Período del Gráfico:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildPeriodButton(7, '7 días'),
                _buildPeriodButton(30, '30 días'),
                _buildPeriodButton(60, '60 días'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodButton(int days, String label) {
    final isSelected = _selectedDays == days;
    
    return ElevatedButton(
      onPressed: () => _changePeriod(days),
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected
            ? const Color(AppConstants.primaryColor)
            : const Color(0xFFEEEEEE),
        foregroundColor: isSelected ? Colors.white : const Color(0xFF424242),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      child: Text(label),
    );
  }

  Widget _buildRateCard() {
    final isPositive = _percentageChange != null && _percentageChange! > 0;
    
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(
              'Tasa Actual',
              style: TextStyle(
                fontSize: 16,
                color: const Color(AppConstants.textSecondary),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '1 ${widget.baseCurrency} = ${widget.currentRate.toStringAsFixed(4)} ${widget.targetCurrency}',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(AppConstants.primaryColor),
              ),
            ),
            if (_percentageChange != null) ...[
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isPositive ? Icons.arrow_upward : Icons.arrow_downward,
                    color: isPositive ? Colors.green : Colors.red,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${_percentageChange!.abs().toStringAsFixed(2)}%',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isPositive ? Colors.green : Colors.red,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    isPositive ? 'de apreciación' : 'de depreciación',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '($_selectedDays días)',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildChart(List<FlSpot> spots, List<String> dates) {
    if (spots.isEmpty) {
      return Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Padding(
          padding: EdgeInsets.all(16),
          child: Center(
            child: Text('No hay datos disponibles para mostrar el gráfico'),
          ),
        ),
      );
    }

    final minY = spots.map((spot) => spot.y).reduce((a, b) => a < b ? a : b) * 0.995;
    final maxY = spots.map((spot) => spot.y).reduce((a, b) => a > b ? a : b) * 1.005;
    
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Evolución',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Últimos $_selectedDays días',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: const FlTitlesData(show: false),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: const Color(AppConstants.accentColor),
                      barWidth: 3,
                      belowBarData: BarAreaData(
                        show: true,
                        color: const Color(AppConstants.accentColor).withAlpha(25),
                      ),
                      dotData: const FlDotData(show: false),
                    ),
                  ],
                  minY: minY,
                  maxY: maxY,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  dates.isNotEmpty ? dates.first : '',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                Text(
                  dates.isNotEmpty ? dates.last : '',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoricalTable(HistoricalRate historicalRate) {
    final dates = historicalRate.rates.keys.toList()..sort();
    
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Historial de Tasas',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${dates.length} registros',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 300,
              child: ListView.builder(
                itemCount: dates.length,
                itemBuilder: (context, index) {
                  final date = dates[index];
                  final rate = historicalRate.rates[date]?[widget.targetCurrency];
                  final isFirst = index == 0;
                  final isLast = index == dates.length - 1;
                  
                  return Container(
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: index < dates.length - 1
                            ? const BorderSide(color: Color(0xFFE0E0E0))
                            : BorderSide.none,
                      ),
                    ),
                    child: ListTile(
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: isFirst || isLast
                              ? const Color(AppConstants.accentColor).withAlpha(50)
                              : const Color(0xFFFAFAFA),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            (index + 1).toString(),
                            style: TextStyle(
                              fontWeight: isFirst || isLast
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: isFirst || isLast
                                  ? const Color(AppConstants.accentColor)
                                  : Colors.grey,
                            ),
                          ),
                        ),
                      ),
                      title: Text(
                        date,
                        style: TextStyle(
                          fontWeight: isFirst || isLast
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                      trailing: Text(
                        rate?.toStringAsFixed(4) ?? 'N/A',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Color(AppConstants.primaryColor),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}