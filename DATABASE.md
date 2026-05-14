# SAMA_DATA DATABASE - Guía de Mantenimiento y Evolución

## 📄 Descripción Técnica
La base de datos de SAMA_DATA está optimizada para la gestión de series temporales (TimeSeries) utilizando **PostgreSQL** con la extensión **TimescaleDB**. Esto permite manejar millones de registros con un rendimiento superior en consultas temporales.

## 🗄️ Esquema de Datos (`sama_iot_storage`)
El sistema se organiza bajo el esquema dedicado `sama_iot_storage` para aislar los datos operativos de las funciones de sistema.

### Tablas Principales
1. **`stations`**: Almacena los metadatos de las estaciones.
   - *Clave Primaria:* `station_id` (UUID o Serial).
   - *Consideración:* Cambios en `station_code` deben ser replicados o gestionados con cuidado ya que la API filtra por este campo.
2. **`variables`**: Catálogo de magnitudes físicas medidas.
   - *Clave Primaria:* `variable_id`.
   - *Consideración:* Los nombres de las variables (`variable_name`) deben ser consistentes (ej. 'temperatura', 'humedad') para que los filtros del Dashboard funcionen correctamente.
3. **`measurements`**: Tabla núcleo de tipo **Hypertable**.
   - *Columnas:* `measurement_timestamp`, `station_id`, `variable_id`, `measured_value`, `quality`.
   - *TimescaleDB:* Segmentada por tiempo para acelerar las consultas de rangos históricos.

## 🔄 Vistas Materializadas
El sistema utiliza vistas materializadas para pre-agregar datos pesados:
- **`mv_precipitation_5min`**: Pre-calcula la suma de precipitación en cubetas de 5 minutos.
- **Mantenimiento:** Debe verificarse la política de refresco (`refresh_materialized_view`) para asegurar que los datos del dashboard estén actualizados.

## 🛠️ Consideraciones para Cambios de Estructura
Si se requiere modificar el esquema o migrar datos, seguir estos principios:

### 1. Evolución de Hypertables
- No usar `ALTER TABLE` de forma masiva en la tabla `measurements` sin considerar el tamaño de los chunks.
- Preferir la creación de nuevas columnas con valores por defecto nulos para evitar bloqueos prolongados.

### 2. Integridad Referencial
- Las claves foráneas (`station_id`, `variable_id`) son críticas. Cualquier cambio en los IDs de las tablas maestras romperá la integridad de los datos históricos en `measurements`.

### 3. Índices Temporales
- El índice más importante es el compuesto por `(measurement_timestamp, station_id)`. Nunca eliminar este índice, ya que es el que permite el funcionamiento de la API a alta velocidad.

### 4. TimescaleDB Features
- **Compresión:** Si el volumen de datos crece, activar la política de compresión de TimescaleDB para datos mayores a 30 días.
- **Retención:** Configurar `drop_chunks` si existe una política de expiración de datos (ej. solo guardar últimos 5 años).

## 🚀 Guía de Mantenimiento Preventivo
- **VACUUM ANALYZE:** Ejecutar periódicamente en las tablas maestras (`stations`, `variables`).
- **Monitoring Chunks:** Verificar que el tamaño de los chunks de TimescaleDB sea acorde a la memoria RAM disponible (idealmente 25% de la RAM).
- **Refresco de Vistas:** Validar que el Job Scheduler de PostgreSQL esté ejecutando los refrescos de las vistas materializadas.
