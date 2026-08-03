const Entry = require('../models/Entry');
const ExcelJS = require('exceljs');

exports.getDashboard = async (req, res) => {
  try {
    let matchQuery = {};
    if (req.user.rol === 'empresa') {
      matchQuery.empresaId = req.user.empresaId;
    }

    const hoy = new Date();
    hoy.setHours(0, 0, 0, 0);
    const mesActual = new Date(hoy.getFullYear(), hoy.getMonth(), 1);

    const [
      totalEntradas,
      entradasHoy,
      entradasMes,
      porEstado,
      porEmpresa,
      porGrano,
      porTonelaje
    ] = await Promise.all([
      Entry.countDocuments(matchQuery),
      Entry.countDocuments({
        ...matchQuery,
        createdAt: { $gte: hoy }
      }),
      Entry.countDocuments({
        ...matchQuery,
        createdAt: { $gte: mesActual }
      }),
      Entry.aggregate([
        { $match: matchQuery },
        { $group: { _id: '$estado', count: { $sum: 1 } } }
      ]),
      Entry.aggregate([
        { $match: matchQuery },
        {
          $group: {
            _id: '$empresaId',
            count: { $sum: 1 },
            pesoTotal: { $sum: '$pesoNeto' }
          }
        },
        { $lookup: { from: 'companies', localField: '_id', foreignField: '_id', as: 'empresa' } },
        { $unwind: '$empresa' },
        { $project: { nombre: '$empresa.nombre', count: 1, pesoTotal: 1 } }
      ]),
      Entry.aggregate([
        { $match: matchQuery },
        { $group: { _id: '$tipoGrano', count: { $sum: 1 }, pesoTotal: { $sum: '$pesoNeto' } } }
      ]),
      Entry.aggregate([
        { $match: matchQuery },
        { $group: { _id: '$tonelajeEstimado', count: { $sum: 1 } } }
      ])
    ]);

    res.status(200).json({
      success: true,
      data: {
        resumen: {
          totalEntradas,
          entradasHoy,
          entradasMes
        },
        porEstado: porEstado.reduce((acc, item) => {
          acc[item._id] = item.count;
          return acc;
        }, {}),
        porEmpresa,
        porGrano: porGrano.map(item => ({
          tipo: item._id,
          cantidad: item.count,
          pesoTotal: item.pesoTotal || 0
        })),
        porTonelaje: porTonelaje.map(item => ({
          tonelaje: item._id,
          cantidad: item.count
        }))
      }
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error del servidor',
      error: error.message
    });
  }
};

exports.exportToExcel = async (req, res) => {
  try {
    const { fechaInicio, fechaFin, empresaId, estado, tipoGrano } = req.query;

    let query = {};
    if (req.user.rol === 'empresa') {
      query.empresaId = req.user.empresaId;
    } else if (empresaId) {
      query.empresaId = empresaId;
    }

    if (estado) query.estado = estado;
    if (tipoGrano) query.tipoGrano = tipoGrano;

    if (fechaInicio || fechaFin) {
      query.createdAt = {};
      if (fechaInicio) query.createdAt.$gte = new Date(fechaInicio);
      if (fechaFin) query.createdAt.$lte = new Date(fechaFin);
    }

    const entries = await Entry.find(query)
      .populate('empresaId', 'nombre rfc')
      .populate('truckId', 'matricula tipo tonelaje')
      .populate('operatorId', 'nombre licencia')
      .populate('creadoPor', 'nombre')
      .populate('aprobadoPor', 'nombre')
      .sort({ createdAt: -1 });

    const workbook = new ExcelJS.Workbook();
    workbook.creator = 'Grain Transport App';
    workbook.created = new Date();

    const worksheet = workbook.addWorksheet('Registros de Transporte', {
      properties: { tabColor: { argb: '2196F3' } }
    });

    worksheet.columns = [
      { header: 'Fecha', key: 'fecha', width: 20 },
      { header: 'Empresa', key: 'empresa', width: 25 },
      { header: 'Matrícula', key: 'matricula', width: 15 },
      { header: 'Tipo Camión', key: 'tipoCamion', width: 15 },
      { header: 'Tonelaje', key: 'tonelaje', width: 12 },
      { header: 'Operador', key: 'operador', width: 25 },
      { header: 'Tipo Grano', key: 'tipoGrano', width: 15 },
      { header: 'Tipo Maniobra', key: 'tipoManiobra', width: 18 },
      { header: 'N° Guía', key: 'numeroGuia', width: 15 },
      { header: 'Entrada Fábrica', key: 'entradaFabrica', width: 20 },
      { header: 'Entrada Báscula', key: 'entradaBascula', width: 20 },
      { header: 'Hora Carga', key: 'horaCarga', width: 20 },
      { header: 'Salida Báscula', key: 'salidaBascula', width: 20 },
      { header: 'Salida', key: 'salida', width: 20 },
      { header: 'Peso Entrada (kg)', key: 'pesoEntrada', width: 18 },
      { header: 'Peso Salida (kg)', key: 'pesoSalida', width: 18 },
      { header: 'Peso Neto (kg)', key: 'pesoNeto', width: 18 },
      { header: 'Estado', key: 'estado', width: 15 },
      { header: 'Observaciones', key: 'observaciones', width: 30 }
    ];

    worksheet.getRow(1).font = { bold: true, color: { argb: 'FFFFFF' } };
    worksheet.getRow(1).fill = {
      type: 'pattern',
      pattern: 'solid',
      fgColor: { argb: '2196F3' }
    };

    const formatFecha = (date) => {
      if (!date) return '';
      return new Date(date).toLocaleString('es-MX');
    };

    const formatGrano = (grano) => {
      const map = {
        soya: 'Soya',
        maiz_blanco: 'Maíz Blanco',
        maiz_amarillo: 'Maíz Amarillo',
        trigo: 'Trigo',
        sorgo: 'Sorgo',
        arroz: 'Arroz',
        otro: 'Otro'
      };
      return map[grano] || grano;
    };

    const formatManiobra = (maniobra) => {
      const map = {
        descarga_directa: 'Descarga Directa',
        acarreo: 'Acarreo',
        transferencia: 'Transferencia',
        almacenamiento: 'Almacenamiento'
      };
      return map[maniobra] || maniobra;
    };

    const formatEstado = (estado) => {
      const map = {
        pendiente: 'Pendiente',
        en_proceso: 'En Proceso',
        completado: 'Completado',
        aprobado: 'Aprobado',
        rechazado: 'Rechazado'
      };
      return map[estado] || estado;
    };

    entries.forEach((entry) => {
      worksheet.addRow({
        fecha: formatFecha(entry.createdAt),
        empresa: entry.empresaId?.nombre || '',
        matricula: entry.truckId?.matricula || '',
        tipoCamion: entry.truckId?.tipo || '',
        tonelaje: entry.tonelajeEstimado,
        operador: entry.operatorId?.nombre || '',
        tipoGrano: formatGrano(entry.tipoGrano),
        tipoManiobra: formatManiobra(entry.tipoManiobra),
        numeroGuia: entry.numeroGuia || '',
        entradaFabrica: formatFecha(entry.horaEntradaFabrica),
        entradaBascula: formatFecha(entry.horaEntradaBascula),
        horaCarga: formatFecha(entry.horaCarga),
        salidaBascula: formatFecha(entry.horaSalidaBascula),
        salida: formatFecha(entry.horaSalida),
        pesoEntrada: entry.pesoEntrada || 0,
        pesoSalida: entry.pesoSalida || 0,
        pesoNeto: entry.pesoNeto || 0,
        estado: formatEstado(entry.estado),
        observaciones: entry.observaciones || ''
      });
    });

    res.setHeader('Content-Type', 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
    res.setHeader('Content-Disposition', 'attachment; filename=registros_transporte.xlsx');

    await workbook.xlsx.write(res);
    res.end();
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error al generar Excel',
      error: error.message
    });
  }
};
