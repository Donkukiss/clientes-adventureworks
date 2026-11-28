# Análisis de clientes – AdventureWorks

Proyecto final del curso **Introducción a Ciencia de Datos** (IDAT).

**Pregunta central:** ¿quién es nuestro cliente y qué lo motiva a comprar?

El proyecto migra datos de la base AdventureWorks2022 a un modelo dimensional (`DW_VENTAS`) mediante un proceso ETL en SQL Server, y luego analiza el perfil de los clientes, los motivos de compra, la efectividad de las promociones y los productos que se compran juntos usando Python.

## Preguntas de negocio

1. ¿Por qué compran nuestros clientes y qué tanto rinde cada tipo de publicidad?
2. ¿El motivo de compra cambia según el tipo de producto?
3. ¿Cómo es el cliente que más gasta (ingreso, educación, ocupación, edad, hijos, autos)?
4. ¿Tener auto influye en la compra de bicicletas?
5. ¿Qué promociones funcionaron y cuáles no?
6. ¿Qué productos se compran juntos?

## Fuente de datos

- **Origen:** AdventureWorks2022 (base de datos de ejemplo de Microsoft), restaurada en SQL Server 2022.
- **Destino:** `DW_VENTAS`, con el siguiente modelo:

| Tabla | Tipo | Contenido |
|---|---|---|
| `FactVentas` | Hechos | Líneas de venta, canal (online/presencial) y promoción aplicada |
| `DimCliente` | Dimensión | Cliente y perfil demográfico (origen XML: dato semiestructurado) |
| `DimProducto` | Dimensión | Producto, categoría y subcategoría |
| `DimPromocion` | Dimensión | Promociones y porcentaje de descuento |
| `DimMotivoCompra` | Dimensión | Motivos de compra declarados |
| `PuenteVentaMotivo` | Puente | Relación pedido–motivo (un pedido puede tener varios motivos) |

## Herramientas

- SQL Server 2022 y SQL Server Management Studio 22
- Python 3 en Google Colab: Pandas, NumPy, Matplotlib y Seaborn

## Estructura del repositorio

```
SQL/
  01_creacion_dw_ventas.sql       Crea la base destino y el modelo base
  02_migracion_clientes.sql       Migra clientes
  03_migracion_productos.sql      Migra productos
  04_migracion_ventas.sql         Migra la tabla de hechos
  05_ampliacion_modelo.sql        Agrega perfil del cliente, promociones, motivos y canal
  06_validacion_migracion.sql     Compara origen vs destino y detecta inconsistencias
  07_exportar_datasets.sql        Genera los datasets para Python
NOTEBOOK/
  08_analisis_clientes.ipynb      Limpieza, estadística descriptiva y visualización
```

## Cómo reproducir el proyecto

1. Restaurar `AdventureWorks2022.bak` en SQL Server.
2. Ejecutar los scripts de la carpeta `SQL/` en orden, del 01 al 06.
3. Ejecutar el script 07 y guardar cada resultado como CSV: `ventas_detalle.csv` y `motivos_compra.csv`.
4. Abrir el notebook en Google Colab, subir los dos CSV y ejecutar todas las celdas.

## Resultados de la migración

| Tabla | Origen | Destino |
|---|---|---|
| Clientes | 19 820 | 19 820 |
| Productos | 504 | 504 |
| Líneas de venta | 121 317 | 121 317 |
| Promociones | 16 | 16 |
| Motivos de compra | 10 | 10 |
| Pedido–motivo | 27 647 | 27 647 |

## Problemas de calidad detectados

- 41 % de los clientes tiene un total de compras (`TotalPurchaseYTD`) negativo.
- Las fechas de primera compra del perfil (2001–2004) tienen un desfase de 10 años respecto a las ventas reales (2011–2014).
- Error de formato en el motivo "Television  Advertisement" (doble espacio).
- Ingreso anual registrado como texto en rangos.
- Clientes con edades atípicas (hasta 104 años).
- 4 647 pedidos online sin motivo de compra registrado.

## Equipo – Grupo 05

| Integrante | Rol |
|---|---|
| Alfredo Lorenzo Cipriano Condori Juarez | |
| Jannett Sheyla Toledo Castro | |
| Alexander Rivera del Valle | |
| Erick Luiyi Sumari Huaita | |
