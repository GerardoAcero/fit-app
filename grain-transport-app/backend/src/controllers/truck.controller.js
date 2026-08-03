const Truck = require('../models/Truck');

exports.getTrucks = async (req, res) => {
  try {
    const { empresaId, tipo, tonelaje, activo, search } = req.query;
    let query = {};

    if (req.user.rol === 'empresa') {
      query.empresaId = req.user.empresaId;
    } else if (empresaId) {
      query.empresaId = empresaId;
    }

    if (tipo) query.tipo = tipo;
    if (tonelaje) query.tonelaje = parseInt(tonelaje);
    if (activo !== undefined) query.activo = activo === 'true';

    if (search) {
      query.matricula = { $regex: search, $options: 'i' };
    }

    const trucks = await Truck.find(query)
      .populate('empresaId', 'nombre')
      .sort({ matricula: 1 });

    res.status(200).json({
      success: true,
      count: trucks.length,
      data: trucks
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error del servidor',
      error: error.message
    });
  }
};

exports.getTruck = async (req, res) => {
  try {
    const truck = await Truck.findById(req.params.id).populate('empresaId', 'nombre');

    if (!truck) {
      return res.status(404).json({
        success: false,
        message: 'Camión no encontrado'
      });
    }

    res.status(200).json({
      success: true,
      data: truck
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error del servidor',
      error: error.message
    });
  }
};

exports.createTruck = async (req, res) => {
  try {
    if (req.user.rol === 'empresa') {
      req.body.empresaId = req.user.empresaId;
    }

    const truck = await Truck.create(req.body);

    res.status(201).json({
      success: true,
      data: truck
    });
  } catch (error) {
    if (error.code === 11000) {
      return res.status(400).json({
        success: false,
        message: 'Ya existe un camión con esa matrícula en la empresa'
      });
    }
    res.status(500).json({
      success: false,
      message: 'Error del servidor',
      error: error.message
    });
  }
};

exports.updateTruck = async (req, res) => {
  try {
    let truck = await Truck.findById(req.params.id);

    if (!truck) {
      return res.status(404).json({
        success: false,
        message: 'Camión no encontrado'
      });
    }

    if (req.user.rol === 'empresa' && truck.empresaId.toString() !== req.user.empresaId.toString()) {
      return res.status(403).json({
        success: false,
        message: 'No autorizado para modificar este camión'
      });
    }

    truck = await Truck.findByIdAndUpdate(
      req.params.id,
      req.body,
      { new: true, runValidators: true }
    );

    res.status(200).json({
      success: true,
      data: truck
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error del servidor',
      error: error.message
    });
  }
};

exports.deleteTruck = async (req, res) => {
  try {
    let truck = await Truck.findById(req.params.id);

    if (!truck) {
      return res.status(404).json({
        success: false,
        message: 'Camión no encontrado'
      });
    }

    if (req.user.rol === 'empresa' && truck.empresaId.toString() !== req.user.empresaId.toString()) {
      return res.status(403).json({
        success: false,
        message: 'No autorizado para eliminar este camión'
      });
    }

    truck = await Truck.findByIdAndUpdate(
      req.params.id,
      { activo: false },
      { new: true }
    );

    res.status(200).json({
      success: true,
      message: 'Camión desactivado correctamente'
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error del servidor',
      error: error.message
    });
  }
};
