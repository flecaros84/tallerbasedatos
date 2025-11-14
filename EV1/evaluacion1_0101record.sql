SET SERVEROUTPUT ON

--Se crea un procedimiento para procesar una ficha definida por el usuario
CREATE OR REPLACE PROCEDURE pr_mi_ficha(p_proyecto_id IN NUMBER) IS
  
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
END;
/