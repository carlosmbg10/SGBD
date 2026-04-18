--
-- TIA-04
-- Script 03 - Microsoft SQL Server - Creación de la base de datos
-- Red Social Estudiantil Pascualina
--

IF DB_ID('red_social_pascualina') IS NOT NULL
BEGIN
    ALTER DATABASE red_social_pascualina SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE red_social_pascualina;
END;
GO

CREATE DATABASE red_social_pascualina;
GO

USE red_social_pascualina;
GO

-- =========================
-- TABLAS INDEPENDIENTES
-- =========================

CREATE TABLE roles (
    id_rol              INT IDENTITY(1,1) NOT NULL,
    nombre              VARCHAR(30) NOT NULL,
    descripcion         VARCHAR(150) NULL,
    CONSTRAINT pk_roles PRIMARY KEY (id_rol),
    CONSTRAINT uq_roles_nombre UNIQUE (nombre)
);
GO

CREATE TABLE intereses (
    id_interes          INT IDENTITY(1,1) NOT NULL,
    nombre              VARCHAR(50) NOT NULL,
    descripcion         VARCHAR(150) NULL,
    CONSTRAINT pk_intereses PRIMARY KEY (id_interes),
    CONSTRAINT uq_intereses_nombre UNIQUE (nombre)
);
GO

CREATE TABLE usuarios (
    id_usuario          INT IDENTITY(1,1) NOT NULL,
    id_rol              INT NOT NULL,
    nombres             VARCHAR(60) NOT NULL,
    apellidos           VARCHAR(60) NOT NULL,
    username            VARCHAR(30) NOT NULL,
    correo              VARCHAR(100) NOT NULL,
    biografia           VARCHAR(300) NULL,
    area_estudio        VARCHAR(80) NULL,
    telefono            VARCHAR(20) NULL,
    fecha_nacimiento    DATE NULL,
    fecha_registro      DATETIME NOT NULL DEFAULT GETDATE(),
    activo              BIT NOT NULL DEFAULT 1,
    CONSTRAINT pk_usuarios PRIMARY KEY (id_usuario),
    CONSTRAINT uq_usuarios_username UNIQUE (username),
    CONSTRAINT uq_usuarios_correo UNIQUE (correo),
    CONSTRAINT fk_usuarios_roles
        FOREIGN KEY (id_rol) REFERENCES roles(id_rol)
        ON UPDATE CASCADE
        ON DELETE NO ACTION
);
GO

CREATE TABLE grupos (
    id_grupo            INT IDENTITY(1,1) NOT NULL,
    id_creador          INT NOT NULL,
    nombre              VARCHAR(80) NOT NULL,
    descripcion         VARCHAR(300) NULL,
    categoria           VARCHAR(50) NULL,
    privacidad          VARCHAR(20) NOT NULL DEFAULT 'publico',
    fecha_creacion      DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT pk_grupos PRIMARY KEY (id_grupo),
    CONSTRAINT uq_grupos_nombre UNIQUE (nombre),
    CONSTRAINT ck_grupos_privacidad CHECK (privacidad IN ('publico', 'privado')),
    CONSTRAINT fk_grupos_creador
        FOREIGN KEY (id_creador) REFERENCES usuarios(id_usuario)
        ON UPDATE CASCADE
        ON DELETE NO ACTION
);
GO

-- =========================
-- TABLAS DEPENDIENTES
-- =========================

CREATE TABLE usuarios_intereses (
    id_usuario          INT NOT NULL,
    id_interes          INT NOT NULL,
    fecha_asociacion    DATETIME NOT NULL DEFAULT GETDATE(),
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
GO

CREATE TABLE publicaciones (
    id_publicacion      INT IDENTITY(1,1) NOT NULL,
    id_usuario          INT NOT NULL,
    contenido           VARCHAR(MAX) NOT NULL,
    tipo_publicacion    VARCHAR(20) NOT NULL DEFAULT 'general',
    visibilidad         VARCHAR(20) NOT NULL DEFAULT 'publico',
    url_recurso         VARCHAR(255) NULL,
    fecha_publicacion   DATETIME NOT NULL DEFAULT GETDATE(),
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
GO

CREATE TABLE comentarios (
    id_comentario       INT IDENTITY(1,1) NOT NULL,
    id_publicacion      INT NOT NULL,
    id_usuario          INT NOT NULL,
    contenido           VARCHAR(500) NOT NULL,
    fecha_comentario    DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT pk_comentarios PRIMARY KEY (id_comentario),
    CONSTRAINT fk_comentarios_publicacion
        FOREIGN KEY (id_publicacion) REFERENCES publicaciones(id_publicacion)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_comentarios_usuario
        FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);
GO

CREATE TABLE reacciones (
    id_reaccion         INT IDENTITY(1,1) NOT NULL,
    id_publicacion      INT NOT NULL,
    id_usuario          INT NOT NULL,
    tipo_reaccion       VARCHAR(20) NOT NULL,
    fecha_reaccion      DATETIME NOT NULL DEFAULT GETDATE(),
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
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);
GO

CREATE TABLE seguimientos (
    id_seguidor         INT NOT NULL,
    id_seguido          INT NOT NULL,
    fecha_seguimiento   DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT pk_seguimientos PRIMARY KEY (id_seguidor, id_seguido),
    CONSTRAINT ck_seguimientos_distintos CHECK (id_seguidor <> id_seguido),
    CONSTRAINT fk_seguimientos_seguidor
        FOREIGN KEY (id_seguidor) REFERENCES usuarios(id_usuario)
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,

    CONSTRAINT fk_seguimientos_seguido
        FOREIGN KEY (id_seguido) REFERENCES usuarios(id_usuario)
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);
GO

CREATE TABLE grupo_miembros (
    id_grupo            INT NOT NULL,
    id_usuario          INT NOT NULL,
    rol_miembro         VARCHAR(20) NOT NULL DEFAULT 'miembro',
    fecha_union         DATETIME NOT NULL DEFAULT GETDATE(),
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
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);
GO

CREATE TABLE eventos (
    id_evento           INT IDENTITY(1,1) NOT NULL,
    id_grupo            INT NULL,
    id_creador          INT NOT NULL,
    titulo              VARCHAR(100) NOT NULL,
    descripcion         VARCHAR(300) NULL,
    ubicacion           VARCHAR(120) NULL,
    fecha_inicio        DATETIME NOT NULL,
    fecha_fin           DATETIME NOT NULL,
    cupo_maximo         INT NULL,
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
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);
GO

CREATE TABLE evento_asistentes (
    id_evento           INT NOT NULL,
    id_usuario          INT NOT NULL,
    estado_asistencia   VARCHAR(20) NOT NULL DEFAULT 'pendiente',
    fecha_respuesta     DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT pk_evento_asistentes PRIMARY KEY (id_evento, id_usuario),
    CONSTRAINT ck_evento_asistentes_estado CHECK (
        estado_asistencia IN ('pendiente', 'confirmado', 'rechazado')
    ),
    CONSTRAINT fk_ea_evento
        FOREIGN KEY (id_evento) REFERENCES eventos(id_evento)
        ON UPDATE NO ACTION
        ON DELETE CASCADE,

    CONSTRAINT fk_ea_usuario
        FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);
GO

CREATE TABLE articulos_servicios (
    id_articulo_servicio    INT IDENTITY(1,1) NOT NULL,
    id_usuario              INT NOT NULL,
    tipo_oferta             VARCHAR(20) NOT NULL,
    titulo                  VARCHAR(100) NOT NULL,
    descripcion             VARCHAR(300) NOT NULL,
    precio                  DECIMAL(10,2) NOT NULL,
    estado                  VARCHAR(20) NOT NULL DEFAULT 'disponible',
    fecha_publicacion       DATETIME NOT NULL DEFAULT GETDATE(),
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
GO

CREATE TABLE transacciones (
    id_transaccion          INT IDENTITY(1,1) NOT NULL,
    id_articulo_servicio    INT NOT NULL,
    id_comprador            INT NOT NULL,
    valor_final             DECIMAL(10,2) NOT NULL,
    fecha_transaccion       DATETIME NOT NULL DEFAULT GETDATE(),
    estado                  VARCHAR(20) NOT NULL DEFAULT 'pendiente',
    CONSTRAINT pk_transacciones PRIMARY KEY (id_transaccion),
    CONSTRAINT ck_transacciones_valor CHECK (valor_final >= 0),
    CONSTRAINT ck_transacciones_estado CHECK (
        estado IN ('pendiente', 'pagada', 'cancelada', 'entregada')
    ),
    CONSTRAINT fk_transacciones_articulo
        FOREIGN KEY (id_articulo_servicio) REFERENCES articulos_servicios(id_articulo_servicio)
        ON UPDATE CASCADE
        ON DELETE NO ACTION,
    CONSTRAINT fk_transacciones_comprador
        FOREIGN KEY (id_comprador) REFERENCES usuarios(id_usuario)
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);
GO

-- =========================
-- ÍNDICES
-- =========================

CREATE INDEX idx_publicaciones_usuario ON publicaciones(id_usuario);
GO
CREATE INDEX idx_comentarios_publicacion ON comentarios(id_publicacion);
GO
CREATE INDEX idx_reacciones_publicacion ON reacciones(id_publicacion);
GO
CREATE INDEX idx_eventos_fecha_inicio ON eventos(fecha_inicio);
GO
CREATE INDEX idx_articulos_usuario ON articulos_servicios(id_usuario);
GO

-- =========================
-- DATOS BÁSICOS
-- =========================

INSERT INTO roles (nombre, descripcion) VALUES
('estudiante', 'Usuario estudiante de la institución'),
('docente', 'Usuario docente de la institución'),
('empleado', 'Usuario empleado administrativo'),
('empresario', 'Usuario del sector empresarial'),
('invitado', 'Usuario invitado o público general');
GO

INSERT INTO intereses (nombre, descripcion) VALUES
('programacion', 'Interés en programación y desarrollo de software'),
('bases_de_datos', 'Interés en modelado y administración de datos'),
('videojuegos', 'Interés en clubes y comunidades de videojuegos'),
('deportes', 'Interés en actividades deportivas'),
('iot', 'Interés en internet de las cosas'),
('big_data', 'Interés en analítica y big data');
GO