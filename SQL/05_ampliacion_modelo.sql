USE DW_VENTAS;
GO

IF COL_LENGTH('dbo.DimProducto', 'Subcategoria') IS NULL
    ALTER TABLE dbo.DimProducto ADD Subcategoria VARCHAR(100) NULL;
GO

UPDATE DP
SET DP.Subcategoria = COALESCE(PS.Name, 'SIN SUBCATEGORIA')
FROM dbo.DimProducto DP
INNER JOIN AdventureWorks2022.Production.Product P
    ON DP.ProductID = P.ProductID
LEFT JOIN AdventureWorks2022.Production.ProductSubcategory PS
    ON P.ProductSubcategoryID = PS.ProductSubcategoryID;
GO

IF COL_LENGTH('dbo.DimCliente', 'FechaNacimiento') IS NULL
    ALTER TABLE dbo.DimCliente ADD
        FechaNacimiento    DATE          NULL,
        EstadoCivil        CHAR(1)       NULL,
        Genero             CHAR(1)       NULL,
        IngresoAnual       VARCHAR(30)   NULL,
        TotalHijos         INT           NULL,
        HijosEnCasa        INT           NULL,
        Educacion          VARCHAR(30)   NULL,
        Ocupacion          VARCHAR(30)   NULL,
        CasaPropia         BIT           NULL,
        AutosPropios       INT           NULL,
        FechaPrimeraCompra DATE          NULL,
        TotalComprasYTD    DECIMAL(18,2) NULL;
GO

UPDATE C
SET
    C.FechaNacimiento    = CAST(D.BirthDate AS DATE),
    C.EstadoCivil        = D.MaritalStatus,
    C.Genero             = D.Gender,
    C.IngresoAnual       = LTRIM(RTRIM(D.YearlyIncome)),
    C.TotalHijos         = D.TotalChildren,
    C.HijosEnCasa        = D.NumberChildrenAtHome,
    C.Educacion          = LTRIM(RTRIM(D.Education)),
    C.Ocupacion          = LTRIM(RTRIM(D.Occupation)),
    C.CasaPropia         = D.HomeOwnerFlag,
    C.AutosPropios       = D.NumberCarsOwned,
    C.FechaPrimeraCompra = CAST(D.DateFirstPurchase AS DATE),
    C.TotalComprasYTD    = CAST(D.TotalPurchaseYTD AS DECIMAL(18,2))
FROM dbo.DimCliente C
INNER JOIN AdventureWorks2022.Sales.Customer SC
    ON C.CustomerID = SC.CustomerID
INNER JOIN AdventureWorks2022.Sales.vPersonDemographics D
    ON SC.PersonID = D.BusinessEntityID
WHERE C.TipoCliente = 'PERSONA';
GO

IF OBJECT_ID('dbo.DimPromocion') IS NULL
BEGIN
    CREATE TABLE dbo.DimPromocion (
        PromocionKey       INT IDENTITY(1,1) PRIMARY KEY,
        SpecialOfferID     INT NOT NULL UNIQUE,
        Promocion          VARCHAR(255),
        TipoPromocion      VARCHAR(50),
        CategoriaPromocion VARCHAR(50),
        DescuentoPct       DECIMAL(5,2),
        FechaInicio        DATE,
        FechaFin           DATE
    );
END;
GO

INSERT INTO dbo.DimPromocion
    (SpecialOfferID, Promocion, TipoPromocion, CategoriaPromocion,
     DescuentoPct, FechaInicio, FechaFin)
SELECT
    O.SpecialOfferID,
    LTRIM(RTRIM(O.Description)),
    O.Type,
    O.Category,
    CAST(O.DiscountPct AS DECIMAL(5,2)),
    CAST(O.StartDate AS DATE),
    CAST(O.EndDate AS DATE)
FROM AdventureWorks2022.Sales.SpecialOffer O
WHERE NOT EXISTS (SELECT 1 FROM dbo.DimPromocion P
                  WHERE P.SpecialOfferID = O.SpecialOfferID);
GO

IF OBJECT_ID('dbo.DimMotivoCompra') IS NULL
BEGIN
    CREATE TABLE dbo.DimMotivoCompra (
        MotivoKey     INT IDENTITY(1,1) PRIMARY KEY,
        SalesReasonID INT NOT NULL UNIQUE,
        Motivo        VARCHAR(50),
        TipoMotivo    VARCHAR(50)
    );
END;
GO

INSERT INTO dbo.DimMotivoCompra (SalesReasonID, Motivo, TipoMotivo)
SELECT R.SalesReasonID, LTRIM(RTRIM(R.Name)), LTRIM(RTRIM(R.ReasonType))
FROM AdventureWorks2022.Sales.SalesReason R
WHERE NOT EXISTS (SELECT 1 FROM dbo.DimMotivoCompra M
                  WHERE M.SalesReasonID = R.SalesReasonID);
GO

IF OBJECT_ID('dbo.PuenteVentaMotivo') IS NULL
BEGIN
    CREATE TABLE dbo.PuenteVentaMotivo (
        SalesOrderID INT NOT NULL,
        MotivoKey    INT NOT NULL,
        CONSTRAINT PK_PuenteVentaMotivo PRIMARY KEY (SalesOrderID, MotivoKey),
        CONSTRAINT FK_Puente_Motivo FOREIGN KEY (MotivoKey)
            REFERENCES dbo.DimMotivoCompra(MotivoKey)
    );
END;
GO

INSERT INTO dbo.PuenteVentaMotivo (SalesOrderID, MotivoKey)
SELECT HR.SalesOrderID, M.MotivoKey
FROM AdventureWorks2022.Sales.SalesOrderHeaderSalesReason HR
INNER JOIN dbo.DimMotivoCompra M
    ON HR.SalesReasonID = M.SalesReasonID
WHERE EXISTS (SELECT 1 FROM dbo.FactVentas F
              WHERE F.SalesOrderID = HR.SalesOrderID)
  AND NOT EXISTS (SELECT 1 FROM dbo.PuenteVentaMotivo PV
                  WHERE PV.SalesOrderID = HR.SalesOrderID
                    AND PV.MotivoKey = M.MotivoKey);
GO

IF COL_LENGTH('dbo.FactVentas', 'PromocionKey') IS NULL
    ALTER TABLE dbo.FactVentas ADD PromocionKey INT NULL;
IF COL_LENGTH('dbo.FactVentas', 'CanalVenta') IS NULL
    ALTER TABLE dbo.FactVentas ADD CanalVenta VARCHAR(20) NULL;
GO

UPDATE F
SET
    F.PromocionKey = PR.PromocionKey,
    F.CanalVenta   = CASE WHEN H.OnlineOrderFlag = 1 THEN 'ONLINE'
                          ELSE 'PRESENCIAL' END
FROM dbo.FactVentas F
INNER JOIN AdventureWorks2022.Sales.SalesOrderDetail D
    ON F.SalesOrderDetailID = D.SalesOrderDetailID
INNER JOIN AdventureWorks2022.Sales.SalesOrderHeader H
    ON F.SalesOrderID = H.SalesOrderID
LEFT JOIN dbo.DimPromocion PR
    ON D.SpecialOfferID = PR.SpecialOfferID;
GO

IF OBJECT_ID('dbo.FK_Fact_Promocion') IS NULL
    ALTER TABLE dbo.FactVentas
        ADD CONSTRAINT FK_Fact_Promocion
        FOREIGN KEY (PromocionKey) REFERENCES dbo.DimPromocion(PromocionKey);
GO

SELECT TOP 10 * FROM dbo.DimCliente WHERE TipoCliente = 'PERSONA';
SELECT * FROM dbo.DimPromocion;
SELECT * FROM dbo.DimMotivoCompra;
SELECT TOP 10 * FROM dbo.FactVentas;
GO
