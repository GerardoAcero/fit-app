import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../config/theme.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../models/entry.dart';
import 'entry_detail_screen.dart';
import 'entry_form_screen.dart';

class EntriesScreen extends StatefulWidget {
  const EntriesScreen({super.key});

  @override
  State<EntriesScreen> createState() => _EntriesScreenState();
}

class _EntriesScreenState extends State<EntriesScreen> {
  List<Entry> _entries = [];
  bool _isLoading = true;
  String? _selectedEstado;
  String? _selectedGrano;
  int _currentPage = 1;
  int _totalPages = 1;

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    setState(() => _isLoading = true);

    try {
      final api = context.read<ApiService>();
      final params = <String, dynamic>{
        'page': _currentPage.toString(),
        'limit': '20',
      };

      if (_selectedEstado != null) params['estado'] = _selectedEstado;
      if (_selectedGrano != null) params['tipoGrano'] = _selectedGrano;

      final response = await api.get('/entries', queryParameters: params);

      if (response.statusCode == 200) {
        final data = response.data;
        setState(() {
          _entries = (data['data'] as List)
              .map((e) => Entry.fromJson(e))
              .toList();
          _totalPages = data['totalPages'] ?? 1;
          _isLoading = false;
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

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildFilters(),
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _entries.isEmpty
                  ? const Center(
                      child: Text(
                        'No hay registros',
                        style: TextStyle(fontSize: 16, color: AppTheme.textSecondary),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadEntries,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _entries.length,
                        itemBuilder: (context, index) {
                          return _buildEntryCard(_entries[index]);
                        },
                      ),
                    ),
        ),
        if (_totalPages > 1) _buildPagination(),
      ],
    );
  }

  Widget _buildFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: AppTheme.surfaceColor,
      child: Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<String>(
              value: _selectedEstado,
              decoration: const InputDecoration(
                labelText: 'Estado',
                isDense: true,
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: const [
                DropdownMenuItem(value: null, child: Text('Todos')),
                DropdownMenuItem(value: 'pendiente', child: Text('Pendiente')),
                DropdownMenuItem(value: 'en_proceso', child: Text('En Proceso')),
                DropdownMenuItem(value: 'completado', child: Text('Completado')),
                DropdownMenuItem(value: 'aprobado', child: Text('Aprobado')),
                DropdownMenuItem(value: 'rechazado', child: Text('Rechazado')),
              ],
              onChanged: (value) {
                setState(() => _selectedEstado = value);
                _currentPage = 1;
                _loadEntries();
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButtonFormField<String>(
              value: _selectedGrano,
              decoration: const InputDecoration(
                labelText: 'Grano',
                isDense: true,
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: const [
                DropdownMenuItem(value: null, child: Text('Todos')),
                DropdownMenuItem(value: 'soya', child: Text('Soya')),
                DropdownMenuItem(value: 'maiz_blanco', child: Text('Maíz Blanco')),
                DropdownMenuItem(value: 'maiz_amarillo', child: Text('Maíz Amarillo')),
                DropdownMenuItem(value: 'trigo', child: Text('Trigo')),
                DropdownMenuItem(value: 'sorgo', child: Text('Sorgo')),
              ],
              onChanged: (value) {
                setState(() => _selectedGrano = value);
                _currentPage = 1;
                _loadEntries();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEntryCard(Entry entry) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => EntryDetailScreen(entry: entry),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      entry.empresaNombre ?? 'Sin empresa',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.getEstadoColor(entry.estado).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      AppTheme.getEstadoText(entry.estado),
                      style: TextStyle(
                        color: AppTheme.getEstadoColor(entry.estado),
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.local_shipping, size: 16, color: AppTheme.textSecondary),
                  const SizedBox(width: 8),
                  Text('${entry.truckMatricula ?? ''} - ${entry.truckTipo ?? ''}'),
                  const Spacer(),
                  const Icon(Icons.grain, size: 16, color: AppTheme.textSecondary),
                  const SizedBox(width: 8),
                  Text(AppTheme.getGranoText(entry.tipoGrano)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.person, size: 16, color: AppTheme.textSecondary),
                  const SizedBox(width: 8),
                  Text(entry.operatorNombre ?? ''),
                  const Spacer(),
                  Text(
                    '${entry.tonelajeEstimado} ton',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ],
              ),
              if (entry.horaEntradaFabrica != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.access_time, size: 16, color: AppTheme.textSecondary),
                    const SizedBox(width: 8),
                    Text(
                      'Entrada: ${dateFormat.format(entry.horaEntradaFabrica!)}',
                      style: const TextStyle(color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ],
              if (entry.pesoNeto != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.scale, size: 16, color: AppTheme.textSecondary),
                    const SizedBox(width: 8),
                    Text(
                      'Peso Neto: ${entry.pesoNeto?.toStringAsFixed(0) ?? 0} kg',
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPagination() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      color: AppTheme.surfaceColor,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: _currentPage > 1
                ? () {
                    setState(() => _currentPage--);
                    _loadEntries();
                  }
                : null,
          ),
          Text('Página $_currentPage de $_totalPages'),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: _currentPage < _totalPages
                ? () {
                    setState(() => _currentPage++);
                    _loadEntries();
                  }
                : null,
          ),
        ],
      ),
    );
  }
}
