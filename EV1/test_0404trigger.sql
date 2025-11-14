-- 0) Se activa el output
SET SERVEROUTPUT ON

-- 1) Chequea el status de los trigger
SELECT trigger_name, status FROM user_triggers WHERE table_name = 'PROYECTO';

-- 2) Limpia filas de testeo
DELETE FROM proyecto WHERE proyecto_id BETWEEN 9100 AND 9110;
DELETE FROM contrato WHERE contrato_id IN (9100,9101);
DELETE FROM cliente  WHERE cliente_id  IN (9100,9102);
COMMIT;

-- 3) Inserts
INSERT INTO cliente (cliente_id, rut, nombre, email, telefono, fecha_registro)
VALUES (9100, '11.111.111-1', 'Cliente OK', 'ok@test.com', '999999000', SYSDATE);

INSERT INTO cliente (cliente_id, rut, nombre, email, telefono, fecha_registro)
VALUES (9102, '22.222.222-2', 'Cliente Otro', 'otro@test.com', '999999111', SYSDATE);

INSERT INTO contrato (contrato_id, cliente_id, fecha_firma, monto_presupuesto, porc_honorarios, descripcion)
VALUES (9100, 9100, SYSDATE, 1000000, 10, 'Contrato C9100');

INSERT INTO contrato (contrato_id, cliente_id, fecha_firma, monto_presupuesto, porc_honorarios, descripcion)
VALUES (9101, 9102, SYSDATE,  500000, 12, 'Contrato C9101');
COMMIT;

--------------------------------------------------------------------------------
-- POSITIVO: Debe pasar la validación 
--------------------------------------------------------------------------------
INSERT INTO proyecto (proyecto_id, cliente_id, contrato_id, nombre, fecha_inicio, fecha_fin_plan, estado)
VALUES (9100, 9100, 9100, 'Proyecto OK', SYSDATE, SYSDATE+30, 'EN_DISENO');
COMMIT;
-- Esperado en consola: "Nuevo proyecto insertado: Proyecto OK"

--------------------------------------------------------------------------------
-- NEGATIVO A: contrato_id NULL -> -20001 Error
--------------------------------------------------------------------------------
BEGIN
  INSERT INTO proyecto (proyecto_id, cliente_id, contrato_id, nombre, fecha_inicio, estado)
  VALUES (9101, 9100, NULL, 'Sin contrato', SYSDATE, 'EN_DISENO');
  COMMIT;
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('Neg A OK (esperado): '||SQLERRM);
END;
/

--------------------------------------------------------------------------------
-- NEGATIVO B: contrato inexistente -> -20003
--------------------------------------------------------------------------------
BEGIN
  INSERT INTO proyecto (proyecto_id, cliente_id, contrato_id, nombre, fecha_inicio, estado)
  VALUES (9102, 9100, 999999, 'Contrato inexistente', SYSDATE, 'EN_DISENO');
  COMMIT;
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('Neg B OK (esperado): '||SQLERRM);
END;
/

--------------------------------------------------------------------------------
-- NEGATIVO C: cliente del proyecto ≠ cliente del contrato -> -20002
--------------------------------------------------------------------------------
BEGIN
  INSERT INTO proyecto (proyecto_id, cliente_id, contrato_id, nombre, fecha_inicio, estado)
  VALUES (9103, 9102, 9100, 'Cliente no coincide', SYSDATE, 'EN_DISENO'); -- contrato 9100 pertenece a cliente 9100
  COMMIT;
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('Neg C OK (esperado): '||SQLERRM);
END;
/

--------------------------------------------------------------------------------
-- UPDATE path: Despues de UPDATE debe validar también 
--------------------------------------------------------------------------------
-- Inserta fila valida
INSERT INTO proyecto (proyecto_id, cliente_id, contrato_id, nombre, fecha_inicio, estado)
VALUES (9104, 9100, 9100, 'Proyecto Update', SYSDATE, 'EN_DISENO');
COMMIT;

-- Negativo D: cambiar contrato_id a uno inexistente -> -20003
BEGIN
  UPDATE proyecto SET contrato_id = 999999 WHERE proyecto_id = 9104;
  COMMIT;
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('Neg D OK (esperado): '||SQLERRM);
END;
/

-- Negativo E: cambiar cliente_id a uno que no coincide con el contrato -> -20002
BEGIN
  UPDATE proyecto SET cliente_id = 9102 WHERE proyecto_id = 9104; -- contrato sigue 9100 (cliente 9100)
  COMMIT;
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('Neg E OK (esperado): '||SQLERRM);
END;
/

--------------------------------------------------------------------------------
-- UPDATE que no debe ejecutarse despues de INSERT
--------------------------------------------------------------------------------
UPDATE proyecto SET estado = 'VIGENTE' WHERE proyecto_id = 9100;
COMMIT;
-- Esperado: ningún DBMS_OUTPUT de log aquí (el log es solo AFTER INSERT)

--------------------------------------------------------------------------------
-- (Opcional) Verifica que sólo se insertó lo válido
--------------------------------------------------------------------------------
SELECT proyecto_id, cliente_id, contrato_id, nombre, estado
FROM proyecto
WHERE proyecto_id BETWEEN 9100 AND 9104
ORDER BY proyecto_id;

-- Cleanup (opcional)
-- DELETE FROM proyecto WHERE proyecto_id BETWEEN 9100 AND 9104;
-- DELETE FROM contrato WHERE contrato_id IN (9100,9101);
-- DELETE FROM cliente  WHERE cliente_id  IN (9100,9102);
-- COMMIT;
