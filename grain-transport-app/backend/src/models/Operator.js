const mongoose = require('mongoose');

const operatorSchema = new mongoose.Schema({
  empresaId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Company',
    required: [true, 'La empresa es obligatoria']
  },
  nombre: {
    type: String,
    required: [true, 'El nombre del operador es obligatorio'],
    trim: true
  },
  licencia: {
    type: String,
    required: [true, 'El número de licencia es obligatorio'],
    unique: true,
    trim: true
  },
  telefono: {
    type: String,
    trim: true
  },
  email: {
    type: String,
    lowercase: true,
    trim: true
  },
  activo: {
    type: Boolean,
    default: true
  }
}, {
  timestamps: true
});

module.exports = mongoose.model('Operator', operatorSchema);
