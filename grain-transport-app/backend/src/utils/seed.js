const mongoose = require('mongoose');
const User = require('../models/User');
const Company = require('../models/Company');
require('dotenv').config();

const seedData = async () => {
  try {
    await mongoose.connect(process.env.MONGODB_URI);
    console.log('Conectado a MongoDB');

    const existingAdmin = await User.findOne({ email: 'admin@graintransport.com' });
    if (existingAdmin) {
      console.log('El admin ya existe');
    } else {
      const admin = await User.create({
        email: 'admin@graintransport.com',
        password: 'admin123',
        nombre: 'Administrador',
        rol: 'admin'
      });
      console.log('Admin creado:', admin.email);
    }

    const existingCompany = await Company.findOne({ rfc: 'TRN001' });
    if (!existingCompany) {
      const company = await Company.create({
        nombre: 'Transportes del Campo S.A. de C.V.',
        rfc: 'TRN001',
        telefono: '5551234567',
        email: 'contacto@transportescampo.com',
        direccion: 'Av. Industrial 123, Ciudad de México',
        representante: 'Juan Pérez García'
      });
      console.log('Empresa de ejemplo creada:', company.nombre);

      const empresaUser = await User.create({
        email: 'empresa@transportescampo.com',
        password: 'empresa123',
        nombre: 'Gerente Transportes del Campo',
        rol: 'empresa',
        empresaId: company._id
      });
      console.log('Usuario de empresa creado:', empresaUser.email);

      const operadorUser = await User.create({
        email: 'operador@transportescampo.com',
        password: 'operador123',
        nombre: 'Carlos López Martínez',
        rol: 'operador',
        empresaId: company._id
      });
      console.log('Usuario operador creado:', operadorUser.email);
    }

    console.log('Seed completado exitosamente');
    process.exit(0);
  } catch (error) {
    console.error('Error en seed:', error);
    process.exit(1);
  }
};

seedData();
