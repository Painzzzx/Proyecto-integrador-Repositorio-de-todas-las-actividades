# Data Mart - Jardinería (`jardineria_dm`)

Proyecto de creación, carga (ETL) y validación de calidad de datos para el Data Mart de **Jardinería** en MySQL, diseñado bajo un esquema en estrella.

## Modelo de Datos

**Tablas de Dimensiones:**
* `dim_tiempo`
* `dim_oficina`
* `dim_empleado`
* `dim_cliente`
* `dim_producto`

**Tablas de Hechos:**
* `fact_ventas`
* `fact_pagos`

## Contenido del Repositorio

* **Script DDL y ETL:** Creación de la base de datos `jardineria_dm`, definición de tablas con llaves subrogadas (`sk_*`) y carga de datos desde `jardineria_staging`.
* **Script de Calidad de Datos:** Consultas de auditoría para validar volumetría, completitud (nulos), unicidad (duplicados), integridad referencial y reglas de negocio.

## Requisitos y Ejecución

1. Contar con **MySQL** y tener cargada previamente la base de datos `jardineria_staging`.
2. Ejecutar el script de creación y carga del Data Mart.
3. Ejecutar el script de pruebas de calidad de datos para verificar la integridad de la información.
