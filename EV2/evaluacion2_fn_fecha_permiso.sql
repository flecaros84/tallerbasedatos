--Función que retorna la fecha de aprobación del permiso de obra asociado a un proyecto

-- 1 Ingresar el número de proyecto

CREATE OR REPLACE FUNCTION fn_fecha_permiso(p_proyecto_id IN NUMBER)
RETURN DATE IS
    v_fecha_aprobacion DATE;

-- 2 Buscamos en la tabla permiso si el permiso asociado al proyecto esta aprobado o no
BEGIN
    SELECT fecha_aprobacion
    INTO v_fecha_aprobacion
    FROM permiso
    WHERE proyecto_id = p_proyecto_id;

-- 3 Retorna fecha de aprobación o null en caso que no este aprobado el permiso
    RETURN v_fecha_aprobacion;
END;
/

-- Testeo
SELECT FN_FECHA_PERMISO(&proyecto) FROM dual;
UNDEFINE proyecto;
