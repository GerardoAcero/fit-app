import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../config/theme.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../models/truck.dart';
import '../../models/operator.dart';
import '../../models/company.dart';

class EntryFormScreen extends StatefulWidget {
  const EntryFormScreen({super.key});

  @override
  State<EntryFormScreen> createState() => _EntryFormScreenState();
}

class _EntryFormScreenState extends State<EntryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  List<Company> _companies = [];
  List<Truck> _trucks = [];
  List<Operator> _operators = [];

  String? _selectedEmpresaId;
  String? _selectedTruckId;
  String? _selectedOperatorId;
  String? _selectedGrano;
  String? _selectedManiobra;
  final _tonelajeController = TextEditingController();
  final _guiaController = TextEditingController();
  final _observacionesController = TextEditingController();

  DateTime? _horaEntradaFabrica;
  DateTime? _horaEntradaBascula;
  DateTime? _horaCarga;
  DateTime? _horaSalidaBascula;
  DateTime? _horaSalida;

  final _pesoEntradaController = TextEditingController();
  final _pesoSalidaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _tonelajeController.dispose();
    _guiaController.dispose();
    _observacionesController.dispose();
    _pesoEntradaController.dispose();
    _pesoSalidaController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      final api = context.read<ApiService>();
      final auth = context.read<AuthService>();

      if (auth.user?.isEmpresa == true) {
        _selectedEmpresaId = auth.user?.empresaId;
      } else {
        final companiesRes = await api.get('/companies');
        if (companiesRes.statusCode == 200) {
          _companies = (companiesRes.data['data'] as List)
              .map((c) => Company.fromJson(c))
              .toList();
        }
      }

      await _loadTrucks();
      await _loadOperators();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error cargando datos: $e')),
        );
      }
    }

    setState(() => _isLoading = false);
  }

  Future<void> _loadTrucks() async {
    if (_selectedEmpresaId == null) return;

    try {
      final api = context.read<ApiService>();
      final response = await api.get('/trucks',
          queryParameters: {'empresaId': _selectedEmpresaId});

      if (response.statusCode == 200) {
        _trucks = (response.data['data'] as List)
            .map((t) => Truck.fromJson(t))
            .toList();
      }
    } catch (e) {
      print('Error loading trucks: $e');
    }
  }

  Future<void> _loadOperators() async {
    if (_selectedEmpresaId == null) return;

    try {
      final api = context.read<ApiService>();
      final response = await api.get('/operators',
          queryParameters: {'empresaId': _selectedEmpresaId});

      if (response.statusCode == 200) {
        _operators = (response.data['data'] as List)
            .map((o) => Operator.fromJson(o))
            .toList();
      }
    } catch (e) {
      print('Error loading operators: $e');
    }
  }

  Future<void> _selectDateTime(Function(DateTime) onSelected) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );

    if (date != null && mounted) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );

      if (time != null) {
        final dateTime = DateTime(
          date.year,
          date.month,
          date.day,
          time.hour,
          time.minute,
        );
        onSelected(dateTime);
      }
    }
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_horaEntradaFabrica == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seleccione la hora de entrada a fábrica')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final api = context.read<ApiService>();
      final auth = context.read<AuthService>();

      final data = {
        'empresaId': _selectedEmpresaId,
        'truckId': _selectedTruckId,
        'operatorId': _selectedOperatorId,
        'tipoGrano': _selectedGrano,
        'tipoManiobra': _selectedManiobra,
        'tonelajeEstimado': double.tryParse(_tonelajeController.text) ?? 0,
        'numeroGuia': _guiaController.text.isNotEmpty ? _guiaController.text : null,
        'horaEntradaFabrica': _horaEntradaFabrica?.toIso8601String(),
        'horaEntradaBascula': _horaEntradaBascula?.toIso8601String(),
        'horaCarga': _horaCarga?.toIso8601String(),
        'horaSalidaBascula': _horaSalidaBascula?.toIso8601String(),
        'horaSalida': _horaSalida?.toIso8601String(),
        'pesoEntrada': double.tryParse(_pesoEntradaController.text),
        'pesoSalida': double.tryParse(_pesoSalidaController.text),
        'observaciones': _observacionesController.text.isNotEmpty
            ? _observacionesController.text
            : null,
      };

      final response = await api.post('/entries', data: data);

      if (response.statusCode == 201) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Registro creado exitosamente'),
              backgroundColor: AppTheme.successColor,
            ),
          );
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final isEmpresa = auth.user?.isEmpresa == true;
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nuevo Registro'),
      ),
      body: _isLoading && _companies.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!isEmpresa) ...[
                      const Text('Empresa Transportista',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: _selectedEmpresaId,
                        decoration: const InputDecoration(
                          labelText: 'Seleccionar empresa',
                        ),
                        items: _companies
                            .map((c) => DropdownMenuItem(
                                  value: c.id,
                                  child: Text(c.nombre),
                                ))
                            .toList(),
                        onChanged: (value) async {
                          setState(() {
                            _selectedEmpresaId = value;
                            _selectedTruckId = null;
                            _selectedOperatorId = null;
                          });
                          await _loadTrucks();
                          await _loadOperators();
                          setState(() {});
                        },
                        validator: (value) =>
                            value == null ? 'Seleccione una empresa' : null,
                      ),
                      const SizedBox(height: 16),
                    ],
                    const Text('Camión',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _selectedTruckId,
                      decoration: const InputDecoration(
                        labelText: 'Seleccionar camión',
                      ),
                      items: _trucks
                          .map((t) => DropdownMenuItem(
                                value: t.id,
                                child: Text(
                                    '${t.matricula} - ${t.tipo} (${t.tonelaje}t)'),
                              ))
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedTruckId = value;
                          final truck = _trucks.firstWhere((t) => t.id == value);
                          _tonelajeController.text = truck.tonelaje.toString();
                        });
                      },
                      validator: (value) =>
                          value == null ? 'Seleccione un camión' : null,
                    ),
                    const SizedBox(height: 16),
                    const Text('Operador',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _selectedOperatorId,
                      decoration: const InputDecoration(
                        labelText: 'Seleccionar operador',
                      ),
                      items: _operators
                          .map((o) => DropdownMenuItem(
                                value: o.id,
                                child: Text(o.nombre),
                              ))
                          .toList(),
                      onChanged: (value) {
                        setState(() => _selectedOperatorId = value);
                      },
                      validator: (value) =>
                          value == null ? 'Seleccione un operador' : null,
                    ),
                    const SizedBox(height: 16),
                    const Text('Tipo de Carga',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _selectedGrano,
                      decoration: const InputDecoration(
                        labelText: 'Tipo de grano',
                      ),
                      items: const [
                        DropdownMenuItem(value: 'soya', child: Text('Soya')),
                        DropdownMenuItem(
                            value: 'maiz_blanco', child: Text('Maíz Blanco')),
                        DropdownMenuItem(
                            value: 'maiz_amarillo', child: Text('Maíz Amarillo')),
                        DropdownMenuItem(value: 'trigo', child: Text('Trigo')),
                        DropdownMenuItem(value: 'sorgo', child: Text('Sorgo')),
                        DropdownMenuItem(value: 'arroz', child: Text('Arroz')),
                        DropdownMenuItem(value: 'otro', child: Text('Otro')),
                      ],
                      onChanged: (value) {
                        setState(() => _selectedGrano = value);
                      },
                      validator: (value) =>
                          value == null ? 'Seleccione el tipo de grano' : null,
                    ),
                    const SizedBox(height: 16),
                    const Text('Tipo de Maniobra',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _selectedManiobra,
                      decoration: const InputDecoration(
                        labelText: 'Tipo de maniobra',
                      ),
                      items: const [
                        DropdownMenuItem(
                            value: 'descarga_directa',
                            child: Text('Descarga Directa')),
                        DropdownMenuItem(
                            value: 'acarreo', child: Text('Acarreo')),
                        DropdownMenuItem(
                            value: 'transferencia', child: Text('Transferencia')),
                        DropdownMenuItem(
                            value: 'almacenamiento',
                            child: Text('Almacenamiento')),
                      ],
                      onChanged: (value) {
                        setState(() => _selectedManiobra = value);
                      },
                      validator: (value) =>
                          value == null ? 'Seleccione el tipo de maniobra' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _tonelajeController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Tonelaje Estimado',
                        suffixText: 'ton',
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Ingrese el tonelaje';
                        }
                        if (double.tryParse(value) == null) {
                          return 'Ingrese un número válido';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _guiaController,
                      decoration: const InputDecoration(
                        labelText: 'N° Guía (opcional)',
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text('Horarios',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: AppTheme.primaryColor)),
                    const Divider(),
                    _buildDateTimeField(
                      'Entrada a Fábrica *',
                      _horaEntradaFabrica,
                      (dt) => setState(() => _horaEntradaFabrica = dt),
                      dateFormat,
                      required: true,
                    ),
                    _buildDateTimeField(
                      'Entrada Báscula',
                      _horaEntradaBascula,
                      (dt) => setState(() => _horaEntradaBascula = dt),
                      dateFormat,
                    ),
                    _buildDateTimeField(
                      'Hora de Carga',
                      _horaCarga,
                      (dt) => setState(() => _horaCarga = dt),
                      dateFormat,
                    ),
                    _buildDateTimeField(
                      'Salida Báscula',
                      _horaSalidaBascula,
                      (dt) => setState(() => _horaSalidaBascula = dt),
                      dateFormat,
                    ),
                    _buildDateTimeField(
                      'Salida',
                      _horaSalida,
                      (dt) => setState(() => _horaSalida = dt),
                      dateFormat,
                    ),
                    const SizedBox(height: 24),
                    const Text('Pesos',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: AppTheme.primaryColor)),
                    const Divider(),
                    TextFormField(
                      controller: _pesoEntradaController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Peso Entrada (kg)',
                        suffixText: 'kg',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _pesoSalidaController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Peso Salida (kg)',
                        suffixText: 'kg',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _observacionesController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Observaciones (opcional)',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _handleSubmit,
                        child: _isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white)
                            : const Text('Guardar Registro',
                                style: TextStyle(fontSize: 16)),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildDateTimeField(
    String label,
    DateTime? value,
    Function(DateTime) onSelected,
    DateFormat dateFormat, {
    bool required = false,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label,
          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
      subtitle: Text(
        value != null ? dateFormat.format(value) : 'Toque para seleccionar',
        style: TextStyle(
          fontSize: 16,
          color: value != null ? AppTheme.textPrimary : AppTheme.textSecondary,
        ),
      ),
      trailing: const Icon(Icons.calendar_today),
      onTap: () => _selectDateTime(onSelected),
    );
  }
}
