import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../services/api_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, dynamic>? _dashboardData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() => _isLoading = true);

    try {
      final api = context.read<ApiService>();
      final response = await api.get('/reports/dashboard');

      if (response.statusCode == 200) {
        setState(() {
          _dashboardData = response.data['data'];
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
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_dashboardData == null) {
      return const Center(child: Text('Error al cargar datos'));
    }

    final resumen = _dashboardData!['resumen'] ?? {};
    final porEstado = _dashboardData!['porEstado'] ?? {};
    final porGrano = _dashboardData!['porGrano'] ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Resumen General',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryColor,
            ),
          ),
          const SizedBox(height: 16),
          _buildSummaryCards(resumen),
          const SizedBox(height: 24),
          const Text(
            'Registros por Estado',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _buildEstadoCards(porEstado),
          const SizedBox(height: 24),
          const Text(
            'Registros por Tipo de Grano',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _buildGranoCards(porGrano),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(Map<String, dynamic> resumen) {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      children: [
        _buildStatCard(
          'Total Registros',
          '${resumen['totalEntradas'] ?? 0}',
          Icons.list_alt,
          AppTheme.primaryColor,
        ),
        _buildStatCard(
          'Hoy',
          '${resumen['entradasHoy'] ?? 0}',
          Icons.today,
          AppTheme.secondaryColor,
        ),
        _buildStatCard(
          'Este Mes',
          '${resumen['entradasMes'] ?? 0}',
          Icons.calendar_month,
          Colors.teal,
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEstadoCards(Map<String, dynamic> porEstado) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _buildEstadoChip('Pendiente', porEstado['pendiente'] ?? 0, Colors.orange),
        _buildEstadoChip('En Proceso', porEstado['en_proceso'] ?? 0, Colors.blue),
        _buildEstadoChip('Completado', porEstado['completado'] ?? 0, Colors.green),
        _buildEstadoChip('Aprobado', porEstado['aprobado'] ?? 0, Colors.teal),
        _buildEstadoChip('Rechazado', porEstado['rechazado'] ?? 0, Colors.red),
      ],
    );
  }

  Widget _buildEstadoChip(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text('$label: $count'),
        ],
      ),
    );
  }

  Widget _buildGranoCards(List<dynamic> porGrano) {
    if (porGrano.isEmpty) {
      return const Center(child: Text('No hay datos'));
    }

    return Column(
      children: porGrano.map<Widget>((grano) {
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: const Icon(Icons.grain, color: AppTheme.primaryColor),
            title: Text(AppTheme.getGranoText(grano['tipo'] ?? '')),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${grano['cantidad'] ?? 0}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                if (grano['pesoTotal'] != null)
                  Text(
                    '${(grano['pesoTotal'] / 1000).toStringAsFixed(1)} ton',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
