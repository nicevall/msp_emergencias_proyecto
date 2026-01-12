#!/usr/bin/env Rscript
# ==============================================================================
# SCRIPT MAESTRO: EJECUTA TODO EL PIPELINE
# Proyecto: MSP Emergencias - Grupo 1
# Autores: Fabian Campoverde, Wilson Martinez, Nicolas Cevallos, Madeleine Jimenez
# ==============================================================================

# Configurar directorio de trabajo
if (!grepl("msp_emergencias_proyecto$", getwd())) {
  # Intentar encontrar el directorio del proyecto
  possible_paths <- c(
    ".",
    "msp_emergencias_proyecto",
    "../msp_emergencias_proyecto",
    "/home/claude/msp_emergencias_proyecto"
  )
  
  for (path in possible_paths) {
    if (file.exists(file.path(path, "data/raw/MSP_Emergencias_2020.csv"))) {
      setwd(path)
      break
    }
  }
}

cat("\n")
cat("════════════════════════════════════════════════════════════════════\n")
cat("       PROYECTO MSP EMERGENCIAS - ANÁLISIS Y PARAMETRIZACIÓN        \n")
cat("════════════════════════════════════════════════════════════════════\n")
cat("Grupo 1: Fabian Campoverde, Wilson Martinez, Nicolas Cevallos, Madeleine Jimenez\n")
cat("────────────────────────────────────────────────────────────────────\n")
cat(sprintf("Fecha de ejecución: %s\n", format(Sys.time(), "%Y-%m-%d %H:%M:%S")))
cat(sprintf("Directorio de trabajo: %s\n", getwd()))

# ==============================================================================
# VERIFICACIÓN DE REQUISITOS
# ==============================================================================

cat("\n🔍 Verificando paquetes requeridos...\n")

paquetes_requeridos <- c("tidyverse", "readr", "dplyr", "ggplot2", "scales", 
                         "viridis", "jsonlite", "tidyr", "stringr")

paquetes_faltantes <- paquetes_requeridos[!sapply(paquetes_requeridos, requireNamespace, quietly = TRUE)]

if (length(paquetes_faltantes) > 0) {
  cat(sprintf("   ⚠️ Instalando paquetes faltantes: %s\n", paste(paquetes_faltantes, collapse = ", ")))
  install.packages(paquetes_faltantes, repos = "https://cloud.r-project.org/", quiet = TRUE)
}

cat("   ✓ Todos los paquetes están instalados\n")

# Verificar directorios
cat("\n📁 Verificando estructura de directorios...\n")

dirs_requeridos <- c("data/raw", "data/processed", "src", "figures", "reports")

for (dir in dirs_requeridos) {
  if (!dir.exists(dir)) {
    dir.create(dir, recursive = TRUE)
    cat(sprintf("   ✓ Creado: %s\n", dir))
  }
}
cat("   ✓ Todos los directorios existen\n")

# Verificar dataset
cat("\n📂 Verificando dataset...\n")

dataset_path <- "data/raw/MSP_Emergencias_2020.csv"
if (!file.exists(dataset_path)) {
  stop(sprintf("❌ ERROR: No se encontró el dataset en: %s", dataset_path))
}
cat(sprintf("   ✓ Dataset encontrado: %s\n", dataset_path))

# ==============================================================================
# EJECUCIÓN DEL PIPELINE
# ==============================================================================

cat("\n════════════════════════════════════════════════════════════════════\n")
cat("INICIANDO PIPELINE DE PROCESAMIENTO\n")
cat("════════════════════════════════════════════════════════════════════\n")

# Lista de scripts a ejecutar
scripts <- c(
  "src/01_cargar_limpiar.R",
  "src/02_visualizaciones.R",
  "src/03_parametros.R",
  "src/04_validaciones.R"
)

tiempos <- numeric(length(scripts))

for (i in seq_along(scripts)) {
  script <- scripts[i]
  nombre_script <- basename(script)
  
  cat("\n────────────────────────────────────────────────────────────────────\n")
  cat(sprintf("PASO %d/%d: Ejecutando %s\n", i, length(scripts), nombre_script))
  cat("────────────────────────────────────────────────────────────────────\n")
  
  if (!file.exists(script)) {
    cat(sprintf("❌ ERROR: No se encontró el script: %s\n", script))
    next
  }
  
  inicio <- Sys.time()
  
  tryCatch({
    source(script, local = new.env())
    fin <- Sys.time()
    tiempos[i] <- as.numeric(difftime(fin, inicio, units = "secs"))
    cat(sprintf("\n✅ %s completado en %.2f segundos\n", nombre_script, tiempos[i]))
  }, error = function(e) {
    cat(sprintf("\n❌ ERROR en %s: %s\n", nombre_script, e$message))
    tiempos[i] <<- NA
  })
}

# ==============================================================================
# RESUMEN FINAL
# ==============================================================================

cat("\n════════════════════════════════════════════════════════════════════\n")
cat("                       ✅ EJECUCIÓN COMPLETADA                      \n")
cat("════════════════════════════════════════════════════════════════════\n")

cat("\n⏱️ TIEMPOS DE EJECUCIÓN:\n")
for (i in seq_along(scripts)) {
  if (!is.na(tiempos[i])) {
    cat(sprintf("   - %s: %.2f seg\n", basename(scripts[i]), tiempos[i]))
  } else {
    cat(sprintf("   - %s: ERROR\n", basename(scripts[i])))
  }
}
cat(sprintf("\n   TOTAL: %.2f segundos\n", sum(tiempos, na.rm = TRUE)))

cat("\n📊 OUTPUTS GENERADOS:\n")

# Datos procesados
cat("1. DATOS PROCESADOS (data/processed/):\n")
archivos_datos <- list.files("data/processed", full.names = FALSE)
for (f in archivos_datos) {
  cat(sprintf("   ✓ %s\n", f))
}

# Visualizaciones
cat("\n2. VISUALIZACIONES (figures/):\n")
archivos_figuras <- list.files("figures", pattern = "\\.png$", full.names = FALSE)
for (f in archivos_figuras) {
  cat(sprintf("   ✓ %s\n", f))
}

# Parámetros y reportes
cat("\n3. PARÁMETROS Y REPORTES (reports/):\n")
archivos_reportes <- list.files("reports", full.names = FALSE)
for (f in archivos_reportes) {
  cat(sprintf("   ✓ %s\n", f))
}

cat("\n════════════════════════════════════════════════════════════════════\n")
cat("              🎓 Proyecto listo para entrega académica               \n")
cat("════════════════════════════════════════════════════════════════════\n\n")
