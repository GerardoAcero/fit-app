import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../config/theme.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../models/entry.dart';

class EntryDetailScreen extends StatelessWidget {
  final Entry entry;

  const EntryDetailScreen({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final isAdmin = auth.user?.isAdmin == true;
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del Registro'),
        actions: [
          if (isAdmin && (entry.estado == 'pendiente' || entry.estado == 'completado'))
            PopupMenuButton(
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'approve',
                  child: ListTile(
                    leading: Icon(Icons.check_circle, color: AppTheme.successColor),
                    title: Text('Aprobar'),
                  ),
                ),
                const PopupMenuItem(
                  value: 'reject',
                  child: ListTile(
                    leading: Icon(Icons.cancel, color: AppTheme.errorColor),
                    title: Text('Rechazar'),
                  ),
                ),
              ],
              onSelected: (value) {
                if (value == 'approve') {
                  _approveEntry(context);
                } else if (value == 'reject') {
                  _showRejectDialog(context);
                }
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatusHeader(),
            const SizedBox(height: 16),
            _buildInfoCard('Empresa', [
              _buildInfoRow('Nombre', entry.empresaNombre ?? 'N/A'),
            ]),
            _buildInfoCard('Camión', [
              _buildInfoRow('Matrícula', entry.truckMatricula ?? 'N/A'),
              _buildInfoRow('Tipo', entry.truckTipo ?? 'N/A'),
              _buildInfoRow('Tonelaje', '${entry.tonelajeEstimado} ton'),
            ]),
            _buildInfoCard('Operador', [
              _buildInfoRow('Nombre', entry.operatorNombre ?? 'N/A'),
            ]),
            _buildInfoCard('Carga', [
              _buildInfoRow('Tipo de Grano', AppTheme.getGranoText(entry.tipoGrano)),
              _buildInfoRow('Maniobra', AppTheme.getManiobraText(entry.tipoManiobra)),
              if (entry.numeroGuia != null)
                _buildInfoRow('N° Guía', entry.numeroGuia!),
            ]),
            _buildInfoCard('Tiempos', [
              if (entry.horaEntradaFabrica != null)
                _buildInfoRow('Entrada Fábrica', dateFormat.format(entry.horaEntradaFabrica!)),
              if (entry.horaEntradaBascula != null)
                _buildInfoRow('Entrada Báscula', dateFormat.format(entry.horaEntradaBascula!)),
              if (entry.horaCarga != null)
                _buildInfoRow('Hora Carga', dateFormat.format(entry.horaCarga!)),
              if (entry.horaSalidaBascula != null)
                _buildInfoRow('Salida Báscula', dateFormat.format(entry.horaSalidaBascula!)),
              if (entry.horaSalida != null)
                _buildInfoRow('Salida', dateFormat.format(entry.horaSalida!)),
            ]),
            _buildInfoCard('Pesos', [
              _buildInfoRow('Peso Entrada', '${entry.pesoEntrada?.toStringAsFixed(0) ?? 'N/A'} kg'),
              _buildInfoRow('Peso Salida', '${entry.pesoSalida?.toStringAsFixed(0) ?? 'N/A'} kg'),
              _buildInfoRow(
                'Peso Neto',
                '${entry.pesoNeto?.toStringAsFixed(0) ?? 'N/A'} kg',
                isHighlighted: true,
              ),
            ]),
            if (entry.observaciones != null && entry.observaciones!.isNotEmpty)
              _buildInfoCard('Observaciones', [
                Text(entry.observaciones!, style: const TextStyle(fontSize: 14)),
              ]),
            if (entry.aprobadoPorNombre != null)
              _buildInfoCard('Aprobación', [
                _buildInfoRow('Aprobado por', entry.aprobadoPorNombre!),
                if (entry.aprobadoEn != null)
                  _buildInfoRow('Fecha', dateFormat.format(entry.aprobadoEn!)),
                if (entry.motivoRechazo != null)
                  _buildInfoRow('Motivo Rechazo', entry.motivoRechazo!,
                      isError: true),
              ]),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.getEstadoColor(entry.estado).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.getEstadoColor(entry.estado),
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Icon(
            _getEstadoIcon(entry.estado),
            size: 48,
            color: AppTheme.getEstadoColor(entry.estado),
          ),
          const SizedBox(height: 8),
          Text(
            AppTheme.getEstadoText(entry.estado),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.getEstadoColor(entry.estado),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getEstadoIcon(String estado) {
    switch (estado) {
      case 'pendiente':
        return Icons.hourglass_empty;
      case 'en_proceso':
        return Icons.sync;
      case 'completado':
        return Icons.check_circle_outline;
      case 'aprobado':
        return Icons.verified;
      case 'rechazado':
        return Icons.cancel_outlined;
      default:
        return Icons.help_outline;
    }
  }

  Widget _buildInfoCard(String title, List<Widget> children) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
            const Divider(),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value,
      {bool isHighlighted = false, bool isError = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: AppTheme.textSecondary),
          ),
          Flexible(
            child: Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: isError
                    ? AppTheme.errorColor
                    : isHighlighted
                        ? AppTheme.primaryColor
                        : AppTheme.textPrimary,
                fontSize: isHighlighted ? 16 : 14,
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _approveEntry(BuildContext context) async {
    try {
      final api = context.read<ApiService>();
      await api.put('/entries/${entry.id}/approve');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Registro aprobado'),
            backgroundColor: AppTheme.successColor,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  void _showRejectDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rechazar Registro'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Motivo de rechazo',
            hintText: 'Ingrese el motivo...',
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              if (controller.text.isNotEmpty) {
                Navigator.pop(context);
                await _rejectEntry(context, controller.text);
              }
            },
            child: const Text('Rechazar',
                style: TextStyle(color: AppTheme.errorColor)),
          ),
        ],
      ),
    );
  }

  Future<void> _rejectEntry(BuildContext context, String motivo) async {
    try {
      final api = context.read<ApiService>();
      await api.put('/entries/${entry.id}/reject', data: {
        'motivoRechazo': motivo,
      });
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Registro rechazado'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }
}
