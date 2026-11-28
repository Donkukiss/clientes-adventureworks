USE DW_VENTAS;
GO

SELECT 'Clientes' AS Tabla,
       (SELECT COUNT(*) FROM AdventureWorks2022.Sales.Customer)                   AS Origen,
       (SELECT COUNT(*) FROM dbo.DimCliente)                                      AS Destino
UNION ALL
SELECT 'Productos',
       (SELECT COUNT(*) FROM AdventureWorks2022.Production.Product),
       (SELECT COUNT(*) FROM dbo.DimProducto)
UNION ALL
SELECT 'Ventas (lineas de detalle)',
       (SELECT COUNT(*) FROM AdventureWorks2022.Sales.SalesOrderDetail),
       (SELECT COUNT(*) FROM dbo.FactVentas)
UNION ALL
SELECT 'Promociones',
       (SELECT COUNT(*) FROM AdventureWorks2022.Sales.SpecialOffer),
       (SELECT COUNT(*) FROM dbo.DimPromocion)
UNION ALL
SELECT 'Motivos de compra',
       (SELECT COUNT(*) FROM AdventureWorks2022.Sales.SalesReason),
       (SELECT COUNT(*) FROM dbo.DimMotivoCompra)
UNION ALL
SELECT 'Pedido-Motivo (puente)',
       (SELECT COUNT(*) FROM AdventureWorks2022.Sales.SalesOrderHeaderSalesReason),
       (SELECT COUNT(*) FROM dbo.PuenteVentaMotivo);
GO

SELECT
    (SELECT SUM(LineTotal) FROM AdventureWorks2022.Sales.SalesOrderDetail) AS TotalOrigen,
    (SELECT SUM(TotalVenta) FROM dbo.FactVentas)                          AS TotalDestino;
GO

SELECT
    SUM(CASE WHEN PromocionKey IS NULL THEN 1 ELSE 0 END) AS SinPromocion,
    SUM(CASE WHEN CanalVenta   IS NULL THEN 1 ELSE 0 END) AS SinCanal
FROM dbo.FactVentas;
GO

SELECT
    TipoCliente,
    COUNT(*)                                                   AS Clientes,
    SUM(CASE WHEN IngresoAnual IS NOT NULL THEN 1 ELSE 0 END)  AS ConDemografia
FROM dbo.DimCliente
GROUP BY TipoCliente;
GO

SELECT
    SUM(CASE WHEN TotalComprasYTD < 0 THEN 1 ELSE 0 END)  AS ComprasYTDNegativas,
    MIN(FechaPrimeraCompra)                               AS PrimeraCompraMin,
    MAX(FechaPrimeraCompra)                               AS PrimeraCompraMax,
    (SELECT MIN(FechaVenta) FROM dbo.FactVentas)          AS PrimeraVentaReal,
    (SELECT MAX(FechaVenta) FROM dbo.FactVentas)          AS UltimaVentaReal
FROM dbo.DimCliente
WHERE TipoCliente = 'PERSONA';
GO

SELECT SalesOrderDetailID, COUNT(*) AS Veces
FROM dbo.FactVentas
GROUP BY SalesOrderDetailID
HAVING COUNT(*) > 1;
GO
