# ==============================================================================
# SCRIPT 01: CARGA Y LIMPIEZA DE DATOS
# Proyecto: MSP Emergencias - Grupo 1
# Autores: Fabian Campoverde, Wilson Martinez, Nicolas Cevallos, Madeleine Jimenez
# ==============================================================================

# --- Cargar librerías ---
suppressPackageStartupMessages({
  library(readr)
  library(dplyr)
  library(stringr)
  library(tidyr)
})

cat("📂 Cargando dataset MSP_Emergencias_2020.csv...\n")

# --- Cargar datos ---
df_raw <- read_delim(
  "data/raw/MSP_Emergencias_2020.csv",
  delim = ";",
  locale = locale(encoding = "ISO-8859-1"),
  col_types = cols(
    PROVINCIA = col_character(),
    `CANTÓN` = col_character(),
    `Aten_ menos de 24 horas` = col_integer(),
    Aten_hosp = col_integer()
  ),
  show_col_types = FALSE
)

cat(sprintf("   ✓ Cargadas %d filas y %d columnas\n", nrow(df_raw), ncol(df_raw)))

# --- Limpieza y transformación ---
cat("\n🧹 Aplicando transformaciones de limpieza...\n")

df_limpio <- df_raw %>%
  # Renombrar columnas para facilitar el trabajo
  rename(
    provincia = PROVINCIA,
    canton = `CANTÓN`,
    atenciones_emergencia = `Aten_ menos de 24 horas`,
    hospitalizaciones = Aten_hosp
  ) %>%
  # Limpiar texto
  mutate(
    provincia = str_to_title(str_trim(provincia)),
    canton = str_to_title(str_trim(canton))
  ) %>%
  # Reemplazar NA por 0 en columnas numéricas
  mutate(
    atenciones_emergencia = ifelse(is.na(atenciones_emergencia), 0, atenciones_emergencia),
    hospitalizaciones = ifelse(is.na(hospitalizaciones), 0, hospitalizaciones)
  ) %>%
  # Calcular métricas derivadas
  mutate(
    total_atenciones = atenciones_emergencia + hospitalizaciones,
    ratio_hospitalizacion = ifelse(
      atenciones_emergencia > 0,
      round(hospitalizaciones / atenciones_emergencia * 100, 2),
      0
    ),
    # Clasificación por volumen
    categoria_volumen = case_when(
      atenciones_emergencia >= 50000 ~ "Alto",
      atenciones_emergencia >= 10000 ~ "Medio",
      atenciones_emergencia >= 1000 ~ "Bajo",
      TRUE ~ "Muy bajo"
    )
  ) %>%
  # Ordenar por provincia y cantón
  arrange(provincia, canton)

cat("   ✓ Columnas renombradas y estandarizadas\n")
cat("   ✓ Valores NA reemplazados por 0\n")
cat("   ✓ Métricas derivadas calculadas (ratio_hospitalizacion, categoria_volumen)\n")

# --- Estadísticas del dataset limpio ---
cat("\n📊 Estadísticas del dataset limpio:\n")
cat(sprintf("   - Total localidades: %d\n", nrow(df_limpio)))
cat(sprintf("   - Total provincias únicas: %d\n", n_distinct(df_limpio$provincia)))
cat(sprintf("   - Total cantones únicos: %d\n", n_distinct(df_limpio$canton)))
cat(sprintf("   - Total atenciones emergencia 2020: %s\n", format(sum(df_limpio$atenciones_emergencia), big.mark = ",")))
cat(sprintf("   - Total hospitalizaciones 2020: %s\n", format(sum(df_limpio$hospitalizaciones), big.mark = ",")))
cat(sprintf("   - Ratio hospitalización nacional: %.2f%%\n", 
            sum(df_limpio$hospitalizaciones) / sum(df_limpio$atenciones_emergencia) * 100))

# --- Guardar dataset limpio ---
cat("\n💾 Guardando archivos procesados...\n")

# CSV
write_csv(df_limpio, "data/processed/dataset_limpio.csv")
cat("   ✓ Guardado: data/processed/dataset_limpio.csv\n")

# RDS (para preservar tipos de datos)
saveRDS(df_limpio, "data/processed/dataset_limpio.rds")
cat("   ✓ Guardado: data/processed/dataset_limpio.rds\n")

# --- Crear diccionario de datos ---
diccionario <- tibble(
  variable = c("provincia", "canton", "atenciones_emergencia", "hospitalizaciones", 
               "total_atenciones", "ratio_hospitalizacion", "categoria_volumen"),
  tipo = c("texto", "texto", "entero", "entero", "entero", "decimal", "texto"),
  unidad = c("NA", "NA", "pacientes/año", "pacientes/año", "pacientes/año", "porcentaje", "categoría"),
  descripcion = c(
    "Provincia de ubicación del establecimiento",
    "Cantón de ubicación del establecimiento",
    "Total de atenciones de emergencia con menos de 24 horas (año 2020)",
    "Total de atenciones que requirieron hospitalización (año 2020)",
    "Suma de atenciones de emergencia + hospitalizaciones",
    "Porcentaje de atenciones que requirieron hospitalización",
    "Clasificación por volumen: Alto (≥50k), Medio (10k-50k), Bajo (1k-10k), Muy bajo (<1k)"
  ),
  fuente = rep("MSP Ecuador - Datos abiertos 2020", 7)
)

write_csv(diccionario, "data/processed/diccionario.csv")
cat("   ✓ Guardado: data/processed/diccionario.csv\n")

cat("\n✅ Limpieza completada exitosamente\n")
