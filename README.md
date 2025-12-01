## DATA WAREHOUSE DE VENTAS Y PROCESO ETL

### RESUMEN DEL PROYECTO

Este repositorio contiene todos los scripts SQL y archivos de código necesarios para construir un Data Warehouse (DW) de ventas a partir de un sistema transaccional (OLTP). El objetivo es transformar los datos operacionales en información analítica estructurada para soportar la toma de decisiones y la generación de reportes.

Tecnologías Clave: SQL (Creación de Esquemas, Consultas y ETL) y Python (Automatización y/o Análisis).

### ARQUITECTURA DEL SISTEMA

El proyecto sigue un patrón típico de Data Warehousing con dos componentes principales:
1. Sistema OLTP (Fuente de Datos): Base de datos transaccional optimizada para inserciones y actualizaciones rápidas (operaciones diarias de ventas).
2. Data Warehouse (Destino Analítico): Base de datos optimizada para consultas complejas y análisis, organizada en un modelo dimensional.

El proceso de ETL (Extract, Transform, Load) se realiza mediante scripts SQL y código Python para migrar y transformar los datos entre estos dos sistemas.

### ESTRUCTURA DEL REPOSITORIO

A continuación, se describe la función de cada archivo en el repositorio:

* 01 OLTP (1).sql: Creación del Esquema OLTP. Contiene los comandos DDL (CREATE TABLE) para definir el sistema de origen transaccional.
* 02 OLTP Inserts Datos (1).sql: Carga Inicial de Datos OLTP. Inserta un conjunto de datos base en las tablas transaccionales.
* 03 DW Creacion (1).sql: Creación del Esquema DW. Contiene los comandos DDL para el Data Warehouse (tablas de Hechos y Dimensiones).
* 04 DW ETL (1).sql: Proceso ETL (Carga Completa). Script para la extracción, transformación y carga inicial de todos los datos desde el OLTP al DW.
* 05 DW Consultas (1).sql: Consultas Analíticas. Ejemplos de consultas SQL complejas para extraer métricas de negocio del Data Warehouse.
* 06 OLTP script para insertar ventas futuras (1).sql: Simulación de Crecimiento de Datos. Script para inyectar un gran volumen de ventas futuras o simuladas en el sistema OLTP.
* 07 OLTP Insert venta nueva (1).sql: Simulación de Transacción Única. Script para insertar una única venta nueva en el OLTP, crucial para probar la carga incremental.
* 08 DW carga incremental (1).sql: Proceso de Carga Incremental. Script optimizado para mover solo los datos nuevos o modificados (delta) del OLTP al DW.
* Python notebook ecommerce.py: Script de Análisis/Automatización. Código Python utilizado para el pre-procesamiento de datos o el análisis del DW.

### GUÍA DE EJECUCIÓN (PASO A PASO)

Para replicar el entorno del proyecto, sigue los siguientes pasos en orden:

#### 1. Configuración del Sistema OLTP (Fuente)
Ejecuta estos scripts en tu motor de base de datos para configurar la fuente de datos:
1. Crear el Esquema: Ejecutar 01 OLTP (1).sql.
2. Cargar Datos Base: Ejecutar 02 OLTP Inserts Datos (1).sql.
3. (Opcional) Simular Datos Futuros: Ejecutar 06 OLTP script para insertar ventas futuras (1).sql.

#### 2. Configuración del Data Warehouse (Destino)
1. Crear el Esquema DW: Ejecutar 03 DW Creacion (1).sql.

#### 3. Ejecución del Proceso ETL
1. Carga Inicial: Ejecutar 04 DW ETL (1).sql. Esto debe poblar las tablas de Hechos y Dimensiones por primera vez.
2. Probar Carga Incremental:
    * Simula una nueva transacción en el origen: Ejecutar 07 OLTP Insert venta nueva (1).sql.
    * Ejecutar la carga incremental: Ejecutar 08 DW carga incremental (1).sql.

#### 4. Ejecución de Consultas Analíticas
1. Generar Reportes: Ejecutar 05 DW Consultas (1).sql para validar que los datos en el DW son correctos y para obtener métricas analíticas.

#### 5. Capa de Análisis
1. Ejecutar el script Python notebook ecommerce.py para realizar análisis o transformaciones adicionales de datos.

---

### PRÓXIMOS PASOS Y MEJORAS

* Orquestación: Usar herramientas como Apache Airflow para automatizar la secuencia de ejecución de los scripts.
* Optimización del DW: Analizar los planes de ejecución para aplicar índices o particionamiento.
* Documentación Adicional: Incluir un diagrama visual del Modelo Dimensional.
