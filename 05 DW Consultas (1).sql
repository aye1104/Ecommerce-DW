use EcommerceDW

--1. Desempeño por Región y Ganancia Promedio

SELECT
    DU.Region,
    COUNT(F.FactKey) AS TotalPedidos,
    SUM(F.MontoVentas) AS VentasTotales,
    AVG(F.MontoGanancia) AS GananciaPromedio
FROM
    DW_Fact_Ventas F
INNER JOIN
    DW_Dim_Ubicacion DU ON F.LocationKey = DU.LocationKey
GROUP BY
    DU.Region
ORDER BY
    VentasTotales DESC;



--2. Top 5 Productos con Mayor Margen de Ganancia

SELECT TOP 5
    DP.NombreProducto,
    DP.Categoria,
    SUM(F.MontoGanancia) AS GananciaTotal,
    (SUM(F.MontoGanancia) / SUM(F.MontoVentas - F.MontoGanancia)) * 100 AS MargenPorcentual
FROM
    DW_Fact_Ventas F
INNER JOIN
    DW_Dim_Producto DP ON F.ProductKey = DP.ProductKey
GROUP BY
    DP.NombreProducto, DP.Categoria
HAVING
    SUM(F.MontoVentas - F.MontoGanancia) > 0 
ORDER BY
    MargenPorcentual DESC;



--3. Distribución de Ventas por Modo de Pago y Descuento Promedio

SELECT
    DPa.ModoPago,
    COUNT(F.FactKey) AS TotalLineasVenta,
    SUM(F.MontoVentas) AS VentasTotales,
    AVG(F.DescuentoAplicado) AS DescuentoPromedio
FROM
    DW_Fact_Ventas F
INNER JOIN
    DW_Dim_Pago DPa ON F.PaymentKey = DPa.PaymentKey
GROUP BY
    DPa.ModoPago
ORDER BY
    VentasTotales DESC;


--4. Venta Total Acumulada por Trimestre

SELECT
    DT.Anio,
    DT.Trimestre,
    SUM(F.MontoVentas) AS VentaTrimestral,
    SUM(SUM(F.MontoVentas)) OVER (ORDER BY DT.Anio, DT.Trimestre) AS VentaAcumulada
FROM
    DW_Fact_Ventas F
INNER JOIN
    DW_Dim_Tiempo DT ON F.TimeKey = DT.TimeKey
GROUP BY
    DT.Anio, DT.Trimestre
ORDER BY
    DT.Anio, DT.Trimestre;



--5. Categoría y Subcategoría con Mayor Volumen de Artículos Vendidos

SELECT TOP 10
    DP.Categoria,
    DP.SubCategoria,
    SUM(F.Cantidad) AS CantidadTotalVendida
FROM
    DW_Fact_Ventas F
INNER JOIN
    DW_Dim_Producto DP ON F.ProductKey = DP.ProductKey
GROUP BY
    DP.Categoria, DP.SubCategoria
ORDER BY
    CantidadTotalVendida DESC;


--

select 
MAX (fv.montoventas)
from DW_Fact_Ventas fv


