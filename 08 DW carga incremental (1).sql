/*
================================================================================
-- Nombre del Script: 08 DW ETL Incremental.sql
-- Descripción: Proceso de Extracción, Transformación y Carga (ETL) para
--              actualizar el Data Warehouse (EcommerceDW) con los NUEVOS
--              datos generados en la base de datos transaccional (EcommerceOLTP).
--              Este script está diseñado para ser ejecutado periódicamente
--              sin duplicar datos.
================================================================================
*/

USE EcommerceDW;
GO

-- ================================================================================
-- PASO 1: Cargar nuevas dimensiones
-- Se insertan los nuevos miembros de cada dimensión que no existan previamente
-- en el Data Warehouse. La cláusula NOT EXISTS es clave para la incrementalidad.
-- ================================================================================

PRINT 'Iniciando carga incremental de dimensiones...';

-- Carga de nuevos Clientes
INSERT INTO DW_Dim_Cliente (ClienteID_OLTP, NombreCliente)
SELECT T.ClienteID, T.NombreCliente
FROM EcommerceOLTP.dbo.TBL_CLIENTE T
WHERE NOT EXISTS (SELECT 1 FROM DW_Dim_Cliente D WHERE T.ClienteID = D.ClienteID_OLTP);

-- Carga de nuevos Productos
INSERT INTO DW_Dim_Producto (ProductoID_OLTP, NombreProducto, Categoria, SubCategoria)
SELECT T.ProductoID, T.NombreProducto, T.Categoria, T.SubCategoria
FROM EcommerceOLTP.dbo.TBL_PRODUCTO T
WHERE NOT EXISTS (SELECT 1 FROM DW_Dim_Producto D WHERE T.ProductoID = D.ProductoID_OLTP);

-- Carga de nuevas Ubicaciones
INSERT INTO DW_Dim_Ubicacion (UbicacionID_OLTP, Region, Ciudad)
SELECT T.UbicacionID, T.Region, T.Ciudad
FROM EcommerceOLTP.dbo.TBL_UBICACION T
WHERE NOT EXISTS (SELECT 1 FROM DW_Dim_Ubicacion D WHERE T.UbicacionID = D.UbicacionID_OLTP);

-- Carga de nuevos Métodos de Pago
INSERT INTO DW_Dim_Pago (PagoID_OLTP, ModoPago)
SELECT T.PagoID, T.ModoPago
FROM EcommerceOLTP.dbo.TBL_PAGO T
WHERE NOT EXISTS (SELECT 1 FROM DW_Dim_Pago D WHERE T.PagoID = D.PagoID_OLTP);

-- Carga de nuevas Fechas en la dimensión Tiempo
INSERT INTO DW_Dim_Tiempo (Fecha, Anio, Mes, NombreMes, Dia, Trimestre)
SELECT DISTINCT
    T.FechaPedido,
    YEAR(T.FechaPedido),
    MONTH(T.FechaPedido),
    DATENAME(MONTH, T.FechaPedido),
    DAY(T.FechaPedido),
    DATENAME(qq, T.FechaPedido)
FROM EcommerceOLTP.dbo.TBL_PEDIDO T
WHERE NOT EXISTS (SELECT 1 FROM DW_Dim_Tiempo D WHERE T.FechaPedido = D.Fecha);

PRINT 'Carga incremental de dimensiones finalizada.';
GO

-- ================================================================================
-- PASO 2: Cargar nuevos hechos en la tabla de Ventas
-- Se insertan únicamente los registros de ventas que no han sido cargados
-- previamente en la tabla de hechos (DW_Fact_Ventas).
-- ================================================================================

PRINT 'Iniciando carga incremental de la tabla de hechos (DW_Fact_Ventas)...';

-- Para evitar duplicados en la tabla de hechos, primero identificamos todas
-- las transacciones del OLTP con sus respectivas claves del DW. Luego, insertamos
-- solo aquellas combinaciones de claves que todavía no existen en DW_Fact_Ventas.

INSERT INTO DW_Fact_Ventas (
    TimeKey, CustomerKey, ProductKey, LocationKey, PaymentKey,
    Cantidad, MontoVentas, MontoGanancia, DescuentoAplicado
)
SELECT
    DT.TimeKey,
    DC.CustomerKey,
    DP.ProductKey,
    DU.LocationKey,
    DPa.PaymentKey,
    DTP.Cantidad,
    DTP.Ventas,
    DTP.Ganancia,
    DTP.Descuento
FROM
    EcommerceOLTP.dbo.TBL_DETALLE_PEDIDO DTP
    INNER JOIN EcommerceOLTP.dbo.TBL_PEDIDO TP ON DTP.PedidoID = TP.PedidoID
    -- Joins para obtener las claves sustitutas (surrogate keys) de las dimensiones
    INNER JOIN DW_Dim_Tiempo DT ON TP.FechaPedido = DT.Fecha
    INNER JOIN DW_Dim_Cliente DC ON TP.ClienteID = DC.ClienteID_OLTP
    INNER JOIN DW_Dim_Producto DP ON DTP.ProductoID = DP.ProductoID_OLTP
    INNER JOIN DW_Dim_Ubicacion DU ON TP.UbicacionID = DU.UbicacionID_OLTP
    INNER JOIN DW_Dim_Pago DPa ON TP.PagoID = DPa.PagoID_OLTP
WHERE NOT EXISTS (
    -- Subconsulta para verificar si una venta con la misma combinación de dimensiones ya fue cargada
    SELECT 1
    FROM DW_Fact_Ventas F
    WHERE
        F.TimeKey = DT.TimeKey AND
        F.CustomerKey = DC.CustomerKey AND
        F.ProductKey = DP.ProductKey AND
        F.LocationKey = DU.LocationKey AND
        F.PaymentKey = DPa.PaymentKey
);

PRINT 'Carga incremental de hechos finalizada.';
GO