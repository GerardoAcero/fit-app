const mongoose = require('mongoose');

const companySchema = new mongoose.Schema({
  nombre: {
    type: String,
    required: [true, 'El nombre de la empresa es obligatorio'],
    trim: true,
    unique: true
  },
  rfc: {
    type: String,
    required: [true, 'El RFC es obligatorio'],
    unique: true,
    uppercase: true,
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
  direccion: {
    type: String,
    trim: true
  },
  representante: {
    type: String,
    trim: true
  },
  activa: {
    type: Boolean,
    default: true
  }
}, {
  timestamps: true
});

module.exports = mongoose.model('Company', companySchema);
