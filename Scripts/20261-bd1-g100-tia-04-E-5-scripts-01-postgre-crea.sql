--
-- TIA-04
-- Script 01 - PostgreSQL - Creación de la base de datos
-- Red Social Estudiantil Pascualina
--

DROP SCHEMA IF EXISTS red_social_pascualina CASCADE;
CREATE SCHEMA red_social_pascualina;
SET search_path TO red_social_pascualina;

-- =========================
-- TABLAS INDEPENDIENTES
-- =========================

CREATE TABLE roles (
    id_rol              INTEGER GENERATED ALWAYS AS IDENTITY,
    nombre              VARCHAR(30) NOT NULL,
    descripcion         VARCHAR(150),
    CONSTRAINT pk_roles PRIMARY KEY (id_rol),
    CONSTRAINT uq_roles_nombre UNIQUE (nombre)
);

CREATE TABLE intereses (
    id_interes          INTEGER GENERATED ALWAYS AS IDENTITY,
    nombre              VARCHAR(50) NOT NULL,
    descripcion         VARCHAR(150),
    CONSTRAINT pk_intereses PRIMARY KEY (id_interes),
    CONSTRAINT uq_intereses_nombre UNIQUE (nombre)
);

CREATE TABLE usuarios (
    id_usuario          INTEGER GENERATED ALWAYS AS IDENTITY,
    id_rol              INTEGER NOT NULL,
    nombres             VARCHAR(60) NOT NULL,
    apellidos           VARCHAR(60) NOT NULL,
    username            VARCHAR(30) NOT NULL,
    correo              VARCHAR(100) NOT NULL,
    biografia           VARCHAR(300),
    area_estudio        VARCHAR(80),
    telefono            VARCHAR(20),
    fecha_nacimiento    DATE,
    fecha_registro      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    activo              BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT pk_usuarios PRIMARY KEY (id_usuario),
    CONSTRAINT uq_usuarios_username UNIQUE (username),
    CONSTRAINT uq_usuarios_correo UNIQUE (correo),
    CONSTRAINT fk_usuarios_roles
        FOREIGN KEY (id_rol) REFERENCES roles(id_rol)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

CREATE TABLE grupos (
    id_grupo            INTEGER GENERATED ALWAYS AS IDENTITY,
    id_creador          INTEGER NOT NULL,
    nombre              VARCHAR(80) NOT NULL,
    descripcion         VARCHAR(300),
    categoria           VARCHAR(50),
    privacidad          VARCHAR(20) NOT NULL DEFAULT 'publico',
    fecha_creacion      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_grupos PRIMARY KEY (id_grupo),
    CONSTRAINT uq_grupos_nombre UNIQUE (nombre),
    CONSTRAINT ck_grupos_privacidad CHECK (privacidad IN ('publico', 'privado')),
    CONSTRAINT fk_grupos_creador
        FOREIGN KEY (id_creador) REFERENCES usuarios(id_usuario)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

-- =========================
-- TABLAS DEPENDIENTES
-- =========================

CREATE TABLE usuarios_intereses (
    id_usuario          INTEGER NOT NULL,
    id_interes          INTEGER NOT NULL,
    fecha_asociacion    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_usuarios_intereses PRIMARY KEY (id_usuario, id_interes),
    CONSTRAINT fk_ui_usuario
        FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_ui_interes
        FOREIGN KEY (id_interes) REFERENCES intereses(id_interes)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);

CREATE TABLE publicaciones (
    id_publicacion      INTEGER GENERATED ALWAYS AS IDENTITY,
    id_usuario          INTEGER NOT NULL,
    contenido           TEXT NOT NULL,
    tipo_publicacion    VARCHAR(20) NOT NULL DEFAULT 'general',
    visibilidad         VARCHAR(20) NOT NULL DEFAULT 'publico',
    url_recurso         VARCHAR(255),
    fecha_publicacion   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_publicaciones PRIMARY KEY (id_publicacion),
    CONSTRAINT ck_publicaciones_tipo CHECK (
        tipo_publicacion IN ('general', 'pregunta', 'recurso', 'meme', 'anuncio')
    ),
    CONSTRAINT ck_publicaciones_visibilidad CHECK (
        visibilidad IN ('publico', 'seguidores', 'privado')
    ),
    CONSTRAINT fk_publicaciones_usuario
        FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);

CREATE TABLE comentarios (
    id_comentario       INTEGER GENERATED ALWAYS AS IDENTITY,
    id_publicacion      INTEGER NOT NULL,
    id_usuario          INTEGER NOT NULL,
    contenido           VARCHAR(500) NOT NULL,
    fecha_comentario    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_comentarios PRIMARY KEY (id_comentario),
    CONSTRAINT fk_comentarios_publicacion
        FOREIGN KEY (id_publicacion) REFERENCES publicaciones(id_publicacion)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_comentarios_usuario
        FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

CREATE TABLE reacciones (
    id_reaccion         INTEGER GENERATED ALWAYS AS IDENTITY,
    id_publicacion      INTEGER NOT NULL,
    id_usuario          INTEGER NOT NULL,
    tipo_reaccion       VARCHAR(20) NOT NULL,
    fecha_reaccion      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_reacciones PRIMARY KEY (id_reaccion),
    CONSTRAINT uq_reaccion_usuario UNIQUE (id_publicacion, id_usuario, tipo_reaccion),
    CONSTRAINT ck_reacciones_tipo CHECK (
        tipo_reaccion IN ('me_gusta', 'me_encanta', 'me_divierte', 'me_interesa')
    ),
    CONSTRAINT fk_reacciones_publicacion
        FOREIGN KEY (id_publicacion) REFERENCES publicaciones(id_publicacion)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_reacciones_usuario
        FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);

CREATE TABLE seguimientos (
    id_seguidor         INTEGER NOT NULL,
    id_seguido          INTEGER NOT NULL,
    fecha_seguimiento   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_seguimientos PRIMARY KEY (id_seguidor, id_seguido),
    CONSTRAINT ck_seguimientos_distintos CHECK (id_seguidor <> id_seguido),
    CONSTRAINT fk_seguimientos_seguidor
        FOREIGN KEY (id_seguidor) REFERENCES usuarios(id_usuario)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_seguimientos_seguido
        FOREIGN KEY (id_seguido) REFERENCES usuarios(id_usuario)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);

CREATE TABLE grupo_miembros (
    id_grupo            INTEGER NOT NULL,
    id_usuario          INTEGER NOT NULL,
    rol_miembro         VARCHAR(20) NOT NULL DEFAULT 'miembro',
    fecha_union         TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_grupo_miembros PRIMARY KEY (id_grupo, id_usuario),
    CONSTRAINT ck_grupo_miembros_rol CHECK (
        rol_miembro IN ('administrador', 'moderador', 'miembro')
    ),
    CONSTRAINT fk_gm_grupo
        FOREIGN KEY (id_grupo) REFERENCES grupos(id_grupo)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_gm_usuario
        FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);

CREATE TABLE eventos (
    id_evento           INTEGER GENERATED ALWAYS AS IDENTITY,
    id_grupo            INTEGER,
    id_creador          INTEGER NOT NULL,
    titulo              VARCHAR(100) NOT NULL,
    descripcion         VARCHAR(300),
    ubicacion           VARCHAR(120),
    fecha_inicio        TIMESTAMP NOT NULL,
    fecha_fin           TIMESTAMP NOT NULL,
    cupo_maximo         INTEGER,
    estado              VARCHAR(20) NOT NULL DEFAULT 'programado',
    CONSTRAINT pk_eventos PRIMARY KEY (id_evento),
    CONSTRAINT ck_eventos_fechas CHECK (fecha_fin > fecha_inicio),
    CONSTRAINT ck_eventos_cupo CHECK (cupo_maximo IS NULL OR cupo_maximo >= 0),
    CONSTRAINT ck_eventos_estado CHECK (
        estado IN ('programado', 'cancelado', 'finalizado')
    ),
    CONSTRAINT fk_eventos_grupo
        FOREIGN KEY (id_grupo) REFERENCES grupos(id_grupo)
        ON UPDATE CASCADE
        ON DELETE SET NULL,
    CONSTRAINT fk_eventos_creador
        FOREIGN KEY (id_creador) REFERENCES usuarios(id_usuario)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

CREATE TABLE evento_asistentes (
    id_evento           INTEGER NOT NULL,
    id_usuario          INTEGER NOT NULL,
    estado_asistencia   VARCHAR(20) NOT NULL DEFAULT 'pendiente',
    fecha_respuesta     TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_evento_asistentes PRIMARY KEY (id_evento, id_usuario),
    CONSTRAINT ck_evento_asistentes_estado CHECK (
        estado_asistencia IN ('pendiente', 'confirmado', 'rechazado')
    ),
    CONSTRAINT fk_ea_evento
        FOREIGN KEY (id_evento) REFERENCES eventos(id_evento)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_ea_usuario
        FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);

CREATE TABLE articulos_servicios (
    id_articulo_servicio    INTEGER GENERATED ALWAYS AS IDENTITY,
    id_usuario              INTEGER NOT NULL,
    tipo_oferta             VARCHAR(20) NOT NULL,
    titulo                  VARCHAR(100) NOT NULL,
    descripcion             VARCHAR(300) NOT NULL,
    precio                  NUMERIC(10,2) NOT NULL,
    estado                  VARCHAR(20) NOT NULL DEFAULT 'disponible',
    fecha_publicacion       TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_articulos_servicios PRIMARY KEY (id_articulo_servicio),
    CONSTRAINT ck_articulos_tipo CHECK (
        tipo_oferta IN ('articulo', 'servicio')
    ),
    CONSTRAINT ck_articulos_precio CHECK (precio >= 0),
    CONSTRAINT ck_articulos_estado CHECK (
        estado IN ('disponible', 'reservado', 'vendido', 'inactivo')
    ),
    CONSTRAINT fk_articulos_usuario
        FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);

CREATE TABLE transacciones (
    id_transaccion          INTEGER GENERATED ALWAYS AS IDENTITY,
    id_articulo_servicio    INTEGER NOT NULL,
    id_comprador            INTEGER NOT NULL,
    valor_final             NUMERIC(10,2) NOT NULL,
    fecha_transaccion       TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    estado                  VARCHAR(20) NOT NULL DEFAULT 'pendiente',
    CONSTRAINT pk_transacciones PRIMARY KEY (id_transaccion),
    CONSTRAINT ck_transacciones_valor CHECK (valor_final >= 0),
    CONSTRAINT ck_transacciones_estado CHECK (
        estado IN ('pendiente', 'pagada', 'cancelada', 'entregada')
    ),
    CONSTRAINT fk_transacciones_articulo
        FOREIGN KEY (id_articulo_servicio) REFERENCES articulos_servicios(id_articulo_servicio)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_transacciones_comprador
        FOREIGN KEY (id_comprador) REFERENCES usuarios(id_usuario)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

-- =========================
-- ÍNDICES
-- =========================

CREATE INDEX idx_publicaciones_usuario ON publicaciones(id_usuario);
CREATE INDEX idx_comentarios_publicacion ON comentarios(id_publicacion);
CREATE INDEX idx_reacciones_publicacion ON reacciones(id_publicacion);
CREATE INDEX idx_eventos_fecha_inicio ON eventos(fecha_inicio);
CREATE INDEX idx_articulos_usuario ON articulos_servicios(id_usuario);

-- =========================
-- DATOS BÁSICOS
-- =========================

INSERT INTO roles (nombre, descripcion) VALUES
('estudiante', 'Usuario estudiante de la institución'),
('docente', 'Usuario docente de la institución'),
('empleado', 'Usuario empleado administrativo'),
('empresario', 'Usuario del sector empresarial'),
('invitado', 'Usuario invitado o público general');

INSERT INTO intereses (nombre, descripcion) VALUES
('programacion', 'Interés en programación y desarrollo de software'),
('bases_de_datos', 'Interés en modelado y administración de datos'),
('videojuegos', 'Interés en clubes y comunidades de videojuegos'),
('deportes', 'Interés en actividades deportivas'),
('iot', 'Interés en internet de las cosas'),
('big_data', 'Interés en analítica y big data');