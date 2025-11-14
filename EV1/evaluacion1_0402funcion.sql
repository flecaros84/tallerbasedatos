--Función simple para contar el número de arquitectos asociados a un proyecto
CREATE OR REPLACE FUNCTION fn_cant_arquitectos(p_proyecto_id IN NUMBER)
RETURN NUMBER IS
    v_cantidad NUMBER;
BEGIN
    SELECT COUNT(*)
    INTO v_cantidad
    FROM proyecto_arquitecto
    WHERE proyecto_id = p_proyecto_id;

    RETURN v_cantidad;
END;
/