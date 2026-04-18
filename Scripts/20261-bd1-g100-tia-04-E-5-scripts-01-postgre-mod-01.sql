--
-- TIA-04
-- Script 01 PostgreSQL - Modificación de datos estructurados
-- Red Social Estudiantil Pascualina
--

SET search_path TO red_social_pascualina;

-- =====================================================
-- 1. Modificación de la tabla usuarios
-- =====================================================

-- Agregar campo de foto de perfil
ALTER TABLE usuarios
ADD COLUMN foto_perfil_url VARCHAR(255);

-- Modificar tamaño del teléfono
ALTER TABLE usuarios
ALTER COLUMN telefono TYPE VARCHAR(25);

-- =====================================================
-- 2. Crear una nueva tabla estructurada coherente
-- =====================================================

CREATE TABLE mentorias (
    id_mentoria         INTEGER GENERATED ALWAYS AS IDENTITY,
    id_usuario          INTEGER NOT NULL,
    tema                VARCHAR(80) NOT NULL,
    costo               NUMERIC(8,2) NOT NULL,
    modalidad           VARCHAR(20) NOT NULL DEFAULT 'virtual',
    CONSTRAINT pk_mentorias PRIMARY KEY (id_mentoria),
    CONSTRAINT fk_mentorias_usuario
        FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);

-- =====================================================
-- 3. Eliminar un campo de la tabla nueva
-- =====================================================

ALTER TABLE mentorias
DROP COLUMN modalidad;

-- =====================================================
-- 4. Renombrar la tabla
-- =====================================================

ALTER TABLE mentorias
RENAME TO sesiones_mentoria;

-- =====================================================
-- 5. Agregar un campo único
-- =====================================================

ALTER TABLE sesiones_mentoria
ADD COLUMN codigo_sesion VARCHAR(20);

ALTER TABLE sesiones_mentoria
ADD CONSTRAINT uq_sesiones_mentoria_codigo UNIQUE (codigo_sesion);

-- =====================================================
-- 6. Agregar fechas con control lógico
-- =====================================================

ALTER TABLE sesiones_mentoria
ADD COLUMN fecha_inicio DATE,
ADD COLUMN fecha_fin DATE;

ALTER TABLE sesiones_mentoria
ADD CONSTRAINT ck_sesiones_mentoria_fechas
CHECK (fecha_fin > fecha_inicio);

-- =====================================================
-- 7. Agregar campo entero con control no negativo
-- =====================================================

ALTER TABLE sesiones_mentoria
ADD COLUMN cupos_disponibles INTEGER;

ALTER TABLE sesiones_mentoria
ADD CONSTRAINT ck_sesiones_mentoria_cupos
CHECK (cupos_disponibles >= 0);

-- =====================================================
-- 8. Modificar tamaño de un campo texto
-- =====================================================

ALTER TABLE sesiones_mentoria
ALTER COLUMN tema TYPE VARCHAR(120);

-- =====================================================
-- 9. Modificar el campo numérico con rango
-- =====================================================

ALTER TABLE sesiones_mentoria
ALTER COLUMN costo TYPE NUMERIC(10,2);

ALTER TABLE sesiones_mentoria
ADD CONSTRAINT ck_sesiones_mentoria_costo
CHECK (costo BETWEEN 0 AND 500000);

-- =====================================================
-- 10. Agregar índice
-- =====================================================

CREATE INDEX idx_sesiones_mentoria_tema
ON sesiones_mentoria(tema);

-- =====================================================
-- 11. Eliminar una de las fechas
-- =====================================================

ALTER TABLE sesiones_mentoria
DROP COLUMN fecha_fin;

-- =====================================================
-- 12. Borrar todos los datos de la tabla
-- =====================================================

TRUNCATE TABLE sesiones_mentoria;