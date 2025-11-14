CREATE OR REPLACE PROCEDURE pr_listar_proyectos_por_estado(p_estado IN VARCHAR2) IS
  --Excepciones personalizadas
  ex_estado_invalido   EXCEPTION;
  ex_sin_arquitectos   EXCEPTION;

  --Cursores parámetrizados
  CURSOR c_proyectos(p_est VARCHAR2) IS
    SELECT proyecto_id, nombre,FECHA_INICIO,FECHA_FIN_PLAN
    FROM   proyecto
    WHERE  estado = p_est
    ORDER  BY nombre;

  CURSOR c_arqs(p_proy_id NUMBER) IS
    SELECT a.nombre
    FROM   proyecto_arquitecto pa
           JOIN arquitecto a ON a.arq_id = pa.arq_id
    WHERE  pa.proyecto_id = p_proy_id
    ORDER  BY a.nombre;

  v_dummy     NUMBER;
  v_cnt_arqs  NUMBER;
BEGIN
  -- 1) Validador de Estado
  IF UPPER(p_estado) NOT IN ('EN_DISENO','VIGENTE','FINALIZADO','EN_EJECUCION') THEN
    RAISE ex_estado_invalido;
  END IF;

  -- 2) Pre-check: Esto lanza la excepción de DATA NOT FOUND si el estado no tiene datos
  SELECT 1 INTO v_dummy
  FROM   proyecto
  WHERE  estado = p_estado
  AND    ROWNUM = 1;

  DBMS_OUTPUT.PUT_LINE('=== Proyectos en estado '||UPPER(p_estado)||' ===');

  -- 3) Loops anidados de proyectos y arquitectos
  FOR pr IN c_proyectos(p_estado) LOOP
    DBMS_OUTPUT.PUT_LINE('Proyecto: '||pr.nombre||' (ID '||pr.proyecto_id||')');
    DBMS_OUTPUT.PUT_LINE('Inicio: '||pr.fecha_inicio||' Fin: '||pr.fecha_fin_plan);

    v_cnt_arqs := 0;
    FOR arq IN c_arqs(pr.proyecto_id) LOOP
      v_cnt_arqs := v_cnt_arqs + 1;
      DBMS_OUTPUT.PUT_LINE('  - Arquitecto: '||arq.nombre);
    END LOOP;

    IF v_cnt_arqs = 0 THEN
      -- Imprime una alerta si no hay arquitectos asignados
      DBMS_OUTPUT.PUT_LINE('  * Atención: sin arquitectos asignados.');
      RAISE ex_sin_arquitectos; 
    END IF;
  END LOOP;

EXCEPTION
  WHEN NO_DATA_FOUND THEN
    -- Cuando no pilla datos
    DBMS_OUTPUT.PUT_LINE('No hay proyectos para el estado especificado.');
    RETURN;

  --Mensaje excepción personalizada
  WHEN ex_estado_invalido THEN
    DBMS_OUTPUT.PUT_LINE('Error: estado inválido. Use EN_DISENO, VIGENTE, EN_EJECUCION o FINALIZADO.');

  --Mensaje exepción personalizada
  WHEN ex_sin_arquitectos THEN
    DBMS_OUTPUT.PUT_LINE('Atención: algún proyecto no tiene arquitectos asignados.');

  --Otros errores
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Error inesperado: '||SQLCODE||' - '||SQLERRM);
END;
/

