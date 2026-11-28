
USE DW_VENTAS;
GO

INSERT INTO dbo.DimCliente
(
    CustomerID,
    TipoCliente,
    NombreCliente,
    PersonaTipo
)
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
GO
