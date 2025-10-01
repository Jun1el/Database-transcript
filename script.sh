# Variables de conexión 
DB_NAME="transcription_db"
DB_USER="tu_usuario"  # Usuario normalmente es 'postgres'
DB_HOST="localhost"   # Host de la base de datos
DB_PORT="5432"        

# Comando SQL para crear la base de datos y las tablas
SQL_SCRIPT="
-- Creación de la base de datos si no existe
CREATE DATABASE IF NOT EXISTS ${DB_NAME};

-- Usar la base de datos creada
\c ${DB_NAME};

-- Tabla de transcripciones
CREATE TABLE IF NOT EXISTS transcripts (
    id SERIAL PRIMARY KEY, -- ID de la transcripción
    filename VARCHAR(255) NOT NULL, -- Nombre del archivo grabado
    status VARCHAR(20) NOT NULL DEFAULT 'NEW', -- Estado de la transcripción
    language VARCHAR(10) NOT NULL, -- Idioma del audio
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Fecha de creación
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Fecha de última actualización
    text TEXT, -- Texto transcrito (solo cuando está listo)
    deleted BOOLEAN DEFAULT FALSE -- Indicador de eliminación
);

-- Para los registros de los procesos (logs o auditoría)
CREATE TABLE IF NOT EXISTS transcript_logs (
    id SERIAL PRIMARY KEY, -- ID del log
    transcript_id INT REFERENCES transcripts(id) ON DELETE CASCADE, -- Relación con transcripción
    message TEXT NOT NULL, -- Mensaje del log
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP -- Fecha de creación del log
);

-- Cola para Kafka o tareas pendientes (opcional si usas colas)
CREATE TABLE IF NOT EXISTS kafka_queue (
    id SERIAL PRIMARY KEY,
    transcript_id INT REFERENCES transcripts(id) ON DELETE CASCADE,
    status VARCHAR(20) NOT NULL DEFAULT 'PENDING',
    message TEXT, -- Mensaje o payload para Kafka
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
"

# Ejecutar el script SQL usando psql
echo "${SQL_SCRIPT}" | psql -U ${DB_USER} -h ${DB_HOST} -p ${DB_PORT}
