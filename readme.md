# INFORME EVALUACIÓN 2

### Alumno: Fabián Lecaros Ampuero

## 1: INTRODUCCIÓN

### 1.1 Descripción del Proyecto

El problema de negocio identificado es la falta de trazabilidad y control operativo en una oficina de arquitectos que actualmente gestiona contratos, proyectos, planos y permisos con clientes de forma dispersa (papeles/Excel). Esto impide monitorear el estado real de los proyectos y conocer exactamente sus responsables.

La idea es ayudar a la organización de la oficina mediante paquetes pl-sql que se relacionen directamente con la lógica del negocio.

### 1.2 Objetivo del Proyecto

Al finalizar la implementación, el sistema permitirá: 
- (1) Se desarollarán dos packages, uno relacionado a la operación de la oficina, que conservará varias de los procedimientos y funciones desarrollados en la parte 1.
- (2) El segundo package tendrá por objetivo llevar la lógica de la gestión de talento o recursos humanos de la oficina.

### 1.3 Alcance

**Procesos afectados:** registro de proyectos, asociación de arquitectos a proyectos, consulta de fichas, consulta de proyectos por estado y control de integridad contrato–proyecto–cliente.
**Limitaciones:** no se ha revisado aún temas de permisos, cronogramas de pago ni planos.

### 1.4 Tecnologías

Oracle Database, PL/SQL, RECORD, VARRAY, cursores explícitos (con parámetros y loops anidados), excepciones (predefinidas y personalizadas), procedimientos, funciones, paquetes y triggers.

## 2: PROCEDIMIENTOS Y FUNCIONES 

**Definición:**  
Bloques de código PL/SQL almacenados en la base de datos que ejecutan operaciones específicas.  
- Los **procedimientos** ejecutan acciones (no retornan valor).  
- Las **funciones** retornan un valor y pueden usarse en consultas SQL.

**Ventajas:**
- Reutilizan código y estandarizan la lógica de negocio.  
- Mejoran el rendimiento (al estar compilados en la BD).  
- Reducen tráfico entre aplicación y servidor.

**Desventajas:**
- Dificultan la portabilidad (dependen del motor Oracle).  
- Su depuración puede ser más compleja que en el lado de la aplicación.

**Implementación en Proyecto:**

**Paquete:** `pkg_operacion`

* **Procedimiento:** `pr_mi_ficha` — genera y muestra la ficha consolidada de un proyecto.
* **Procedimiento:** `pr_listar_proyectos_por_estado` — cursores con parámetros + loop anidado; validaciones y alertas.
* **Función:** `fn_nombre_proyecto` — devuelve el nombre del proyecto por ID.
* **Función:** `fn_cant_arquitectos` — devuelve la cantidad de arquitectos asignados a un proyecto.
* **Función:** `fn_fecha_permiso` — devuelve la fecha del permiso de un proyecto.

**Paquete:** `pkg_talento`
* **Procedimiento:** `pr_listar_arquitectos` — lista ordenada de arquitectos usando VARRAY y métricas de la colección.
* **Función:** `fn_total_arquitectos_activos` — devuelve el número de arquitectos activos.

## 3: PAQUETES

**Definición:**  
Estructuras que agrupan procedimientos, funciones, cursores y variables relacionadas bajo un mismo nombre lógico.

**Ventajas:**
- Favorecen la modularidad y organización del código.  
- Mejoran el rendimiento (carga una sola vez en memoria).  
- Permiten ocultar la implementación (encapsulamiento).  

**Desventajas:**
- Si se modifica una parte del *spec*, se recompila todo el paquete.  
- Pueden aumentar la complejidad del mantenimiento si crecen demasiado.

**Implementación en Proyecto:**

Para la definición de los paquetes se consideró la división natural de departamentos dentro de una oficina de arquitectura:

**Paquete:** `pkg_operacion` - El paquete tiene como su ambito de acción la operación regular de la oficina, es decir los proyectos en sí.
 
**Paquete:** `pkg_talento` - El paquete tiene como ambito de acción la gestión de talento o recursos humanos de la oficina.

Otros posibles paquetes no desarrollados podrían ser el comercial y el de soporte.

## 4: TRIGGERS

**Definición:**  
Bloques PL/SQL que se ejecutan automáticamente ante eventos DML (INSERT, UPDATE, DELETE) o DDL sobre una tabla o vista.

**Ventajas:**
- Automatizan validaciones y auditorías sin intervención del usuario.  
- Garantizan integridad y coherencia de datos a nivel de base de datos.

**Desventajas:**
- Pueden generar efectos colaterales difíciles de rastrear.  
- Impactan el rendimiento si se abusan o mal diseñan.  
- No son visibles para la aplicación (difícil detectar errores lógicos).

**Implementación en Proyecto:**

* `trg_log_insert_proyecto` — **AFTER INSERT** en PROYECTO; emite mensaje de auditoría.
* `trg_validar_proyecto_contrato` — **BEFORE INSERT/UPDATE** en PROYECTO; valida existencia de contrato y coherencia de cliente.

## 5: BASE DE DATOS

## Modelo Relacional - Base de Datos **ARQUITECTURA**

Este modelo representa la estructura de datos de una **oficina de arquitectura**, incluyendo clientes, proyectos, arquitectos, contratos, planos, permisos y cronogramas de pago.  
A continuación se detallan las tablas con sus atributos, claves primarias (P), foráneas (F) y tipos de datos según la definición observada en Oracle SQL Developer.

---

### Tabla: ARQUITECTO
| Tipo | Campo | Tipo de dato | Descripción |
|------|--------|---------------|--------------|
| P | **ARQ_ID** | NUMBER | Identificador único del arquitecto |
|   | **NOMBRE** | VARCHAR2(100 BYTE) | Nombre completo del arquitecto |
|   | **EMAIL** | VARCHAR2(100 BYTE) | Correo electrónico de contacto |
|   | **REGISTRO_PROF** | VARCHAR2(100 BYTE) | Registro profesional del arquitecto |
|   | **ACTIVO** | VARCHAR2(1 BYTE) | Indica si el arquitecto está activo ('S' / 'N') |

---

### Tabla: CLIENTE
| Tipo | Campo | Tipo de dato | Descripción |
|------|--------|---------------|--------------|
| P | **CLIENTE_ID** | NUMBER | Identificador único del cliente |
|   | **RUT** | VARCHAR2(12 BYTE) | RUT o número tributario |
|   | **NOMBRE** | VARCHAR2(100 BYTE) | Nombre o razón social del cliente |
|   | **EMAIL** | VARCHAR2(100 BYTE) | Correo electrónico de contacto |
|   | **TELEFONO** | VARCHAR2(20 BYTE) | Número de teléfono |
|   | **FECHA_REGISTRO** | DATE | Fecha de incorporación al sistema |

---

### Tabla: CONTRATO
| Tipo | Campo | Tipo de dato | Descripción |
|------|--------|---------------|--------------|
| P | **CONTRATO_ID** | NUMBER | Identificador único del contrato |
| F | **CLIENTE_ID** | NUMBER | Identificador del cliente asociado |
|   | **FECHA_FIRMA** | DATE | Fecha en que se firmó el contrato |
|   | **MONTO_PRESUPUESTO** | NUMBER | Monto total presupuestado |
|   | **PORC_HONORARIOS** | NUMBER | Porcentaje de honorarios |
|   | **DESCRIPCION** | VARCHAR2(200 BYTE) | Descripción general del contrato |

**Relaciones:**  
🔗 `FK_CONTRATO_CLIENTE → CLIENTE.CLIENTE_ID`

---

### Tabla: CRONOGRAMA_PAGO
| Tipo | Campo | Tipo de dato | Descripción |
|------|--------|---------------|--------------|
| P | **CRONOGRAMA_ID** | NUMBER | Identificador único del cronograma |
| F | **CONTRATO_ID** | NUMBER | Contrato asociado |
|   | **NRO_CUOTA** | NUMBER | Número de cuota |
|   | **FECHA_VENCIMIENTO** | DATE | Fecha de vencimiento de la cuota |
|   | **MONTO_CUOTA** | NUMBER | Monto programado de la cuota |
|   | **FECHA_PAGO** | DATE | Fecha en que se realizó el pago |
|   | **MONTO_PAGADO** | NUMBER | Monto efectivamente pagado |

**Relaciones:**  
🔗 `FK_CRON_CONTRATO → CONTRATO.CONTRATO_ID`

---

### Tabla: PROYECTO
| Tipo | Campo | Tipo de dato | Descripción |
|------|--------|---------------|--------------|
| P | **PROYECTO_ID** | NUMBER | Identificador único del proyecto |
| F | **CLIENTE_ID** | NUMBER | Cliente que encarga el proyecto |
| F | **CONTRATO_ID** | NUMBER | Contrato asociado al proyecto |
|   | **NOMBRE** | VARCHAR2(100 BYTE) | Nombre del proyecto |
|   | **FECHA_INICIO** | DATE | Fecha de inicio |
|   | **FECHA_FIN_PLAN** | DATE | Fecha planificada de término |
|   | **ESTADO** | VARCHAR2(20 BYTE) | Estado del proyecto (Planificado, En curso, Finalizado) |

**Relaciones:**  
🔗 `FK_PROYECTO_CLIENTE → CLIENTE.CLIENTE_ID`  
🔗 `FK_PROYECTO_CONTRATO → CONTRATO.CONTRATO_ID`

---

### Tabla: PROYECTO_ARQUITECTO
| Tipo | Campo | Tipo de dato | Descripción |
|------|--------|---------------|--------------|
| PF | **PROYECTO_ID** | NUMBER | Proyecto asignado |
| PF | **ARQ_ID** | NUMBER | Arquitecto participante |
|   | **ROL** | VARCHAR2(20 BYTE) | Rol del arquitecto en el proyecto |
|   | **FECHA_ASIGNACION** | DATE | Fecha en que se asignó al proyecto |

**Relaciones:**  
🔗 `FK_PROY_ARQ_PROY → PROYECTO.PROYECTO_ID`  
🔗 `FK_PROY_ARQ_ARQ → ARQUITECTO.ARQ_ID`

---

### Tabla: PLANO
| Tipo | Campo | Tipo de dato | Descripción |
|------|--------|---------------|--------------|
| P | **PLANO_ID** | NUMBER | Identificador del plano |
| F | **PROYECTO_ID** | NUMBER | Proyecto al que pertenece |
| P | **VERSION_INFO** | NUMBER | Número de versión |
|   | **NOMBRE** | VARCHAR2(100 BYTE) | Nombre del plano |
|   | **ESTADO** | VARCHAR2(20 BYTE) | Estado del plano (Borrador, Aprobado, etc.) |
|   | **FECHA_VERSION** | DATE | Fecha de la versión |
| F | **AUTOR_ARQ_ID** | NUMBER | Arquitecto autor |
|   | **COMPARTIDO** | VARCHAR2(1 BYTE) | Indica si el plano está compartido ('S' / 'N') |

**Relaciones:**  
🔗 `FK_PLANO_PROY → PROYECTO.PROYECTO_ID`  
🔗 `FK_PLANO_AUTOR → ARQUITECTO.ARQ_ID`

---

### Tabla: PERMISO
| Tipo | Campo | Tipo de dato | Descripción |
|------|--------|---------------|--------------|
| P | **PERMISO_ID** | NUMBER | Identificador del permiso |
| F | **PROYECTO_ID** | NUMBER | Proyecto vinculado |
|   | **TIPO** | VARCHAR2(50 BYTE) | Tipo de permiso (Obra, Municipal, etc.) |
|   | **NUMERO** | VARCHAR2(20 BYTE) | Número o código del permiso |
|   | **FECHA_SOLICITUD** | DATE | Fecha de solicitud del permiso |
|   | **FECHA_APROBACION** | DATE | Fecha de aprobación |
|   | **EMISOR** | VARCHAR2(50 BYTE) | Entidad emisora del permiso |

**Relaciones:**  
🔗 `FK_PERMISO_PROY → PROYECTO.PROYECTO_ID`

---

### Relaciones principales entre tablas

- **CLIENTE** 1──∞ **CONTRATO**
- **CLIENTE** 1──∞ **PROYECTO**
- **CONTRATO** 1──∞ **CRONOGRAMA_PAGO**
- **PROYECTO** 1──∞ **PLANO**
- **PROYECTO** 1──∞ **PERMISO**
- **PROYECTO** ∞──∞ **ARQUITECTO** (mediante **PROYECTO_ARQUITECTO**)

---

### Dimensiones del sistema

| Dimensión | Tablas incluidas | Descripción |
|------------|------------------|--------------|
| **Comercial** | CLIENTE, CONTRATO, CRONOGRAMA_PAGO | Administración de clientes, contratos y pagos |
| **Gestión de Talento** | ARQUITECTO, PROYECTO_ARQUITECTO | Control de arquitectos, roles y asignaciones |
| **Operación Técnica** | PROYECTO, PLANO, PERMISO | Ejecución técnica, documentación y permisos de proyectos |

## 6: CONCLUSIONES Y RECOMENDACIONES

### 6.1 Logros del Proyecto

* Se logró desarrollar dos packages con lógicas separadas de acuerdo la dimensión del negocio particular de cada uno.
* Se implementaron triggers de notificación y de válidación.

### 6.2 Impacto en el Negocio

* La implementación de packages con lógicas individuales permite separar responsabilidad y fácilita el otorgar permisos dentro de una base de datos operativa.

## ANEXOS 

### Anexo A: Código Completo

### Anexo B: Evidencias de Ejecución

### Anexo C: Diagrama


