[x] Record
[x] Varray
[x] Cursor con parámetros
[x] Cursor con loop anidado
[] Excepciones pre-definidas 1/3
[x] Excepciones personalizadas 2/2
[x] Procedimientos 3/2
[x] Funciones 2/2
[] Paquete
[x] Triggers 2/2


#### ✅ 1. Tipos de Datos Compuestos (AMBOS)
```sql
-- RECORD (ejemplo para completar)
TYPE empleado_record IS RECORD (
    nombre VARCHAR2(50),
    -- COMPLETA CON AL MENOS 4 CAMPOS MÁS
);

-- VARRAY (ejemplo para completar)  
TYPE departamentos_array IS VARRAY(10) OF VARCHAR2(30);
-- COMPLETA CON TU CASO ESPECÍFICO
```

#### ✅ 2. Cursores Explícitos Complejos (AL MENOS 2)
```sql
-- Cursor con parámetros
CURSOR c_ejemplo(parametro1 datatype) IS
    -- TU SELECT AQUÍ

-- Cursor con loops anidados
FOR registro IN cursor_name LOOP
    -- TU LÓGICA AQUÍ
END LOOP;
```

#### ✅ 3. Manejo de Excepciones (AMBOS TIPOS)
```sql
-- Excepciones predefinidas (elige 3 mínimo)
-- Excepciones personalizadas (crea 2 mínimo)
```

#### ✅ 4. Procedimientos y Funciones (MÍNIMO 2 DE CADA UNO)
```sql
-- 2 Procedimientos mínimo
-- 2 Funciones mínimo
-- 1 Paquete que los contenga
-- 2 Triggers mínimo