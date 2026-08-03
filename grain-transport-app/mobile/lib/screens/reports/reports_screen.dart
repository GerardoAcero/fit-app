import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:excel/excel.dart';
import '../../config/theme.dart';
import '../../services/api_service.dart';
import '../../models/entry.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  DateTime? _fechaInicio;
  DateTime? _fechaFin;
  String? _selectedGrano;
  String? _selectedEstado;
  List<Entry> _entries = [];
  bool _isLoading = false;
  bool _hasSearched = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildFilters(),
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : !_hasSearched
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.assessment, size: 64, color: AppTheme.textSecondary),
                          SizedBox(height: 16),
                          Text(
                            'Seleccione los filtros y presione Buscar',
                            style: TextStyle(color: AppTheme.textSecondary),
                          ),
                        ],
                      ),
                    )
                    : _entries.isEmpty
                        ? const Center(
                            child: Text(
                              'No se encontraron registros',
                              style: TextStyle(color: AppTheme.textSecondary),
                            ),
                          )
                        : _buildResults(),
        ),
      ],
    );
  }

  Widget _buildFilters() {
    final dateFormat = DateFormat('dd/MM/yyyy');

    return Container(
      padding: const EdgeInsets.all(16),
      color: AppTheme.surfaceColor,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Fecha Inicio',
                      style: TextStyle(fontSize: 12)),
                  subtitle: Text(
                    _fechaInicio != null
                        ? dateFormat.format(_fechaInicio!)
                        : 'Seleccionar',
                    style: const TextStyle(fontSize: 16),
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: _fechaInicio ?? DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                    );
                    if (date != null) {
                      setState(() => _fechaInicio = date);
                    }
                  },
                ),
              ),
              Expanded(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Fecha Fin',
                      style: TextStyle(fontSize: 12)),
                  subtitle: Text(
                    _fechaFin != null
                        ? dateFormat.format(_fechaFin!)
                        : 'Seleccionar',
                    style: const TextStyle(fontSize: 16),
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: _fechaFin ?? DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                    );
                    if (date != null) {
                      setState(() => _fechaFin = date);
                    }
                  },
                ),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _selectedGrano,
                  decoration: const InputDecoration(
                    labelText: 'Tipo de Grano',
                    isDense: true,
                  ),
                  items: const [
                    DropdownMenuItem(value: null, child: Text('Todos')),
                    DropdownMenuItem(value: 'soya', child: Text('Soya')),
                    DropdownMenuItem(
                        value: 'maiz_blanco', child: Text('Maíz Blanco')),
                    DropdownMenuItem(
                        value: 'maiz_amarillo', child: Text('Maíz Amarillo')),
                    DropdownMenuItem(value: 'trigo', child: Text('Trigo')),
                    DropdownMenuItem(value: 'sorgo', child: Text('Sorgo')),
                  ],
                  onChanged: (value) {
                    setState(() => _selectedGrano = value);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _selectedEstado,
                  decoration: const InputDecoration(
                    labelText: 'Estado',
                    isDense: true,
                  ),
                  items: const [
                    DropdownMenuItem(value: null, child: Text('Todos')),
                    DropdownMenuItem(
                        value: 'aprobado', child: Text('Aprobado')),
                    DropdownMenuItem(
                        value: 'completado', child: Text('Completado')),
                    DropdownMenuItem(
                        value: 'pendiente', child: Text('Pendiente')),
                  ],
                  onChanged: (value) {
                    setState(() => _selectedEstado = value);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _searchEntries,
                  icon: const Icon(Icons.search),
                  label: const Text('Buscar'),
                ),
              ),
              if (_entries.isNotEmpty) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _exportToExcel,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.secondaryColor,
                    ),
                    icon: const Icon(Icons.file_download),
                    label: const Text('Exportar Excel'),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResults() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          color: AppTheme.primaryColor.withOpacity(0.1),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${_entries.length} registros encontrados',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _entries.length,
            itemBuilder: (context, index) {
              return _buildEntryTile(_entries[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEntryTile(Entry entry) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(
          '${entry.truckMatricula ?? ''} - ${AppTheme.getGranoText(entry.tipoGrano)}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${entry.empresaNombre ?? ''}'),
            if (entry.horaEntradaFabrica != null)
              Text('Entrada: ${dateFormat.format(entry.horaEntradaFabrica!)}'),
            if (entry.pesoNeto != null)
              Text('Peso Neto: ${entry.pesoNeto?.toStringAsFixed(0)} kg'),
          ],
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AppTheme.getEstadoColor(entry.estado).withOpacity(0.1),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            AppTheme.getEstadoText(entry.estado),
            style: TextStyle(
              color: AppTheme.getEstadoColor(entry.estado),
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _searchEntries() async {
    setState(() => _isLoading = true);

    try {
      final api = context.read<ApiService>();
      final params = <String, dynamic>{};

      if (_fechaInicio != null) {
        params['fechaInicio'] = _fechaInicio!.toIso8601String();
      }
      if (_fechaFin != null) {
        params['fechaFin'] = _fechaFin!.toIso8601String();
      }
      if (_selectedGrano != null) params['tipoGrano'] = _selectedGrano;
      if (_selectedEstado != null) params['estado'] = _selectedEstado;

      final response = await api.get('/entries', queryParameters: params);

      if (response.statusCode == 200) {
        setState(() {
          _entries = (response.data['data'] as List)
              .map((e) => Entry.fromJson(e))
              .toList();
          _isLoading = false;
          _hasSearched = true;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _exportToExcel() async {
    try {
      final excel = Excel.createExcel();
      final sheet = excel['Registros'];

      sheet.appendRow([
        TextCellValue('Fecha'),
        TextCellValue('Empresa'),
        TextCellValue('Matrícula'),
        TextCellValue('Tipo'),
        TextCellValue('Tonelaje'),
        TextCellValue('Operador'),
        TextCellValue('Grano'),
        TextCellValue('Maniobra'),
        TextCellValue('Entrada Fábrica'),
        TextCellValue('Salida'),
        TextCellValue('Peso Neto (kg)'),
        TextCellValue('Estado'),
      ]);

      final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

      for (var entry in _entries) {
        sheet.appendRow([
          TextCellValue(
              entry.createdAt != null ? dateFormat.format(entry.createdAt!) : ''),
          TextCellValue(entry.empresaNombre ?? ''),
          TextCellValue(entry.truckMatricula ?? ''),
          TextCellValue(entry.truckTipo ?? ''),
          TextCellValue('${entry.tonelajeEstimado}'),
          TextCellValue(entry.operatorNombre ?? ''),
          TextCellValue(AppTheme.getGranoText(entry.tipoGrano)),
          TextCellValue(AppTheme.getManiobraText(entry.tipoManiobra)),
          TextCellValue(entry.horaEntradaFabrica != null
              ? dateFormat.format(entry.horaEntradaFabrica!)
              : ''),
          TextCellValue(entry.horaSalida != null
              ? dateFormat.format(entry.horaSalida!)
              : ''),
          TextCellValue('${entry.pesoNeto?.toStringAsFixed(0) ?? 'N/A'}'),
          TextCellValue(AppTheme.getEstadoText(entry.estado)),
        ]);
      }

      final directory = await getApplicationDocumentsDirectory();
      final fileName =
          'registros_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.xlsx';
      final file = File('${directory.path}/$fileName');

      final fileBytes = excel.save();
      if (fileBytes != null) {
        await file.writeAsBytes(fileBytes);

        if (mounted) {
          await Share.shareXFiles(
            [XFile(file.path)],
            text: 'Reporte de Registros de Transporte',
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error exportando: $e')),
        );
      }
    }
  }
}
