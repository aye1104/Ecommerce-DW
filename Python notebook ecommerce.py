import pandas as pd
import numpy as np
import pyodbc 



DRIVER = '{ODBC Driver 17 for SQL Server}' 
SERVER = 'consulta1_pandas = df_maestro.groupby(['NivelMembresia', 'CodigoMoneda']).agg(
    VentasTotalesConvertidas=('VentasTotalesConvertidas', 'sum')
).reset_index().sort_values(by=['NivelMembresia', 'VentasTotalesConvertidas'], ascending=[True, False])
print("\n--- CONSULTA 1: Ventas Totales por Nivel de Membresía y Moneda ---\n", consulta1_pandas)


# CONSULTA 2: Ganancia Promedio (en USD) por Categoría de Producto y Nivel de Membresía
# Filtro: DMON.CodigoMoneda = 'USD'
consulta2_pandas = df_maestro[df_maestro['CodigoMoneda'] == 'USD'].groupby(['Categoria', 'NivelMembresia']).agg(
    GananciaPromedio_USD=('MontoGananciaConvertidas', 'mean')
).reset_index().sort_values(by=['Categoria', 'GananciaPromedio_USD'], ascending=[True, False])
print("\n--- CONSULTA 2: Ganancia Promedio (USD) por Categoría y Membresía ---\n", consulta2_pandas)


# CONSULTA 3: Desempeño por Región (Ventas en USD) y Nivel de Membresía
# Filtro: DMON.CodigoMoneda = 'USD'
consulta3_pandas = df_maestro[df_maestro['CodigoMoneda'] == 'USD'].groupby(['Region', 'NivelMembresia']).agg(
    VentasTotales_USD=('VentasTotalesConvertidas', 'sum'),
    TotalLineasVenta=('FactKey', 'nunique') 
).reset_index().sort_values(by=['Region', 'VentasTotales_USD'], ascending=[True, False])
print("\n--- CONSULTA 3: Desempeño por Región (USD) y Nivel de Membresía ---\n", consulta3_pandas)


# CONSULTA 4: Venta Total Acumulada por Trimestre y Moneda
# Simulación de Window Function (PARTITION BY CodigoMoneda ORDER BY Anio, Trimestre)
consulta4_pandas = df_maestro.groupby(['Anio', 'Trimestre', 'CodigoMoneda']).agg(
    VentaTrimestral=('VentasTotalesConvertidas', 'sum')
).reset_index()

# Cálculo Acumulado (SUM OVER PARTITION BY)
consulta4_pandas['VentaAcumulada'] = consulta4_pandas.groupby('CodigoMoneda')['VentaTrimestral'].cumsum()

consulta4_pandas = consulta4_pandas.sort_values(by=['CodigoMoneda', 'Anio', 'Trimestre'])
print("\n--- CONSULTA 4: Venta Total Acumulada por Trimestre y Moneda ---\n", consulta4_pandas)


# CONSULTA 5: Top 5 Productos (en Cantidad) comprados por Clientes 'Oro'
# Filtro: NivelMembresia = 'Oro'
consulta5_pandas = df_maestro[df_maestro['NivelMembresia'] == 'Oro'].groupby(['NombreProducto', 'Categoria']).agg(
    TotalUnidadesVendidas=('Cantidad', 'sum')
).reset_index().sort_values(by='TotalUnidadesVendidas', ascending=False).head(5) # TOP 5
print("\n--- CONSULTA 5: Top 5 Productos (Cantidad) Clientes 'Oro' ---\n", consulta5_pandas)


# 4. GRÁFICOS
# =======================================================
print("\n\n--- GRÁFICOS ---")

# GRÁFICO 1: Ventas Totales por Nivel de Membresía y Moneda (Consulta 1)
plt.figure(figsize=(12, 6))
sns.barplot(
    x='NivelMembresia', 
    y='VentasTotalesConvertidas', 
    hue='CodigoMoneda', 
    data=consulta1_pandas,
    palette='viridis'
)
plt.title('C1: Ventas Totales Convertidas por Membresía y Moneda')
plt.xlabel('Nivel de Membresía')
plt.ylabel('Ventas Totales Convertidas')
plt.show()

# GRÁFICO 2: Ganancia Promedio (USD) por Categoría y Nivel de Membresía (Consulta 2)
plt.figure(figsize=(12, 6))
sns.barplot(
    x='Categoria', 
    y='GananciaPromedio_USD', 
    hue='NivelMembresia', 
    data=consulta2_pandas,
    palette='magma'
)
plt.title('C2: Ganancia Promedio (USD) por Categoría y Membresía')
plt.xlabel('Categoría de Producto')
plt.ylabel('Ganancia Promedio USD')
plt.show()

# GRÁFICO 3: Desempeño por Región (Ventas en USD) (Consulta 3)
plt.figure(figsize=(10, 5))
sns.barplot(
    x='Region', 
    y='VentasTotales_USD', 
    hue='NivelMembresia', 
    data=consulta3_pandas,
    palette='cividis'
)
plt.title('C3: Ventas Totales (USD) por Región y Membresía')
plt.xlabel('Región')
plt.ylabel('Ventas Totales USD')
plt.show()

# GRÁFICO 4: Venta Total Acumulada por Trimestre y Moneda (Consulta 4)
plt.figure(figsize=(12, 6))
sns.lineplot(
    x='Trimestre', 
    y='VentaAcumulada', 
    hue='CodigoMoneda', 
    data=consulta4_pandas,
    style='Anio',
    marker='o'
)
plt.title('C4: Venta Acumulada por Trimestre y Moneda')
plt.xlabel('Trimestre del Año')
plt.ylabel('Venta Acumulada')
plt.xticks(consulta4_pandas['Trimestre'].unique())
plt.show()

# GRÁFICO 5: Top 5 Productos Clientes 'Oro' (Consulta 5)
plt.figure(figsize=(10, 5))
sns.barplot(
    x='NombreProducto', 
    y='TotalUnidadesVendidas', 
    data=consulta5_pandas,
    palette='plasma'
)
plt.title('C5: Top 5 Productos comprados por Clientes Oro (Unidades)')
plt.xlabel('Producto')
plt.ylabel('Total Unidades Vendidas')
plt.xticks(rotation=15)
plt.show()' 
DATABASE = 'EcommerceDW'
CONNECTION_STRING = f'DRIVER={DRIVER};SERVER={SERVER};DATABASE={DATABASE};Trusted_Connection=yes;'


def obtener_datos_numpy():
    """
    Función que extrae los datos del DW y los prepara como un array de NumPy.
    """
    try:
        conn = pyodbc.connect(CONNECTION_STRING)
        SQL_QUERY = """
        SELECT F.Cantidad, F.MontoVentas AS Sales, F.MontoGanancia AS Profit, F.DescuentoAplicado AS Discount
        FROM DW_Fact_Ventas F;
        """
        df = pd.read_sql(SQL_QUERY, conn)
        conn.close()

        datos_analisis_df = df[['Cantidad', 'Sales', 'Profit', 'Discount']]
        print(f"Dataset cargado con éxito. Filas extraídas: {len(datos_analisis_df)}")
        
        return datos_analisis_df.values, datos_analisis_df.columns.tolist()

    except Exception as e:
        print(f"\nERROR AL OBTENER DATOS DESDE SQL SERVER: {e}")
        
        return np.array([]), []

# --------------------------------------------------------------------------------
# 2. CÁLCULOS Y PRESENTACIÓN DE RESULTADOS 
# --------------------------------------------------------------------------------

datos_numpy, columnas = obtener_datos_numpy()

if datos_numpy.size == 0:
    print("No se pudo realizar el análisis estadístico debido a un fallo en la carga de datos.")
else:
    print("\n---REALIZANDO CÁLCULOS ESTADÍSTICOS---")
    
    # 1. MÁXIMO
    maximos = np.amax(datos_numpy, axis=0)
    
    # 2. MÍNIMO
    minimos = np.amin(datos_numpy, axis=0)
    
    # 3. RANGO INTERCUARTIL (IQR)
    Q3 = np.percentile(datos_numpy, 75, axis=0)
    Q1 = np.percentile(datos_numpy, 25, axis=0)
    rango_intercuartil = Q3 - Q1
    
    # 4. DESVÍO ESTÁNDAR
    desvio_estandar = np.std(datos_numpy, axis=0)
    
    # 5. MATRIZ DE CORRELACIÓN
    matriz_correlacion = np.corrcoef(datos_numpy, rowvar=False) 

    print("\n\n#################################################")
    print("RESULTADOS DEL ANÁLISIS ESTADÍSTICO ")
    print("#################################################")

   
    print("\n--- RESUMEN ESTADÍSTICO POR VARIABLE ---")
    print("{:<20} {:<10} {:<10} {:<15} {:<15}".format(
        "VARIABLE", "MÁXIMO", "MÍNIMO", "IQR", "DESV. EST."))
    print("-" * 70)
    
    for i, col in enumerate(columnas):
        print("{:<20} {:<10.2f} {:<10.2f} {:<15.2f} {:<15.2f}".format(
            col, maximos[i], minimos[i], rango_intercuartil[i], desvio_estandar[i]))


print("\n--- 5. MATRIZ DE CORRELACIÓN ---")
print("Muestra la correlación entre las siguientes variables:")
    

df_correlacion = pd.DataFrame(matriz_correlacion, 
                                 index=columnas, 
                                 columns=columnas)
                                 
print(df_correlacion.round(3)) 