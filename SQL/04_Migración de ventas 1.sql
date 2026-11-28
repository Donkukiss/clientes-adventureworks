
INSERT INTO dbo.FactVentas
(
    SalesOrderID,
    SalesOrderDetailID,
    ClienteKey,
    ProductoKey,
    FechaVenta,
    Cantidad,
    PrecioUnitario,
    Descuento,
    TotalVenta
)
SELECT
    H.SalesOrderID,
    D.SalesOrderDetailID,
    C.ClienteKey,
    P.ProductoKey,
    CAST(H.OrderDate AS DATE),
    D.OrderQty,
    CAST(D.UnitPrice AS DECIMAL(18,2)),
    D.UnitPriceDiscount,

    CAST(D.LineTotal AS DECIMAL(18,2))

FROM AdventureWorks2022.Sales.SalesOrderHeader H

INNER JOIN AdventureWorks2022.Sales.SalesOrderDetail D
    ON H.SalesOrderID = D.SalesOrderID

INNER JOIN dbo.DimCliente C
    ON H.CustomerID = C.CustomerID

INNER JOIN dbo.DimProducto P
    ON D.ProductID = P.ProductID;
GO
