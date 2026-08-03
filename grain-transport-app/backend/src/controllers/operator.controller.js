const Operator = require('../models/Operator');

exports.getOperators = async (req, res) => {
  try {
    const { empresaId, activo, search } = req.query;
    let query = {};

    if (req.user.rol === 'empresa') {
      query.empresaId = req.user.empresaId;
    } else if (empresaId) {
      query.empresaId = empresaId;
    }

    if (activo !== undefined) query.activo = activo === 'true';

    if (search) {
      query.$or = [
        { nombre: { $regex: search, $options: 'i' } },
        { licencia: { $regex: search, $options: 'i' } }
      ];
    }

    const operators = await Operator.find(query)
      .populate('empresaId', 'nombre')
      .sort({ nombre: 1 });

    res.status(200).json({
      success: true,
      count: operators.length,
      data: operators
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error del servidor',
      error: error.message
    });
  }
};

exports.getOperator = async (req, res) => {
  try {
    const operator = await Operator.findById(req.params.id).populate('empresaId', 'nombre');

    if (!operator) {
      return res.status(404).json({
        success: false,
        message: 'Operador no encontrado'
      });
    }

    res.status(200).json({
      success: true,
      data: operator
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error del servidor',
      error: error.message
    });
  }
};

exports.createOperator = async (req, res) => {
  try {
    if (req.user.rol === 'empresa') {
      req.body.empresaId = req.user.empresaId;
    }

    const operator = await Operator.create(req.body);

    res.status(201).json({
      success: true,
      data: operator
    });
  } catch (error) {
    if (error.code === 11000) {
      return res.status(400).json({
        success: false,
        message: 'Ya existe un operador con esa licencia'
      });
    }
    res.status(500).json({
      success: false,
      message: 'Error del servidor',
      error: error.message
    });
  }
};

exports.updateOperator = async (req, res) => {
  try {
    let operator = await Operator.findById(req.params.id);

    if (!operator) {
      return res.status(404).json({
        success: false,
        message: 'Operador no encontrado'
      });
    }

    if (req.user.rol === 'empresa' && operator.empresaId.toString() !== req.user.empresaId.toString()) {
      return res.status(403).json({
        success: false,
        message: 'No autorizado para modificar este operador'
      });
    }

    operator = await Operator.findByIdAndUpdate(
      req.params.id,
      req.body,
      { new: true, runValidators: true }
    );

    res.status(200).json({
      success: true,
      data: operator
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error del servidor',
      error: error.message
    });
  }
};

exports.deleteOperator = async (req, res) => {
  try {
    let operator = await Operator.findById(req.params.id);

    if (!operator) {
      return res.status(404).json({
        success: false,
        message: 'Operador no encontrado'
      });
    }

    if (req.user.rol === 'empresa' && operator.empresaId.toString() !== req.user.empresaId.toString()) {
      return res.status(403).json({
        success: false,
        message: 'No autorizado para eliminar este operador'
      });
    }

    operator = await Operator.findByIdAndUpdate(
      req.params.id,
      { activo: false },
      { new: true }
    );

    res.status(200).json({
      success: true,
      message: 'Operador desactivado correctamente'
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error del servidor',
      error: error.message
    });
  }
};
