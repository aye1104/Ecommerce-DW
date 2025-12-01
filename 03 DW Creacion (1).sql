CREATE DATABASE EcommerceDW;
USE EcommerceDW; 
GO



IF OBJECT_ID('DW_Dim_Tiempo') IS NOT NULL DROP TABLE DW_Dim_Tiempo;
CREATE TABLE DW_Dim_Tiempo (
    TimeKey INT IDENTITY(1,1) PRIMARY KEY,
    Fecha DATE NOT NULL UNIQUE,
    Anio INT,
    Mes INT,
    NombreMes NVARCHAR(15),
    Dia INT,
    Trimestre INT
);


IF OBJECT_ID('DW_Dim_Cliente') IS NOT NULL DROP TABLE DW_Dim_Cliente;
CREATE TABLE DW_Dim_Cliente (
    CustomerKey INT IDENTITY(1,1) PRIMARY KEY,
    ClienteID_OLTP INT NOT NULL UNIQUE, 
    NombreCliente NVARCHAR(100)
);

IF OBJECT_ID('DW_Dim_Producto') IS NOT NULL DROP TABLE DW_Dim_Producto;
CREATE TABLE DW_Dim_Producto (
    ProductKey INT IDENTITY(1,1) PRIMARY KEY,
    ProductoID_OLTP INT NOT NULL UNIQUE, 
    NombreProducto NVARCHAR(255),
    Categoria NVARCHAR(100),
    SubCategoria NVARCHAR(100)
);


IF OBJECT_ID('DW_Dim_Ubicacion') IS NOT NULL DROP TABLE DW_Dim_Ubicacion;
CREATE TABLE DW_Dim_Ubicacion (
    LocationKey INT IDENTITY(1,1) PRIMARY KEY,
    UbicacionID_OLTP INT NOT NULL UNIQUE, 
    Region NVARCHAR(50),
    Ciudad NVARCHAR(100)
);


IF OBJECT_ID('DW_Dim_Pago') IS NOT NULL DROP TABLE DW_Dim_Pago;
CREATE TABLE DW_Dim_Pago (
    PaymentKey INT IDENTITY(1,1) PRIMARY KEY,
    PagoID_OLTP INT NOT NULL UNIQUE, 
    ModoPago NVARCHAR(50)
);
GO



IF OBJECT_ID('DW_Fact_Ventas') IS NOT NULL DROP TABLE DW_Fact_Ventas;
CREATE TABLE DW_Fact_Ventas (
    FactKey BIGINT IDENTITY(1,1) PRIMARY KEY,
    

    TimeKey INT NOT NULL FOREIGN KEY REFERENCES DW_Dim_Tiempo (TimeKey),
    CustomerKey INT NOT NULL FOREIGN KEY REFERENCES DW_Dim_Cliente (CustomerKey),
    ProductKey INT NOT NULL FOREIGN KEY REFERENCES DW_Dim_Producto (ProductKey),
    LocationKey INT NOT NULL FOREIGN KEY REFERENCES DW_Dim_Ubicacion (LocationKey),
    PaymentKey INT NOT NULL FOREIGN KEY REFERENCES DW_Dim_Pago (PaymentKey),
    

    Cantidad INT NOT NULL,
    MontoVentas DECIMAL(10, 2) NOT NULL,
    MontoGanancia DECIMAL(10, 2) NOT NULL,
    DescuentoAplicado DECIMAL(10, 2) NOT NULL
);
GO