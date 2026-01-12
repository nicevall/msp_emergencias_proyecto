# Proyecto MSP Emergencias - Grupo 1

## Análisis y Parametrización de Servicios de Emergencia

**Asignatura:** Simulación de Sistemas  
**Autores:** Fabian Campoverde, Wilson Martinez, Nicolas Cevallos, Madeleine Jimenez

---

## 📋 Descripción

Este proyecto analiza datos del Ministerio de Salud Pública (MSP) de Ecuador sobre atenciones de emergencia durante el año 2020. El objetivo es parametrizar un modelo conceptual de simulación para servicios de emergencia hospitalarios.

## 📁 Estructura del Proyecto

```
msp_emergencias_proyecto/
├── 00_run_all.R              ← Script maestro (ejecuta todo)
├── README.md                  
├── data/
│   ├── raw/
│   │   └── MSP_Emergencias_2020.csv
│   └── processed/
│       ├── dataset_limpio.csv
│       ├── diccionario.csv
│       └── dataset_limpio.rds
├── src/
│   ├── 01_cargar_limpiar.R
│   ├── 02_visualizaciones.R
│   ├── 03_parametros.R
│   └── 04_validaciones.R
├── figures/
│   ├── 01_demanda_geografica.png
│   ├── 02_distribucion_atenciones.png
│   ├── 03_comparacion_provincia.png
│   ├── 04_heatmap_hora_dia.png
│   └── 05_ratio_hospitalizacion.png
└── reports/
    ├── params.csv
    ├── params.json
    ├── params_metadata.json
    └── validation_report.csv
```

## 🚀 Ejecución

### Opción 1: Ejecutar todo el pipeline
```r
source("00_run_all.R")
```

### Opción 2: Ejecutar scripts individuales
```r
source("src/01_cargar_limpiar.R")
source("src/02_visualizaciones.R")
source("src/03_parametros.R")
source("src/04_validaciones.R")
```

## 📦 Requisitos

Paquetes R necesarios:
- tidyverse
- readr
- dplyr
- ggplot2
- scales
- viridis
- jsonlite
- tidyr
- stringr

El script `00_run_all.R` instala automáticamente los paquetes faltantes.

## 📊 Dataset

**Archivo:** `MSP_Emergencias_2020.csv`  
**Filas:** 183 (localidades por cantón)  
**Columnas:** 4

| Columna | Descripción |
|---------|-------------|
| PROVINCIA | Provincia de ubicación |
| CANTÓN | Cantón de ubicación |
| Aten_ menos de 24 horas | Atenciones de emergencia (total anual) |
| Aten_hosp | Hospitalizaciones (total anual) |

**Nota importante:** Los datos son AGREGADOS por cantón, no individuales. Los parámetros granulares (horarios, triage, tiempos) se estiman usando fuentes documentadas.

## 📈 Outputs

### Visualizaciones (5 gráficos)
1. **Demanda geográfica:** Top 15 cantones por volumen
2. **Distribución de atenciones:** Histograma con densidad
3. **Comparación provincial:** Emergencias vs Hospitalizaciones
4. **Heatmap hora×día:** Patrón circadiano simulado
5. **Ratio hospitalización:** Por provincia

### Parámetros (34 total)
- 6 tasas de llegada
- 5 distribución de triage
- 6 probabilidades de exámenes
- 9 tiempos de servicio
- 6 capacidad de recursos
- 2 otros parámetros

### Validaciones (7 checks)
- No valores negativos
- Triage suma 100%
- Tipos de examen suman 100%
- Tiempos en rango válido
- Ratio hospitalización razonable
- Integridad temporal
- Consistencia de recursos

## 📚 Fuentes

- **Dataset:** MSP Ecuador - Datos Abiertos 2020
- **Sistema Triage:** Acuerdo Ministerial MSP 000005169
- **Parámetros:** Emergency Medicine Journal, Sistema Manchester
- **Referencia hospitalaria:** Hospital Eugenio Espejo, Quito

## 📝 Licencia

Proyecto académico - Universidad 2026
