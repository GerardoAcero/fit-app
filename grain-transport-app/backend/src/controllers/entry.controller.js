const Entry = require('../models/Entry');

exports.getEntries = async (req, res) => {
  try {
    const {
      empresaId,
      estado,
      tipoGrano,
      fechaInicio,
      fechaFin,
      page = 1,
      limit = 20
    } = req.query;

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

    const total = await Entry.countDocuments(query);
    const entries = await Entry.find(query)
      .populate('empresaId', 'nombre')
      .populate('truckId', 'matricula tipo tonelaje')
      .populate('operatorId', 'nombre licencia')
      .populate('creadoPor', 'nombre')
      .populate('aprobadoPor', 'nombre')
      .sort({ createdAt: -1 })
      .skip((page - 1) * limit)
      .limit(parseInt(limit));

    res.status(200).json({
      success: true,
      count: entries.length,
      total,
      totalPages: Math.ceil(total / limit),
      currentPage: parseInt(page),
      data: entries
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error del servidor',
      error: error.message
    });
  }
};

exports.getEntry = async (req, res) => {
  try {
    const entry = await Entry.findById(req.params.id)
      .populate('empresaId', 'nombre rfc')
      .populate('truckId', 'matricula tipo tonelaje marca modelo')
      .populate('operatorId', 'nombre licencia telefono')
      .populate('creadoPor', 'nombre email')
      .populate('aprobadoPor', 'nombre email');

    if (!entry) {
      return res.status(404).json({
        success: false,
        message: 'Registro no encontrado'
      });
    }

    if (req.user.rol === 'empresa' && entry.empresaId._id.toString() !== req.user.empresaId.toString()) {
      return res.status(403).json({
        success: false,
        message: 'No autorizado para ver este registro'
      });
    }

    res.status(200).json({
      success: true,
      data: entry
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error del servidor',
      error: error.message
    });
  }
};

exports.createEntry = async (req, res) => {
  try {
    if (req.user.rol === 'empresa') {
      req.body.empresaId = req.user.empresaId;
    }

    req.body.creadoPor = req.user._id;

    const entry = await Entry.create(req.body);

    const populatedEntry = await Entry.findById(entry._id)
      .populate('empresaId', 'nombre')
      .populate('truckId', 'matricula tipo tonelaje')
      .populate('operatorId', 'nombre licencia');

    res.status(201).json({
      success: true,
      data: populatedEntry
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error del servidor',
      error: error.message
    });
  }
};

exports.updateEntry = async (req, res) => {
  try {
    let entry = await Entry.findById(req.params.id);

    if (!entry) {
      return res.status(404).json({
        success: false,
        message: 'Registro no encontrado'
      });
    }

    if (req.user.rol === 'empresa' && entry.empresaId.toString() !== req.user.empresaId.toString()) {
      return res.status(403).json({
        success: false,
        message: 'No autorizado para modificar este registro'
      });
    }

    if (entry.estado === 'aprobado' && req.user.rol !== 'admin') {
      return res.status(400).json({
        success: false,
        message: 'No se puede modificar un registro aprobado'
      });
    }

    entry = await Entry.findByIdAndUpdate(
      req.params.id,
      req.body,
      { new: true, runValidators: true }
    )
      .populate('empresaId', 'nombre')
      .populate('truckId', 'matricula tipo tonelaje')
      .populate('operatorId', 'nombre licencia');

    res.status(200).json({
      success: true,
      data: entry
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error del servidor',
      error: error.message
    });
  }
};

exports.approveEntry = async (req, res) => {
  try {
    const entry = await Entry.findById(req.params.id);

    if (!entry) {
      return res.status(404).json({
        success: false,
        message: 'Registro no encontrado'
      });
    }

    if (entry.estado !== 'completado' && entry.estado !== 'pendiente') {
      return res.status(400).json({
        success: false,
        message: 'Solo se pueden aprobar registros completados o pendientes'
      });
    }

    entry.estado = 'aprobado';
    entry.aprobadoPor = req.user._id;
    entry.aprobadoEn = new Date();
    await entry.save();

    const populatedEntry = await Entry.findById(entry._id)
      .populate('empresaId', 'nombre')
      .populate('truckId', 'matricula tipo tonelaje')
      .populate('operatorId', 'nombre licencia')
      .populate('aprobadoPor', 'nombre');

    res.status(200).json({
      success: true,
      message: 'Registro aprobado correctamente',
      data: populatedEntry
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error del servidor',
      error: error.message
    });
  }
};

exports.rejectEntry = async (req, res) => {
  try {
    const { motivoRechazo } = req.body;

    if (!motivoRechazo) {
      return res.status(400).json({
        success: false,
        message: 'El motivo de rechazo es obligatorio'
      });
    }

    const entry = await Entry.findById(req.params.id);

    if (!entry) {
      return res.status(404).json({
        success: false,
        message: 'Registro no encontrado'
      });
    }

    entry.estado = 'rechazado';
    entry.aprobadoPor = req.user._id;
    entry.aprobadoEn = new Date();
    entry.motivoRechazo = motivoRechazo;
    await entry.save();

    const populatedEntry = await Entry.findById(entry._id)
      .populate('empresaId', 'nombre')
      .populate('truckId', 'matricula tipo tonelaje')
      .populate('operatorId', 'nombre licencia')
      .populate('aprobadoPor', 'nombre');

    res.status(200).json({
      success: true,
      message: 'Registro rechazado',
      data: populatedEntry
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error del servidor',
      error: error.message
    });
  }
};

exports.syncEntries = async (req, res) => {
  try {
    const { entries } = req.body;

    if (!entries || !Array.isArray(entries)) {
      return res.status(400).json({
        success: false,
        message: 'Se requiere un array de entradas'
      });
    }

    const results = {
      created: [],
      updated: [],
      errors: []
    };

    for (const entryData of entries) {
      try {
        if (entryData.syncId) {
          const existing = await Entry.findOne({ syncId: entryData.syncId });
          if (existing) {
            const updated = await Entry.findByIdAndUpdate(
              existing._id,
              entryData,
              { new: true }
            );
            results.updated.push(updated);
          } else {
            entryData.sincronizado = true;
            const created = await Entry.create(entryData);
            results.created.push(created);
          }
        } else {
          entryData.sincronizado = true;
          const created = await Entry.create(entryData);
          results.created.push(created);
        }
      } catch (error) {
        results.errors.push({
          data: entryData,
          error: error.message
        });
      }
    }

    res.status(200).json({
      success: true,
      message: `Sincronizados: ${results.created.length} creados, ${results.updated.length} actualizados, ${results.errors.length} errores`,
      data: results
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error del servidor',
      error: error.message
    });
  }
};
