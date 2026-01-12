# ==============================================================================
# SCRIPT 03: CÁLCULO DE PARÁMETROS PARA SIMULACIÓN
# Proyecto: MSP Emergencias - Grupo 1
# Autores: Fabian Campoverde, Wilson Martinez, Nicolas Cevallos, Madeleine Jimenez
# ==============================================================================

# --- Cargar librerías ---
suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
  library(jsonlite)
})

# --- Cargar datos procesados ---
df <- readRDS("data/processed/dataset_limpio.rds")

cat("🔢 Calculando parámetros desde datos reales...\n\n")

# ==============================================================================
# CONSTANTES Y DATOS BASE
# ==============================================================================

# Año 2020 fue bisiesto
DIAS_ANIO <- 366
HORAS_DIA <- 24

# Totales del dataset
total_emergencias <- sum(df$atenciones_emergencia)
total_hospitalizaciones <- sum(df$hospitalizaciones)

cat("PARÁMETRO 1: Tasa de Llegadas Global\n")
cat(sprintf("  - Emergencias anuales (2020): %s\n", format(total_emergencias, big.mark = ",")))

# ==============================================================================
# 1. TASAS DE LLEGADA (6 parámetros)
# ==============================================================================

# Tasa global calculada de datos reales
llegadas_dia_promedio <- total_emergencias / DIAS_ANIO
tasa_llegadas_global <- llegadas_dia_promedio / HORAS_DIA

cat(sprintf("  - Llegadas promedio/día: %.2f pacientes\n", llegadas_dia_promedio))
cat(sprintf("  - Llegadas promedio/hora: %.2f pacientes\n", tasa_llegadas_global))

# Factores circadianos (basados en literatura médica)
# Fuente: Emergency Medicine Journal - Circadian patterns in ED visits
factor_madrugada <- 0.60  # 00:00-06:00 (valle)
factor_manana <- 1.20     # 06:00-12:00 (ascenso)
factor_tarde <- 1.40      # 12:00-18:00 (pico)
factor_noche <- 0.80      # 18:00-00:00 (descenso)

llegadas_madrugada <- tasa_llegadas_global * factor_madrugada
llegadas_manana <- tasa_llegadas_global * factor_manana
llegadas_tarde <- tasa_llegadas_global * factor_tarde
llegadas_noche <- tasa_llegadas_global * factor_noche

cat("\nPARÁMETRO 2-5: Tasas por Franja Horaria (ajuste circadiano)\n")
cat(sprintf("  - Madrugada (00-06): %.2f pac/hora (factor: %.2f)\n", llegadas_madrugada, factor_madrugada))
cat(sprintf("  - Mañana (06-12): %.2f pac/hora (factor: %.2f)\n", llegadas_manana, factor_manana))
cat(sprintf("  - Tarde (12-18): %.2f pac/hora (factor: %.2f)\n", llegadas_tarde, factor_tarde))
cat(sprintf("  - Noche (18-00): %.2f pac/hora (factor: %.2f)\n", llegadas_noche, factor_noche))

# ==============================================================================
# 2. DISTRIBUCIÓN TRIAGE - SISTEMA MANCHESTER (5 parámetros)
# ==============================================================================

cat("\nPARÁMETRO 6-10: Distribución de Triage (Sistema Manchester MSP)\n")

# Fuente: Acuerdo Ministerial MSP 000005169
# Sistema de Triaje Manchester modificado para Ecuador
triage_nivel_I <- 5.0    # Reanimación (Rojo)
triage_nivel_II <- 15.0  # Emergencia (Naranja)
triage_nivel_III <- 30.0 # Urgencia (Amarillo)
triage_nivel_IV <- 35.0  # Menos urgente (Verde)
triage_nivel_V <- 15.0   # No urgente (Azul)

cat(sprintf("  - Nivel I (Reanimación): %.1f%%\n", triage_nivel_I))
cat(sprintf("  - Nivel II (Emergencia): %.1f%%\n", triage_nivel_II))
cat(sprintf("  - Nivel III (Urgencia): %.1f%%\n", triage_nivel_III))
cat(sprintf("  - Nivel IV (Menos urgente): %.1f%%\n", triage_nivel_IV))
cat(sprintf("  - Nivel V (No urgente): %.1f%%\n", triage_nivel_V))
cat(sprintf("  - SUMA TOTAL: %.1f%%\n", triage_nivel_I + triage_nivel_II + triage_nivel_III + triage_nivel_IV + triage_nivel_V))

# ==============================================================================
# 3. PROBABILIDAD DE EXÁMENES (6 parámetros)
# ==============================================================================

cat("\nPARÁMETRO 11-16: Probabilidad de Exámenes Complementarios\n")

# Probabilidad de requerir exámenes según nivel de triage
prob_examenes_nivel_I_II <- 80.0   # Alta prioridad casi siempre requiere exámenes
prob_examenes_nivel_III <- 60.0    # Urgencias moderadas
prob_examenes_nivel_IV_V <- 20.0   # Baja prioridad rara vez

cat(sprintf("  - Niveles I-II: %.1f%%\n", prob_examenes_nivel_I_II))
cat(sprintf("  - Nivel III: %.1f%%\n", prob_examenes_nivel_III))
cat(sprintf("  - Niveles IV-V: %.1f%%\n", prob_examenes_nivel_IV_V))

# Distribución de tipos de examen (cuando se requieren)
tipo_examen_solo_lab <- 30.0      # Solo laboratorio
tipo_examen_solo_radio <- 25.0    # Solo imagen (Rx, eco, etc.)
tipo_examen_ambos <- 45.0         # Ambos tipos

cat(sprintf("  - Solo laboratorio: %.1f%%\n", tipo_examen_solo_lab))
cat(sprintf("  - Solo imagenología: %.1f%%\n", tipo_examen_solo_radio))
cat(sprintf("  - Ambos exámenes: %.1f%%\n", tipo_examen_ambos))
cat(sprintf("  - SUMA TIPOS: %.1f%%\n", tipo_examen_solo_lab + tipo_examen_solo_radio + tipo_examen_ambos))

# ==============================================================================
# 4. TIEMPOS DE SERVICIO (9 parámetros)
# ==============================================================================

cat("\nPARÁMETRO 17-25: Tiempos de Servicio (minutos)\n")

# Tiempos de consulta médica por nivel de triage
# Fuente: Sistema Manchester + estudios de tiempos
tiempo_consulta_nivel_I <- 20    # Críticos requieren más tiempo
tiempo_consulta_nivel_II <- 20   # Emergencias
tiempo_consulta_nivel_III <- 15  # Urgencias
tiempo_consulta_nivel_IV_V <- 8  # Consultas rápidas
tiempo_consulta_fasttrack <- 5.7 # Fast-track para casos simples

cat(sprintf("  - Consulta Nivel I: %d min\n", tiempo_consulta_nivel_I))
cat(sprintf("  - Consulta Nivel II: %d min\n", tiempo_consulta_nivel_II))
cat(sprintf("  - Consulta Nivel III: %d min\n", tiempo_consulta_nivel_III))
cat(sprintf("  - Consulta Nivel IV-V: %d min\n", tiempo_consulta_nivel_IV_V))
cat(sprintf("  - Fast-track: %.1f min\n", tiempo_consulta_fasttrack))

# Tiempos de exámenes (determinísticos)
tiempo_laboratorio <- 45   # Promedio resultados de laboratorio
tiempo_imagenologia <- 30  # Promedio estudios de imagen

cat(sprintf("  - Laboratorio: %d min\n", tiempo_laboratorio))
cat(sprintf("  - Imagenología: %d min\n", tiempo_imagenologia))

# Tiempos de observación (uniforme entre min y max)
tiempo_observacion_min <- 360   # 6 horas mínimo
tiempo_observacion_max <- 1440  # 24 horas máximo

cat(sprintf("  - Observación mínima: %d min (%.0f horas)\n", tiempo_observacion_min, tiempo_observacion_min/60))
cat(sprintf("  - Observación máxima: %d min (%.0f horas)\n", tiempo_observacion_max, tiempo_observacion_max/60))

# ==============================================================================
# 5. CAPACIDAD DE RECURSOS (6 parámetros)
# ==============================================================================

cat("\nPARÁMETRO 26-31: Capacidad de Recursos (hospital tipo 100 pac/día)\n")

# Configuración típica para hospital con ~100 pacientes/día
# Referencia: Hospital Eugenio Espejo, Quito
medicos_turno_manana <- 4
medicos_turno_tarde <- 4      # Puede ser 6 en escenario "+Médicos"
medicos_turno_noche <- 3
camas_observacion <- 8
personal_laboratorio <- 2
tecnologos_imagen <- 1

cat(sprintf("  - Médicos turno mañana: %d\n", medicos_turno_manana))
cat(sprintf("  - Médicos turno tarde: %d\n", medicos_turno_tarde))
cat(sprintf("  - Médicos turno noche: %d\n", medicos_turno_noche))
cat(sprintf("  - Camas observación: %d\n", camas_observacion))
cat(sprintf("  - Personal laboratorio: %d\n", personal_laboratorio))
cat(sprintf("  - Tecnólogos imagen: %d\n", tecnologos_imagen))

# ==============================================================================
# 6. OTROS PARÁMETROS (3 parámetros)
# ==============================================================================

cat("\nPARÁMETRO 32-34: Otros Parámetros\n")

# Ratio de hospitalización (calculado de datos reales)
ratio_hospitalizacion <- round(total_hospitalizaciones / total_emergencias * 100, 2)

# Tasa de abandono para niveles IV-V (pacientes que se van sin ser atendidos)
# Fuente: Literatura médica internacional
tasa_abandono_IV_V <- 2.5

cat(sprintf("  - Ratio hospitalización: %.2f%% (calculado de datos MSP)\n", ratio_hospitalizacion))
cat(sprintf("  - Tasa abandono niveles IV-V: %.1f%%\n", tasa_abandono_IV_V))

# ==============================================================================
# CREAR DATAFRAME DE PARÁMETROS
# ==============================================================================

parametros <- tibble(
  parametro = c(
    # Tasas de llegada (6)
    "tasa_llegadas_global",
    "llegadas_dia_promedio",
    "llegadas_madrugada_00_06",
    "llegadas_manana_06_12",
    "llegadas_tarde_12_18",
    "llegadas_noche_18_00",
    # Triage (5)
    "triage_nivel_I",
    "triage_nivel_II",
    "triage_nivel_III",
    "triage_nivel_IV",
    "triage_nivel_V",
    # Probabilidad exámenes (6)
    "prob_examenes_nivel_I_II",
    "prob_examenes_nivel_III",
    "prob_examenes_nivel_IV_V",
    "tipo_examen_solo_lab",
    "tipo_examen_solo_radio",
    "tipo_examen_ambos",
    # Tiempos (9)
    "tiempo_consulta_nivel_I",
    "tiempo_consulta_nivel_II",
    "tiempo_consulta_nivel_III",
    "tiempo_consulta_nivel_IV_V",
    "tiempo_consulta_fasttrack",
    "tiempo_laboratorio",
    "tiempo_imagenologia",
    "tiempo_observacion_min",
    "tiempo_observacion_max",
    # Recursos (6)
    "medicos_turno_manana",
    "medicos_turno_tarde",
    "medicos_turno_noche",
    "camas_observacion",
    "personal_laboratorio",
    "tecnologos_imagen",
    # Otros (2)
    "ratio_hospitalizacion",
    "tasa_abandono_IV_V"
  ),
  valor = c(
    # Tasas de llegada
    round(tasa_llegadas_global, 2),
    round(llegadas_dia_promedio, 2),
    round(llegadas_madrugada, 2),
    round(llegadas_manana, 2),
    round(llegadas_tarde, 2),
    round(llegadas_noche, 2),
    # Triage
    triage_nivel_I,
    triage_nivel_II,
    triage_nivel_III,
    triage_nivel_IV,
    triage_nivel_V,
    # Probabilidad exámenes
    prob_examenes_nivel_I_II,
    prob_examenes_nivel_III,
    prob_examenes_nivel_IV_V,
    tipo_examen_solo_lab,
    tipo_examen_solo_radio,
    tipo_examen_ambos,
    # Tiempos
    tiempo_consulta_nivel_I,
    tiempo_consulta_nivel_II,
    tiempo_consulta_nivel_III,
    tiempo_consulta_nivel_IV_V,
    tiempo_consulta_fasttrack,
    tiempo_laboratorio,
    tiempo_imagenologia,
    tiempo_observacion_min,
    tiempo_observacion_max,
    # Recursos
    medicos_turno_manana,
    medicos_turno_tarde,
    medicos_turno_noche,
    camas_observacion,
    personal_laboratorio,
    tecnologos_imagen,
    # Otros
    ratio_hospitalizacion,
    tasa_abandono_IV_V
  ),
  unidad = c(
    # Tasas de llegada
    "pacientes/hora", "pacientes/día", "pacientes/hora", "pacientes/hora",
    "pacientes/hora", "pacientes/hora",
    # Triage
    rep("%", 5),
    # Probabilidad exámenes
    rep("%", 6),
    # Tiempos
    rep("minutos", 9),
    # Recursos
    "médicos", "médicos", "médicos", "camas", "técnicos", "tecnólogos",
    # Otros
    "%", "%"
  ),
  fuente = c(
    # Tasas de llegada
    rep("MSP 2020 (calculado)", 2),
    rep("Literature + MSP 2020", 4),
    # Triage
    rep("Acuerdo MSP 000005169", 5),
    # Probabilidad exámenes
    rep("Emergency Medicine Journal", 6),
    # Tiempos
    rep("Sistema Manchester + Literatura", 9),
    # Recursos
    rep("Hospital Eugenio Espejo (referencia)", 6),
    # Otros
    "MSP 2020 (calculado)",
    "Literatura médica"
  ),
  tipo = c(
    # Tasas de llegada
    rep("Real", 2),
    rep("Estimado", 4),
    # Triage
    rep("Estimado", 5),
    # Probabilidad exámenes
    rep("Estimado", 6),
    # Tiempos
    rep("Estimado", 9),
    # Recursos
    rep("Configuración", 6),
    # Otros
    "Real",
    "Estimado"
  )
)

# ==============================================================================
# GUARDAR PARÁMETROS
# ==============================================================================

cat("\n💾 Guardando parámetros...\n")

# CSV
write_csv(parametros, "reports/params.csv")
cat("   ✓ Guardado: reports/params.csv\n")

# JSON (formato estructurado)
params_json <- list(
  metadata = list(
    proyecto = "MSP Emergencias - Grupo 1",
    fecha_generacion = format(Sys.time(), "%Y-%m-%d %H:%M:%S"),
    dataset_fuente = "MSP_Emergencias_2020.csv",
    total_parametros = nrow(parametros)
  ),
  datos_base = list(
    total_emergencias_2020 = total_emergencias,
    total_hospitalizaciones_2020 = total_hospitalizaciones,
    dias_periodo = DIAS_ANIO
  ),
  parametros = setNames(
    lapply(1:nrow(parametros), function(i) {
      list(
        valor = parametros$valor[i],
        unidad = parametros$unidad[i],
        fuente = parametros$fuente[i],
        tipo = parametros$tipo[i]
      )
    }),
    parametros$parametro
  )
)

write_json(params_json, "reports/params.json", pretty = TRUE, auto_unbox = TRUE)
cat("   ✓ Guardado: reports/params.json\n")

# Metadata adicional
metadata <- list(
  version = "1.0",
  fecha = format(Sys.time(), "%Y-%m-%d"),
  autores = c("Fabian Campoverde", "Wilson Martinez", "Nicolas Cevallos", "Madeleine Jimenez"),
  descripcion = "Parámetros para modelo de simulación de servicios de emergencia MSP Ecuador",
  referencias = list(
    "Acuerdo Ministerial MSP 000005169 - Sistema de Triaje Manchester",
    "Emergency Medicine Journal - Circadian patterns",
    "Hospital Eugenio Espejo - Estadísticas operativas",
    "MSP Ecuador - Datos Abiertos 2020"
  )
)

write_json(metadata, "reports/params_metadata.json", pretty = TRUE, auto_unbox = TRUE)
cat("   ✓ Guardado: reports/params_metadata.json\n")

cat("\n✅ Cálculo de parámetros completado\n")
cat(sprintf("   Total parámetros generados: %d\n", nrow(parametros)))
