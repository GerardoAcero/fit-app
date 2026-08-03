# Grain Transport App

Sistema de Gestión de Transporte de Granos para empresas transportistas.

## Descripción

Aplicación multiplataforma (móvil y escritorio) para el registro y control de entradas/salidas de camiones transportistas de granos en fábricas.

### Características Principales

- Gestión de múltiples empresas transportistas
- Control de flotilla de camiones (18, 38 y 55 toneladas)
- Registro de entradas/salidas con timestamps precisos
- Tipos de carga: Soya, Maíz Blanco, Maíz Amarillo, Trigo, Sorgo, Arroz
- Tipos de maniobra: Descarga Directa, Acarreo, Transferencia, Almacenamiento
- Panel de administración con estadísticas
- Exportación de datos a Excel
- Modo offline con sincronización automática
- Autenticación con roles (Admin, Empresa, Operador)

## Tecnologías

| Componente | Tecnología |
|------------|------------|
| Frontend | Flutter 3.x |
| Backend | Node.js + Express |
| Base de Datos | MongoDB Atlas |
| Autenticación | JWT |
| Offline | SQLite |

## Instalación

### Requisitos Previos

- Node.js 18.x+
- Flutter SDK 3.x+
- MongoDB Atlas (o local)
- Android Studio / VS Code

### Backend

```bash
cd grain-transport-app/backend
npm install

# Configurar .env con tus credenciales de MongoDB
# Copiar .env.example a .env

npm run seed  # Crear datos iniciales
npm run dev   # Iniciar servidor
```

### Frontend (Flutter)

```bash
cd grain-transport-app/mobile
flutter pub get
flutter run
```

## Estructura del Proyecto

```
grain-transport-app/
├── backend/                 # API Node.js + Express
│   ├── src/
│   │   ├── config/         # Configuración
│   │   ├── controllers/    # Controladores
│   │   ├── middleware/     # Middleware
│   │   ├── models/        # Modelos MongoDB
│   │   ├── routes/        # Rutas API
│   │   └── utils/         # Utilidades
│   └── package.json
│
├── mobile/                  # App Flutter
│   ├── lib/
│   │   ├── config/         # Configuración
│   │   ├── models/         # Modelos de datos
│   │   ├── screens/        # Pantallas
│   │   └── services/       # Servicios
│   └── pubspec.yaml
│
└── docs/                    # Documentación
```

## API Endpoints

### Autenticación
- `POST /api/auth/login` - Iniciar sesión
- `POST /api/auth/register` - Registrar usuario (admin)
- `GET /api/auth/me` - Obtener usuario actual

### Empresas
- `GET /api/companies` - Listar empresas
- `POST /api/companies` - Crear empresa
- `PUT /api/companies/:id` - Actualizar empresa

### Camiones
- `GET /api/trucks` - Listar camiones
- `POST /api/trucks` - Crear camión
- `PUT /api/trucks/:id` - Actualizar camión

### Registros
- `GET /api/entries` - Listar registros
- `POST /api/entries` - Crear registro
- `PUT /api/entries/:id/approve` - Aprobar registro
- `PUT /api/entries/:id/reject` - Rechazar registro

### Reportes
- `GET /api/reports/dashboard` - Estadísticas
- `GET /api/reports/export/excel` - Exportar a Excel

## Usuarios por Defecto

| Email | Contraseña | Rol |
|-------|------------|-----|
| admin@graintransport.com | admin123 | Admin |
| empresa@transportescampo.com | empresa123 | Empresa |
| operador@transportescampo.com | operador123 | Operador |

## Generar Instaladores

### Android
```bash
flutter build apk --release
```

### Windows
```bash
flutter build windows --release
```

### macOS
```bash
flutter build macos --release
```

### Linux
```bash
flutter build linux --release
```

## Documentación

Ver `docs/generate_documentation.py` para generar la documentación completa en Word.

## Licencia

MIT License
