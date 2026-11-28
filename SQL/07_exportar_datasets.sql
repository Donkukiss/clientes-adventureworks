USE DW_VENTAS;
GO

SELECT
    F.SalesOrderID,
    F.SalesOrderDetailID,
    CONVERT(VARCHAR(10), F.FechaVenta, 23)          AS FechaVenta,
    F.CanalVenta,
    F.Cantidad,
    CAST(F.PrecioUnitario AS VARCHAR(30))           AS PrecioUnitario,
    CAST(F.Descuento      AS VARCHAR(30))           AS Descuento,
    CAST(F.TotalVenta     AS VARCHAR(30))           AS TotalVenta,

    REPLACE(P.NombreProducto, ',', ' -')            AS Producto,
    REPLACE(P.Categoria,    ',', ' ')               AS Categoria,
    REPLACE(P.Subcategoria, ',', ' ')               AS Subcategoria,
    CAST(P.CostoEstandar  AS VARCHAR(30))           AS CostoEstandar,

    REPLACE(PR.Promocion, ',', ' ')                 AS Promocion,
    PR.TipoPromocion,
    CAST(PR.DescuentoPct  AS VARCHAR(30))           AS DescuentoPromocion,

    C.CustomerID,
    C.TipoCliente,
    C.Genero,
    C.EstadoCivil,
    CONVERT(VARCHAR(10), C.FechaNacimiento, 23)     AS FechaNacimiento,
    C.IngresoAnual,
    C.TotalHijos,
    C.HijosEnCasa,
    C.Educacion,
    C.Ocupacion,
    CAST(C.CasaPropia AS INT)                       AS CasaPropia,
    C.AutosPropios,
    CONVERT(VARCHAR(10), C.FechaPrimeraCompra, 23)  AS FechaPrimeraCompra,
    CAST(C.TotalComprasYTD AS VARCHAR(30))          AS TotalComprasYTD
FROM dbo.FactVentas F
INNER JOIN dbo.DimProducto  P  ON F.ProductoKey  = P.ProductoKey
INNER JOIN dbo.DimCliente   C  ON F.ClienteKey   = C.ClienteKey
LEFT  JOIN dbo.DimPromocion PR ON F.PromocionKey = PR.PromocionKey
ORDER BY F.SalesOrderID, F.SalesOrderDetailID;
GO

SELECT
    PV.SalesOrderID,
    REPLACE(M.Motivo, ',', ' ') AS Motivo,
    M.TipoMotivo
FROM dbo.PuenteVentaMotivo PV
INNER JOIN dbo.DimMotivoCompra M ON PV.MotivoKey = M.MotivoKey
ORDER BY PV.SalesOrderID;
GO
