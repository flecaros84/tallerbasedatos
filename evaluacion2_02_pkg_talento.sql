--package pkg_talento esta orientada a la gestión del talento (RRHH) de la oficina

--Especificación
CREATE OR REPLACE PACKAGE pkg_talento IS
  -- Procedimientos
  PROCEDURE pr_listar_arquitectos;

  -- Funciones
  FUNCTION fn_total_arquitectos_activos RETURN NUMBER;

END pkg_talento;
/

--Cuerpo del paquete
CREATE OR REPLACE PACKAGE BODY pkg_talento IS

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

  -- Función: fn_total_arquitectos_activos
  -- Retorna la cantidad total de arquitectos

  FUNCTION fn_total_arquitectos_activos RETURN NUMBER IS
      v_total NUMBER;
  BEGIN
      SELECT COUNT(*)
      INTO v_total
      FROM arquitecto
      WHERE activo IN ('S');

      RETURN v_total;
  END fn_total_arquitectos_activos;


END pkg_talento;
/
