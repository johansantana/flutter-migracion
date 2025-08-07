# Agente Migración RD

Aplicación móvil desarrollada para agentes de migración en República Dominicana que permite registrar información sobre personas indocumentadas detectadas durante operativos.

## Características

### 📝 Registro de Personas Indocumentadas
- Registro rápido y seguro de datos básicos
- Captura de foto del individuo
- Grabación de notas de voz
- Ubicación GPS automática
- Descripción detallada del encuentro

### 📋 Visualización de Registros
- Listado completo de personas registradas
- Vista detallada de cada caso
- Visualización de fotos y notas de voz
- Filtros por fecha y otros criterios

### 🔒 Seguridad y Privacidad
- **Función "Borrar Todo"** para eliminar todos los datos al finalizar la jornada
- Almacenamiento local seguro con SQLite
- Sin transmisión de datos a servidores externos

### ℹ️ Información del Agente
- Perfil personalizable con foto, nombre y matrícula
- Frase motivadora sobre la labor migratoria
- Información de contacto y soporte

## Tecnologías Utilizadas

- **Flutter** - Framework de desarrollo móvil
- **SQLite** - Base de datos local para persistencia
- **MapBox** - Mapas interactivos

## Instalación

1. Clonar el repositorio
2. Instalar dependencias:
   ```bash
   flutter pub get
   ```

3. Obtener un token de acceso de Mapbox desde [Mapbox Account](https://account.mapbox.com/access-tokens/)
4. Reemplazar `YOUR_MAPBOX_ACCESS_TOKEN_HERE` en `lib/config/mapbox_config.dart` con tu token real
5. Ejecutar en dispositivo/emulador:
   ```bash
   flutter run
   ```

## Configuración de Permisos

La aplicación requiere los siguientes permisos:
- **Cámara** - Para capturar fotos
- **Microfono** - Para grabar notas de voz
- **Ubicación** - Para registrar coordenadas GPS

## Uso de la Aplicación

### Registro de Nueva Persona
1. Tocar en "Registrar" en la barra de navegación inferior
2. Completar los campos disponibles:
   - Nombre (opcional)
   - Edad estimada (opcional)
   - Nacionalidad (opcional)
   - Descripción del encuentro (obligatorio)
3. Tomar foto (opcional)
4. Grabar nota de voz (opcional)
5. Presionar "Guardar Registro"

### Visualizar Registros
1. Tocar en "Listado" en la barra de navegación
2. Ver lista de todas las personas registradas
3. Tocar en cualquier elemento para ver detalles completos

### Borrar Datos
1. En la pantalla de listado, tocar el ícono de "Borrar Todo"
2. Confirmar la acción
3. Todos los datos serán eliminados permanentemente

### Información del Agente
1. Tocar en "Acerca de" en la barra de navegación
2. Ver información del agente actual
3. La información puede ser personalizada en futuras versiones
