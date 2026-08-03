"""
Documentación del Sistema de Gestión de Transporte de Granos
Este script genera un documento Word (.docx) con la documentación completa del sistema.
"""

from docx import Document
from docx.shared import Inches, Pt, Cm, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.style import WD_STYLE_TYPE
import os

def create_documentation():
    doc = Document()
    
    # Estilos
    style = doc.styles['Normal']
    font = style.font
    font.name = 'Calibri'
    font.size = Pt(11)
    
    # Título principal
    title = doc.add_heading('Sistema de Gestión de Transporte de Granos', 0)
    title.alignment = WD_ALIGN_PARAGRAPH.CENTER
    
    subtitle = doc.add_paragraph('Documentación Técnica y Manual de Usuario')
    subtitle.alignment = WD_ALIGN_PARAGRAPH.CENTER
    subtitle.runs[0].font.size = Pt(14)
    subtitle.runs[0].font.color.rgb = RGBColor(100, 100, 100)
    
    doc.add_paragraph()
    
    # Información del documento
    doc.add_heading('Información del Documento', level=1)
    table = doc.add_table(rows=4, cols=2)
    table.style = 'Light Grid Accent 1'
    table.rows[0].cells[0].text = 'Proyecto'
    table.rows[0].cells[1].text = 'Grain Transport App'
    table.rows[1].cells[0].text = 'Versión'
    table.rows[1].cells[1].text = '1.0.0'
    table.rows[2].cells[0].text = 'Fecha'
    table.rows[2].cells[1].text = 'Julio 2026'
    table.rows[3].cells[0].text = 'Autor'
    table.rows[3].cells[1].text = 'Desarrollador'
    
    doc.add_page_break()
    
    # Índice
    doc.add_heading('Índice', level=1)
    toc_items = [
        '1. Introducción',
        '2. Arquitectura del Sistema',
        '3. Tecnologías Utilizadas',
        '4. Modelo de Datos',
        '5. API REST - Endpoints',
        '6. Guía de Instalación',
        '7. Manual de Usuario - App Móvil',
        '8. Panel de Administración',
        '9. Exportación de Datos',
        '10. Distribución de la Aplicación',
        '11. Mantenimiento y Soporte'
    ]
    for item in toc_items:
        doc.add_paragraph(item, style='List Number')
    
    doc.add_page_break()
    
    # 1. Introducción
    doc.add_heading('1. Introducción', level=1)
    doc.add_paragraph(
        'El Sistema de Gestión de Transporte de Granos es una aplicación diseñada para '
        'administrar las operaciones de empresas transportistas de granos. El sistema permite '
        'el registro de entradas y salidas de camiones en fábricas, control de cargas por '
        'tipo de grano, gestión de flotilla y generación de reportes.'
    )
    
    doc.add_heading('1.1 Objetivos', level=2)
    objectives = [
        'Controlar el flujo de camiones transportistas de granos',
        'Registrar entradas y salidas con timestamps precisos',
        'Gestionar múltiples empresas transportistas',
        'Controlar tipos de carga: soya, maíz blanco, maíz amarillo, trigo, sorgo',
        'Administrar flotilla de camiones (18, 38 y 55 toneladas)',
        'Generar reportes y exportar datos a Excel',
        'Funcionar en modo offline y sincronizar datos'
    ]
    for obj in objectives:
        doc.add_paragraph(obj, style='List Bullet')
    
    doc.add_heading('1.2 Alcance', level=2)
    doc.add_paragraph(
        'La aplicación está disponible para dispositivos móviles (Android e iOS) y '
        'escritorio (Windows, macOS, Linux), permitiendo su uso en cualquier entorno.'
    )
    
    doc.add_page_break()
    
    # 2. Arquitectura
    doc.add_heading('2. Arquitectura del Sistema', level=1)
    doc.add_paragraph(
        'El sistema utiliza una arquitectura cliente-servidor con las siguientes capas:'
    )
    
    doc.add_heading('2.1 Frontend (Flutter)', level=2)
    doc.add_paragraph(
        'La aplicación móvil y de escritorio está desarrollada con Flutter, permitiendo '
        'un solo código fuente para múltiples plataformas.'
    )
    
    doc.add_heading('2.2 Backend (Node.js + Express)', level=2)
    doc.add_paragraph(
        'El servidor REST API está construido con Node.js y Express, proporcionando '
        'endpoints para todas las operaciones del sistema.'
    )
    
    doc.add_heading('2.3 Base de Datos (MongoDB)', level=2)
    doc.add_paragraph(
        'MongoDB Atlas se utiliza como base de datos en la nube, ofreciendo escalabilidad '
        y flexibilidad para el manejo de datos.'
    )
    
    doc.add_heading('2.4 Diagrama de Arquitectura', level=2)
    doc.add_paragraph(
        '[Insertar diagrama de arquitectura aquí]'
    )
    
    doc.add_page_break()
    
    # 3. Tecnologías
    doc.add_heading('3. Tecnologías Utilizadas', level=1)
    
    table = doc.add_table(rows=8, cols=3)
    table.style = 'Light Grid Accent 1'
    table.rows[0].cells[0].text = 'Componente'
    table.rows[0].cells[1].text = 'Tecnología'
    table.rows[0].cells[2].text = 'Versión'
    table.rows[1].cells[0].text = 'Frontend'
    table.rows[1].cells[1].text = 'Flutter'
    table.rows[1].cells[2].text = '3.x'
    table.rows[2].cells[0].text = 'Backend'
    table.rows[2].cells[1].text = 'Node.js + Express'
    table.rows[2].cells[2].text = '18.x / 4.x'
    table.rows[3].cells[0].text = 'Base de Datos'
    table.rows[3].cells[1].text = 'MongoDB Atlas'
    table.rows[3].cells[2].text = '7.x'
    table.rows[4].cells[0].text = 'Autenticación'
    table.rows[4].cells[1].text = 'JWT'
    table.rows[4].cells[2].text = '9.x'
    table.rows[5].cells[0].text = 'HTTP Client'
    table.rows[5].cells[1].text = 'Dio'
    table.rows[5].cells[2].text = '5.x'
    table.rows[6].cells[0].text = 'Estado'
    table.rows[6].cells[1].text = 'Provider'
    table.rows[6].cells[2].text = '6.x'
    table.rows[7].cells[0].text = 'Excel'
    table.rows[7].cells[1].text = 'ExcelJS / excel'
    table.rows[7].cells[2].text = '4.x'
    
    doc.add_page_break()
    
    # 4. Modelo de Datos
    doc.add_heading('4. Modelo de Datos', level=1)
    
    doc.add_heading('4.1 Usuarios (Users)', level=2)
    doc.add_paragraph('Campos:')
    fields = [
        'email: String (requerido, único)',
        'password: String (requerido, hasheado)',
        'nombre: String (requerido)',
        'rol: String (admin | operador | empresa)',
        'empresaId: ObjectId (ref: Company)',
        'activo: Boolean',
        'createdAt: Date',
        'updatedAt: Date'
    ]
    for field in fields:
        doc.add_paragraph(field, style='List Bullet')
    
    doc.add_heading('4.2 Empresas (Companies)', level=2)
    fields = [
        'nombre: String (requerido, único)',
        'rfc: String (requerido, único)',
        'telefono: String',
        'email: String',
        'direccion: String',
        'representante: String',
        'activa: Boolean',
        'createdAt: Date'
    ]
    for field in fields:
        doc.add_paragraph(field, style='List Bullet')
    
    doc.add_heading('4.3 Camiones (Trucks)', level=2)
    fields = [
        'empresaId: ObjectId (ref: Company, requerido)',
        'matricula: String (requerido)',
        'tipo: String (propio | tercero)',
        'tonelaje: Number (18 | 38 | 55)',
        'tipoCarga: Array[String]',
        'marca: String',
        'modelo: String',
        'year: Number',
        'activo: Boolean'
    ]
    for field in fields:
        doc.add_paragraph(field, style='List Bullet')
    
    doc.add_heading('4.4 Operadores (Operators)', level=2)
    fields = [
        'empresaId: ObjectId (ref: Company, requerido)',
        'nombre: String (requerido)',
        'licencia: String (requerido, único)',
        'telefono: String',
        'email: String',
        'activo: Boolean'
    ]
    for field in fields:
        doc.add_paragraph(field, style='List Bullet')
    
    doc.add_heading('4.5 Registros de Entrada/Salida (Entries)', level=2)
    fields = [
        'empresaId: ObjectId (ref: Company)',
        'truckId: ObjectId (ref: Truck)',
        'operatorId: ObjectId (ref: Operator)',
        'tipoGrano: String (soya | maiz_blanco | maiz_amarillo | trigo | sorgo | arroz | otro)',
        'tipoManiobra: String (descarga_directa | acarreo | transferencia | almacenamiento)',
        'tonelajeEstimado: Number',
        'numeroGuia: String',
        'horaEntradaFabrica: Date',
        'horaEntradaBascula: Date',
        'horaCarga: Date',
        'horaSalidaBascula: Date',
        'horaSalida: Date',
        'pesoEntrada: Number (kg)',
        'pesoSalida: Number (kg)',
        'pesoNeto: Number (kg, calculado)',
        'estado: String (pendiente | en_proceso | completado | aprobado | rechazado)',
        'observaciones: String',
        'creadoPor: ObjectId (ref: User)',
        'aprobadoPor: ObjectId (ref: User)',
        'aprobadoEn: Date',
        'motivoRechazo: String',
        'syncId: String (para sincronización offline)',
        'sincronizado: Boolean'
    ]
    for field in fields:
        doc.add_paragraph(field, style='List Bullet')
    
    doc.add_page_break()
    
    # 5. API Endpoints
    doc.add_heading('5. API REST - Endpoints', level=1)
    
    doc.add_heading('5.1 Autenticación', level=2)
    table = doc.add_table(rows=4, cols=4)
    table.style = 'Light Grid Accent 1'
    table.rows[0].cells[0].text = 'Método'
    table.rows[0].cells[1].text = 'Ruta'
    table.rows[0].cells[2].text = 'Descripción'
    table.rows[0].cells[3].text = 'Auth'
    table.rows[1].cells[0].text = 'POST'
    table.rows[1].cells[1].text = '/api/auth/login'
    table.rows[1].cells[2].text = 'Iniciar sesión'
    table.rows[1].cells[3].text = 'No'
    table.rows[2].cells[0].text = 'POST'
    table.rows[2].cells[1].text = '/api/auth/register'
    table.rows[2].cells[2].text = 'Registrar usuario'
    table.rows[2].cells[3].text = 'Admin'
    table.rows[3].cells[0].text = 'GET'
    table.rows[3].cells[1].text = '/api/auth/me'
    table.rows[3].cells[2].text = 'Obtener usuario actual'
    table.rows[3].cells[3].text = 'Sí'
    
    doc.add_heading('5.2 Empresas', level=2)
    table = doc.add_table(rows=5, cols=4)
    table.style = 'Light Grid Accent 1'
    table.rows[0].cells[0].text = 'Método'
    table.rows[0].cells[1].text = 'Ruta'
    table.rows[0].cells[2].text = 'Descripción'
    table.rows[0].cells[3].text = 'Auth'
    table.rows[1].cells[0].text = 'GET'
    table.rows[1].cells[1].text = '/api/companies'
    table.rows[1].cells[2].text = 'Listar empresas'
    table.rows[1].cells[3].text = 'Sí'
    table.rows[2].cells[0].text = 'GET'
    table.rows[2].cells[1].text = '/api/companies/:id'
    table.rows[2].cells[2].text = 'Obtener empresa'
    table.rows[2].cells[3].text = 'Sí'
    table.rows[3].cells[0].text = 'POST'
    table.rows[3].cells[1].text = '/api/companies'
    table.rows[3].cells[2].text = 'Crear empresa'
    table.rows[3].cells[3].text = 'Admin'
    table.rows[4].cells[0].text = 'PUT'
    table.rows[4].cells[1].text = '/api/companies/:id'
    table.rows[4].cells[2].text = 'Actualizar empresa'
    table.rows[4].cells[3].text = 'Admin'
    
    doc.add_heading('5.3 Camiones', level=2)
    table = doc.add_table(rows=5, cols=4)
    table.style = 'Light Grid Accent 1'
    table.rows[0].cells[0].text = 'Método'
    table.rows[0].cells[1].text = 'Ruta'
    table.rows[0].cells[2].text = 'Descripción'
    table.rows[0].cells[3].text = 'Auth'
    table.rows[1].cells[0].text = 'GET'
    table.rows[1].cells[1].text = '/api/trucks'
    table.rows[1].cells[2].text = 'Listar camiones'
    table.rows[1].cells[3].text = 'Sí'
    table.rows[2].cells[0].text = 'GET'
    table.rows[2].cells[1].text = '/api/trucks/:id'
    table.rows[2].cells[2].text = 'Obtener camión'
    table.rows[2].cells[3].text = 'Sí'
    table.rows[3].cells[0].text = 'POST'
    table.rows[3].cells[1].text = '/api/trucks'
    table.rows[3].cells[2].text = 'Crear camión'
    table.rows[3].cells[3].text = 'Admin/Empresa'
    table.rows[4].cells[0].text = 'PUT'
    table.rows[4].cells[1].text = '/api/trucks/:id'
    table.rows[4].cells[2].text = 'Actualizar camión'
    table.rows[4].cells[3].text = 'Admin/Empresa'
    
    doc.add_heading('5.4 Registros', level=2)
    table = doc.add_table(rows=7, cols=4)
    table.style = 'Light Grid Accent 1'
    table.rows[0].cells[0].text = 'Método'
    table.rows[0].cells[1].text = 'Ruta'
    table.rows[0].cells[2].text = 'Descripción'
    table.rows[0].cells[3].text = 'Auth'
    table.rows[1].cells[0].text = 'GET'
    table.rows[1].cells[1].text = '/api/entries'
    table.rows[1].cells[2].text = 'Listar registros'
    table.rows[1].cells[3].text = 'Sí'
    table.rows[2].cells[0].text = 'GET'
    table.rows[2].cells[1].text = '/api/entries/:id'
    table.rows[2].cells[2].text = 'Obtener registro'
    table.rows[2].cells[3].text = 'Sí'
    table.rows[3].cells[0].text = 'POST'
    table.rows[3].cells[1].text = '/api/entries'
    table.rows[3].cells[2].text = 'Crear registro'
    table.rows[3].cells[3].text = 'Todos'
    table.rows[4].cells[0].text = 'PUT'
    table.rows[4].cells[1].text = '/api/entries/:id'
    table.rows[4].cells[2].text = 'Actualizar registro'
    table.rows[4].cells[3].text = 'Todos'
    table.rows[5].cells[0].text = 'PUT'
    table.rows[5].cells[1].text = '/api/entries/:id/approve'
    table.rows[5].cells[2].text = 'Aprobar registro'
    table.rows[5].cells[3].text = 'Admin'
    table.rows[6].cells[0].text = 'PUT'
    table.rows[6].cells[1].text = '/api/entries/:id/reject'
    table.rows[6].cells[2].text = 'Rechazar registro'
    table.rows[6].cells[3].text = 'Admin'
    
    doc.add_heading('5.5 Reportes', level=2)
    table = doc.add_table(rows=3, cols=4)
    table.style = 'Light Grid Accent 1'
    table.rows[0].cells[0].text = 'Método'
    table.rows[0].cells[1].text = 'Ruta'
    table.rows[0].cells[2].text = 'Descripción'
    table.rows[0].cells[3].text = 'Auth'
    table.rows[1].cells[0].text = 'GET'
    table.rows[1].cells[1].text = '/api/reports/dashboard'
    table.rows[1].cells[2].text = 'Estadísticas dashboard'
    table.rows[1].cells[3].text = 'Admin'
    table.rows[2].cells[0].text = 'GET'
    table.rows[2].cells[1].text = '/api/reports/export/excel'
    table.rows[2].cells[2].text = 'Exportar a Excel'
    table.rows[2].cells[3].text = 'Sí'
    
    doc.add_page_break()
    
    # 6. Guía de Instalación
    doc.add_heading('6. Guía de Instalación', level=1)
    
    doc.add_heading('6.1 Requisitos Previos', level=2)
    requirements = [
        'Node.js 18.x o superior',
        'npm o yarn',
        'MongoDB Atlas (o MongoDB local)',
        'Flutter SDK 3.x',
        'Android Studio / VS Code',
        'Xcode (para iOS en macOS)'
    ]
    for req in requirements:
        doc.add_paragraph(req, style='List Bullet')
    
    doc.add_heading('6.2 Instalación del Backend', level=2)
    steps = [
        'cd grain-transport-app/backend',
        'npm install',
        'Configurar archivo .env con tus credenciales de MongoDB',
        'npm run seed (para crear datos iniciales)',
        'npm run dev (para iniciar en modo desarrollo)'
    ]
    for i, step in enumerate(steps, 1):
        doc.add_paragraph(f'{i}. {step}')
    
    doc.add_heading('6.3 Instalación del Frontend (Flutter)', level=2)
    steps = [
        'cd grain-transport-app/mobile',
        'flutter pub get',
        'flutter run (para ejecutar en emulador/dispositivo)',
        'flutter build apk --release (para generar APK)',
        'flutter build ios --release (para iOS)'
    ]
    for i, step in enumerate(steps, 1):
        doc.add_paragraph(f'{i}. {step}')
    
    doc.add_heading('6.4 Configuración de MongoDB Atlas', level=2)
    doc.add_paragraph(
        '1. Crear cuenta en MongoDB Atlas\n'
        '2. Crear cluster gratuito\n'
        '3. Crear usuario de base de datos\n'
        '4. Configurar IP whitelist (0.0.0.0/0 para acceso global)\n'
        '5. Copiar connection string y agregar a .env'
    )
    
    doc.add_page_break()
    
    # 7. Manual de Usuario
    doc.add_heading('7. Manual de Usuario - App Móvil', level=1)
    
    doc.add_heading('7.1 Inicio de Sesión', level=2)
    doc.add_paragraph(
        'Al abrir la aplicación, se mostrará la pantalla de login. Ingrese su email '
        'y contraseña proporcionados por el administrador.'
    )
    
    doc.add_heading('7.2 Pantalla Principal', level=2)
    doc.add_paragraph(
        'Después del login, se mostrará la pantalla principal con las siguientes '
        'secciones según su rol:'
    )
    sections = [
        'Dashboard (solo administradores): Resumen de estadísticas',
        'Registros: Lista de entradas/salidas de camiones',
        'Camiones: Gestión de flotilla',
        'Reportes: Generación y exportación de reportes'
    ]
    for section in sections:
        doc.add_paragraph(section, style='List Bullet')
    
    doc.add_heading('7.3 Crear Nuevo Registro', level=2)
    steps = [
        'Presionar el botón "+" en la pantalla de Registros',
        'Seleccionar la empresa transportista',
        'Seleccionar el camión de la lista',
        'Seleccionar el operador',
        'Elegir el tipo de grano (soya, maíz, trigo, etc.)',
        'Seleccionar el tipo de maniobra',
        'Ingresar el tonelaje estimado',
        'Registrar las horas: entrada fábrica, báscula, carga, salida',
        'Ingresar pesos de entrada y salida (opcional)',
        'Agregar observaciones si es necesario',
        'Presionar "Guardar Registro"'
    ]
    for i, step in enumerate(steps, 1):
        doc.add_paragraph(f'{i}. {step}')
    
    doc.add_heading('7.4 Aprobar/Rechazar Registros (Admin)', level=2)
    doc.add_paragraph(
        'Los administradores pueden aprobar o rechazar registros desde la vista '
        'detallada. Al rechazar, es obligatorio indicar el motivo.'
    )
    
    doc.add_heading('7.5 Modo Offline', level=2)
    doc.add_paragraph(
        'La aplicación funciona sin conexión a internet. Los registros se guardan '
        'localmente y se sincronizan automáticamente cuando se restaura la conexión.'
    )
    
    doc.add_page_break()
    
    # 8. Panel de Administración
    doc.add_heading('8. Panel de Administración', level=1)
    
    doc.add_heading('8.1 Dashboard', level=2)
    doc.add_paragraph(
        'El dashboard muestra un resumen de las estadísticas del sistema:'
    )
    stats = [
        'Total de registros',
        'Registros del día',
        'Registros del mes',
        'Distribución por estado',
        'Distribución por tipo de grano',
        'Registros por empresa'
    ]
    for stat in stats:
        doc.add_paragraph(stat, style='List Bullet')
    
    doc.add_heading('8.2 Gestión de Usuarios', level=2)
    doc.add_paragraph(
        'El administrador puede crear, editar y desactivar usuarios con diferentes '
        'roles: admin, empresa y operador.'
    )
    
    doc.add_heading('8.3 Gestión de Empresas', level=2)
    doc.add_paragraph(
        'Administración completa de empresas transportistas, incluyendo información '
        'de contacto y representante legal.'
    )
    
    doc.add_page_break()
    
    # 9. Exportación
    doc.add_heading('9. Exportación de Datos', level=1)
    
    doc.add_heading('9.1 Exportar a Excel', level=2)
    doc.add_paragraph(
        'Desde la pantalla de Reportes, seleccione los filtros deseados y presione '
        '"Exportar Excel". Se generará un archivo .xlsx con todos los campos del registro.'
    )
    
    doc.add_heading('9.2 Campos Exportados', level=2)
    fields = [
        'Fecha del registro',
        'Empresa transportista',
        'Matrícula del camión',
        'Tipo y tonelaje',
        'Nombre del operador',
        'Tipo de grano',
        'Tipo de maniobra',
        'N° de guía',
        'Horarios (entrada, báscula, carga, salida)',
        'Pesos (entrada, salida, neto)',
        'Estado del registro'
    ]
    for field in fields:
        doc.add_paragraph(field, style='List Bullet')
    
    doc.add_page_break()
    
    # 10. Distribución
    doc.add_heading('10. Distribución de la Aplicación', level=1)
    
    doc.add_heading('10.1 Generar Instaladores', level=2)
    
    doc.add_heading('Android (APK)', level=3)
    doc.add_paragraph('flutter build apk --release')
    doc.add_paragraph('El APK se generará en: build/app/outputs/flutter-apk/')
    
    doc.add_heading('Windows', level=3)
    doc.add_paragraph('flutter build windows --release')
    doc.add_paragraph('El instalador se generará en: build/windows/runner/Release/')
    
    doc.add_heading('macOS', level=3)
    doc.add_paragraph('flutter build macos --release')
    
    doc.add_heading('Linux', level=3)
    doc.add_paragraph('flutter build linux --release')
    
    doc.add_heading('10.2 Distribución vía Google Drive', level=2)
    steps = [
        'Crear una carpeta compartida en Google Drive',
        'Subir todos los instaladores generados',
        'Configurar permisos de acceso (con enlace o específico)',
        'Compartir el enlace con los usuarios',
        'Los usuarios descargan e instalan según su plataforma'
    ]
    for i, step in enumerate(steps, 1):
        doc.add_paragraph(f'{i}. {step}')
    
    doc.add_page_break()
    
    # 11. Mantenimiento
    doc.add_heading('11. Mantenimiento y Soporte', level=1)
    
    doc.add_heading('11.1 Copias de Seguridad', level=2)
    doc.add_paragraph(
        'MongoDB Atlas realiza copias de seguridad automáticas. Adicionalmente, '
        'se recomienda exportar datos regularmente usando la función de exportar a Excel.'
    )
    
    doc.add_heading('11.2 Actualizaciones', level=2)
    doc.add_paragraph(
        'Para actualizar la aplicación, simplemente generar nuevos instaladores '
        'y subirlos a Google Drive. Los usuarios descargarán la versión más reciente.'
    )
    
    doc.add_heading('11.3 Soporte Técnico', level=2)
    doc.add_paragraph(
        'Para soporte técnico, contactar al equipo de desarrollo a través del '
        'correo electrónico o sistema de tickets.'
    )
    
    # Guardar documento
    output_path = 'Documentacion_Sistema_Transporte_Granos.docx'
    doc.save(output_path)
    print(f'Documentación generada: {output_path}')
    return output_path

if __name__ == '__main__':
    create_documentation()
