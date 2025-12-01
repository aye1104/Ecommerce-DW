USE EcommerceOLTP;
GO


IF OBJECT_ID('SP_InsertarNuevaVenta', 'P') IS NOT NULL
    DROP PROCEDURE SP_InsertarNuevaVenta;
GO

CREATE PROCEDURE SP_InsertarNuevaVenta
   
    @ClienteID INT,
    @ProductoID INT,
    @UbicacionID INT,
    @PagoID INT,
    @Cantidad INT,
    @PrecioUnitario DECIMAL(10, 2),
    @Descuento DECIMAL(5, 2) 
AS
BEGIN
    SET NOCOUNT ON;

   
    DECLARE @NuevoPedidoID INT; 
    DECLARE @Ventas DECIMAL(10, 2);
    DECLARE @Ganancia DECIMAL(10, 2);
    DECLARE @Fecha DATE = GETDATE();
    
 
    SET @Ventas = @Cantidad * @PrecioUnitario * (1 - (@Descuento / 100.00));
    SET @Ganancia = @Cantidad * @PrecioUnitario * 0.15; 

    
    SELECT @NuevoPedidoID = ISNULL(MAX(PedidoID), 10000) + 1 FROM TBL_PEDIDO WITH (UPDLOCK);

    BEGIN TRANSACTION;
    BEGIN TRY
        

        INSERT INTO TBL_PEDIDO (PedidoID, FechaPedido, ClienteID, UbicacionID, PagoID)
        VALUES (@NuevoPedidoID, @Fecha, @ClienteID, @UbicacionID, @PagoID);


        INSERT INTO TBL_DETALLE_PEDIDO (PedidoID, ProductoID, Cantidad, PrecioUnitario, Descuento, Ventas, Ganancia)
        VALUES (@NuevoPedidoID, @ProductoID, @Cantidad, @PrecioUnitario, @Descuento, @Ventas, @Ganancia);

        COMMIT TRANSACTION;
        

        SELECT '✅ Venta insertada' AS Resultado, @NuevoPedidoID AS NuevoPedidoID, @Ventas AS VentasRegistradas;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
        RETURN 1;
    END CATCH
END
GO