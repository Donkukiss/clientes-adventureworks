
INSERT INTO dbo.DimProducto
(
    ProductID,
    NombreProducto,
    NumeroProducto,
    Color,
    Categoria,
    PrecioLista,
    CostoEstandar
)
SELECT
    P.ProductID,
    LTRIM(RTRIM(P.Name)),
    P.ProductNumber,

    COALESCE(P.Color, 'SIN COLOR'),

    COALESCE(PC.Name, 'SIN CATEGORIA'),

    CAST(P.ListPrice AS DECIMAL(18,2)),
    CAST(P.StandardCost AS DECIMAL(18,2))

FROM AdventureWorks2022.Production.Product P

LEFT JOIN AdventureWorks2022.Production.ProductSubcategory PS
    ON P.ProductSubcategoryID = PS.ProductSubcategoryID

LEFT JOIN AdventureWorks2022.Production.ProductCategory PC
    ON PS.ProductCategoryID = PC.ProductCategoryID;
GO
