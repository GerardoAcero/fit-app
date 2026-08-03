const mongoose = require('mongoose');

const entrySchema = new mongoose.Schema({
  empresaId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Company',
    required: [true, 'La empresa es obligatoria']
  },
  truckId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Truck',
    required: [true, 'El camión es obligatorio']
  },
  operatorId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Operator',
    required: [true, 'El operador es obligatorio']
  },
  tipoGrano: {
    type: String,
    enum: ['soya', 'maiz_blanco', 'maiz_amarillo', 'trigo', 'sorgo', 'arroz', 'otro'],
    required: [true, 'El tipo de grano es obligatorio']
  },
  tipoManiobra: {
    type: String,
    enum: ['descarga_directa', 'acarreo', 'transferencia', 'almacenamiento'],
    required: [true, 'El tipo de maniobra es obligatorio']
  },
  tonelajeEstimado: {
    type: Number,
    required: [true, 'El tonelaje estimado es obligatorio']
  },
  numeroGuia: {
    type: String,
    trim: true
  },
  horaEntradaFabrica: {
    type: Date,
    required: [true, 'La hora de entrada a fábrica es obligatoria']
  },
  horaEntradaBascula: {
    type: Date
  },
  horaCarga: {
    type: Date
  },
  horaSalidaBascula: {
    type: Date
  },
  horaSalida: {
    type: Date
  },
  pesoEntrada: {
    type: Number,
    min: 0
  },
  pesoSalida: {
    type: Number,
    min: 0
  },
  pesoNeto: {
    type: Number,
    min: 0
  },
  estado: {
    type: String,
    enum: ['pendiente', 'en_proceso', 'completado', 'aprobado', 'rechazado'],
    default: 'pendiente'
  },
  observaciones: {
    type: String,
    trim: true
  },
  creadoPor: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true
  },
  aprobadoPor: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User'
  },
  aprobadoEn: {
    type: Date
  },
  motivoRechazo: {
    type: String,
    trim: true
  },
  syncId: {
    type: String,
    unique: true,
    sparse: true
  },
  sincronizado: {
    type: Boolean,
    default: true
  }
}, {
  timestamps: true
});

entrySchema.index({ empresaId: 1, createdAt: -1 });
entrySchema.index({ estado: 1 });
entrySchema.index({ syncId: 1 });

entrySchema.pre('save', function(next) {
  if (this.pesoEntrada && this.pesoSalida) {
    this.pesoNeto = this.pesoSalida - this.pesoEntrada;
  }
  next();
});

module.exports = mongoose.model('Entry', entrySchema);
