--Especificación
CREATE OR REPLACE PACKAGE pkg_oficina IS
  -- Procedimientos
  PROCEDURE pr_mi_ficha(p_proyecto_id IN NUMBER);
  PROCEDURE pr_listar_arquitectos;
  PROCEDURE pr_listar_proyectos_por_estado(p_estado IN VARCHAR2);

  -- Funciones
  FUNCTION fn_nombre_proyecto(p_proyecto_id IN NUMBER) RETURN VARCHAR2;
  FUNCTION fn_cant_arquitectos(p_proyecto_id IN NUMBER) RETURN NUMBER;
END pkg_oficina;
/

--Cuerpo del paquete
CREATE OR REPLACE PACKAGE BODY pkg_oficina IS

  --Se crea un procedimiento para procesar una ficha definida por el usuario
  PROCEDURE pr_mi_ficha(p_proyecto_id IN NUMBER) IS
    
    --Se crea un record que contendrá la información de la ficha llamada
    TYPE t_mi_ficha IS RECORD (
      proyecto_id                 NUMBER,
      proyecto_nombre             VARCHAR2(120),
      proyecto_fecha_inicio       DATE,
      proyecto_fecha_fin_plan     DATE,
      proyecto_estado             VARCHAR2(20),
      proyecto_arquitecto_nombre  VARCHAR2(100)
    );

    --Se inicia la ficha
    mi_ficha t_mi_ficha;
  BEGIN
    
    --Se guardan los datos del proyecto en la ficha
    SELECT p.proyecto_id, p.nombre, p.fecha_inicio, p.fecha_fin_plan, p.estado, a.nombre
    INTO   mi_ficha.proyecto_id, mi_ficha.proyecto_nombre, mi_ficha.proyecto_fecha_inicio,
           mi_ficha.proyecto_fecha_fin_plan, mi_ficha.proyecto_estado, mi_ficha.proyecto_arquitecto_nombre
    FROM   PROYECTO p
    --Joins requeridos para obtener información de arquitecto encargado del proyecto
    JOIN   PROYECTO_ARQUITECTO pa ON p.proyecto_id = pa.proyecto_id
    JOIN   ARQUITECTO a ON pa.arq_id = a.arq_id
    
    --Se establece un WHERE para igualar el proyecto id al ingresado por usuario
    WHERE  p.proyecto_id = p_proyecto_id;

    --Print de la ficha.
    DBMS_OUTPUT.PUT_LINE('¡Ficha procesada: ' || mi_ficha.proyecto_id || '!');
    DBMS_OUTPUT.PUT_LINE('Proyecto: ' || mi_ficha.proyecto_nombre || ' - Arquitecto: ' || mi_ficha.proyecto_arquitecto_nombre);
    DBMS_OUTPUT.PUT_LINE('Fecha Inicio: ' || mi_ficha.proyecto_fecha_inicio || ' - Fecha Fin: ' || mi_ficha.proyecto_fecha_fin_plan);
    DBMS_OUTPUT.PUT_LINE('Estado: ' || mi_ficha.proyecto_estado);

  --Excepción para id inexistentes.
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      DBMS_OUTPUT.PUT_LINE('No existe un proyecto con ese ID.');
  END pr_mi_ficha;


  PROCEDURE pr_listar_arquitectos IS
      -- VARRAY para almacenar nombres de arquitectos (máximo 500)
      TYPE lista_nombres IS VARRAY(500) OF VARCHAR2(100);
      nombres_arquitectos lista_nombres := lista_nombres(); -- Inicialización vacía

      -- Cursor para obtener todos los nombres de los arquitectos
      CURSOR c_arquitectos IS
          SELECT nombre
          FROM arquitecto
          ORDER BY nombre; -- Ordenamos alfabéticamente
  BEGIN
      DBMS_OUTPUT.PUT_LINE('=== LISTA DE ARQUITECTOS DE LA OFICINA ===');

      -- Llenamos el VARRAY con nombres
      FOR arquitecto IN c_arquitectos LOOP
          nombres_arquitectos.EXTEND;
          nombres_arquitectos(nombres_arquitectos.COUNT) := arquitecto.nombre;
      END LOOP;

      DBMS_OUTPUT.PUT_LINE('Equipo Total: ' || nombres_arquitectos.COUNT);
      DBMS_OUTPUT.PUT_LINE('--- LISTA DETALLADA ---');

      FOR i IN 1..nombres_arquitectos.COUNT LOOP
          DBMS_OUTPUT.PUT_LINE('Arquitecto N° ' || LPAD(i, 3, '0') || ': ' || nombres_arquitectos(i));
      END LOOP;

      -- Info adicional
      DBMS_OUTPUT.PUT_LINE('--- INFORMACIÓN DEL VARRAY ---');
      DBMS_OUTPUT.PUT_LINE('Primer índice (FIRST): ' || nombres_arquitectos.FIRST);
      DBMS_OUTPUT.PUT_LINE('Último índice (LAST): ' || nombres_arquitectos.LAST);
      DBMS_OUTPUT.PUT_LINE('Límite máximo (LIMIT): ' || nombres_arquitectos.LIMIT);
      DBMS_OUTPUT.PUT_LINE('Elementos actuales (COUNT): ' || nombres_arquitectos.COUNT);
  END pr_listar_arquitectos;


  PROCEDURE pr_listar_proyectos_por_estado(p_estado IN VARCHAR2) IS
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
  END pr_listar_proyectos_por_estado;


  --Función Simple para retornar el nombre de un proyecto desde su ID
  FUNCTION fn_nombre_proyecto(p_proyecto_id IN NUMBER)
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
  END fn_nombre_proyecto;


  --Función simple para contar el número de arquitectos asociados a un proyecto
  FUNCTION fn_cant_arquitectos(p_proyecto_id IN NUMBER)
  RETURN NUMBER IS
      v_cantidad NUMBER;
  BEGIN
      SELECT COUNT(*)
      INTO v_cantidad
      FROM proyecto_arquitecto
      WHERE proyecto_id = p_proyecto_id;

      RETURN v_cantidad;
  END fn_cant_arquitectos;

END pkg_oficina;
/
