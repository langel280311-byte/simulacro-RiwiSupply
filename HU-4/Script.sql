CREATE TABLE estudiantes (
    id_estudiante SERIAL PRIMARY KEY,
    nombre_completo VARCHAR(150) NOT NULL,
    correo_electronico VARCHAR(150) NOT NULL UNIQUE,
    genero VARCHAR(20) NOT NULL,
    identificacion VARCHAR(20) NOT NULL UNIQUE,
    carrera VARCHAR(100) NOT NULL,
    fecha_nacimiento DATE NOT NULL,
    fecha_ingreso DATE NOT NULL
);

CREATE TABLE docentes (
    id_docente SERIAL PRIMARY KEY,
    nombre_completo VARCHAR(150) NOT NULL,
    correo_institucional VARCHAR(150) NOT NULL UNIQUE,
    departamento_academico VARCHAR(100) NOT NULL,
    anios_experiencia INT NOT NULL CHECK (anios_experiencia >= 0)
);

CREATE TABLE cursos (
    id_curso SERIAL PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL,
    codigo VARCHAR(20) NOT NULL UNIQUE,
    creditos INT NOT NULL CHECK (creditos > 0),
    semestre INT NOT NULL CHECK (semestre BETWEEN 1 AND 10),
    id_docente INT,
    CONSTRAINT fk_cursos_docente
        FOREIGN KEY (id_docente) REFERENCES docentes(id_docente)
        ON DELETE SET NULL
        ON UPDATE CASCADE
);

CREATE TABLE inscripciones (
    id_inscripcion SERIAL PRIMARY KEY,
    id_estudiante INT NOT NULL,
    id_curso INT NOT NULL,
    fecha_inscripcion DATE NOT NULL,
    calificacion_final DECIMAL(3,2) CHECK (calificacion_final BETWEEN 0.0 AND 5.0),
    CONSTRAINT fk_inscripciones_estudiante
        FOREIGN KEY (id_estudiante) REFERENCES estudiantes(id_estudiante)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_inscripciones_curso
        FOREIGN KEY (id_curso) REFERENCES cursos(id_curso)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);


-- TASK 2: Insercion de datos

INSERT INTO docentes (nombre_completo, correo_institucional, departamento_academico, anios_experiencia) VALUES
('Andrés Barros', 'andres.barros@riwi.io', 'Ingeniería de Software', 8),
('Javier Ariza', 'javier.ariza@riwi.io', 'Ingeniería de Software', 12),
('Moisés Castillo', 'moises.castillo@riwi.io', 'Ingeniería de Software', 3);

INSERT INTO estudiantes (nombre_completo, correo_electronico, genero, identificacion, carrera, fecha_nacimiento, fecha_ingreso) VALUES
('Luis Fuentes', 'luis.fuentes@riwi.io', 'Masculino', '1001234567', 'Frontend', '2001-03-15', '2022-01-20'),
('Isaac Ortiz', 'isaac.ortiz@riwi.io', 'Masculino', '1002345678', 'Backend', '2000-07-22', '2021-08-10'),
('Adriano Gonzales', 'adriano.gonzales@riwi.io', 'Masculino', '1003456789', 'Analista', '2002-11-05', '2022-01-20'),
('Juan Montaño', 'juan.montano@riwi.io', 'Masculino', '1004567890', 'Frontend', '2001-05-30', '2021-01-15'),
('Frank Cañas', 'frank.canas@riwi.io', 'Masculino', '1005678901', 'Backend', '2000-09-18', '2020-08-12');

INSERT INTO cursos (nombre, codigo, creditos, semestre, id_docente) VALUES
('Bases de Datos', 'BD-101', 4, 3, 1),
('Python', 'PY-201', 3, 1, 2),
('JavaScript', 'JS-301', 3, 4, 3),
('HTML', 'HTML-101', 2, 2, 1);

INSERT INTO inscripciones (id_estudiante, id_curso, fecha_inscripcion, calificacion_final) VALUES
(1, 1, '2024-01-25', 4.5),
(1, 4, '2024-01-25', 3.8),
(2, 3, '2024-01-26', 4.2),
(3, 1, '2024-01-25', 3.5),
(3, 4, '2024-01-26', 4.0),
(4, 2, '2024-01-27', 4.8),
(4, 1, '2024-01-27', 4.1),
(5, 3, '2024-01-28', 3.9);


-- TASK 3: Consultas basicas y manipulacion

-- 1. Estudiantes con sus inscripciones y cursos (JOIN)
SELECT 
    e.nombre_completo AS estudiante,
    c.nombre AS curso,
    i.fecha_inscripcion,
    i.calificacion_final
FROM estudiantes e
JOIN inscripciones i ON e.id_estudiante = i.id_estudiante
JOIN cursos c ON i.id_curso = c.id_curso
ORDER BY e.nombre_completo;

-- 2. Cursos dictados por docentes con mas de 5 anios de experiencia
SELECT 
    c.nombre AS curso,
    d.nombre_completo AS docente,
    d.anios_experiencia
FROM cursos c
JOIN docentes d ON c.id_docente = d.id_docente
WHERE d.anios_experiencia > 5;

-- 3. Promedio de calificaciones por curso (GROUP BY + AVG)
SELECT 
    c.nombre AS curso,
    ROUND(AVG(i.calificacion_final), 2) AS promedio
FROM cursos c
JOIN inscripciones i ON c.id_curso = i.id_curso
GROUP BY c.nombre;

-- 4. Estudiantes inscritos en mas de un curso (HAVING)
SELECT 
    e.nombre_completo AS estudiante,
    COUNT(i.id_curso) AS total_cursos
FROM estudiantes e
JOIN inscripciones i ON e.id_estudiante = i.id_estudiante
GROUP BY e.nombre_completo
HAVING COUNT(i.id_curso) > 1;

-- 5. ALTER TABLE: agregar columna estado_academico
ALTER TABLE estudiantes
ADD COLUMN estado_academico VARCHAR(20) DEFAULT 'Activo';

-- 6. Eliminar un docente y observar el efecto en cursos (ON DELETE)
SELECT * FROM cursos WHERE id_docente = 3;

DELETE FROM docentes WHERE id_docente = 3;

SELECT * FROM cursos WHERE id_curso = 3;

-- 7. Cursos con mas de 2 estudiantes inscritos (GROUP BY + COUNT + HAVING)
SELECT 
    c.nombre AS curso,
    COUNT(i.id_estudiante) AS total_estudiantes
FROM cursos c
JOIN inscripciones i ON c.id_curso = i.id_curso
GROUP BY c.nombre
HAVING COUNT(i.id_estudiante) > 2;


-- TASK 4: Subconsultas y funciones

-- 1. Estudiantes cuya calificacion promedio sea mayor al promedio general
SELECT 
    e.nombre_completo AS estudiante,
    ROUND(AVG(i.calificacion_final), 2) AS promedio_estudiante
FROM estudiantes e
JOIN inscripciones i ON e.id_estudiante = i.id_estudiante
GROUP BY e.nombre_completo
HAVING AVG(i.calificacion_final) > (
    SELECT AVG(calificacion_final) FROM inscripciones
);

-- 2. Carreras con estudiantes inscritos en cursos de semestre >= 2 (IN)
SELECT DISTINCT e.carrera
FROM estudiantes e
WHERE e.id_estudiante IN (
    SELECT i.id_estudiante
    FROM inscripciones i
    JOIN cursos c ON i.id_curso = c.id_curso
    WHERE c.semestre >= 2
);

-- 2b. Misma consulta usando EXISTS
SELECT DISTINCT e.carrera
FROM estudiantes e
WHERE EXISTS (
    SELECT 1
    FROM inscripciones i
    JOIN cursos c ON i.id_curso = c.id_curso
    WHERE i.id_estudiante = e.id_estudiante
    AND c.semestre >= 2
);

-- 3. Indicadores con ROUND, SUM, MAX, MIN, COUNT
SELECT 
    COUNT(*) AS total_inscripciones,
    ROUND(AVG(calificacion_final), 2) AS promedio_general,
    MAX(calificacion_final) AS nota_maxima,
    MIN(calificacion_final) AS nota_minima,
    ROUND(SUM(calificacion_final), 2) AS suma_total_notas
FROM inscripciones;


-- TASK 5: Creacion de una vista

CREATE VIEW vista_historial_academico AS
SELECT 
    e.nombre_completo AS estudiante,
    c.nombre AS curso,
    d.nombre_completo AS docente,
    c.semestre,
    i.calificacion_final
FROM inscripciones i
JOIN estudiantes e ON i.id_estudiante = e.id_estudiante
JOIN cursos c ON i.id_curso = c.id_curso
LEFT JOIN docentes d ON c.id_docente = d.id_docente;

SELECT * FROM vista_historial_academico;


-- TASK 6: Control de acceso y transacciones

-- 1. Crear rol y otorgar SELECT sobre la vista
CREATE ROLE revisor_academico LOGIN PASSWORD 'revisor123';

GRANT SELECT ON vista_historial_academico TO revisor_academico;

-- 2. Revocar permisos de modificacion sobre inscripciones
REVOKE INSERT, UPDATE, DELETE ON inscripciones FROM revisor_academico;

-- 3. Simular actualizacion de calificaciones con transacciones
BEGIN;

UPDATE inscripciones
SET calificacion_final = 5.0
WHERE id_inscripcion = 1;

SAVEPOINT antes_de_error;

UPDATE inscripciones
SET calificacion_final = 4.7
WHERE id_inscripcion = 2;

ROLLBACK TO SAVEPOINT antes_de_error;

COMMIT;

SELECT * FROM inscripciones WHERE id_inscripcion IN (1, 2);