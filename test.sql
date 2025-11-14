-- Package operacion
--------------------

--  operacion/procedures:
EXEC pkg_operacion.pr_mi_ficha(1);

BEGIN
  pkg_operacion.pr_listar_proyectos_por_estado('EN_DISENO');
END;
/

--  operacion/funciones:
SELECT pkg_operacion.fn_nombre_proyecto(1) FROM dual;
SELECT pkg_oficina.fn_cant_arquitectos(1) FROM dual;

-- Package talento
------------------

--  talento/procedures
EXEC pkg_talento.pr_listar_arquitectos;

--  talento/funciones
SELECT pkg_talento.fn_total_arquitectos_activos FROM dual;

