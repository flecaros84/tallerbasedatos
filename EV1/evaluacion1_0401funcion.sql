--Función Simple para retornar el nombre de un proyecto desde su ID
CREATE OR REPLACE FUNCTION fn_nombre_proyecto(p_proyecto_id IN NUMBER)
RETURN VARCHAR2 IS
    v_nombre VARCHAR2(120);
BEGIN
    SELECT nombre
    INTO v_nombre
    FROM proyecto
    WHERE proyecto_id = p_proyecto_id;

    RETURN v_nombre;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 'Proyecto no encontrado';
END;
/