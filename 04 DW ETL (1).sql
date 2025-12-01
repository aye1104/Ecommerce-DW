USE EcommerceDW; 
GO


INSERT INTO DW_Dim_Cliente (ClienteID_OLTP, NombreCliente)
SELECT T.ClienteID, T.NombreCliente
FROM EcommerceOLTP.dbo.TBL_CLIENTE T 
WHERE NOT EXISTS (SELECT 1 FROM DW_Dim_Cliente D WHERE T.ClienteID = D.ClienteID_OLTP);

INSERT INTO DW_Dim_Producto (ProductoID_OLTP, NombreProducto, Categoria, SubCategoria)
SELECT T.ProductoID, T.NombreProducto, T.Categoria, T.SubCategoria
FROM EcommerceOLTP.dbo.TBL_PRODUCTO T 
WHERE NOT EXISTS (SELECT 1 FROM DW_Dim_Producto D WHERE T.ProductoID = D.ProductoID_OLTP);



INSERT INTO DW_Dim_Ubicacion (UbicacionID_OLTP, Region, Ciudad)
SELECT T.UbicacionID, T.Region, T.Ciudad
FROM EcommerceOLTP.dbo.TBL_UBICACION T
WHERE NOT EXISTS (SELECT 1 FROM DW_Dim_Ubicacion D WHERE T.UbicacionID = D.UbicacionID_OLTP);

INSERT INTO DW_Dim_Pago (PagoID_OLTP, ModoPago)
SELECT T.PagoID, T.ModoPago
FROM EcommerceOLTP.dbo.TBL_PAGO T
WHERE NOT EXISTS (SELECT 1 FROM DW_Dim_Pago D WHERE T.PagoID = D.PagoID_OLTP);

INSERT INTO DW_Dim_Tiempo (Fecha, Anio, Mes, NombreMes, Dia, Trimestre)
SELECT DISTINCT 
    T.FechaPedido, YEAR(T.FechaPedido), MONTH(T.FechaPedido), DATENAME(MONTH, T.FechaPedido), 
    DAY(T.FechaPedido), DATENAME(qq, T.FechaPedido)
FROM EcommerceOLTP.dbo.TBL_PEDIDO T 
WHERE NOT EXISTS (SELECT 1 FROM DW_Dim_Tiempo D WHERE T.FechaPedido = D.Fecha);
GO


INSERT INTO DW_Fact_Ventas (
    TimeKey, CustomerKey, ProductKey, LocationKey, PaymentKey,
    Cantidad, MontoVentas, MontoGanancia, DescuentoAplicado
)
SELECT
    
    DT.TimeKey, DC.CustomerKey, DP.ProductKey, DU.LocationKey, DPa.PaymentKey,
    
    DTP.Cantidad, DTP.Ventas, DTP.Ganancia, DTP.Descuento
FROM
    EcommerceOLTP.dbo.TBL_DETALLE_PEDIDO DTP  
INNER JOIN EcommerceOLTP.dbo.TBL_PEDIDO TP ON DTP.PedidoID = TP.PedidoID 
INNER JOIN DW_Dim_Tiempo DT ON TP.FechaPedido = DT.Fecha
INNER JOIN DW_Dim_Cliente DC ON TP.ClienteID = DC.ClienteID_OLTP
INNER JOIN DW_Dim_Producto DP ON DTP.ProductoID = DP.ProductoID_OLTP
INNER JOIN DW_Dim_Ubicacion DU ON TP.UbicacionID = DU.UbicacionID_OLTP
INNER JOIN DW_Dim_Pago DPa ON TP.PagoID = DPa.PagoID_OLTP;
GO