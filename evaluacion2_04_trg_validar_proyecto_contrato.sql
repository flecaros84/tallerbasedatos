-- Valida que el PROYECTO tenga un CONTRATO válido
-- y que el CLIENTE del proyecto coincida con el del contrato.
CREATE OR REPLACE TRIGGER trg_validar_proyecto_contrato
BEFORE INSERT OR UPDATE OF contrato_id, cliente_id ON proyecto
FOR EACH ROW
DECLARE
  v_cliente_del_contrato contrato.cliente_id%TYPE;
BEGIN
  -- 1) Debe venir contrato_id
  IF :NEW.contrato_id IS NULL THEN
    RAISE_APPLICATION_ERROR(-20001, 'Debe indicar CONTRATO_ID para el proyecto.');
  END IF;

  -- 2) El contrato debe existir
  SELECT c.cliente_id
  INTO   v_cliente_del_contrato
  FROM   contrato c
  WHERE  c.contrato_id = :NEW.contrato_id;

  -- 3) (Opcional pero recomendable) Coherencia de cliente
  IF :NEW.cliente_id IS NOT NULL
     AND v_cliente_del_contrato <> :NEW.cliente_id THEN
    RAISE_APPLICATION_ERROR(-20002,
      'El CLIENTE_ID del PROYECTO debe coincidir con el CLIENTE_ID del CONTRATO.');
  END IF;

EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20003, 'El CONTRATO_ID especificado no existe.');
END;
/