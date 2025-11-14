CREATE OR REPLACE TRIGGER trg_log_insert_proyecto
AFTER INSERT ON proyecto
FOR EACH ROW
BEGIN
  DBMS_OUTPUT.PUT_LINE('Nuevo proyecto insertado: ' || :NEW.nombre);
END;
/
