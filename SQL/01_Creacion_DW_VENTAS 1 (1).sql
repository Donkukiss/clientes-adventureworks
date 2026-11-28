
-- ============================================
-- 1. CREAR BASE DE DATOS DESTINO
-- ============================================

IF DB_ID('DW_VENTAS') IS NULL
BEGIN
    CREATE DATABASE DW_VENTAS;
END;
GO

USE DW_VENTAS;
GO

-- ============================================
-- 2. CREAR TABLA DIMENSION CLIENTE
-- ============================================

CREATE TABLE dbo.DimCliente (
    ClienteKey INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT NOT NULL UNIQUE,
    TipoCliente VARCHAR(20),
    NombreCliente VARCHAR(200),
    PersonaTipo CHAR(2)
);
GO

-- ============================================
-- 3. CREAR TABLA DIMENSION PRODUCTO
-- ============================================

CREATE TABLE dbo.DimProducto (
    ProductoKey INT IDENTITY(1,1) PRIMARY KEY,
    ProductID INT NOT NULL UNIQUE,
    NombreProducto VARCHAR(200),
    NumeroProducto VARCHAR(50),
    Color VARCHAR(30),
    Categoria VARCHAR(100),
    PrecioLista DECIMAL(18,2),
    CostoEstandar DECIMAL(18,2)
);
GO

-- ============================================
-- 4. CREAR TABLA HECHOS VENTAS
-- ============================================

CREATE TABLE dbo.FactVentas (
    VentaKey INT IDENTITY(1,1) PRIMARY KEY,
    SalesOrderID INT NOT NULL,
    SalesOrderDetailID INT NOT NULL,
    ClienteKey INT NOT NULL,
    ProductoKey INT NOT NULL,
    FechaVenta DATE,
    Cantidad INT,
    PrecioUnitario DECIMAL(18,2),
    Descuento DECIMAL(18,4),
    TotalVenta DECIMAL(18,2),

    CONSTRAINT FK_Fact_Cliente
        FOREIGN KEY (ClienteKey)
        REFERENCES dbo.DimCliente(ClienteKey),

    CONSTRAINT FK_Fact_Producto
        FOREIGN KEY (ProductoKey)
        REFERENCES dbo.DimProducto(ProductoKey),

    CONSTRAINT UQ_Fact_Detalle
        UNIQUE (SalesOrderDetailID)
);
GO
uSE [AdventureWorks2022]

SELECT
    C.CustomerID,

    CASE
        WHEN C.StoreID IS NOT NULL THEN 'EMPRESA'
        ELSE 'PERSONA'
    END,

    LTRIM(RTRIM(
        COALESCE(
            S.Name,
            CONCAT(P.FirstName, ' ',
                   COALESCE(P.MiddleName + ' ', ''),
                   P.LastName),
            'CLIENTE SIN NOMBRE'
        )
    )),

    P.PersonType

FROM AdventureWorks2022.Sales.Customer C

LEFT JOIN AdventureWorks2022.Person.Person P
    ON C.PersonID = P.BusinessEntityID

LEFT JOIN AdventureWorks2022.Sales.Store S
    ON C.StoreID = S.BusinessEntityID;