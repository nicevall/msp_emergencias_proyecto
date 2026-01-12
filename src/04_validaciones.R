# ==============================================================================
# SCRIPT 04: VALIDACIONES AUTOMÁTICAS
# Proyecto: MSP Emergencias - Grupo 1
# Autores: Fabian Campoverde, Wilson Martinez, Nicolas Cevallos, Madeleine Jimenez
# ==============================================================================

# --- Cargar librerías ---
suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
})

# --- Cargar datos ---
df <- readRDS("data/processed/dataset_limpio.rds")
params <- read_csv("reports/params.csv", show_col_types = FALSE)

# Función auxiliar para obtener valor de parámetro
get_param <- function(nombre) {
  params %>% filter(parametro == nombre) %>% pull(valor)
}

# --- Contadores de validación ---
checks_total <- 0
checks_pasados <- 0
resultados <- list()

cat("🔍 Ejecutando validaciones automáticas...\n\n")

# ==============================================================================
# CHECK 1: No valores negativos
# ==============================================================================
checks_total <- checks_total + 1

check1_emergencia <- all(df$atenciones_emergencia >= 0)
check1_hosp <- all(df$hospitalizaciones >= 0)
check1_pass <- check1_emergencia && check1_hosp

if (check1_pass) {
  cat("✅ CHECK 1: No hay valores negativos\n")
  checks_pasados <- checks_pasados + 1
} else {
  cat("❌ CHECK 1: Se encontraron valores negativos\n")
  if (!check1_emergencia) cat("   - Valores negativos en atenciones_emergencia\n")
  if (!check1_hosp) cat("   - Valores negativos en hospitalizaciones\n")
}

resultados[[1]] <- list(
  check = "CHECK 1",
  descripcion = "No valores negativos en datos numéricos",
  resultado = ifelse(check1_pass, "PASS", "FAIL"),
  detalle = sprintf("Emergencias OK: %s, Hospitalizaciones OK: %s", check1_emergencia, check1_hosp)
)

# ==============================================================================
# CHECK 2: Porcentajes de triage suman 100%
# ==============================================================================
checks_total <- checks_total + 1

triage_I <- get_param("triage_nivel_I")
triage_II <- get_param("triage_nivel_II")
triage_III <- get_param("triage_nivel_III")
triage_IV <- get_param("triage_nivel_IV")
triage_V <- get_param("triage_nivel_V")

suma_triage <- triage_I + triage_II + triage_III + triage_IV + triage_V
check2_pass <- abs(suma_triage - 100) <= 0.1  # Tolerancia de 0.1%

if (check2_pass) {
  cat(sprintf("✅ CHECK 2: Porcentajes de triage suman %.1f%%\n", suma_triage))
  checks_pasados <- checks_pasados + 1
} else {
  cat(sprintf("❌ CHECK 2: Porcentajes de triage suman %.1f%% (esperado: 100%%)\n", suma_triage))
}

resultados[[2]] <- list(
  check = "CHECK 2",
  descripcion = "Distribución triage suma 100%",
  resultado = ifelse(check2_pass, "PASS", "FAIL"),
  detalle = sprintf("Suma actual: %.1f%% (tolerancia: ±0.1%%)", suma_triage)
)

# ==============================================================================
# CHECK 3: Porcentajes de tipo de examen suman 100%
# ==============================================================================
checks_total <- checks_total + 1

examen_lab <- get_param("tipo_examen_solo_lab")
examen_radio <- get_param("tipo_examen_solo_radio")
examen_ambos <- get_param("tipo_examen_ambos")

suma_examen <- examen_lab + examen_radio + examen_ambos
check3_pass <- abs(suma_examen - 100) <= 0.1

if (check3_pass) {
  cat(sprintf("✅ CHECK 3: Porcentajes de tipo de examen suman %.1f%%\n", suma_examen))
  checks_pasados <- checks_pasados + 1
} else {
  cat(sprintf("❌ CHECK 3: Porcentajes de tipo de examen suman %.1f%% (esperado: 100%%)\n", suma_examen))
}

resultados[[3]] <- list(
  check = "CHECK 3",
  descripcion = "Distribución tipo examen suma 100%",
  resultado = ifelse(check3_pass, "PASS", "FAIL"),
  detalle = sprintf("Suma actual: %.1f%% (tolerancia: ±0.1%%)", suma_examen)
)

# ==============================================================================
# CHECK 4: Tiempos de consulta en rango válido [5-60] minutos
# ==============================================================================
checks_total <- checks_total + 1

tiempo_I <- get_param("tiempo_consulta_nivel_I")
tiempo_II <- get_param("tiempo_consulta_nivel_II")
tiempo_III <- get_param("tiempo_consulta_nivel_III")
tiempo_IV_V <- get_param("tiempo_consulta_nivel_IV_V")
tiempo_fast <- get_param("tiempo_consulta_fasttrack")

tiempos_consulta <- c(tiempo_I, tiempo_II, tiempo_III, tiempo_IV_V, tiempo_fast)
check4_pass <- all(tiempos_consulta >= 5 & tiempos_consulta <= 60)

if (check4_pass) {
  cat(sprintf("✅ CHECK 4: Tiempos de consulta en rango [5-60] minutos\n"))
  checks_pasados <- checks_pasados + 1
} else {
  cat(sprintf("❌ CHECK 4: Algunos tiempos de consulta fuera del rango [5-60]\n"))
  fuera_rango <- tiempos_consulta[tiempos_consulta < 5 | tiempos_consulta > 60]
  cat(sprintf("   - Valores fuera de rango: %s\n", paste(fuera_rango, collapse = ", ")))
}

resultados[[4]] <- list(
  check = "CHECK 4",
  descripcion = "Tiempos consulta en rango [5-60] min",
  resultado = ifelse(check4_pass, "PASS", "FAIL"),
  detalle = sprintf("Rango actual: [%.1f - %.1f] min", min(tiempos_consulta), max(tiempos_consulta))
)

# ==============================================================================
# CHECK 5: Ratio de hospitalización en rango razonable [5%-15%]
# ==============================================================================
checks_total <- checks_total + 1

ratio_hosp <- get_param("ratio_hospitalizacion")
check5_pass <- ratio_hosp >= 5 && ratio_hosp <= 15

if (check5_pass) {
  cat(sprintf("✅ CHECK 5: Ratio hospitalización %.2f%% en rango [5%%-15%%]\n", ratio_hosp))
  checks_pasados <- checks_pasados + 1
} else {
  cat(sprintf("❌ CHECK 5: Ratio hospitalización %.2f%% fuera del rango esperado [5%%-15%%]\n", ratio_hosp))
}

resultados[[5]] <- list(
  check = "CHECK 5",
  descripcion = "Ratio hospitalización en rango [5%-15%]",
  resultado = ifelse(check5_pass, "PASS", "FAIL"),
  detalle = sprintf("Ratio actual: %.2f%%", ratio_hosp)
)

# ==============================================================================
# CHECK BONUS 1: Integridad temporal (no NA en atenciones)
# ==============================================================================
checks_total <- checks_total + 1

check6_pass <- all(!is.na(df$atenciones_emergencia))

if (check6_pass) {
  cat("✅ CHECK BONUS 1: Integridad temporal verificada (sin NA)\n")
  checks_pasados <- checks_pasados + 1
} else {
  na_count <- sum(is.na(df$atenciones_emergencia))
  cat(sprintf("❌ CHECK BONUS 1: Se encontraron %d valores NA en atenciones\n", na_count))
}

resultados[[6]] <- list(
  check = "CHECK BONUS 1",
  descripcion = "Integridad temporal (sin NA)",
  resultado = ifelse(check6_pass, "PASS", "FAIL"),
  detalle = sprintf("NA encontrados: %d", sum(is.na(df$atenciones_emergencia)))
)

# ==============================================================================
# CHECK BONUS 2: Consistencia de recursos (médicos)
# ==============================================================================
checks_total <- checks_total + 1

med_manana <- get_param("medicos_turno_manana")
med_tarde <- get_param("medicos_turno_tarde")
med_noche <- get_param("medicos_turno_noche")

# Lógica: turno tarde >= turno noche, turno mañana >= turno noche
check7_pass <- (med_tarde >= med_noche) && (med_manana >= med_noche)

if (check7_pass) {
  cat("✅ CHECK BONUS 2: Consistencia de recursos verificada\n")
  checks_pasados <- checks_pasados + 1
} else {
  cat("❌ CHECK BONUS 2: Inconsistencia en asignación de médicos por turno\n")
  cat(sprintf("   - Mañana: %d, Tarde: %d, Noche: %d\n", med_manana, med_tarde, med_noche))
}

resultados[[7]] <- list(
  check = "CHECK BONUS 2",
  descripcion = "Consistencia recursos (médicos por turno)",
  resultado = ifelse(check7_pass, "PASS", "FAIL"),
  detalle = sprintf("Mañana: %d, Tarde: %d, Noche: %d", med_manana, med_tarde, med_noche)
)

# ==============================================================================
# RESUMEN Y REPORTE
# ==============================================================================

cat("\n" , rep("─", 60), "\n", sep = "")
cat("📋 RESUMEN DE VALIDACIONES\n")
cat(rep("─", 60), "\n", sep = "")
cat(sprintf("Total de checks ejecutados: %d\n", checks_total))
cat(sprintf("Checks pasados: %d\n", checks_pasados))
cat(sprintf("Checks fallidos: %d\n", checks_total - checks_pasados))

if (checks_pasados == checks_total) {
  cat("\n🎉 ¡TODAS LAS VALIDACIONES PASADAS!\n")
} else {
  cat("\n⚠️ Algunas validaciones fallaron. Revisar los detalles arriba.\n")
}

# --- Guardar reporte de validación ---
reporte_df <- tibble(
  check = sapply(resultados, function(x) x$check),
  descripcion = sapply(resultados, function(x) x$descripcion),
  resultado = sapply(resultados, function(x) x$resultado),
  detalle = sapply(resultados, function(x) x$detalle)
)

write_csv(reporte_df, "reports/validation_report.csv")
cat("\n💾 Reporte guardado: reports/validation_report.csv\n")

cat("\n✅ Validaciones completadas\n")
