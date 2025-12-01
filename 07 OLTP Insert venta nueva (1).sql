USE EcommerceOLTP;
GO

---CODIGO PARA INSERTAR CADA VENTA, ESTE ES UN INSERT DE PRUEBA

EXEC SP_InsertarNuevaVenta
    @ClienteID = 5,
    @ProductoID = 120,
    @UbicacionID = 2,
    @PagoID = 3,
    @Cantidad = 2,
    @PrecioUnitario = 999.00,
    @Descuento = 10.00;
GO



-- VERIFICAMOS SI SE INSERTO CORRECTAMENTE LOS DATOS
SELECT MAX(PedidoID) AS Ultimo_Pedido_Insertado
FROM TBL_PEDIDO;
GO



-- 1. SELECCIONAR LOS ULTIMOS 5 PARA VER SI PEDIDOID ES CORRECTO
SELECT TOP 5
    
    P.PedidoID,
    P.FechaPedido,
    C.NombreCliente,
    U.Region + ' - ' + U.Ciudad AS Ubicacion,
    PG.ModoPago,
    
  
    PR.NombreProducto,
    DP.Cantidad,
    DP.PrecioUnitario,
    DP.Descuento,
    DP.Ventas,
    DP.Ganancia
    
FROM TBL_PEDIDO P
INNER JOIN TBL_DETALLE_PEDIDO DP ON P.PedidoID = DP.PedidoID
INNER JOIN TBL_CLIENTE C ON P.ClienteID = C.ClienteID
INNER JOIN TBL_UBICACION U ON P.UbicacionID = U.UbicacionID
INNER JOIN TBL_PAGO PG ON P.PagoID = PG.PagoID
INNER JOIN TBL_PRODUCTO PR ON DP.ProductoID = PR.ProductoID


ORDER BY 
    P.PedidoID DESC; 
GO