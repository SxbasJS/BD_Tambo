# 🏪 Base de datos para el almacenamiento de productos en un Tambo

Base de datos relacional en **SQL Server** para gestionar el inventario, los proveedores, los clientes, los empleados y las ventas de una tienda de conveniencia tipo Tambo.

Proyecto del curso **Base de Datos** · Universidad Tecnológica del Perú (UTP) · Ciclo IV · Lima, noviembre de 2023.

## 🎯 Objetivos

- Almacenar el inventario de productos, las ventas y los datos de clientes.
- Hacer un seguimiento preciso del stock de cada producto.
- Registrar proveedores, pedidos y facturas.
- Aprovechar SQL Server para consultar, automatizar y proteger los datos.

## 🛠️ Tecnologías

| Herramienta | Uso |
|---|---|
| SQL Server 2022 | Motor de base de datos |
| SQL Server Management Studio (SSMS) | Ejecución del script y administración |
| T-SQL | Tablas, consultas, procedimientos, funciones, vistas e índices |

## 🗂️ Modelo de datos

Diseñado en 5 etapas: modelo conceptual → entidad-relación → relacional → lógico → físico.

```mermaid
erDiagram
    CATEGORIAS ||--o{ PRODUCTO : "clasifica"
    STOCK_INVENTARIO ||--o{ INVENTARIO : "define stock"
    PRODUCTO ||--o{ INVENTARIO : "se almacena en"
    CLIENTE ||--o{ FACTURA : "compra"
    EMPLEADO ||--o{ FACTURA : "atiende"
    INVENTARIO ||--o{ Existen_InventarioProducto : ""
    PRODUCTO ||--o{ Existen_InventarioProducto : ""
    PROVEEDOR ||--o{ Tiene_ProveedorProductos : "abastece"
    PRODUCTO ||--o{ Tiene_ProveedorProductos : ""
    CLIENTE ||--o{ Tiene_FacturaClientes : ""
    FACTURA ||--o{ Tiene_FacturaClientes : ""
    EMPLEADO ||--o{ Tiene_FacturaEmpleados : ""
    FACTURA ||--o{ Tiene_FacturaEmpleados : ""

    CATEGORIAS {
        string CATEGORY_ID PK
        string NOMBRE_CAT
    }
    STOCK_INVENTARIO {
        string Stock_InvID PK
        int STOCK_INV
    }
    PRODUCTO {
        string PRODUCT_ID PK
        string CATEGORY_ID FK
        string NOMBRE_PRO
        money PRECIO_PRO
        int STOCK_PRO
    }
    INVENTARIO {
        string INVENTORY_ID PK
        string PRODUCT_ID FK
        int STOCK_INV
        string Stock_InvID FK
    }
    PROVEEDOR {
        string SUPPLIER_ID PK
        string NOMBRE_EMPRESA
        string CONTACTO
        string TELEFONO
    }
    CLIENTE {
        string CUSTOMER_ID PK
        string NOMBRE_CLI
        string APELLIDO_CLI
        string CONTACTO_CLI
        string TELEFONO_CLI
    }
    EMPLEADO {
        string EMPLOYEE_ID PK
        string NOMBRE_EMP
        string APELLIDO_EMP
        string TITULO_EMP
        date FechaNacim_EMP
        date FechaContra_EMP
    }
    FACTURA {
        string ORDER_ID PK
        string CUSTOMER_ID FK
        string EMPLOYEE_ID FK
        date FECHA_ORDEN
        date FECHA_REQUERIDA
    }
```

### Tablas

| Tabla | Tipo | Qué guarda |
|---|---|---|
| `CATEGORIAS` | Entidad | Categorías de productos (bebidas, snacks, limpieza) |
| `PRODUCTO` | Entidad | Nombre, precio y stock de cada producto |
| `STOCK_INVENTARIO` | Entidad | Cantidad de stock por identificador (resultado de la normalización) |
| `INVENTARIO` | Entidad | Producto almacenado y su stock |
| `PROVEEDOR` | Entidad | Empresas que abastecen los productos |
| `CLIENTE` | Entidad | Datos de contacto de los clientes |
| `EMPLEADO` | Entidad | Personal de la tienda |
| `FACTURA` | Entidad | Ventas: cliente, empleado y fechas |
| `Existen_InventarioProducto` | Relación | Inventario ↔ producto |
| `Tiene_ProveedorProductos` | Relación | Proveedor ↔ producto |
| `Tiene_FacturaClientes` | Relación | Cliente ↔ factura |
| `Tiene_FacturaEmpleados` | Relación | Empleado ↔ factura |

## 📐 Normalización

| Forma normal | Qué se hizo |
|---|---|
| **1FN** | Atributos atómicos y claves primarias definidas |
| **2FN** | El stock se separó en `STOCK_INVENTARIO`, porque dependía solo de parte de la clave |
| **3FN** | No se encontraron dependencias transitivas |
| **Desnormalización** | Se duplicó el stock en `PRODUCTO` para consultar más rápido, y cada cliente y proveedor guarda un solo teléfono y contacto |

## 📚 Diccionario de datos

<details>
<summary><b>Ver las tablas con todos sus campos</b></summary>

**PRODUCTO**

| Campo | Tipo | Restricción |
|---|---|---|
| PRODUCT_ID | varchar(50) | PK |
| CATEGORY_ID | varchar(50) | FK → CATEGORIAS |
| NOMBRE_PRO | varchar(100) | NOT NULL |
| PRECIO_PRO | money | NOT NULL |
| STOCK_PRO | int | NOT NULL |

**INVENTARIO**

| Campo | Tipo | Restricción |
|---|---|---|
| INVENTORY_ID | varchar(50) | PK |
| PRODUCT_ID | varchar(50) | FK → PRODUCTO |
| STOCK_INV | int | NOT NULL |
| Stock_InvID | varchar(50) | FK → STOCK_INVENTARIO |

**PROVEEDOR**

| Campo | Tipo | Restricción |
|---|---|---|
| SUPPLIER_ID | varchar(50) | PK |
| NOMBRE_EMPRESA | varchar(100) | NOT NULL |
| CONTACTO | varchar(100) | NOT NULL |
| TELEFONO | varchar(50) | NOT NULL |

**CLIENTE**

| Campo | Tipo | Restricción |
|---|---|---|
| CUSTOMER_ID | varchar(50) | PK |
| NOMBRE_CLI | varchar(100) | NOT NULL |
| APELLIDO_CLI | varchar(100) | NOT NULL |
| CONTACTO_CLI | varchar(100) | NOT NULL |
| TELEFONO_CLI | varchar(50) | NOT NULL |

**EMPLEADO**

| Campo | Tipo | Restricción |
|---|---|---|
| EMPLOYEE_ID | varchar(50) | PK |
| NOMBRE_EMP | varchar(100) | NOT NULL |
| APELLIDO_EMP | varchar(100) | NOT NULL |
| TITULO_EMP | varchar(50) | NOT NULL |
| FechaNacim_EMP | date | NOT NULL |
| FechaContra_EMP | date | NOT NULL |

**FACTURA**

| Campo | Tipo | Restricción |
|---|---|---|
| ORDER_ID | varchar(50) | PK |
| CUSTOMER_ID | varchar(50) | FK → CLIENTE |
| EMPLOYEE_ID | varchar(50) | FK → EMPLEADO |
| FECHA_ORDEN | date | NOT NULL |
| FECHA_REQUERIDA | date | NOT NULL |

**CATEGORIAS** y **STOCK_INVENTARIO**

| Tabla | Campos |
|---|---|
| CATEGORIAS | CATEGORY_ID (PK), NOMBRE_CAT |
| STOCK_INVENTARIO | Stock_InvID (PK), STOCK_INV |

**Tablas de relación** (clave primaria compuesta, ambas columnas son FK)

| Tabla | Columnas |
|---|---|
| Existen_InventarioProducto | INVENTORY_ID, PRODUCT_ID |
| Tiene_ProveedorProductos | SUPPLIER_ID, PRODUCT_ID |
| Tiene_FacturaClientes | CUSTOMER_ID, ORDER_ID |
| Tiene_FacturaEmpleados | EMPLOYEE_ID, ORDER_ID |

</details>

## ⚙️ Qué incluye el script

El archivo [`BD_TAMBO.sql`](BD_TAMBO.sql) crea todo en orden:

| Sección | Contenido |
|---|---|
| Base de datos | Crea `BD_TAMBO` si no existe |
| Tablas | 12 tablas con claves primarias y foráneas |
| Datos | 76 registros de ejemplo |
| Consultas | Simples, con grupos, subconsultas y de varias tablas |
| Procedimientos | 7 procedimientos almacenados |
| Funciones | 4 funciones (2 escalares y 2 de tabla) |
| Vistas | 5 vistas |
| Índices | 5 índices |
| Backup | Comandos de respaldo y restauración (comentados) |
| Usuario | Login `usuario1` con permiso de lectura |

### Procedimientos almacenados

| Procedimiento | Qué hace | Ejemplo |
|---|---|---|
| `SP_ListarProductosPorCategoria` | Lista los productos de una categoría | `EXEC SP_ListarProductosPorCategoria '0101'` |
| `SP_ActualizarStockProducto` | Actualiza el stock de un producto | `EXEC SP_ActualizarStockProducto '1101', 25` |
| `SP_ListarVentasCliente` | Muestra las ventas de un cliente | `EXEC SP_ListarVentasCliente 'C001'` |
| `SP_RegistrarCompra` | Registra una factura nueva | `EXEC SP_RegistrarCompra 'FAC08','C001','E003','2023-12-15','2023-12-20'` |
| `SP_ListarFacturasPorFecha` | Facturas dentro de un rango de fechas | `EXEC SP_ListarFacturasPorFecha '2023-01-01','2023-12-31'` |
| `SP_ListarInventarioBajoStock` | Productos con stock menor al mínimo | `EXEC SP_ListarInventarioBajoStock 30` |
| `SP_ListarClientesFrecuentes` | Los clientes que más compran | `EXEC SP_ListarClientesFrecuentes 3` |

### Funciones

| Función | Devuelve | Ejemplo |
|---|---|---|
| `FNC_StockPromedioProducto` | Stock promedio de un producto | `SELECT dbo.FNC_StockPromedioProducto('1101')` |
| `FNC_UltimaVentaCliente` | Fecha de la última venta de un cliente | `SELECT dbo.FNC_UltimaVentaCliente('C002')` |
| `FNC_ListarProveedoresProducto` | Proveedores de un producto | `SELECT * FROM dbo.FNC_ListarProveedoresProducto('1101')` |
| `FNC_ListarEmpleadosConMenosVentas` | Empleados con menos ventas | `SELECT * FROM dbo.FNC_ListarEmpleadosConMenosVentas(3)` |

### Vistas e índices

| Vistas | Índices |
|---|---|
| `producto_stock` | `IDX_INDICEPRODUCTO` (producto) |
| `producto_precio` | `IDX_INDICECLIENTE` (cliente) |
| `Tipo_empleado` | `IDX_INDICEEMPLEADO` (empleado) |
| `Involucrados_operacion` | `IDX_INDICEPROVEEDOR` (proveedor) |
| `FECHAS_EMPLEADO` | `IDX_INDICEFACTURA` (factura) |

## ▶️ Cómo ejecutarlo

- Instala **SQL Server** y **SQL Server Management Studio (SSMS)**.
- Abre `BD_TAMBO.sql` en SSMS.
- Conéctate a tu servidor y presiona **F5** (Ejecutar).
- Al terminar, en el Explorador de objetos actualiza **Databases** y abre `BD_TAMBO`.

El script se puede ejecutar varias veces: vuelve a crear las tablas y los datos desde cero.

## 💾 Backup

Dentro del script están los comandos `BACKUP DATABASE` y `RESTORE DATABASE`. Para usarlos, quita los comentarios y cambia la ruta `C:\Backup\` por una carpeta que exista en tu equipo.

## 🔐 Usuario

- El script crea el login `usuario1` con autenticación de SQL Server y permiso de lectura sobre `BD_TAMBO`.
- La contraseña del script es solo de prueba: **cámbiala** antes de usarlo fuera de un entorno de práctica.

## 📁 Estructura del repositorio

```
├── BD_TAMBO.sql     # script completo de la base de datos
├── README.md
└── docs/            # documentación del proyecto (PDF)
```

## 👤 Autor

**Sebastian Matias Palacios Valencia**
Ingeniería de Software / Sistemas e Informática · Universidad Tecnológica del Perú
