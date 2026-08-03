import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../models/truck.dart';

class TrucksScreen extends StatefulWidget {
  const TrucksScreen({super.key});

  @override
  State<TrucksScreen> createState() => _TrucksScreenState();
}

class _TrucksScreenState extends State<TrucksScreen> {
  List<Truck> _trucks = [];
  bool _isLoading = true;
  String? _searchQuery;

  @override
  void initState() {
    super.initState();
    _loadTrucks();
  }

  Future<void> _loadTrucks() async {
    setState(() => _isLoading = true);

    try {
      final api = context.read<ApiService>();
      final params = <String, dynamic>{};
      if (_searchQuery != null && _searchQuery!.isNotEmpty) {
        params['search'] = _searchQuery;
      }

      final response = await api.get('/trucks', queryParameters: params);

      if (response.statusCode == 200) {
        setState(() {
          _trucks = (response.data['data'] as List)
              .map((t) => Truck.fromJson(t))
              .toList();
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
    final auth = context.watch<AuthService>();
    final canCreate = auth.user?.isAdmin == true || auth.user?.isEmpresa == true;

    return Column(
      children: [
        _buildSearchBar(),
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _trucks.isEmpty
                  ? const Center(
                      child: Text(
                        'No hay camiones registrados',
                        style: TextStyle(fontSize: 16, color: AppTheme.textSecondary),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadTrucks,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _trucks.length,
                        itemBuilder: (context, index) {
                          return _buildTruckCard(_trucks[index], canCreate);
                        },
                      ),
                    ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: AppTheme.surfaceColor,
      child: TextField(
        decoration: const InputDecoration(
          hintText: 'Buscar por matrícula...',
          prefixIcon: Icon(Icons.search),
          isDense: true,
        ),
        onChanged: (value) {
          setState(() => _searchQuery = value);
          _loadTrucks();
        },
      ),
    );
  }

  Widget _buildTruckCard(Truck truck, bool canEdit) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
          child: Icon(
            Icons.local_shipping,
            color: AppTheme.primaryColor,
          ),
        ),
        title: Text(
          truck.matricula,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Row(
              children: [
                _buildChip(truck.tipo == 'propio' ? 'Propio' : 'Tercero',
                    truck.tipo == 'propio' ? Colors.blue : Colors.orange),
                const SizedBox(width: 8),
                _buildChip('${truck.tonelaje}t', AppTheme.primaryColor),
              ],
            ),
            if (truck.empresaNombre != null) ...[
              const SizedBox(height: 4),
              Text(
                truck.empresaNombre!,
                style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
              ),
            ],
          ],
        ),
        trailing: canEdit
            ? PopupMenuButton(
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: ListTile(
                      leading: Icon(Icons.edit),
                      title: Text('Editar'),
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: ListTile(
                      leading: Icon(Icons.delete, color: AppTheme.errorColor),
                      title: Text('Eliminar',
                          style: TextStyle(color: AppTheme.errorColor)),
                    ),
                  ),
                ],
                onSelected: (value) {
                  if (value == 'edit') {
                    // TODO: Navigate to edit truck
                  } else if (value == 'delete') {
                    _deleteTruck(truck);
                  }
                },
              )
            : null,
      ),
    );
  }

  Widget _buildChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w500),
      ),
    );
  }

  Future<void> _deleteTruck(Truck truck) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Camión'),
        content: Text('¿Está seguro de eliminar el camión ${truck.matricula}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar',
                style: TextStyle(color: AppTheme.errorColor)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final api = context.read<ApiService>();
        await api.delete('/trucks/${truck.id}');
        _loadTrucks();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Camión eliminado'),
              backgroundColor: AppTheme.successColor,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      }
    }
  }
}
