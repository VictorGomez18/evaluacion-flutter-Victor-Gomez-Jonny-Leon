import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';

class ConverterScreen extends StatefulWidget {
  const ConverterScreen({Key? key}) : super(key: key);

  @override
  _ConverterScreenState createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  late final ApiService _apiService;
  String _fromCurrency = 'EUR';
  String _toCurrency = 'USD';
  String _amountText = '1';
  double _amount = 1.0;
  double _convertedAmount = 0.0;
  double _exchangeRate = 0.0;
  bool _isLoading = false;
  String? _error;
  bool _hasConverted = false;
  final _formKey = GlobalKey<FormState>();
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _apiService = ApiService();
    _loadExchangeRate();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _apiService.dispose();
    super.dispose();
  }

  Future<void> _loadExchangeRate({Duration debounce = const Duration(milliseconds: 400)}) async {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounce, () async {
      try {
        final result = await _apiService.convertCurrency(1.0, _fromCurrency, _toCurrency);
        setState(() {
          _exchangeRate = (result['unitRate'] as double?) ?? (result['rate'] as double?) ?? 0.0;
          _error = null;
        });
      } catch (e) {
        setState(() {
          _error = 'Error al cargar la tasa de cambio';
        });
      }
    });
  }

  Future<void> _convertCurrency() async {
    if (_fromCurrency == _toCurrency) {
      setState(() {
        _error = 'No se puede convertir entre la misma moneda. Selecciona monedas diferentes.';
        _hasConverted = false;
      });
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final parsedAmount = double.tryParse(_amountText.replaceAll(',', '.'));
    if (parsedAmount == null || parsedAmount <= 0) {
      setState(() {
        _error = 'Por favor ingresa una cantidad válida mayor a 0';
        _hasConverted = false;
      });
      return;
    }

    setState(() {
      _amount = parsedAmount;
      _isLoading = true;
      _error = null;
    });

    try {
      final result = await _api_service_convert(amount: _amount, from: _fromCurrency, to: _toCurrency);

      setState(() {
        _convertedAmount = (result['result'] as double) ;
        _exchangeRate = (result['unitRate'] as double) ;
        _hasConverted = true;
        _error = null;
      });
    } catch (e) {
      setState(() {
        _error = 'Error al convertir: ${e.toString()}';
        _hasConverted = false;
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<Map<String, dynamic>> _api_service_convert({
    required double amount,
    required String from,
    required String to,
  }) {
    return _apiService.convertCurrency(amount, from, to);
  }

  void _swapCurrencies() {
    setState(() {
      final temp = _fromCurrency;
      _fromCurrency = _toCurrency;
      _toCurrency = temp;
      _hasConverted = false;
      _error = null;
    });
    _loadExchangeRate();
  }

  void _clearAll() {
    setState(() {
      _amountText = '1';
      _amount = 1.0;
      _convertedAmount = 0.0;
      _hasConverted = false;
      _error = null;
    });
    _loadExchangeRate();
  }

  String? _validateAmount(String? value) {
    if (value == null || value.isEmpty) {
      return 'Por favor ingresa una cantidad';
    }

    final normalizedValue = value.replaceAll(',', '.');
    final parsedValue = double.tryParse(normalizedValue);

    if (parsedValue == null) {
      return 'Solo se permiten números';
    }

    if (parsedValue <= 0) {
      return 'La cantidad debe ser mayor a 0';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(AppConstants.backgroundColor),
      appBar: AppBar(
        title: const Text('Conversor de Monedas'),
        backgroundColor: Color(AppConstants.primaryColor),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _clearAll,
            tooltip: 'Restablecer',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildAmountInput(),
              const SizedBox(height: 24),
              _buildCurrencySelectors(),
              const SizedBox(height: 16),
              if (_fromCurrency == _toCurrency) _buildSameCurrencyWarning(),
              const SizedBox(height: 24),
              _buildConvertButton(),
              const SizedBox(height: 32),
              if (_hasConverted) _buildResultCard(),
              if (_error != null) _buildErrorCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAmountInput() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Cantidad a Convertir', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
          const SizedBox(height: 12),
          TextFormField(
            initialValue: _amountText,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.attach_money),
              suffixIcon: IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  setState(() {
                    _amountText = '';
                    _hasConverted = false;
                  });
                },
              ),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              hintText: 'Ej: 100.50',
              labelText: 'Ingresa la cantidad',
            ),
            validator: _validateAmount,
            onChanged: (value) {
              setState(() {
                _amountText = value;
                _hasConverted = false;
              });
            },
            onFieldSubmitted: (_) {
              if (_fromCurrency != _toCurrency) {
                _convertCurrency();
              }
            },
          ),
          const SizedBox(height: 8),
          Text(
            'Tip: Usa punto (.) o coma (,) para decimales',
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
        ]),
      ),
    );
  }

  Widget _buildCurrencySelectors() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: _buildFromDropdown()),
              IconButton(
                icon: const Icon(Icons.swap_horiz, size: 32),
                onPressed: _swapCurrencies,
                tooltip: 'Intercambiar monedas',
              ),
              Expanded(child: _buildToDropdown()),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(8)),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.info_outline, size: 16, color: Colors.blue),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Tasa actual: 1 $_fromCurrency = ${_exchangeRate.toStringAsFixed(4)} $_toCurrency',
                  style: const TextStyle(fontSize: 14, color: Color(AppConstants.textSecondary), fontWeight: FontWeight.w500),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _buildFromDropdown() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('De', style: TextStyle(fontSize: 14, color: Colors.grey)),
      DropdownButton<String>(
        value: _fromCurrency,
        isExpanded: true,
        items: AppConstants.majorCurrencies.map((currency) {
          return DropdownMenuItem<String>(value: currency, child: Text(currency));
        }).toList(),
        onChanged: (value) {
          if (value != null) {
            setState(() {
              _fromCurrency = value;
              _hasConverted = false;
            });
            _loadExchangeRate();
          }
        },
      ),
    ]);
  }

  Widget _buildToDropdown() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('A', style: TextStyle(fontSize: 14, color: Colors.grey)),
      DropdownButton<String>(
        value: _toCurrency,
        isExpanded: true,
        items: AppConstants.majorCurrencies.map((currency) {
          return DropdownMenuItem<String>(value: currency, child: Text(currency));
        }).toList(),
        onChanged: (value) {
          if (value != null) {
            setState(() {
              _toCurrency = value;
              _hasConverted = false;
            });
            _loadExchangeRate();
          }
        },
      ),
    ]);
  }

  Widget _buildSameCurrencyWarning() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange),
      ),
      child: Row(children: [
        const Icon(Icons.warning, color: Colors.orange),
        const SizedBox(width: 8),
        Expanded(
          child: Text('Selecciona monedas diferentes para convertir', style: TextStyle(color: Colors.orange[800], fontSize: 14)),
        ),
      ]),
    );
  }

  Widget _buildConvertButton() {
    final isSameCurrency = _fromCurrency == _toCurrency;
    final isValidAmount = _amountText.isNotEmpty && double.tryParse(_amountText.replaceAll(',', '.')) != null;

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: (isSameCurrency || !isValidAmount || _isLoading) ? null : _convertCurrency,
        style: ElevatedButton.styleFrom(
          backgroundColor: Color(AppConstants.primaryColor),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(vertical: 16),
          elevation: 4,
        ),
        child: _isLoading
            ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)))
            : Row(mainAxisAlignment: MainAxisAlignment.center, children: const [
                Icon(Icons.currency_exchange, size: 20),
                SizedBox(width: 8),
                Text('Convertir', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ]),
      ),
    );
  }

  Widget _buildResultCard() {
    final formatter = NumberFormat.currency(symbol: '', decimalDigits: AppConstants.converterDecimalDigits);

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Color(AppConstants.primaryColor).withOpacity(0.2), width: 1.5)),
      color: Color(AppConstants.cardColor),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          const Text('Resultado de la Conversión', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(AppConstants.textSecondary))),
          const SizedBox(height: 16),
          Text('${formatter.format(_amount)} $_fromCurrency =', style: const TextStyle(fontSize: 18, color: Color(AppConstants.textSecondary))),
          const SizedBox(height: 8),
          Text('${formatter.format(_convertedAmount)} $_toCurrency', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(AppConstants.primaryColor))),
          const SizedBox(height: 16),
          Divider(color: Colors.grey[300]),
          const SizedBox(height: 12),
          Text('Tasa: 1 $_fromCurrency = ${_exchangeRate.toStringAsFixed(4)} $_toCurrency', style: const TextStyle(fontSize: 14, color: Color(AppConstants.textSecondary))),
          const SizedBox(height: 8),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.access_time, size: 14, color: Colors.grey[600]),
            const SizedBox(width: 4),
            Text('Actualizado: ${DateFormat('HH:mm').format(DateTime.now())}', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
          ]),
        ]),
      ),
    );
  }

  Widget _buildErrorCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: Colors.red[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          const Icon(Icons.error_outline, color: Colors.red),
          const SizedBox(width: 12),
          Expanded(child: Text(_error ?? '', style: const TextStyle(color: Colors.red, fontSize: 14))),
        ]),
      ),
    );
  }
}
