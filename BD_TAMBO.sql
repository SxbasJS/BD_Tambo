/* ============================================================================
   BASE DE DATOS PARA EL ALMACENAMIENTO DE PRODUCTOS EN UN TAMBO
   Motor     : Microsoft SQL Server (probado en el diseño para SQL Server 2022)
   Base      : BD_TAMBO
   Contenido : tablas, datos de ejemplo, consultas, procedimientos almacenados,
               funciones, vistas, indices, backup y usuario
   Uso       : SQL Server Management Studio (SSMS) 
   ============================================================================ */


/* ---------------------------------------------------------------------------
   1. CREACION DE LA BASE DE DATOS
   ---------------------------------------------------------------------------- */
USE master;
GO

IF DB_ID(N'BD_TAMBO') IS NULL
    CREATE DATABASE BD_TAMBO;
GO

USE BD_TAMBO;
GO


/* ----------------------------------------------------------------------------
   2. LIMPIEZA (permite volver a ejecutar el script sin errores)
   ---------------------------------------------------------------------------- */
DROP VIEW IF EXISTS producto_stock;
DROP VIEW IF EXISTS producto_precio;
DROP VIEW IF EXISTS Tipo_empleado;
DROP VIEW IF EXISTS Involucrados_operacion;
DROP VIEW IF EXISTS FECHAS_EMPLEADO;
GO

DROP PROCEDURE IF EXISTS SP_ListarProductosPorCategoria;
DROP PROCEDURE IF EXISTS SP_ActualizarStockProducto;
DROP PROCEDURE IF EXISTS SP_ListarVentasCliente;
DROP PROCEDURE IF EXISTS SP_RegistrarCompra;
DROP PROCEDURE IF EXISTS SP_ListarFacturasPorFecha;
DROP PROCEDURE IF EXISTS SP_ListarInventarioBajoStock;
DROP PROCEDURE IF EXISTS SP_ListarClientesFrecuentes;
GO

DROP FUNCTION IF EXISTS dbo.FNC_StockPromedioProducto;
DROP FUNCTION IF EXISTS dbo.FNC_UltimaVentaCliente;
DROP FUNCTION IF EXISTS dbo.FNC_ListarProveedoresProducto;
DROP FUNCTION IF EXISTS dbo.FNC_ListarEmpleadosConMenosVentas;
GO

DROP TABLE IF EXISTS Tiene_FacturaEmpleados;
DROP TABLE IF EXISTS Tiene_FacturaClientes;
DROP TABLE IF EXISTS Tiene_ProveedorProductos;
DROP TABLE IF EXISTS Existen_InventarioProducto;
DROP TABLE IF EXISTS FACTURA;
DROP TABLE IF EXISTS EMPLEADO;
DROP TABLE IF EXISTS CLIENTE;
DROP TABLE IF EXISTS PROVEEDOR;
DROP TABLE IF EXISTS INVENTARIO;
DROP TABLE IF EXISTS PRODUCTO;
DROP TABLE IF EXISTS STOCK_INVENTARIO;
DROP TABLE IF EXISTS CATEGORIAS;
GO


/* ----------------------------------------------------------------------------
   3. CREACION DE TABLAS
   ---------------------------------------------------------------------------- */
CREATE TABLE CATEGORIAS (
    CATEGORY_ID   VARCHAR(50)  NOT NULL PRIMARY KEY,
    NOMBRE_CAT    VARCHAR(100) NOT NULL
);
GO

CREATE TABLE STOCK_INVENTARIO (
    Stock_InvID   VARCHAR(50)  NOT NULL PRIMARY KEY,
    STOCK_INV     INT          NOT NULL
);
GO

CREATE TABLE PRODUCTO (
    PRODUCT_ID    VARCHAR(50)  NOT NULL PRIMARY KEY,
    CATEGORY_ID   VARCHAR(50)  NOT NULL REFERENCES CATEGORIAS,
    NOMBRE_PRO    VARCHAR(100) NOT NULL,
    PRECIO_PRO    MONEY        NOT NULL,
    STOCK_PRO     INT          NOT NULL
);
GO

CREATE TABLE INVENTARIO (
    INVENTORY_ID  VARCHAR(50)  NOT NULL PRIMARY KEY,
    PRODUCT_ID    VARCHAR(50)  NOT NULL REFERENCES PRODUCTO,
    STOCK_INV     INT          NOT NULL,
    Stock_InvID   VARCHAR(50)  NOT NULL REFERENCES STOCK_INVENTARIO
);
GO

CREATE TABLE PROVEEDOR (
    SUPPLIER_ID     VARCHAR(50)  NOT NULL PRIMARY KEY,
    NOMBRE_EMPRESA  VARCHAR(100) NOT NULL,
    CONTACTO        VARCHAR(100) NOT NULL,
    TELEFONO        VARCHAR(50)  NOT NULL
);
GO

CREATE TABLE CLIENTE (
    CUSTOMER_ID   VARCHAR(50)  NOT NULL PRIMARY KEY,
    NOMBRE_CLI    VARCHAR(100) NOT NULL,
    APELLIDO_CLI  VARCHAR(100) NOT NULL,
    CONTACTO_CLI  VARCHAR(100) NOT NULL,
    TELEFONO_CLI  VARCHAR(50)  NOT NULL
);
GO

CREATE TABLE EMPLEADO (
    EMPLOYEE_ID      VARCHAR(50)  NOT NULL PRIMARY KEY,
    NOMBRE_EMP       VARCHAR(100) NOT NULL,
    APELLIDO_EMP     VARCHAR(100) NOT NULL,
    TITULO_EMP       VARCHAR(50)  NOT NULL,
    FechaNacim_EMP   DATE         NOT NULL,
    FechaContra_EMP  DATE         NOT NULL
);
GO

CREATE TABLE FACTURA (
    ORDER_ID        VARCHAR(50) NOT NULL PRIMARY KEY,
    CUSTOMER_ID     VARCHAR(50) NOT NULL REFERENCES CLIENTE,
    EMPLOYEE_ID     VARCHAR(50) NOT NULL REFERENCES EMPLEADO,
    FECHA_ORDEN     DATE        NOT NULL,
    FECHA_REQUERIDA DATE        NOT NULL
);
GO

CREATE TABLE Existen_InventarioProducto (
    INVENTORY_ID  VARCHAR(50) NOT NULL REFERENCES INVENTARIO,
    PRODUCT_ID    VARCHAR(50) NOT NULL REFERENCES PRODUCTO,
    PRIMARY KEY (INVENTORY_ID, PRODUCT_ID)
);
GO

CREATE TABLE Tiene_ProveedorProductos (
    SUPPLIER_ID   VARCHAR(50) NOT NULL REFERENCES PROVEEDOR,
    PRODUCT_ID    VARCHAR(50) NOT NULL REFERENCES PRODUCTO,
    PRIMARY KEY (SUPPLIER_ID, PRODUCT_ID)
);
GO

CREATE TABLE Tiene_FacturaClientes (
    CUSTOMER_ID   VARCHAR(50) NOT NULL REFERENCES CLIENTE,
    ORDER_ID      VARCHAR(50) NOT NULL REFERENCES FACTURA,
    PRIMARY KEY (CUSTOMER_ID, ORDER_ID)
);
GO

CREATE TABLE Tiene_FacturaEmpleados (
    EMPLOYEE_ID   VARCHAR(50) NOT NULL REFERENCES EMPLEADO,
    ORDER_ID      VARCHAR(50) NOT NULL REFERENCES FACTURA,
    PRIMARY KEY (EMPLOYEE_ID, ORDER_ID)
);
GO


/* ----------------------------------------------------------------------------
   4. REGISTRO DE DATOS
   (Ordenadas de las claves foraneas: primero las tablas "padre")
   ---------------------------------------------------------------------------- */

-- CATEGORIAS
INSERT INTO CATEGORIAS VALUES ('0101', 'BEBIDAS');
INSERT INTO CATEGORIAS VALUES ('0102', 'SNACKS');
INSERT INTO CATEGORIAS VALUES ('0103', 'LIMPIEZA');
INSERT INTO CATEGORIAS VALUES ('0104', 'SNACKS');
INSERT INTO CATEGORIAS VALUES ('0105', 'SNACKS');
INSERT INTO CATEGORIAS VALUES ('0106', 'BEBIDAS');
INSERT INTO CATEGORIAS VALUES ('0107', 'LIMPIEZA');

-- PRODUCTO
INSERT INTO PRODUCTO VALUES ('1101', '0101', 'GASEOSA INKA KOLA',   5.00, 30);
INSERT INTO PRODUCTO VALUES ('1102', '0102', 'INKA CHIPS JALAPEÑO', 6.00, 45);
INSERT INTO PRODUCTO VALUES ('1103', '0103', 'PAPEL PARACAS',       3.50, 35);
INSERT INTO PRODUCTO VALUES ('1125', '0104', 'DORITOS',             2.00, 43);
INSERT INTO PRODUCTO VALUES ('1109', '0105', 'GALLETAS OREO',       1.20, 37);
INSERT INTO PRODUCTO VALUES ('1134', '0106', 'CERVEZA CUSQUEÑA',    7.00, 68);
INSERT INTO PRODUCTO VALUES ('1115', '0107', 'JABÓN LÍQUIDO',       6.50, 18);

-- STOCK_INVENTARIO
INSERT INTO STOCK_INVENTARIO VALUES ('0321', 30);
INSERT INTO STOCK_INVENTARIO VALUES ('0322', 45);
INSERT INTO STOCK_INVENTARIO VALUES ('0323', 35);
INSERT INTO STOCK_INVENTARIO VALUES ('0324', 43);
INSERT INTO STOCK_INVENTARIO VALUES ('0325', 37);
INSERT INTO STOCK_INVENTARIO VALUES ('0326', 68);
INSERT INTO STOCK_INVENTARIO VALUES ('0327', 18);

-- INVENTARIO  (INVENTORY_ID, PRODUCT_ID, STOCK_INV, Stock_InvID)
INSERT INTO INVENTARIO VALUES ('11', '1101', 30, '0321');
INSERT INTO INVENTARIO VALUES ('22', '1102', 45, '0322');
INSERT INTO INVENTARIO VALUES ('33', '1103', 35, '0323');
INSERT INTO INVENTARIO VALUES ('44', '1125', 43, '0324');
INSERT INTO INVENTARIO VALUES ('55', '1109', 37, '0325');
INSERT INTO INVENTARIO VALUES ('66', '1134', 68, '0326');
INSERT INTO INVENTARIO VALUES ('77', '1115', 18, '0327');

-- PROVEEDOR
INSERT INTO PROVEEDOR VALUES ('111', 'BACKUS', 'LUIS.A@GMAIL.COM',  '958234145');
INSERT INTO PROVEEDOR VALUES ('112', 'ACOSTA', 'CARLOS.P@GMAIL.COM', '967583523');
INSERT INTO PROVEEDOR VALUES ('113', 'PUREX',  'PEDRO.Q@GMAIL.COM',  '933556708');

-- CLIENTE
INSERT INTO CLIENTE VALUES ('C001', 'Juan',   'Pérez',     'juan@gmail.com',   '912345678');
INSERT INTO CLIENTE VALUES ('C002', 'María',  'Gómez',     'maria@gmail.com',  '987654321');
INSERT INTO CLIENTE VALUES ('C003', 'Oscar',  'Palomino',  'oscar@gmail.com',  '955512345');
INSERT INTO CLIENTE VALUES ('C004', 'Sofía',  'Gutiérrez', 'sofia@gmail.com',  '907856896');
INSERT INTO CLIENTE VALUES ('C005', 'Andrés', 'López',     'andres@gmail.com', '999362514');
INSERT INTO CLIENTE VALUES ('C006', 'Camila', 'Fernández', 'camila@gmail.com', '925846718');
INSERT INTO CLIENTE VALUES ('C007', 'Martín', 'Sánchez',   'martin@gmail.com', '946958741');

-- EMPLEADO
INSERT INTO EMPLEADO VALUES ('E001', 'Ana',       'García',  'Cajero',                   '1990-05-15', '2022-01-01');
INSERT INTO EMPLEADO VALUES ('E002', 'Juan',      'López',   'Vendedor',                 '1999-08-22', '2021-11-15');
INSERT INTO EMPLEADO VALUES ('E003', 'Sebastian', 'Paredes', 'Supervisor del Inventario', '2000-12-10', '2022-03-10');

-- FACTURA
INSERT INTO FACTURA VALUES ('FAC01', 'C001', 'E001', '2023-07-13', '2023-07-15');
INSERT INTO FACTURA VALUES ('FAC02', 'C002', 'E002', '2023-05-02', '2023-05-05');
INSERT INTO FACTURA VALUES ('FAC03', 'C003', 'E003', '2023-11-20', '2023-11-22');
INSERT INTO FACTURA VALUES ('FAC04', 'C004', 'E002', '2023-08-10', '2023-08-12');
INSERT INTO FACTURA VALUES ('FAC05', 'C005', 'E003', '2023-09-18', '2023-09-20');
INSERT INTO FACTURA VALUES ('FAC06', 'C006', 'E001', '2023-06-25', '2023-08-27');
INSERT INTO FACTURA VALUES ('FAC07', 'C007', 'E002', '2023-04-13', '2023-04-15');

-- Existen_InventarioProducto
INSERT INTO Existen_InventarioProducto VALUES ('11', '1101');
INSERT INTO Existen_InventarioProducto VALUES ('22', '1102');
INSERT INTO Existen_InventarioProducto VALUES ('33', '1103');
INSERT INTO Existen_InventarioProducto VALUES ('44', '1125');
INSERT INTO Existen_InventarioProducto VALUES ('55', '1109');
INSERT INTO Existen_InventarioProducto VALUES ('66', '1134');
INSERT INTO Existen_InventarioProducto VALUES ('77', '1115');

-- Tiene_ProveedorProductos
INSERT INTO Tiene_ProveedorProductos VALUES ('111', '1101');
INSERT INTO Tiene_ProveedorProductos VALUES ('112', '1102');
INSERT INTO Tiene_ProveedorProductos VALUES ('113', '1103');
INSERT INTO Tiene_ProveedorProductos VALUES ('112', '1125');
INSERT INTO Tiene_ProveedorProductos VALUES ('112', '1109');
INSERT INTO Tiene_ProveedorProductos VALUES ('111', '1134');
INSERT INTO Tiene_ProveedorProductos VALUES ('113', '1115');

-- Tiene_FacturaClientes
INSERT INTO Tiene_FacturaClientes VALUES ('C001', 'FAC01');
INSERT INTO Tiene_FacturaClientes VALUES ('C002', 'FAC02');
INSERT INTO Tiene_FacturaClientes VALUES ('C003', 'FAC03');
INSERT INTO Tiene_FacturaClientes VALUES ('C004', 'FAC04');
INSERT INTO Tiene_FacturaClientes VALUES ('C005', 'FAC05');
INSERT INTO Tiene_FacturaClientes VALUES ('C006', 'FAC06');
INSERT INTO Tiene_FacturaClientes VALUES ('C007', 'FAC07');

-- Tiene_FacturaEmpleados
INSERT INTO Tiene_FacturaEmpleados VALUES ('E001', 'FAC01');
INSERT INTO Tiene_FacturaEmpleados VALUES ('E002', 'FAC02');
INSERT INTO Tiene_FacturaEmpleados VALUES ('E003', 'FAC03');
INSERT INTO Tiene_FacturaEmpleados VALUES ('E001', 'FAC04');
INSERT INTO Tiene_FacturaEmpleados VALUES ('E002', 'FAC05');
INSERT INTO Tiene_FacturaEmpleados VALUES ('E003', 'FAC06');
INSERT INTO Tiene_FacturaEmpleados VALUES ('E001', 'FAC07');
GO

-- Verificacion de los datos cargados
SELECT * FROM CATEGORIAS;
SELECT * FROM PRODUCTO;
SELECT * FROM STOCK_INVENTARIO;
SELECT * FROM INVENTARIO;
SELECT * FROM PROVEEDOR;
SELECT * FROM CLIENTE;
SELECT * FROM EMPLEADO;
SELECT * FROM FACTURA;
SELECT * FROM Existen_InventarioProducto;
SELECT * FROM Tiene_ProveedorProductos;
SELECT * FROM Tiene_FacturaClientes;
SELECT * FROM Tiene_FacturaEmpleados;
GO


/* ----------------------------------------------------------------------------
   5. CONSULTAS
   ---------------------------------------------------------------------------- */

-- Consultas simples
-- Productos ordenados del mas caro al mas barato
SELECT NOMBRE_PRO, PRECIO_PRO
FROM PRODUCTO
ORDER BY PRECIO_PRO DESC;

-- Productos con poco stock (menos de 40 unidades)
SELECT NOMBRE_PRO, STOCK_PRO
FROM PRODUCTO
WHERE STOCK_PRO < 40;

-- Empleados nacidos despues de 1990
SELECT NOMBRE_EMP, FechaNacim_EMP
FROM EMPLEADO
WHERE YEAR(FechaNacim_EMP) > 1990;

-- Facturas emitidas despues del 1 de julio de 2023
SELECT ORDER_ID, FECHA_ORDEN
FROM FACTURA
WHERE FECHA_ORDEN > '2023-07-01';

-- Consultas en grupos
-- Cantidad de productos por categoria
SELECT CATEGORY_ID, COUNT(*) AS TOTAL_PRODUCTOS
FROM PRODUCTO
GROUP BY CATEGORY_ID;

-- Precio minimo y maximo de los productos de cada proveedor
SELECT TP.SUPPLIER_ID, MIN(PRECIO_PRO) AS MIN_PRECIO, MAX(PRECIO_PRO) AS MAX_PRECIO
FROM PRODUCTO P
JOIN Tiene_ProveedorProductos TP ON P.PRODUCT_ID = TP.PRODUCT_ID
GROUP BY TP.SUPPLIER_ID;

-- Subconsultas
-- Productos que provee el proveedor 112
SELECT NOMBRE_PRO
FROM PRODUCTO
WHERE PRODUCT_ID IN (SELECT PRODUCT_ID
                     FROM Tiene_ProveedorProductos
                     WHERE SUPPLIER_ID = '112');

-- Clientes que compraron entre septiembre y diciembre de 2023
SELECT NOMBRE_CLI
FROM CLIENTE
WHERE CUSTOMER_ID IN (SELECT DISTINCT CUSTOMER_ID
                      FROM FACTURA
                      WHERE YEAR(FECHA_ORDEN) = 2023
                        AND MONTH(FECHA_ORDEN) BETWEEN 9 AND 12);

-- Productos con precio menor al promedio
SELECT NOMBRE_PRO, PRECIO_PRO
FROM PRODUCTO
WHERE PRECIO_PRO < (SELECT AVG(PRECIO_PRO) FROM PRODUCTO);

SELECT AVG(PRECIO_PRO) AS PROMEDIO_PRO
FROM PRODUCTO;

-- Consultas multiples
-- Producto y su proveedor
SELECT P.NOMBRE_PRO, PR.NOMBRE_EMPRESA
FROM PRODUCTO P
JOIN Tiene_ProveedorProductos TP ON P.PRODUCT_ID = TP.PRODUCT_ID
JOIN PROVEEDOR PR ON TP.SUPPLIER_ID = PR.SUPPLIER_ID;

-- Total de ventas por empleado
SELECT E.NOMBRE_EMP, COUNT(F.ORDER_ID) AS TOTAL_VENTAS
FROM EMPLEADO E
JOIN Tiene_FacturaEmpleados TE ON E.EMPLOYEE_ID = TE.EMPLOYEE_ID
JOIN FACTURA F ON TE.ORDER_ID = F.ORDER_ID
GROUP BY E.EMPLOYEE_ID, E.NOMBRE_EMP;

-- Producto y proveedor de los productos con stock de 40 o mas
SELECT P.NOMBRE_PRO, PR.NOMBRE_EMPRESA
FROM PRODUCTO P
JOIN Tiene_ProveedorProductos TP ON P.PRODUCT_ID = TP.PRODUCT_ID
JOIN PROVEEDOR PR ON TP.SUPPLIER_ID = PR.SUPPLIER_ID
WHERE P.PRODUCT_ID IN (SELECT PRODUCT_ID FROM INVENTARIO WHERE STOCK_INV >= 40);
GO


/* ----------------------------------------------------------------------------
   6. PROCEDIMIENTOS ALMACENADOS
   ---------------------------------------------------------------------------- */

-- Muestra todos los productos de una categoria especifica
CREATE PROCEDURE SP_ListarProductosPorCategoria
    @CategoriaID VARCHAR(50)
AS
BEGIN
    SELECT *
    FROM PRODUCTO
    WHERE CATEGORY_ID = @CategoriaID;
END
GO

-- Actualiza el stock de un producto en el inventario
CREATE PROCEDURE SP_ActualizarStockProducto
    @ProductoID VARCHAR(50),
    @NuevoStock INT
AS
BEGIN
    UPDATE INVENTARIO
    SET STOCK_INV = @NuevoStock
    WHERE PRODUCT_ID = @ProductoID;
END
GO

-- Muestra todas las ventas realizadas a un cliente
CREATE PROCEDURE SP_ListarVentasCliente
    @ClienteID VARCHAR(50)
AS
BEGIN
    SELECT F.*, P.NOMBRE_CLI, E.NOMBRE_EMP
    FROM FACTURA F
    JOIN CLIENTE P  ON F.CUSTOMER_ID = P.CUSTOMER_ID
    JOIN EMPLEADO E ON F.EMPLOYEE_ID = E.EMPLOYEE_ID
    WHERE P.CUSTOMER_ID = @ClienteID;
END
GO

-- Registra una nueva compra en la base de datos
CREATE PROCEDURE SP_RegistrarCompra
    @NuevoOrderID  VARCHAR(50),
    @ClienteID     VARCHAR(50),
    @EmpleadoID    VARCHAR(50),
    @FechaOrden    DATE,
    @FechaRequerida DATE
AS
BEGIN
    INSERT INTO FACTURA (ORDER_ID, CUSTOMER_ID, EMPLOYEE_ID, FECHA_ORDEN, FECHA_REQUERIDA)
    VALUES (@NuevoOrderID, @ClienteID, @EmpleadoID, @FechaOrden, @FechaRequerida);
END
GO

-- Muestra las facturas emitidas en un rango de fechas
CREATE PROCEDURE SP_ListarFacturasPorFecha
    @FechaInicio DATE,
    @FechaFin    DATE
AS
BEGIN
    SELECT *
    FROM FACTURA
    WHERE FECHA_ORDEN BETWEEN @FechaInicio AND @FechaFin;
END
GO

-- Muestra los productos con bajo stock en el inventario
CREATE PROCEDURE SP_ListarInventarioBajoStock
    @StockMinimo INT
AS
BEGIN
    SELECT P.NOMBRE_PRO, I.STOCK_INV
    FROM INVENTARIO I
    JOIN PRODUCTO P ON I.PRODUCT_ID = P.PRODUCT_ID
    WHERE I.STOCK_INV < @StockMinimo;
END
GO

-- Muestra los clientes que mas han comprado
CREATE PROCEDURE SP_ListarClientesFrecuentes
    @TopN INT
AS
BEGIN
    SELECT TOP (@TopN) C.NOMBRE_CLI, COUNT(*) AS ComprasRealizadas
    FROM FACTURA F
    JOIN CLIENTE C ON F.CUSTOMER_ID = C.CUSTOMER_ID
    GROUP BY C.NOMBRE_CLI
    ORDER BY ComprasRealizadas DESC;
END
GO


/* ----------------------------------------------------------------------------
   7. FUNCIONES
   ---------------------------------------------------------------------------- */

-- Calcula el stock promedio de un producto por su codigo
CREATE FUNCTION dbo.FNC_StockPromedioProducto
    (@ProductoID VARCHAR(50))
RETURNS INT
AS
BEGIN
    DECLARE @StockPromedio INT;

    SELECT @StockPromedio = AVG(STOCK_INV)
    FROM INVENTARIO
    WHERE PRODUCT_ID = @ProductoID;

    RETURN @StockPromedio;
END
GO

-- Obtiene la fecha de la ultima venta realizada por un cliente segun su codigo
CREATE FUNCTION dbo.FNC_UltimaVentaCliente
    (@ClienteID VARCHAR(50))
RETURNS DATE
AS
BEGIN
    DECLARE @FechaUltimaVenta DATE;

    SELECT TOP 1 @FechaUltimaVenta = FECHA_ORDEN
    FROM FACTURA
    WHERE CUSTOMER_ID = @ClienteID
    ORDER BY FECHA_ORDEN DESC;

    RETURN @FechaUltimaVenta;
END
GO

-- Lista los proveedores de un producto segun su codigo
CREATE FUNCTION dbo.FNC_ListarProveedoresProducto
    (@ProductoID VARCHAR(50))
RETURNS TABLE
AS
RETURN
(
    SELECT P.NOMBRE_EMPRESA, P.CONTACTO, P.TELEFONO
    FROM PROVEEDOR P
    JOIN Tiene_ProveedorProductos TP ON P.SUPPLIER_ID = TP.SUPPLIER_ID
    WHERE TP.PRODUCT_ID = @ProductoID
)
GO

-- Lista los empleados con menos ventas realizadas
CREATE FUNCTION dbo.FNC_ListarEmpleadosConMenosVentas
    (@TopN INT)
RETURNS TABLE
AS
RETURN
(
    SELECT TOP (@TopN) E.NOMBRE_EMP, COUNT(F.ORDER_ID) AS VentasRealizadas
    FROM EMPLEADO E
    LEFT JOIN FACTURA F ON E.EMPLOYEE_ID = F.EMPLOYEE_ID
    GROUP BY E.NOMBRE_EMP
    ORDER BY VentasRealizadas ASC
)
GO


/* ----------------------------------------------------------------------------
   8. VISTAS
   ---------------------------------------------------------------------------- */
CREATE VIEW producto_stock AS
SELECT NOMBRE_PRO, STOCK_PRO
FROM PRODUCTO;
GO

CREATE VIEW producto_precio AS
SELECT NOMBRE_PRO, PRECIO_PRO
FROM PRODUCTO;
GO

CREATE VIEW Tipo_empleado AS
SELECT NOMBRE_EMP, TITULO_EMP
FROM EMPLEADO;
GO

CREATE VIEW Involucrados_operacion AS
SELECT CUSTOMER_ID, EMPLOYEE_ID
FROM FACTURA;
GO

CREATE VIEW FECHAS_EMPLEADO AS
SELECT NOMBRE_EMP, FechaNacim_EMP, FechaContra_EMP
FROM EMPLEADO;
GO

SELECT * FROM producto_stock;
SELECT * FROM producto_precio;
SELECT * FROM Tipo_empleado;
SELECT * FROM Involucrados_operacion;
SELECT * FROM FECHAS_EMPLEADO;
GO


/* ----------------------------------------------------------------------------
   9. INDICES
   ---------------------------------------------------------------------------- */
CREATE INDEX IDX_INDICEPRODUCTO
    ON PRODUCTO (NOMBRE_PRO, CATEGORY_ID);
GO

CREATE NONCLUSTERED INDEX IDX_INDICECLIENTE
    ON CLIENTE (NOMBRE_CLI, APELLIDO_CLI);
GO

CREATE INDEX IDX_INDICEEMPLEADO
    ON EMPLEADO (NOMBRE_EMP, APELLIDO_EMP);
GO

CREATE INDEX IDX_INDICEPROVEEDOR
    ON PROVEEDOR (SUPPLIER_ID, NOMBRE_EMPRESA);
GO

CREATE INDEX IDX_INDICEFACTURA
    ON FACTURA (ORDER_ID, FECHA_ORDEN);
GO


/* ----------------------------------------------------------------------------
   10. EJEMPLOS DE USO (procedimientos y funciones)
   ---------------------------------------------------------------------------- */
EXEC SP_ListarProductosPorCategoria '0101';
EXEC SP_ListarVentasCliente 'C001';
EXEC SP_ListarFacturasPorFecha '2023-01-01', '2023-12-31';
EXEC SP_ListarInventarioBajoStock 30;
EXEC SP_ListarClientesFrecuentes 3;

SELECT dbo.FNC_StockPromedioProducto('1101') AS StockPromedio;
SELECT dbo.FNC_UltimaVentaCliente('C002')    AS UltimaVenta;
SELECT * FROM dbo.FNC_ListarProveedoresProducto('1101');
SELECT * FROM dbo.FNC_ListarEmpleadosConMenosVentas(3);

-- Estos dos ejemplos MODIFICAN datos(quitar comentarios para probar):
-- EXEC SP_ActualizarStockProducto '1101', 25;
-- EXEC SP_RegistrarCompra 'FAC08', 'C001', 'E003', '2023-12-15', '2023-12-20';
GO


/* ----------------------------------------------------------------------------
   11. BACKUP
   Cambiar la ruta por una carpeta existente (ej. C:\Backup).
   ---------------------------------------------------------------------------- */
-- BACKUP DATABASE BD_TAMBO
-- TO DISK = N'C:\Backup\BD_TAMBO.bak'
-- WITH INIT, NAME = N'BD_TAMBO - copia completa', STATS = 10;
-- GO

-- Para restaurarlo:
-- USE master;
-- RESTORE DATABASE BD_TAMBO
-- FROM DISK = N'C:\Backup\BD_TAMBO.bak'
-- WITH REPLACE;
-- GO


/* ----------------------------------------------------------------------------
   12. USUARIO
   Login con autenticacion de SQL Server y acceso de lectura a BD_TAMBO.
   IMPORTANTE: cambiar la contrasena antes de usarlo fuera de un entorno de pruebas.
   ---------------------------------------------------------------------------- */
USE master;
GO

IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = N'usuario1')
    CREATE LOGIN usuario1
        WITH PASSWORD = N'Tambo#2023_Cambiar',
             DEFAULT_DATABASE = master,
             CHECK_POLICY = ON;
GO

USE BD_TAMBO;
GO

IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = N'usuario1')
    CREATE USER usuario1 FOR LOGIN usuario1;
GO

ALTER ROLE db_datareader ADD MEMBER usuario1;
GO

PRINT 'BD_TAMBO creada correctamente.';
GO
