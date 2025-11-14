-- El socio principal de la firma necesita tener en tiempo real un mi_ficha consolidado del estado de la oficina, 
-- que incluya los proyectos vigentes más importantes, sus responsables y avances.

-- En esta primera parte usaré record para definir la estructura de una ficha de proyecto y lo probaré con un
-- proyecto específico (id=1).

SET SERVEROUTPUT ON;
SET VERIFY OFF
SET DEFINE ON 
UNDEFINE proyecto_id

DECLARE
    -- Aquí defines qué info va en tu ficha
    TYPE t_mi_ficha IS RECORD (
        -- información ficha
        proyecto_id                 NUMBER,
        proyecto_nombre             VARCHAR2(120),
        proyecto_fecha_inicio       DATE,
        proyecto_fecha_fin_plan     DATE,
        proyecto_estado             VARCHAR2(20),
        proyecto_arquitecto_nombre  VARCHAR2(100)   
    );

    v_proyecto_id                   NUMBER;
    
    -- Tu ficha lista para usar
    mi_ficha t_mi_ficha;
    
BEGIN

    v_proyecto_id := &proyecto_id;
    
    SELECT
        p.proyecto_id,
        p.nombre,
        p.fecha_inicio,
        p.fecha_fin_plan,
        p.estado,
        a.nombre
    INTO
        mi_ficha.proyecto_id,
        mi_ficha.proyecto_nombre,
        mi_ficha.proyecto_fecha_inicio,
        mi_ficha.proyecto_fecha_fin_plan,
        mi_ficha.proyecto_estado,
        mi_ficha.proyecto_arquitecto_nombre
        
    FROM PROYECTO p
    JOIN PROYECTO_ARQUITECTO pa ON p.proyecto_id = pa.proyecto_id
    JOIN ARQUITECTO a ON pa.arq_id = a.arq_id
    WHERE p.proyecto_id = v_proyecto_id;

    DBMS_OUTPUT.PUT_LINE('¡Ficha procesada: ' || mi_ficha.proyecto_id || '!');
    DBMS_OUTPUT.PUT_LINE('Proyecto: ' || mi_ficha.proyecto_nombre || ' - Arquitecto: ' || mi_ficha.proyecto_arquitecto_nombre);
    DBMS_OUTPUT.PUT_LINE('Fecha Inicio: ' || mi_ficha.proyecto_fecha_inicio || ' - Fecha Fin: ' || mi_ficha.proyecto_fecha_fin_plan);
    DBMS_OUTPUT.PUT_LINE('Estado: ' || mi_ficha.proyecto_estado);
    
END;
/
UNDEFINE proyecto_id