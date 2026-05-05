-- =====================================================
-- USUARIO ADMIN / SYS / SYSTEM
-- CASO 1: ESTRATEGIA DE SEGURIDAD
-- =====================================================

-- Estos comandos se ejecutan con ADMIN, SYS o SYSTEM.
-- Si ya existen usuarios o roles, puede aparecer error de que ya existen.

-- CREATE USER PRY2205_USER1 IDENTIFIED BY "Duoc2025_1";
-- CREATE USER PRY2205_USER2 IDENTIFIED BY "Duoc2025_2";

-- GRANT CREATE SESSION TO PRY2205_USER1;
-- GRANT CREATE SESSION TO PRY2205_USER2;

-- GRANT RESOURCE TO PRY2205_USER1;
-- GRANT RESOURCE TO PRY2205_USER2;

-- ALTER USER PRY2205_USER1 QUOTA UNLIMITED ON DATA;
-- ALTER USER PRY2205_USER2 QUOTA UNLIMITED ON DATA;

-- CREATE ROLE PRY2205_ROL_D;
-- CREATE ROLE PRY2205_ROL_P;

-- GRANT PRY2205_ROL_D TO PRY2205_USER1;
-- GRANT PRY2205_ROL_P TO PRY2205_USER2;

-- Permisos necesarios para crear vistas e índices
-- GRANT CREATE VIEW TO PRY2205_USER1;
-- GRANT CREATE VIEW TO PRY2205_USER2;
-- GRANT CREATE SYNONYM TO PRY2205_USER1;
-- GRANT CREATE SYNONYM TO PRY2205_USER2;
-- GRANT CREATE PUBLIC SYNONYM TO PRY2205_USER1;
-- GRANT CREATE INDEX TO PRY2205_USER1;


-- =====================================================
-- USUARIO PRY2205_USER2
-- CASO 2: CREACION DE VISTA DE LECTURA
-- VW_RECALCULO_COSTOS
-- =====================================================

CREATE OR REPLACE VIEW VW_RECALCULO_COSTOS AS
SELECT
P.PAC_RUN || '-' || P.DV_RUN AS "RUT_PACIENTE",
P.PNOMBRE || ' ' || P.APATERNO || ' ' || P.AMATERNO AS "NOMBRE_PACIENTE",
S.DESCRIPCION AS "SISTEMA_SALUD",
B.COSTO AS "COSTO",
B.HR_CONSULTA AS "HORARIO_ATENCION",
TO_CHAR(B.FECHA_BONO, 'MM-YYYY') AS "FECHA_CONSULTA",
CASE
WHEN B.COSTO BETWEEN 15000 AND 25000 THEN ROUND(B.COSTO * 1.15)
WHEN B.COSTO > 25000 THEN ROUND(B.COSTO * 1.20)
ELSE B.COSTO
END AS "REAJUSTE"
FROM BONO_CONSULTA B
JOIN PACIENTE P
ON B.PAC_RUN = P.PAC_RUN
JOIN SALUD S
ON P.SAL_ID = S.SAL_ID
WHERE B.HR_CONSULTA > '17:15'
ORDER BY B.FECHA_BONO ASC, P.PAC_RUN ASC;

-- Verificación Caso 2
SELECT *
FROM VW_RECALCULO_COSTOS;


-- =====================================================
-- USUARIO PRY2205_USER1
-- CASO 3.1: CREACION DE VISTA EDITABLE
-- VW_AUM_MEDICO_X_CARGO
-- =====================================================

CREATE OR REPLACE VIEW VW_AUM_MEDICO_X_CARGO AS
SELECT
M.RUT_MED || '-' || M.DV_RUN AS "RUT_MEDICO",
C.NOMBRE AS "CARGO",
M.SUELDO_BASE AS "SUELDO_ACTUAL",
ROUND(M.SUELDO_BASE * 1.15) AS "SUELDO_AUMENTADO"
FROM MEDICO M
JOIN CARGO C
ON M.CAR_ID = C.CAR_ID
WHERE LOWER(C.NOMBRE) LIKE '%atenci%'
AND M.SUELDO_BASE IS NOT NULL;

-- Verificación Caso 3.1
SELECT *
FROM VW_AUM_MEDICO_X_CARGO
ORDER BY "SUELDO_AUMENTADO" DESC;


-- =====================================================
-- USUARIO PRY2205_USER1
-- CASO 3.2: CREACION DE INDICES
-- =====================================================

-- Estos índices mejoran el acceso a las tablas usadas por la vista.
-- Si ya existen, Oracle puede mostrar error ORA-00955 u ORA-01408.


-- CREATE INDEX IDX_MEDICO_CAR_ID
-- ON MEDICO(CAR_ID);

-- CREATE INDEX IDX_CARGO_NOMBRE
-- ON CARGO(NOMBRE);


-- Verificación de índices creados
SELECT index_name, table_name
FROM user_indexes
WHERE index_name IN ('IDX_MEDICO_CAR_ID', 'IDX_CARGO_NOMBRE');


-- =====================================================
-- FIN DEL SCRIPT
-- Archivo organizado por usuario y por caso solicitado.
-- =====================================================