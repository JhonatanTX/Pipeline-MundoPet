# 🐾 MundoPet — ETL Pipeline (SQL Server + SSIS)

## Documentación técnica del proyecto

> **Proyecto:** Pipeline de datos ETL para la tienda de artículos para mascotas **MundoPet**
> **Tecnologías:** Microsoft SQL Server (2025), SQL Server Integration Services (SSIS), DWH Modelo Estrella (Kimball)
> **Alcance:** Extraer datos de la base transaccional (OLTP), cargarlos en una capa de etapas (Stage) y poblar un Data Warehouse (DWH) con modelo estrella.

---

## 📑 Contenido

1. [Objetivo del proyecto](#1-objetivo-del-proyecto)
2. [Glosario](#2-glosario)
3. [Arquitectura general](#3-arquitectura-general)
4. [Capa por capa: cómo funciona cada archivo](#4-capa-por-capa)
   - [4.1 Capa OLTP](#41-capa-oltp)
   - [4.2 Capa STAGE](#42-capa-stage)
   - [4.3 Capa DWH](#43-capa-dwh)
   - [4.4 Paquetes SSIS](#44-paquetes-ssis)
   - [4.5 SSAS](#45-ssas)
5. [Diccionario de datos](#5-diccionario-de-datos)
6. [Guía de ejecución paso a paso](#6-guía-de-ejecución-paso-a-paso)
7. [Errores y mejorías encontradas](#7-errores-y-mejorías-encontradas)
8. [Script legado](#8-script-legado)

---

## 1. Objetivo del proyecto

El proyecto implementa un **pipeline ETL completo** para un negocio de venta de artículos para mascotas (MundoPet). Los datos generados por la aplicación transaccional (pedidos, clientes, productos, empleados, proveedores) se extraen, se limpian y se estructuran en un **Data Warehouse** para el análisis de ventas.

El pipeline consta de **tres capas**:

| Capa | Base de datos | Rol |
|------|---------------|-----|
| **OLTP** | `MundoPet` | Sistema transaccional: opera el negocio día a día (pedidos, stock, facturación). |
| **STAGE** | `MundoPet_Stage` | Zona de aterrizaje temporal: espejo de los datos extraídos, con control de carga (`upload_at`). |
| **DWH** | `MundoPet_DWH` | Almacén de datos en **modelo estrella**: dimensiones + tabla de hechos para análisis. |

Entre las capas hay **dos paquetes SSIS** que automatizan el movimiento de datos:

```
┌──────────────────┐   Paquete 1    ┌──────────────────────┐   Paquete 2    ┌──────────────────┐
│   MundoPet       │  Ingesta       │  MundoPet_Stage      │  ETL Stage→DWH │  MundoPet_DWH    │
│   (OLTP)         │ =============> │  (capa de etapas)    │ =============> │  (Data Warehouse)│
│  14 tablas +     │   8 vistas     │  8 tablas stg.*      │  SCD1/SCD2 +   │  1 hecho +       │
│  8 vistas        │  vw_extract_*  │  + log_auditoria     │  MERGE        │  5 dimensiones   │
│                  │                │  + tbl_error_usp     │                │                  │
└──────────────────┘                └──────────────────────┘                └──────────────────┘
```

---

## 2. Glosario

| Término | Definición |
|---------|------------|
| **ETL** | *Extract, Transform, Load*: extraer, transformar y cargar datos entre sistemas. |
| **OLTP** | Base de datos transaccional (operaciones del negocio: INSERT/UPDATE por cada venta). |
| **STAGE / Etapa** | Capa intermedia donde aterrizan los datos extraídos antes de llegar al DWH. |
| **DWH** | *Data Warehouse*: almacén de datos optimizado para consultas analíticas. |
| **Modelo estrella** | Estructura DWH: una tabla de hechos en el centro rodeada por tablas de dimensiones. |
| **Grano** | El nivel de detalle más fino de una fila en la tabla de hechos (aquí: *una línea de detalle de una orden de venta*). |
| **Clave subrogada (SK)** | Clave generada por el DWH (`IDENTITY`) que sustituye a la clave del sistema origen. Convención: `<Entidad>_SK`. |
| **Clave de negocio (BK)** | Clave original del sistema origen (ej. `id_cli_in`). Convención: `<Entidad>_BK`. |
| **SCD Tipo 1** | *Slowly Changing Dimension*: los cambios se **sobrescriben** (no se guarda historial). |
| **SCD Tipo 2** | Los cambios se conservan: se "cierra" la fila antigua (fecha fin) y se inserta una fila nueva. |
| **Rol-playing dimension** | Una misma dimensión (tiempo) usada para varias medidas: fecha de pedido, envío y pago. |
| **Atributo degenerado** | Clave descriptiva que se guarda directamente en el hecho porque no conviene modelarla como dimensión (ej. `Id_Estado_Orden`). |
| **SSIS** | SQL Server Integration Services: motor de integración de datos (paquetes con flujo de control y flujos de datos). |
| **OLE DB Command** | Tarea de flujo de datos que ejecuta un comando SQL **fila por fila** (ideal para UPDATEs por fila). |
| **Lookup** | Tarea de flujo de datos que "consulta" otra tabla para comparar/obtener información (comportamiento de un JOIN). |
| **Truncate** | Vaciar una tabla rápidamente (DDL, no reverso transaccional). |
| **SSAS** | SQL Server Analysis Services: motor de modelos analíticos (cubos / tablas de análisis). |

---

## 3. Arquitectura general

### 3.1 Estructura de carpetas del proyecto

```
PROYECTO_PRIV_MUNDOPET/
├── 1.OLTP_MundoPet/                        # Capa transaccional
│   ├── 01.creacion_db_tabla_insercion_mundoPet.sql   # BD, schemas, tablas, constraints, datos
│   └── 05.vw_extract_tablas_mundoPet.sql             # 8 vistas de extracción (fuentes SSIS)
├── 2.MundoPet_STG/                         # Capa de etapas
│   ├── 02.creacion_db_mundoPet_stage.sql               # Creación de la BD Stage
│   ├── 03.creacion_tablas_mundoPet_stage.sql           # Tablas stg.*, log_auditoria, tbl_error_usp
│   ├── 04.sp_truncates_mundoPet_stage.sql              # SPs sp_truncate_stg_*
│   └── 0X_Tienda de art. para mascotas - Script Datamart.sql  # ⚠️ Script legado (ver §8)
├── 3.MundoPet_DWH/                         # Capa analítica
│   ├── 06_creacion_db_mundoPet_DWH.sql                   # Creación de la BD DWH
│   ├── 07_creacion_tablas_mundoPet_DWH.sql               # Modelo estrella (fact + dims)
│   └── 08_poblacion_de_dimensiones_DWH.sql               # SPs de carga de dimensiones
├── 4.SSIS_mundoPet/                        # Proyecto SSIS (Visual Studio/SSDT)
│   └── ETL_MundoPet/
│       ├── ETL_Stage_mundoPet.dtproj / .sln             # Proyecto de SSIS
│       ├── MundoPet.conmgr / MundoPet_Stage.conmgr / MundoPet_DWH.conmgr  # Conexiones
│       ├── 1_Ingesta_OLTP_a_StageMundoPet.dtsx          # Paquete 1: OLTP → Stage
│       └── 2_ETL_Stage_a_DWH.dtsx                       # Paquete 2: Stage → DWH
└── 5.SSAS_mundoPet/                        # (VACÍO — ver §4.5)
```

### 3.2 Mapeo fuente → destino por tabla

| Fuente (OLTP) | Vista | Stage | DWH | Estrategia de carga |
|---------------|-------|-------|-----|---------------------|
| `Almacen.Categoria` | `vw_extract_almacen_categoria` | `stg.categoria` | (denormalizada en `Dim_Producto`) | **Completa**: truncate + insert |
| `Almacen.Producto` | `vw_extract_almacen_producto` | `stg.producto` | `Dim_Producto` | **Completa** al stage; **SCD 2** al DWH |
| `Compras.Proveedor` | `vw_extract_compras_proveedor` | `stg.proveedor` | `Dim_Proveedor` | **Completa** al stage; **incremental** al DWH |
| `dbo.Distrito` | `vw_extract_distrito` | `stg.distrito` | (denormalizada en `Dim_Cliente`) | **Completa**: truncate + insert |
| `Personal.Empleado` | `vw_extract_personal_empleado` | `stg.empleado` | `Dim_Empleado` | **Incremental** en ambos tramos |
| `Ventas.Cliente` | `vw_extract_ventas_cliente` | `stg.cliente` | `Dim_Cliente` | **Incremental** al stage; **MERGE (SCD 1)** al DWH |
| `Ventas.Orden` | `vw_extract_ventas_orden` | `stg.orden` | (tributa a `Fact_Ventas`) | **Incremental** al stage |
| `Ventas.Detalle_de_Orden` | `vw_extract_ventas_detalle_de_orden` | `stg.detalle_de_orden` | `Fact_Ventas` | **Incremental** al stage; **incremental** al DWH |

Las tablas OLTP **`Usuario`, `Factura`, `Estado_de_Orden`, `Rol`, `Privilegio` y `Privilegio_de_empleado` no participan en el pipeline** (no tienen vista de extracción). El estado de orden y el tipo de pago se conservan como **atributos degenerados** en `Fact_Ventas`, y el rol del empleado como atributo de `Dim_Empleado` (ver §4.3.3 "Supuestos del modelo").

### 3.3 Clave del diseño incremental

Las tablas OLTP que cambian con el tiempo (`Cliente`, `Producto`, `Orden`, `Detalle_de_Orden`, `Empleado`) llevan una columna **`update_at DATETIME DEFAULT GETDATE()`** y las tablas stage una columna **`upload_at`** (marcador de la última carga). En los paquetes SSIS se usa el patrón:

```
OLE DB Source (vista OLTP)
        │
        ▼
   Lookup (select * from stg.<tabla>)      ← compara con lo ya cargado
        │
        ▼
   Conditional Split
     ├─ Filas NO existentes en stage ─────────────► OLE DB Destination (INSERT)
     └─ Filas existentes con datos modificados ──► OLE DB Command (UPDATE, fila por fila)
```

---

## 4. Capa por capa

### 4.1 Capa OLTP — `1.OLTP_MundoPet`

#### `01.creacion_db_tabla_insercion_mundoPet.sql`

Crea de cero la base de datos `MundoPet` (incluye `DROP DATABASE` previo si existe) y contenido:

1. **6 schemas** con `AUTHORIZATION dbo`: `Ventas`, `Compras`, `Almacen`, `Facturacion`, `Sistemas`, `Personal`. La tabla `Distrito` queda en `dbo`.
2. **14 tablas** (detalles en el diccionario §5.1) con claves foráneas, que modelan el ciclo del negocio:

```
                ┌─────────────┐
                │    Rol      │
                └──────┬───────┘
                       │
 ┌──────────┐   ┌──────▼───────┐   ┌──────────────────────┐   ┌────────────────┐
 │ Usuario  │◄──┤   Empleado   │   │   Privilegio (Sist.) │◄──│ Privilegio_de_  │
 └────┬─────┘   └──────┬───────┘   └──────────────────────┘   └────────┬───────┘
      │                │                                                │
 ┌────▼─────┐          │  ┌────────────────┐                           │
 │ Cliente  │          │  │ Detalle_de_    │◄──────────────────────┐   │
 └────┬─────┘          │  │ Orden          │                      │   │
      │  ┌────────┐    │  └───────▲────────┘   ┌───────────────┐  │   │
      │  │Distrito│    │          │            │  Producto     │  │   │
      │  └────────┘    │          │            └───┬────────┬──┘  │   │
 ┌────▼─────┐          │   ┌──────┴───────┐        │        │     │   │
 │  Orden   │──────────┘   │  Factura     │     ┌───┴───┐ ┌──┴──────────┐
 └──────────┘               └──────────────┘     │Cate- │ │ Proveedor   │
                                                 │goría │ └─────────────┘
                                                 └───────┘
```

3. **Constraints** nombrados con convención:
   - PK: `pk_<schema>_<tabla>_<columna>` (ej. `pk_ventas_orden_id_ord_in`)
   - UK: `ak_ventas_usuario_ema_usu_vc`, `ak_almacen_producto_cod_pro_vc`
   - FK: `fk_<esquema>_<tabla>_<esquema_origen>_<tabla_origen>_<columna>`
   - Se crean en **3 niveles** para respetar dependencias (tablas independientes → dependientes de nivel 1 → tablas que dependen de Orden).
4. **Datos semilla** (para el desarrollo/demo):

| Tabla | Registros |
|-------|-----------|
| `Personal.Rol` | 6 (Ventas, Compras, Almacen, Facturación, Personal, Sistemas) |
| `Distrito` | 50 (distritos de Lima + provincias) |
| `Ventas.Usuario` | ~100 (contraseñas con hash `SHA2_256`) |
| `Ventas.Cliente` | ~165 |
| `Compras.Proveedor` | ~110 (proveedores de 40+ países) |
| `Almacen.Categoria` | 47 |
| `Almacen.Producto` | 200 (`PROD001`–`PROD200`) |
| `Ventas.Estado_de_Orden` | 5 (Pendiente, Nuevo, Facturado, Enviado, Cerrado) |
| `Personal.Empleado` | 96 |
| `Ventas.Orden` | ~126 |
| `Ventas.Detalle_de_Orden` | ~200 líneas |
| `Facturacion.Factura` | ~57 |
| `Sistemas.Privilegio` | 35 |
| `Personal.Privilegio_de_empleado` | Asignaciones a ~17 empleados clave |

#### `05.vw_extract_tablas_mundoPet.sql`

Crea **8 vistas de extracción** con `WITH ENCRYPTION` (el código fuente queda oculto en el catálogo — práctica de seguridad para que los consumidores de los datos no inspecten la lógica interna):

| Vista | Tabla origen |
|-------|--------------|
| `vw_extract_almacen_categoria` | `Almacen.Categoria` |
| `vw_extract_ventas_cliente` | `Ventas.Cliente` |
| `vw_extract_ventas_detalle_de_orden` | `Ventas.Detalle_de_Orden` |
| `vw_extract_ventas_orden` | `Ventas.Orden` |
| `vw_extract_almacen_producto` | `Almacen.Producto` |
| `vw_extract_compras_proveedor` | `Compras.Proveedor` |
| `vw_extract_distrito` | `dbo.Distrito` |
| `vw_extract_personal_empleado` | `Personal.Empleado` |

Cada vista expone **todas las columnas** de su tabla base. Son **las fuentes que leen los paquetes SSIS**.

---

### 4.2 Capa STAGE — `2.MundoPet_STG`

#### `02.creacion_db_mundoPet_stage.sql`

Crea `MundoPet_Stage` con ficheros explícitos:

| Fichero | Rutas y tamaños |
|---------|----------------|
| Datos | `C:\db\mundoPet_stage-dat.mdf` · 30 MB inicial, máx. 50 MB, crecimiento 10 MB |
| Log | `C:\db\mundoPet_stage-log.ldf` · 10 MB, crecimiento 10% |

> ⚠️ La carpeta `C:\db` debe existir previamente en el servidor. Ver §7 (mejoras 8).

#### `03.creacion_tablas_mundoPet_stage.sql`

Crea el **schema `stg`** con 8 tablas espejo de las vistas OLTP. Todas conservan la estructura original y agregan:

```sql
[upload_at] [datetime] DEFAULT GETDATE() NOT NULL   -- marcador de control de carga
```

Además crea dos tablas de apoyo en `dbo`:

- **`log_auditoria`**: control de ejecuciones del ETL (paquete, tabla destino, inicio, fin, estado, mensaje de error). *Nota: por un error de sintaxis actual no se crea; ver §7 error 1.*
- **`tbl_error_usp`**: log de errores de stored procedures. Se genera con `SELECT ... INTO` a partir de las funciones `ERROR_NUMBER()`, `ERROR_SEVERITY()`, etc., y se vacía con `TRUNCATE`. Es la tabla a la que escriben los CATCH de los SPs de §4.2.3 y el Script Task de errores del SSIS.

#### `04.sp_truncates_mundoPet_stage.sql`

7 stored procedures, una por tabla de catálogo stage:

```
sp_truncate_stg_categoria   sp_truncate_stg_distrito    sp_truncate_stg_proveedor
sp_truncate_stg_cliente     sp_truncate_stg_empleado
sp_truncate_stg_detalle_de_orden  sp_truncate_stg_orden
```

Cada SP sigue el mismo esqueleto:

```sql
BEGIN TRANSACTION
    BEGIN TRY
        TRUNCATE TABLE stg.<tabla>
        COMMIT TRANSACTION;
        RETURN 0
    END TRY
    BEGIN CATCH
        -- Captura ERROR_NUMBER/SEVERITY/STATE/PROCEDURE/MESSAGE/LINE
        ROLLBACK TRANSACTION;
        INSERT INTO [dbo].[tbl_error_usp] (...) VALUES (...)
        RETURN -1
    END CATCH
END
```

> ⚠️ El `TRUNCATE` es DDL y **no puede revertirse con ROLLBACK**; el bloque transaccional del CATCH sirve para el logueo, no para deshacer el truncate. Ver §7 (mejora 4).

---

### 4.3 Capa DWH — `3.MundoPet_DWH`

#### `06_creacion_db_mundoPet_DWH.sql`

Crea `MundoPet_DWH` (datos: `C:\db\mundoPet_DWH-dat.mdf` 40→60 MB; log en `C:\db`).

#### `07_creacion_tablas_mundoPet_DWH.sql`

Crea el **modelo estrella** en el esquema `dbo`. El encabezado del script documenta el diseño (grano, SCD y supuestos). Resumen:

**Tabla de hechos `Fact_Ventas`** — *grano: una fila por cada línea de detalle de una orden de venta* (equivalente 1:1 al grano de `stg.detalle_de_orden`):

| Grupo | Columnas |
|-------|----------|
| Identidad | `Venta_SK` (BIGINT IDENTITY, PK) |
| Dimensiones degeneradas | `Orden_BK`, `Detalle_BK`, `Id_Estado_Orden`, `Tipo_Pago` |
| Claves subrogadas | `Cliente_SK` (NULL), `Producto_SK`, `Proveedor_SK`, `Empleado_SK`, `Tiempo_SK` (fecha de pedido) |
| Medidas | `Cantidad` (aditiva), `PrecioUnitario` (semiaditiva), `Descuento` (aditiva), `MontoVenta` DECIMAL(12,2) = `Cantidad × PrecioUnitario − Descuento` (aditiva) |
| Control | `FechaCarga` |

Con 5 FKs a las dimensiones e índices en cada clave subrogada y en `(Orden_BK, Detalle_BK)`.

**Dimensiones:**

| Dimensión | Estrategia | Origen | Detalle |
|-----------|-----------|--------|---------|
| `Dim_Tiempo` | Rol-playing, SK = `YYYYMMDD` | Calendar generado | `Fecha, Dia, Mes, NombreMes, Trimestre, Año, Semana, DiaSemana, NombreDia` |
| `Dim_Producto` | **SCD Tipo 2** | `stg.producto` + `stg.categoria` (denormalizada) | Atributos: código, nombre, categoría (nombre+descripción), precio lista, costo estimado; columnas `FechaInicio`/`FechaFin` para historial |
| `Dim_Proveedor` | **SCD Tipo 1** | `stg.proveedor` | Nombres, apellidos, empresa, dirección, país, teléfono |
| `Dim_Cliente` | **SCD Tipo 1** | `stg.cliente` + `stg.distrito` (denormalizado) | Atributos del cliente + `Distrito_BK`/`NombreDistrito` |
| `Dim_Empleado` | **SCD Tipo 1** | `stg.empleado` | Atributos del empleado + `Id_Rol` (degenerado) |

**Supuestos del modelo** (documentados en el propio script, por ausencia de tablas catálogo en el stage):

1. `id_est_ord_in` no tiene catálogo → **atributo degenerado** en el hecho.
2. `id_rol_in` no tiene catálogo → **atributo degenerado** en `Dim_Empleado`.
3. `tip_pag_ord_vc` ya es un valor descriptivo → atributo degenerado en el hecho.
4. `Dim_Proveedor` se enlaza directo al hecho para habilitar análisis "ventas por proveedor" sin pasar por producto.
5. `stk_min/act_pro_in` quedan fuera (descriptivos no aditivos); si se requiere historial de inventario, se propone un `Fact_Inventario` snapshot.
6. Esquema destino: `dbo`.

#### `08_poblacion_de_dimensiones_DWH.sql`

Contiene los procedimientos de carga de las dimensiones (se ejecutan dentro del paquete SSIS 2):

| Procedimiento | Lógica |
|--------------|--------|
| `sp_cc_dim_tiempo` | Genera el calendario año completo entre `MIN/MAX(fec_ped_ord_da)` de `stg.orden`; si `Dim_Tiempo` ya tiene filas continúa desde `MAX(Fecha)+1` (carga incremental). Bucle día a día con control de duplicados. |
| `sp_ci_dim_producto` | **SCD 2 en 2 pasos**: (1) `UPDATE` cierra (`FechaFin = hoy`) las filas vigentes que cambiaron; (2) `INSERT` la fila nueva/cambiada con `FechaInicio = hoy` y `FechaFin = 9999-12-31`. |
| `sp_ci_dim_cliente` | **MERGE SCD 1**: actualiza si cambió algún atributo (comparación con `ISNULL(..., -1)` por el `Usuario_BK` nullable) e inserta si es nuevo. |
| Carga `Dim_Empleado` | `TRUNCATE` + `INSERT` (refresco completo, válido en la carga inicial). |
| Carga `Dim_Proveedor` | `TRUNCATE` + `INSERT` (refresco completo, válido en la carga inicial). |

> ⚠️ Los `TRUNCATE` de `Dim_Empleado`/`Dim_Proveedor` fallarían si `Fact_Ventas` ya contiene filas (FK activas). Estos bloques corresponden a la **carga inicial**; en corridas posteriores el paquete SSIS 2 los actualiza incrementalemente. Ver §7 (mejora 5) y §6.

---

### 4.4 Paquetes SSIS — `4.SSIS_mundoPet\ETL_MundoPet`

**Proyecto:** `ETL_Stage_mundoPet` (SQL Server 2025, deployment model *Project*).
**Connection managers OLE DB** (seguridad integrada Windows, `Data Source=.`):

| Connection manager | BD destino |
|--------------------|-----------|
| `MundoPet.conmgr` | `MundoPet` (fuente) |
| `MundoPet_Stage.conmgr` | `MundoPet_Stage` |
| `MundoPet_DWH.conmgr` | `MundoPet_DWH` |

#### 4.4.1 Paquete 1 — `1_Ingesta_OLTP_a_StageMundoPet.dtsx`

Nombre interno: **Ingesta_OLTP_a_StageMundoPet**. 8 contenedores de secuencia encadenados:

```
┌─[Contenedor] Categoria───────────┐   ┌─[Contenedor] Producto───────────┐
│ Truncar Categoria (ExecuteSQL)   │──►│ Truncar Producto (ExecuteSQL)   │
│ Ingesta_categoria (DataFlow)     │   │ Ingesta_Producto (DataFlow)     │
└──────────────────────────────────┘   └───────────────┬─────────────────┘
                                                       ▼
┌─[Contenedor] Proveedor───────────┐   ┌─[Contenedor] Distrito──────────┐
│ Truncar Proveedor (ExecuteSQL)   │◄──│ Truncar Distrito (ExecuteSQL)  │
│ Ingesta_Proveedor (DataFlow)     │   │ Ingesta_Distrito (DataFlow)    │
└───────────────┬──────────────────┘   └────────────────────────────────┘
                ▼
[ Carga Incremental Empleado ] ──► [ Carga incremental Cliente ]
        ──► [ Carga incremental de Detalle de orden ]
        ──► [ Carga incremental de orden ]
```

**Orden de ejecución total:** `Categoria → Producto → Proveedor → Distrito → Empleado → Cliente → Detalle_Orden → Orden`.

1. **Carga completa (catálogos pequeños):** en cada contenedor, un *Execute SQL Task* ejecuta `EXEC sp_truncate_stg_<tabla>` y luego un *Data Flow Task* copia la vista completa:

   ```
   OLE DB Source (vw_extract_...)  ──►  OLE DB Destination (stg.<tabla>)
   ```

2. **Carga incremental (tablas cambiantes):** un solo *Data Flow Task* por tabla con el patrón Lookup + Split:

   | Componente | Función |
   |------------|---------|
   | `OLE DB Source` ("Origen de datos OLTP" / "Origen MundoPet_vw_*") | Lee la vista de extracción de `MundoPet`. |
   | `Lookup` ("Compara registros de OLTP con MundoPetStage") | `SELECT * FROM stg.<tabla>` para saber si la fila ya existe. |
   | `Conditional Split` ("Los registros repetidos se compara y actualiza") | Separa filas **nuevas** de filas **modificadas** (comparando columnas contra el Lookup). |
   | `OLE DB Command` ("Actualiza los registros modificados") | `UPDATE stg.<tabla> SET ... , upload_at = GETDATE() WHERE <clave> = ?` por cada fila modificada. |
   | `OLE DB Destination` ("Carga de registros a MundoPet_Stage(...)") | `INSERT` de las filas nuevas. |

3. **Manejo de errores (package-level):** el paquete tiene un **event handler `OnError`** con un *Script Task* en C# (`ETL_log error`) que:
   - Lee `System::ErrorDescription`, `System::ErrorCode`, `System::SourceName` y `System::PackageName`;
   - `INSERT` el error en `MundoPet_Stage.dbo.tbl_error_usp`;
   - Si el logueo falla, escribe como respaldo en `C:\SSIS_Errors\error_log.txt`.

#### 4.4.2 Paquete 2 — `2_ETL_Stage_a_DWH.dtsx`

Nombre interno: **Package1**. 6 contenedores secuenciales que pueblan el DWH:

```
[ Carga completa Dim_Tiempo ]
        ▼
[ Carga incremental con SCD2 Dim_Producto ]
        ▼
[ Carga Incremental con SSIS Dim_Empleado ]
        ▼
[ Carga Incremental con MERGE o SSIS Dim_Cliente ]
        ▼
[ Carga Incremental con SSIS Dim_Proveedor ]
        ▼
[ Carga Incremental Fact_Ventas ]
```

| Paso | Componente(s) | Qué hace |
|------|---------------|----------|
| 1. `Dim_Tiempo` | Execute SQL `DELETE FROM Dim_Tiempo` → Execute SQL `EXEC sp_cc_dim_tiempo` | Refresco del calendario (el SP llena hasta el fin del año máximo de los pedidos; con la tabla vacía reconstruye el rango completo). |
| 2. `Dim_Producto` | Execute SQL `EXEC sp_ci_dim_producto` | SCD 2 (cerrar + insertar) contra `stg.producto` + `stg.categoria`. |
| 3. `Dim_Empleado` | Data Flow `Ingesta a Dim_Empleado` | `Origen Stg Empleado` → `Lookup Dim_Empleado` → `Conditional Split` → `OLE DB Command` (UPDATE empleados modificados) / `OLE DB Destination` (INSERT nuevos). |
| 4. `Dim_Cliente` | Execute SQL `EXEC sp_ci_dim_cliente` | MERGE SCD 1. |
| 5. `Dim_Proveedor` | Data Flow `Ingesta Dim_Proveedor` | Mismo patrón lookup/split/update/insert que empleados. |
| 6. `Fact_Ventas` | Data Flow `Ingesta Fact_Ventas` | Ver detalle siguiente. |

**Data Flow `Ingesta Fact_Ventas`** (el más complejo):

```
┌────────────────────────────┐        ┌────────────────────┐
│ Origen stg_detalle_orden   │        │  Origen stg_orden   │
│ (query con JOIN a producto │───────►│  (rowset de tabla)  │
│  y cálculo de "monto")     │        └─────────┬──────────┘
└──────────────┬─────────────┘                  │
               ▼                                ▼
        [ Comparacion Fact_Ventas (Lookup) ]  [ Merge Join ]
               │
               ▼
        [ Conditional Split ]
          ├─ Filas existentes ─────────────► [ OLE DB Command ]
          │   UPDATE Fact_Ventas SET Id_Estado_Orden, Tipo_Pago,
          │   Cantidad, PrecioUnitario, Descuento, MontoVenta,
          │   FechaCarga = SYSDATETIME()
          │   WHERE Orden_BK = ? AND Detalle_BK = ?
          │
          └─ Filas nuevas ──► Lookups a Dim_Cliente / Dim_Empleado /
                              Dim_Producto / Dim_Proveedor / Dim_Tiempo
                              ──► [ OLE DB Destination (INSERT) ]
```

- La query del origen calcula la medida al vuelo:
  ```sql
  SELECT do.id_ord_in, do.id_det_in, do.id_pro_in, do.pre_ord_dc,
         do.can_ord_in, do.des_ord_dc, p.id_prv_in,
         ROUND((do.can_ord_in * do.pre_ord_dc) * (1 - do.des_ord_dc), 4) AS monto
  FROM stg.detalle_de_orden do
  JOIN stg.producto p ON do.id_pro_in = p.id_pro_in
  ```
- Los 5 *Lookups* de dimensiones resuelven las claves subrogadas (`*_SK`) a partir de las claves de negocio; el *Merge Join* combina el detalle de orden con la orden (estado, tipo de pago, fechas, cliente, empleado).

> ⚠️ Este paquete **no tiene event handler de errores**; los fallos no se loguean en `tbl_error_usp` de forma automática. Ver §7 (mejora 9).

---

### 4.5 SSAS — `5.SSAS_mundoPet`

La carpeta existe pero **está vacía**: aún no se ha creado ningún modelo SSAS (cubo o tabla de análisis). La capa analítica hasta el momento es el propio DWH en SQL Server, del cual ya se puede consultar con tableros (Power BI, Reporting Services, MDX/DAX sobre el DWH).

**Próximos pasos sugeridos:**
1. Crear un tablero SSAS (table model) sobre `MundoPet_DWH` o un cubo con `Fact_Ventas` y sus dimensiones.
2. Publicarlo en un servidor de Analysis Services y consumir desde Power BI.

---

## 5. Diccionario de datos

### 5.1 `MundoPet` (OLTP)

| Tabla | Columnas | PK / UK / FK |
|-------|----------|--------------|
| `Ventas.Usuario` | `id_usu_in` INT ID, `ema_usu_vc` VARCHAR(150), `con_usu_vc` VARBINARY(64), `fec_reg_usu_da` DATE | PK `id_usu_in`; UK email; UK hash de contraseña |
| `Ventas.Cliente` | `id_cli_in` INT ID, `id_usu_in` INT NULL, `nom_cli_vc`, `ape_cli_vc`, `dir_cli_vc` VARCHAR(100), `tel_cli_ch` CHAR(25), `id_dis_in` INT, `update_at` DATETIME | PK `id_cli_in`; FK → `Usuario(id_usu_in)`, FK → `Distrito(id_dis_in)` |
| `Almacen.Categoria` | `id_cat_in` INT ID, `nom_cat_vc` VARCHAR(100), `des_cat_vc` VARCHAR(200) | PK `id_cat_in` |
| `Almacen.Producto` | `id_pro_in` INT ID, `nom_pro_vc` VARCHAR(100), `cod_pro_vc` VARCHAR(25), `pre_lis_pro_dc` DECIMAL(8,2), `cst_est_pro_dc` DECIMAL(8,2), `stk_min_pro_in` INT, `stk_act_pro_in` INT, `id_prv_in` INT, `id_cat_in` INT, `update_at` DATETIME | PK `id_pro_in`; UK `cod_pro_vc`; FK → `Proveedor`, FK → `Categoria` |
| `Compras.Proveedor` | `id_prv_in` INT ID, `nom_prv_vc`, `ape_prv_vc`, `nom_emp_prv_vc` VARCHAR(100), `dir_prv_vc`, `pai_emp_prv_vc` VARCHAR(50), `tel_prv_vc` VARCHAR(25) | PK `id_prv_in` |
| `Ventas.Orden` | `id_ord_in` INT ID, `id_cli_in` INT NULL, `fec_ped_ord_da` DATE NULL, `fec_env_ord_da` DATE NULL, `tip_pag_ord_vc` VARCHAR(50) NULL, `fec_pag_ord_da` DATE NULL, `id_epl_in` INT, `id_est_ord_in` INT, `update_at` DATETIME | PK `id_ord_in`; FK → `Cliente`, `Empleado`, `Estado_de_Orden` |
| `Ventas.Detalle_de_Orden` | `id_ord_in` INT, `id_det_in` INT, `id_pro_in` INT, `pre_ord_dc` DECIMAL(8,2), `can_ord_in` INT, `des_ord_dc` DECIMAL(8,2), `update_at` DATETIME | PK `(id_ord_in, id_det_in)`; FK → `Orden`, `Producto` |
| `Facturacion.Factura` | `id_fac_in` INT ID, `id_ord_in` INT, `fec_fac_da` DATE NULL, `igv_fac_dc` DECIMAL(8,2) NULL, `env_fac_dc` DECIMAL(8,2) NULL, `update_at` DATETIME | PK `id_fac_in`; FK → `Orden` |
| `Ventas.Estado_de_Orden` | `id_est_ord_in` INT, `nom_est_ord_vc` VARCHAR(30) | PK `id_est_ord_in` |
| `Personal.Empleado` | `id_epl_in` INT ID, `nom_epl_vc`, `ape_epl_vc`, `dni_epl_ch` VARCHAR(8), `cor_ele_epl_vc` VARCHAR(150), `crg_epl_vc` VARCHAR(100), `tel_epl_vc`, `id_rol_in` INT, `update_at` DATETIME | PK `id_epl_in`; FK → `Rol` |
| `Personal.Privilegio_de_empleado` | `id_pri_in` INT, `id_epl_in` INT | PK compuesta `(id_pri_in, id_epl_in)`; FK → `Privilegio`, `Empleado` |
| `Sistemas.Privilegio` | `id_pri_in` INT ID, `nom_pri_vc` VARCHAR(60) | PK `id_pri_in` |
| `Personal.Rol` | `id_rol_in` INT ID, `cod_rol_vc` VARCHAR(40), `nom_rol_vc` VARCHAR(60) | PK `id_rol_in` |
| `dbo.Distrito` | `id_dis_in` INT ID, `nom_dis_in` VARCHAR(100) | PK `id_dis_in` |

### 5.2 `MundoPet_Stage`

| Tabla | Columnas | Notas |
|-------|----------|-------|
| `stg.categoria` | `id_cat_in` (sin PK), `nom_cat_vc`, `des_cat_vc`, `upload_at` | Sin `update_at` origen → carga completa cada vez |
| `stg.producto` | `id_pro_in`, `nom_pro_vc`, `cod_pro_vc`, `pre_lis_pro_dc`, `cst_est_pro_dc`, `stk_min_pro_in`, `stk_act_pro_in`, `id_prv_in`, `id_cat_in`, `update_at`, `upload_at` | |
| `stg.proveedor` | `id_prv_in`, `nom_prv_vc`, `ape_prv_vc`, `nom_emp_prv_vc`, `dir_prv_vc`, `pai_emp_prv_vc`, `tel_prv_vc`, `upload_at` | |
| `stg.distrito` | `id_dis_in`, `nom_dis_in`, `upload_at` | |
| `stg.empleado` | `id_epl_in`, `nom_epl_vc`, `ape_epl_vc`, `dni_epl_ch`, `cor_ele_epl_vc`, `crg_epl_vc`, `tel_epl_vc`, `id_rol_in`, `update_at`, `upload_at` | |
| `stg.cliente` | `id_cli_in`, `id_usu_in` NULL, `nom_cli_vc`, `ape_cli_vc`, `dir_cli_vc`, `tel_cli_ch` CHAR(25), `id_dis_in`, `update_at`, `upload_at` | |
| `stg.orden` | `id_ord_in`, `id_cli_in` NULL, `fec_ped_ord_da` DATE, `fec_env_ord_da` DATE, `tip_pag_ord_vc`, `fec_pag_ord_da` DATE, `id_epl_in`, `id_est_ord_in`, `update_at`, `upload_at` | |
| `stg.detalle_de_orden` | `id_ord_in`, `id_det_in`, `id_pro_in`, `pre_ord_dc`, `can_ord_in`, `des_ord_dc`, `update_at`, `upload_at` | |
| `dbo.log_auditoria` | `id_aud_in` INT ID PK, `nom_paq_vc` VARCHAR(100), `tab_des_vc` VARCHAR(100), `fec_ini_dt` DATETIME, `fec_fin_dt` DATETIME, `est_tra_vc` VARCHAR(20) DEFAULT 'en proceso', `men_err_vc` VARCHAR(200) | ⚠️ Falla por coma final (error 1 §7) |
| `dbo.tbl_error_usp` | `ErrorNumber`, `ErrorSeverity`, `ErrorState`, `ErrorProcedure`, `ErrorMessage`, `ErrorLine`, `ErrorDate` | Sin PK; la escriben los CATCH y el SSIS |

### 5.3 `MundoPet_DWH`

| Tabla | Columnas | PK / FK |
|-------|----------|---------|
| `Dim_Tiempo` | `Tiempo_SK` INT (YYYYMMDD), `Fecha`, `Dia`, `Mes`, `NombreMes`, `Trimestre`, `Año`, `Semana`, `DiaSemana`, `NombreDia` | PK `Tiempo_SK` |
| `Dim_Producto` | `Producto_SK` INT ID, `Producto_BK`, `CodigoProducto`, `NombreProducto`, `Categoria_BK`, `NombreCategoria`, `DescripcionCategoria`, `PrecioLista`, `CostoEstimado`, `FechaInicio`, `FechaFin`, `FechaCarga` | PK `Producto_SK`; índice en `Producto_BK` |
| `Dim_Proveedor` | `Proveedor_SK` INT ID, `Proveedor_BK`, `Nombres`, `Apellidos`, `NombreEmpresa`, `Direccion`, `Pais`, `Telefono`, `FechaCarga` | PK; UK `Proveedor_BK` |
| `Dim_Cliente` | `Cliente_SK` INT ID, `Cliente_BK`, `Usuario_BK` NULL, `Nombres`, `Apellidos`, `Direccion`, `Telefono`, `Distrito_BK`, `NombreDistrito`, `FechaCarga` | PK; UK `Cliente_BK` |
| `Dim_Empleado` | `Empleado_SK` INT ID, `Empleado_BK`, `Nombres`, `Apellidos`, `DNI`, `CorreoElectronico`, `Cargo`, `Telefono`, `Id_Rol`, `FechaCarga` | PK; UK `Empleado_BK` |
| `Fact_Ventas` | `Venta_SK` BIGINT ID; `Orden_BK`, `Detalle_BK`, `Id_Estado_Orden`, `Tipo_Pago` (degenerados); `Cliente_SK` NULL, `Producto_SK`, `Proveedor_SK`, `Empleado_SK`, `Tiempo_SK`; `Cantidad`, `PrecioUnitario`, `Descuento`, `MontoVenta` DECIMAL(12,2); `FechaCarga` | PK `Venta_SK`; 5 FK a dimensiones; índices en cada FK y en `(Orden_BK, Detalle_BK)` |

---

## 6. Guía de ejecución paso a paso

### 6.1 Requisitos

- **SQL Server 2025** (o compatible) + SSMS/SQL Server Data Tools.
- Carpeta **`C:\db`** creada en el servidor con permisos para el servicio de SQL Server (los scripts 02 y 06 escriben los ficheros `.mdf`/`.ldf` allí).
- **Visual Studio + SSDT** (o SQL Server Data Tools) para abrir y ejecutar el proyecto `4.SSIS_mundoPet`.
- Cuenta Windows con permisos `sysadmin` (para `DROP/CREATE DATABASE`) y `db_owner` en las 3 bases.

### 6.2 Orden de ejecución (carga inicial completa)

| Paso | Archivo / Objeto | Qué logra |
|------|------------------|-----------|
| 1 | `1.OLTP_MundoPet\01...sql` | Crea `MundoPet` con todo su contenido |
| 2 | `1.OLTP_MundoPet\05...sql` | Crea las 8 vistas de extracción |
| 3 | `2.MundoPet_STG\02...sql` | Crea `MundoPet_Stage` |
| 4 | `2.MundoPet_STG\03...sql` | Crea tablas `stg.*`, `log_auditoria` y `tbl_error_usp` |
| 5 | `2.MundoPet_STG\04...sql` | Crea los 7 SPs `sp_truncate_stg_*` |
| 6 | `3.MundoPet_DWH\06...sql` | Crea `MundoPet_DWH` |
| 7 | `3.MundoPet_DWH\07...sql` | Crea el modelo estrella |
| 8 | `3.MundoPet_DWH\08...sql` | Crea los SPs de carga + carga inicial de `Dim_Empleado`/`Dim_Proveedor` |
| 9 | **SSIS Paquete 1** (`1_Ingesta_OLTP_a_StageMundoPet`) | Llena el Stage |
| 10 | **SSIS Paquete 2** (`2_ETL_Stage_a_DWH`) | Llena el DWH |

> ⚠️ El paso 8 incluye `TRUNCATE Dim_Empleado` y `TRUNCATE Dim_Proveedor`, que solo son válidos **antes** de que `Fact_Ventas` tenga filas (paso 10). En corridas posteriores **no se vuelve a ejecutar el 08**: los SPs que contiene ya fueron creados y los paquetes SSIS 1 y 2 se encargan de todo incrementalmente.

### 6.3 Cómo ejecutar los paquetes SSIS

**Desde Visual Studio / SSDT (desarrollo):**
1. Abrir `4.SSIS_mundoPet\ETL_MundoPet\ETL_Stage_mundoPet.sln`.
2. Clic derecho en `1_Ingesta_OLTP_a_StageMundoPet.dtsx` → *Execute Package (F5)*.
3. Revisar la pestaña **Results** y el *Progress* de cada tarea (filas leídas/escribidas).
4. Repetir con `2_ETL_Stage_a_DWH.dtsx`.

**Desde SSISDB (SQL Server — producción):**
1. En SSMS → *Integration Services Catalogs* → crear carpeta de proyecto.
2. Desplegar `bin\Development\ETL_Stage_mundoPet.ispac` (o el `.ispac` de la build correspondiente).
3. Cargar los parámetros de conexión (`CM.MundoPet.*`, `CM.LocalHost.MundoPet_Stage.*`, `CM.MundoPet_DWH.*`) en *References* del proyecto.
4. Programar con **SQL Server Agent**: Job → *SSIS Package* → `1_Ingesta...` y luego `2_ETL...` (o dos jobs con dependencia).

### 6.4 Verificación de cargas (queries de control)

**Stage después del paquete 1:**

```sql
-- Comparar contadores OLTP vs Stage (deben coincidir)
SELECT 'cliente' AS tabla,
       (SELECT COUNT(*) FROM MundoPet.Ventas.Cliente)            AS oltp,
       (SELECT COUNT(*) FROM MundoPet_Stage.stg.cliente)         AS stage
UNION ALL
SELECT 'orden',
       (SELECT COUNT(*) FROM MundoPet.Ventas.Orden),
       (SELECT COUNT(*) FROM MundoPet_Stage.stg.orden)
UNION ALL
SELECT 'detalle_de_orden',
       (SELECT COUNT(*) FROM MundoPet.Ventas.Detalle_de_Orden),
       (SELECT COUNT(*) FROM MundoPet_Stage.stg.detalle_de_orden)
UNION ALL
SELECT 'empleado',
       (SELECT COUNT(*) FROM MundoPet.Personal.Empleado),
       (SELECT COUNT(*) FROM MundoPet_Stage.stg.empleado)
UNION ALL
SELECT 'producto',
       (SELECT COUNT(*) FROM MundoPet.Almacen.Producto),
       (SELECT COUNT(*) FROM MundoPet_Stage.stg.producto)
UNION ALL
SELECT 'proveedor',
       (SELECT COUNT(*) FROM MundoPet.Compras.Proveedor),
       (SELECT COUNT(*) FROM MundoPet_Stage.stg.proveedor)
UNION ALL
SELECT 'categoria',
       (SELECT COUNT(*) FROM MundoPet.Almacen.Categoria),
       (SELECT COUNT(*) FROM MundoPet_Stage.stg.categoria)
UNION ALL
SELECT 'distrito',
       (SELECT COUNT(*) FROM MundoPet.dbo.Distrito),
       (SELECT COUNT(*) FROM MundoPet_Stage.stg.distrito);

-- Últimas cargas por tabla
SELECT 'stg.cliente' AS tabla, MAX(upload_at) AS ultima_carga FROM MundoPet_Stage.stg.cliente
UNION ALL SELECT 'stg.orden', MAX(upload_at) FROM MundoPet_Stage.stg.orden;

-- Errores registrados (debe estar vacío en una carga limpia)
SELECT * FROM MundoPet_Stage.dbo.tbl_error_usp;
```

**DWH después del paquete 2:**

```sql
SELECT (SELECT COUNT(*) FROM MundoPet_DWH.dbo.Fact_Ventas)      AS fact_ventas,
       (SELECT COUNT(*) FROM MundoPet_DWH.dbo.Dim_Producto)    AS dim_producto_tot,
       (SELECT COUNT(*) FROM MundoPet_DWH.dbo.Dim_Producto WHERE FechaFin = '9999-12-31') AS dim_producto_vigentes,
       (SELECT COUNT(*) FROM MundoPet_DWH.dbo.Dim_Cliente)     AS dim_cliente,
       (SELECT COUNT(*) FROM MundoPet_DWH.dbo.Dim_Empleado)    AS dim_empleado,
       (SELECT COUNT(*) FROM MundoPet_DWH.dbo.Dim_Proveedor)   AS dim_proveedor,
       (SELECT COUNT(*) FROM MundoPet_DWH.dbo.Dim_Tiempo)      AS dim_tiempo;

-- La suma de MontoVenta del DWH debe coincidir con el cálculo del stage:
SELECT SUM(MontoVenta) AS total_dwh FROM MundoPet_DWH.dbo.Fact_Ventas;
SELECT SUM(ROUND((do.can_ord_in * do.pre_ord_dc) * (1 - do.des_ord_dc), 4)) AS total_stage
FROM MundoPet_Stage.stg.detalle_de_orden do
JOIN MundoPet_Stage.stg.producto p ON do.id_pro_in = p.id_pro_in;
```

**Consulta analítica de ejemplo (ventas por mes y categoría):**

```sql
SELECT t.Año, t.Mes, t.NombreMes, dp.NombreCategoria,
       SUM(f.Cantidad)   AS unidades,
       SUM(f.MontoVenta) AS total_ventas
FROM MundoPet_DWH.dbo.Fact_Ventas f
JOIN MundoPet_DWH.dbo.Dim_Tiempo   t  ON f.Tiempo_SK = t.Tiempo_SK
JOIN MundoPet_DWH.dbo.Dim_Producto dp ON f.Producto_SK = dp.Producto_SK
GROUP BY t.Año, t.Mes, t.NombreMes, dp.NombreCategoria
ORDER BY t.Año, t.Mes, total_ventas DESC;
```

---

## 7. Errores y mejorías encontradas

Inventario de hallazgos del análisis de código (con severidad, ubicación, causa y corrección sugerida). **Ningún archivo del proyecto fue modificado**; son propuestas.

### 🔴 Errores (impiden la ejecución o corruptan datos)

**Error 1 — Coma final en `CREATE TABLE log_auditoria`**
- Archivo: `2.MundoPet_STG\03.creacion_tablas_mundoPet_stage.sql` (bloque de `log_auditoria`, ~línea 205).
- Causa: `men_err_vc VARCHAR(200) NULL,` termina con coma antes del `)` → **error de sintaxis** y el script `03` falla en ese punto.
- Corrección:
  ```sql
  CREATE TABLE log_auditoria
  (
      id_aud_in    INT IDENTITY(1,1) PRIMARY KEY NOT NULL,
      nom_paq_vc   VARCHAR(100) NOT NULL,
      tab_des_vc   VARCHAR(100) NOT NULL,
      fec_ini_dt   DATETIME DEFAULT GETDATE(),
      fec_fin_dt   DATETIME NOT NULL,
      est_tra_vc   VARCHAR(20) DEFAULT 'en proceso',
      men_err_vc   VARCHAR(200) NULL      -- ← sin coma final
  );
  ```

**Error 2 — `DEFAULT 'GETDATE()'` (cadena literal) en `Ventas.Usuario`**
- Archivo: `1.OLTP_MundoPet\01.creacion_db_tabla_insercion_mundoPet.sql` (línea 104).
- Causa: `fec_reg_usu_da DATE NOT NULL DEFAULT 'GETDATE()'` entre comillas guarda el **texto literal** `'GETDATE()'` en vez de la fecha; al insertar omitiendo la columna falla la conversión varchar→date.
- Corrección:
  ```sql
  fec_reg_usu_da DATE NOT NULL DEFAULT GETDATE()
  ```

**Error 3 — Script `0X_Tienda de art. para mascotas - Script Datamart.sql` no ejecutable**
- Ver detalle en [§8](#8-script-legado).

### 🟡 Advertencias (funcionan, pero con riesgo o inconsistency)

**Advertencia 4 — `ROLLBACK` tras `TRUNCATE` es inefectivo en los SPs de stage**
- Archivo: `2.MundoPet_STG\04.sp_truncates_mundoPet_stage.sql` (los 7 SPs).
- Causa: `TRUNCATE TABLE` es DDL: se loguea de forma mínima y **no puede revertirse**. El `BEGIN TRANSACTION/ROLLBACK` del CATCH no deshace el truncate.
- Corrección sugerida: usar `DELETE FROM stg.<tabla>` si se requiere reversión, o documentar que el CATCH solo loguea el error.

**Advertencia 5 — `TRUNCATE Dim_Empleado` / `Dim_Proveedor` en el script 08 solo es válido en la carga inicial**
- Archivo: `3.MundoPet_DWH\08_poblacion_de_dimensiones_DWH.sql`.
- Causa: `TRUNCATE` falla sobre una tabla referenciada por FK activas; si `Fact_Ventas` ya tiene filas, el script rompe.
- Corrección sugerida: eliminar los bloques TRUNCATE+INSERT del 08 y dejar únicamente la creación de los SPs (que es lo que usa el paquete SSIS 2); los TRUNCATE pasan a ser parte de un script de "reconstrucción inicial" documentado.

**Advertencia 6 — Verificación de schema `Personal` con carácter extra**
- Archivo: `01.creacion_db_tabla_insercion_mundoPet.sql` (línea 79).
- Causa: `WHERE name = '´Personal'` contiene una comilla invertida (`´`) no deseada; el `IF EXISTS` nunca coincide, por lo que al **re-ejecutar** el script el `DROP SCHEMA Personal` no corre y el `CREATE SCHEMA Personal` falla ("ya existe").
- Corrección:
  ```sql
  WHERE name = 'Personal'
  ```

**Advertencia 7 — Nombre lógico del log en la BD del DWH**
- Archivo: `3.MundoPet_DWH\06_creacion_db_mundoPet_DWH.sql` (línea 23).
- Causa: `NAME = 'C:\db\mundoPet_DWH-log'` usa la ruta completa como *nombre lógico* del fichero de log (inconsistente con el Stage, que usa `mundoPet_stage-log`).
- Corrección:
  ```sql
  NAME = 'mundoPet_DWH-log'
  ```

**Advertencia 8 — Rutas de ficheros hardcodeadas (`C:\db`)**
- Archivos: `02.creacion_db_mundoPet_stage.sql` y `06_creacion_db_mundoPet_DWH.sql`.
- Causa: si la carpeta `C:\db` no existe en el servidor, `CREATE DATABASE` falla.
- Corrección sugerida: crear la carpeta como paso de despliegue (o usar `DATA FILE(...)` con rutas por defecto del instancia y personalizar por entorno).

**Advertencia 9 — El paquete SSIS 2 no tiene manejo de errores**
- Archivo: `4.SSIS_mundoPet\...\2_ETL_Stage_a_DWH.dtsx`.
- Causa: a diferencia del paquete 1, no existe event handler `OnError`/`OnTaskFailed`; un fallo no queda registrado en `tbl_error_usp`.
- Corrección sugerida: replicar el event handler `OnError` + Script Task log del paquete 1, o usar el *Error Output* de los dataflows hacia una tabla de errores.

**Nota menor 10 — Inconsistencia de nombre en `DROP CONSTRAINT` de `Detalle_de_Orden`**
- Archivo: `01.creacion_db_tabla_insercion_mundoPet.sql` (~línea 749).
- Causa: el `IF EXISTS` busca `pk_ventas_detalle_de_orden_id_ord_in` pero el `DROP CONSTRAINT` usa `pk_ventas_detalle_de_orden_id_ord_in_id_det_in`. El script sigue funcionando, pero si existiera la PK con el nombre "largo", no se detectaría en la verificación.
- Corrección: igualar ambos nombres.

### 💡 Mejorías (buenas prácticas)

**Mejora 11 — Las tablas `stg.*` no tienen clave primaria**
- Beneficio: PK en las claves de negocio (`id_cli_in`, `(id_ord_in,id_det_in)`, etc.) aceleraría Lookups/incrementales y protegería contra duplicados.
- Sugerencia: `ALTER TABLE stg.cliente ADD CONSTRAINT pk_stg_cliente PRIMARY KEY (id_cli_in);` (similar por tabla).

**Mejora 12 — `log_auditoria` se crea pero nunca se usa**
- Causa: todo el logueo real va a `tbl_error_usp`.
- Sugerencia: (a) registrar en `log_auditoria` cada carga (paquete, tabla, inicio/fin, estado) desde el evento `OnTaskCompleted` de los contenedores, o (b) eliminar la tabla para no confundir.

**Mejora 13 — `stg.categoria` no tiene `update_at`**
- Causa: la carga es siempre "truncate + completa".
- Sugerencia: aceptable por el tamaño pequeño del catálogo; si crece, agregar `update_at` en OLTP y migrar a carga incremental.

**Mejora 14 — `07` menciona SCD/rol-playing pero las columnas `Tiempo_Envio_SK`/`Tiempo_Pago_SK` están comentadas**
- En `Fact_Ventas` solo se materializa la fecha de pedido (`Tiempo_SK`). Si el análisis lo requiere, descomentar las columnas y sus FKs (ya quedaron documentadas como supuesto) y alimentarlas en el dataflow del paquete 2.

---

## 8. Script legado

### `2.MundoPet_STG\0X_Tienda de art. para mascotas - Script Datamart.sql` ⚠️

**Estado: NO UTILIZADO / LEGADO — no ejecutar.**

Este script pertenece a una **versión anterior** del proyecto y no es compatible con la estructura actual:

| Incompatibilidad | Detalle |
|------------------|---------|
| Base de datos destino | Crea `MundoPet_DataMart` (no existe en esta arquitectura; el destino actual es `MundoPet_DWH`). |
| Tablas origen | Referencia `MundoPet_Stage.dbo.Stage_Cliente`, `Stage_Orden`, `Stage_Producto`, `Stage_Distrito`, `Stage_Categoria`, `Stage_Proveedor`, `Stage_Empleado`, `Stage_Detalle_de_Orden` — tablas que **no existen** (el stage actual usa el schema `stg` con nombres en minúscula: `stg.cliente`, `stg.orden`, …). |
| Nombres de columnas | Usa nombres en español (`cliente_id`, `nombre`, `apellido`, `dni`, `producto_id`, `precio_lista`, `categoria_id`, `proveedor_id`, `nombre_empresa`, `orden_id`, `fecha_orden`, `precio`, `cantidad`, `descuento`, `empleado_id`, `distrito_id`) que no coinciden con los reales (`id_cli_in`, `nom_cli_vc`, `ape_cli_vc`, …). |
| Codificación | Presenta caracteres corruptos en UTF-8 (`NombreCompaÃ±iaProveedor`, `año`), lo que provoca advertencias o errores al interpretarse. |

El concepto del script (un "datamart" con dimensiones `Dim_Clientes`, `Dim_Empleados`, `Dim_Productos`, `Dim_Fechas` y hecho `Fact_Sales`) **fue reemplazado** por el DWH actual (`07/08`), que modela el mismo caso de uso con el modelo estrella documentado en §4.3.

**Recomendación:** marcarlo como histórico (renombrar a `00_LEGACY_...`) o eliminarlo de la carpeta de trabajo para evitar su ejecución accidental.

---

## Anexo — Resumen de decisiones de diseño

| Decisión | Justificación |
|----------|---------------|
| Vistas con `ENCRYPTION` en OLTP | Ocultan la definición de las fuentes de extracción a los usuarios no autorizados del OLTP. |
| Truncate + carga completa para catálogos pequeños (categoría, producto, proveedor, distrito) | Evita el costo de lógica incremental en tablas de bajo volumen; `producto` luego usa SCD 2 en DWH para conservar el historial de precios. |
| Lookup + Conditional Split + OLE DB Command en stage | Patrón clásico de carga incremental por fila: identifica nuevas y modificadas sin dependencias de timestamps no confiables en destino. |
| `MontoVenta` calculado en el origen del hecho | Garantiza que la medida mede el valor **a la fecha de la venta** (precios históricos consistentes con el SCD 2 de producto). |
| Handler `OnError` con Script Task C# en paquete 1 | Loguea el paquete, la tarea (`System::SourceName`) y el mensaje; respaldo en archivo si la tabla de log no está disponible. |

---

*Documentación generada a partir del análisis estático de todos los archivos del proyecto (scripts SQL, paquetes `.dtsx`, connection managers `.conmgr` y proyecto `.dtproj`).*
