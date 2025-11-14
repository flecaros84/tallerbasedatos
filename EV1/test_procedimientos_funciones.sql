--Testeo de 0101 Procedimiento con Record
EXEC pr_mi_ficha(&proyecto_id); 
UNDEFINE proyecto_id;

--Testeo de 0102 Procedimiento con Varray
EXEC pr_listar_arquitectos;

--Testeo de 0201 Procedimiento con Cursores y Excepciones
EXEC pr_listar_proyectos_por_estado('&estado');
UNDEFINE estado;

--Testeo de 0404 Función
SELECT fn_nombre_proyecto(&proyecto) FROM dual;
UNDEFINE proyecto;

--Testeo de 0405 Función
SELECT fn_cant_arquitectos(&proyecto) FROM dual;
UNDEFINE proyecto;