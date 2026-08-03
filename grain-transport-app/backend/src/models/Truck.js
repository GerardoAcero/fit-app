const mongoose = require('mongoose');

const truckSchema = new mongoose.Schema({
  empresaId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Company',
    required: [true, 'La empresa es obligatoria']
  },
  matricula: {
    type: String,
    required: [true, 'La matrícula es obligatoria'],
    uppercase: true,
    trim: true
  },
  tipo: {
    type: String,
    enum: ['propio', 'tercero'],
    required: [true, 'El tipo de camión es obligatorio']
  },
  tonelaje: {
    type: Number,
    enum: [18, 38, 55],
    required: [true, 'El tonelaje es obligatorio']
  },
  tipoCarga: [{
    type: String,
    enum: ['soya', 'maiz_blanco', 'maiz_amarillo', 'trigo', 'sorgo', 'arroz', 'otro']
  }],
  marca: {
    type: String,
    trim: true
  },
  modelo: {
    type: String,
    trim: true
  },
  year: {
    type: Number
  },
  activo: {
    type: Boolean,
    default: true
  }
}, {
  timestamps: true
});

truckSchema.index({ empresaId: 1, matricula: 1 }, { unique: true });

module.exports = mongoose.model('Truck', truckSchema);
