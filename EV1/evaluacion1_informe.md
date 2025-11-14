# INFORME EVALUACIÓN 1

### Alumno: Fabián Lecaros Ampuero

## PÁGINA 1: INTRODUCCIÓN

### 1.1 Descripción del Proyecto

El problema de negocio identificado es la falta de trazabilidad y control operativo en una oficina de arquitectos que actualmente gestiona contratos, proyectos, planos y permisos con clientes de forma dispersa (papeles/Excel). Esto impide monitorear el estado real de los proyectos y conocer exactamente sus responsables.
Este proyecto resuelve específicamente: 
- (1) La generación de una ficha consolidada de proyecto.
- (2) El listado parametrizable de proyectos por estado con sus arquitectos.
- (3) La validación automática de reglas clave (coherencia contrato–cliente) al crear o actualizar proyectos.

### 1.2 Objetivo del Proyecto

Al finalizar la implementación, el sistema permitirá: 
- (1) consultar fichas completas de proyecto en tiempo real.
- (2) listar proyectos por estado con su dotación responsable.
- (3) impedir inserciones/actualizaciones incoherentes mediante validaciones en BD 
- (4) exponer un paquete PL/SQL reutilizable con procedimientos y funciones de negocio.

### 1.3 Alcance

**Procesos afectados:** registro de proyectos, asociación de arquitectos a proyectos, consulta de fichas, consulta de proyectos por estado y control de integridad contrato–proyecto–cliente.
**Limitaciones:** no se ha revisado aún temas de permisos, cronogramas de pago ni planos.

### 1.4 Tecnologías

Oracle Database, PL/SQL, RECORD, VARRAY, cursores explícitos (con parámetros y loops anidados), excepciones (predefinidas y personalizadas), procedimientos, funciones, paquetes y triggers.

</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>

## PÁGINA 2: TIPOS DE DATOS COMPUESTOS

### 2.1 Definiciones

**RECORD:** Tipo compuesto que agrupa campos heterogéneos bajo una sola variable, útil para modelar fichas o vistas lógicas de negocio. En este caso, representa la ficha de proyecto (id, nombre, fechas, estado, arquitecto responsable).
**VARRAY:** Colección con tamaño máximo fijo que preserva el orden de inserción. Se emplea para almacenar y recorrer una lista acotada de nombres de arquitectos, con control sobre índices y cardinalidad.

### 2.2 Implementación en tu Proyecto

Se utiliza un RECORD para encapsular la ficha de proyecto dentro de un procedimiento que imprime sus atributos clave. El VARRAY se usa para cargar, contar y mostrar alfabéticamente los nombres de arquitectos, incluyendo métricas de la colección (FIRST/LAST/LIMIT/COUNT).

### 2.3 Justificación

En la Oficina de Arquitectos, los RECORD permiten consolidar información de múltiples tablas en una estructura clara para salida y trazabilidad. Los VARRAY resuelven la necesidad de listar un equipo con límite superior conocido, manteniendo orden y operaciones simples de recorrido y conteo.

</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>



## PÁGINA 3: CURSORES EXPLÍCITOS COMPLEJOS

### 3.1 ¿Qué problema resuelven en tu caso?

Permiten recuperar y recorrer conjuntos de datos controlando parámetros de filtrado y relaciones jerárquicas entre entidades. En particular, listar **proyectos por estado** y, para cada uno, sus **arquitectos asignados**.

### 3.2 Implementación

Se definieron dos cursores: uno **parametrizado por estado** para proyectos y otro **parametrizado por proyecto** para arquitectos. Se implementó un **loop anidado** (proyectos → arquitectos) que imprime resultados y contabiliza asignaciones, generando además mensajes de alerta cuando un proyecto carece de arquitectos.

### 3.3 Comparación con alternativas

Sin cursores, habría que ejecutar múltiples consultas independientes y combinar resultados en la capa cliente, con mayor complejidad y riesgo de inconsistencias. Con cursores parametrizados y loops anidados se logra un flujo secuencial, ordenado y eficiente, directamente en la base de datos y con manejo de excepciones integrado.

</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>


## PÁGINA 4: MANEJO DE EXCEPCIONES

### 4.1 Excepciones Predefinidas Implementadas

Se maneja **NO_DATA_FOUND** para estados sin proyectos y para búsquedas por ID inexistente; adicionalmente se usan errores de aplicación (familia ORA-20000 mediante `RAISE_APPLICATION_ERROR`) para comunicar validaciones en triggers.

### 4.2 Excepciones Personalizadas Creadas

Se definieron excepciones personalizadas para: (1) **estado inválido** y (2) **proyecto sin arquitectos asignados**, elevadas según condiciones de negocio. En los triggers se señalan casos específicos: falta de `CONTRATO_ID`, contrato inexistente o discrepancia de **CLIENTE_ID** entre proyecto y contrato.

### 4.3 Impacto en la Robustez del Sistema

El sistema evita estados silenciosos y datos incoherentes, guiando al usuario con mensajes claros. Esto mejora la calidad de datos, reduce reprocesos y facilita la auditoría y el soporte.
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>



## PÁGINA 5: PROCEDIMIENTOS, FUNCIONES, PAQUETES Y TRIGGERS

### 5.1 Arquitectura de la Solución

**Paquete:** `pkg_oficina`

* **Procedimiento 1:** `pr_mi_ficha` — genera y muestra la ficha consolidada de un proyecto.
* **Procedimiento 2:** `pr_listar_arquitectos` — lista ordenada de arquitectos usando VARRAY y métricas de la colección.
* **Procedimiento 3:** `pr_listar_proyectos_por_estado` — cursores con parámetros + loop anidado; validaciones y alertas.
* **Función 1:** `fn_nombre_proyecto` — devuelve el nombre del proyecto por ID.
* **Función 2:** `fn_cant_arquitectos` — devuelve la cantidad de arquitectos asignados a un proyecto.

**Triggers:**

* `trg_log_insert_proyecto` — **AFTER INSERT** en PROYECTO; emite mensaje de auditoría.
* `trg_validar_proyecto_contrato` — **BEFORE INSERT/UPDATE** en PROYECTO; valida existencia de contrato y coherencia de cliente.

### 5.2 Organización del Código (sin incluirlo)

El código se estructura por responsabilidades: tipos y colecciones, cursores parametrizados, manejo de excepciones, procedimientos y funciones, y validaciones automáticas mediante triggers. El detalle se adjunta en anexos.

### 5.3 Justificación de Arquitectura

Centralizar la lógica en un **package** promueve reutilización, encapsulamiento y rendimiento (carga en memoria). Los **triggers** garantizan integridad al origen, evitando inconsistencias desde cualquier cliente. Los **cursores** y **tipos compuestos** simplifican la orquestación de consultas y salidas.

</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>
</br>


## PÁGINA 6: CONCLUSIONES Y RECOMENDACIONES

### 6.1 Logros del Proyecto

* Cobertura de la pauta: RECORD, VARRAY, cursores con parámetros y loops anidados, excepciones (predefinidas y personalizadas), **procedimientos**, **funciones**, **paquete** y **triggers**.
* Validaciones críticas en BD: bloqueo de proyectos sin contrato o con cliente incoherente.
* Consultas operativas listas para uso (ficha de proyecto, listado por estado).
* Batería de pruebas positivas/negativas documentadas con resultados esperados.

### 6.2 Impacto en el Negocio

* Disminución de errores de registro y retrabajos por incoherencias contractuales.
* Mayor visibilidad del portafolio y responsables, con alertas de carencias.
* Base sólida para reportabilidad y auditoría, al mover reglas a la capa de datos.

### 6.3 Recomendaciones Futuras

* Persistir auditorías en tablas de log (en vez de `DBMS_OUTPUT`) para explotación analítica.
* Extender reglas de negocio (p. ej., impedir “FINALIZADO” sin fecha fin plan; versionado/permisos de planos).
* Exponer servicios/APIs o vistas seguras para integración con front-end u otras áreas.



## 📎 ANEXOS OBLIGATORIOS

### Anexo A: Código Completo

Se adjunta el paquete `pkg_oficina` con procedimientos y funciones, y los triggers de auditoría y validación, organizados por secciones (tipos/colecciones, cursores, excepciones, procedimientos, funciones, paquetes, triggers) y con comentarios explicativos.

### Anexo B: Evidencias de Ejecución

* Capturas de ejecución de `pr_mi_ficha`, `pr_listar_arquitectos`, `pr_listar_proyectos_por_estado`.
* Salidas de pruebas con estados válidos/sin datos y con proyectos sin arquitectos.
* Resultados de pruebas de triggers: casos positivos y negativos con mensajes personalizados (ORA-20001/20002/20003).
