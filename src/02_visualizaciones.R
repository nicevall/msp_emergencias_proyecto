# ==============================================================================
# SCRIPT 02: VISUALIZACIONES
# Proyecto: MSP Emergencias - Grupo 1
# Autores: Fabian Campoverde, Wilson Martinez, Nicolas Cevallos, Madeleine Jimenez
# ==============================================================================

# --- Cargar librerías ---
suppressPackageStartupMessages({
  library(dplyr)
  library(ggplot2)
  library(scales)
  library(viridis)
  library(tidyr)
})

# --- Cargar datos procesados ---
df <- readRDS("data/processed/dataset_limpio.rds")

# Configuración global de tema
theme_msp <- theme_minimal(base_size = 12) +
  theme(
    plot.title = element_text(face = "bold", size = 14, hjust = 0),
    plot.subtitle = element_text(color = "gray40", size = 10),
    plot.caption = element_text(color = "gray50", size = 8, hjust = 0),
    panel.grid.minor = element_blank(),
    legend.position = "bottom"
  )

# ==============================================================================
# GRÁFICO 1: DEMANDA GEOGRÁFICA (Top 15 cantones)
# ==============================================================================
cat("📊 Generando Gráfico 1: Demanda Geográfica...\n")

top_cantones <- df %>%
  arrange(desc(atenciones_emergencia)) %>%
  head(15) %>%
  mutate(
    etiqueta = paste0(canton, " (", provincia, ")"),
    etiqueta = factor(etiqueta, levels = rev(etiqueta))
  )

g1 <- ggplot(top_cantones, aes(x = atenciones_emergencia, y = etiqueta, fill = provincia)) +
  geom_col(show.legend = FALSE) +
  geom_text(aes(label = format(atenciones_emergencia, big.mark = ",")), 
            hjust = -0.1, size = 3) +
  scale_x_continuous(labels = comma, expand = expansion(mult = c(0, 0.15))) +
  scale_fill_viridis_d(option = "turbo") +
  labs(
    title = "Top 15 Cantones por Atenciones de Emergencia",
    subtitle = "Total de atenciones en 2020 (menos de 24 horas)",
    x = "Total de Atenciones",
    y = NULL,
    caption = "Fuente: MSP Ecuador - Datos Abiertos 2020"
  ) +
  theme_msp

ggsave("figures/01_demanda_geografica.png", g1, width = 10, height = 7, dpi = 300)
cat("   ✓ Guardado: figures/01_demanda_geografica.png\n")

# ==============================================================================
# GRÁFICO 2: DISTRIBUCIÓN DE ATENCIONES (Histograma)
# ==============================================================================
cat("📊 Generando Gráfico 2: Distribución de Atenciones...\n")

df_hist <- df %>% filter(atenciones_emergencia > 0)

media_aten <- mean(df_hist$atenciones_emergencia)
mediana_aten <- median(df_hist$atenciones_emergencia)

g2 <- ggplot(df_hist, aes(x = atenciones_emergencia)) +
  geom_histogram(aes(y = after_stat(density)), bins = 30, fill = "#3498db", 
                 color = "white", alpha = 0.7) +
  geom_density(color = "#e74c3c", linewidth = 1) +
  geom_vline(aes(xintercept = media_aten, color = "Media"), 
             linetype = "dashed", linewidth = 1) +
  geom_vline(aes(xintercept = mediana_aten, color = "Mediana"), 
             linetype = "dashed", linewidth = 1) +
  scale_x_continuous(labels = comma, trans = "log10") +
  scale_color_manual(name = "Estadísticos", 
                     values = c("Media" = "#e74c3c", "Mediana" = "#2ecc71")) +
  labs(
    title = "Distribución de Atenciones de Emergencia por Localidad",
    subtitle = sprintf("Media: %s | Mediana: %s (escala logarítmica)", 
                       format(round(media_aten), big.mark = ","),
                       format(round(mediana_aten), big.mark = ",")),
    x = "Atenciones de Emergencia (escala log)",
    y = "Densidad",
    caption = "Fuente: MSP Ecuador - Datos Abiertos 2020 | Nota: Excluidas localidades con 0 atenciones"
  ) +
  theme_msp +
  theme(legend.position = "top")

ggsave("figures/02_distribucion_atenciones.png", g2, width = 10, height = 6, dpi = 300)
cat("   ✓ Guardado: figures/02_distribucion_atenciones.png\n")

# ==============================================================================
# GRÁFICO 3: COMPARACIÓN POR PROVINCIA (Barras agrupadas)
# ==============================================================================
cat("📊 Generando Gráfico 3: Comparación por Provincia...\n")

df_provincia <- df %>%
  group_by(provincia) %>%
  summarise(
    Emergencia = sum(atenciones_emergencia),
    Hospitalización = sum(hospitalizaciones),
    .groups = "drop"
  ) %>%
  arrange(desc(Emergencia)) %>%
  head(10) %>%
  pivot_longer(cols = c(Emergencia, Hospitalización), 
               names_to = "tipo", values_to = "total") %>%
  mutate(provincia = factor(provincia, levels = unique(provincia)))

g3 <- ggplot(df_provincia, aes(x = provincia, y = total, fill = tipo)) +
  geom_col(position = "dodge", width = 0.7) +
  geom_text(aes(label = format(total, big.mark = ",")), 
            position = position_dodge(width = 0.7), vjust = -0.3, size = 2.5) +
  scale_y_continuous(labels = comma, expand = expansion(mult = c(0, 0.15))) +
  scale_fill_manual(values = c("Emergencia" = "#3498db", "Hospitalización" = "#e74c3c")) +
  labs(
    title = "Top 10 Provincias: Emergencias vs Hospitalizaciones",
    subtitle = "Comparación de tipos de atención por provincia (2020)",
    x = NULL,
    y = "Total de Atenciones",
    fill = "Tipo de Atención",
    caption = "Fuente: MSP Ecuador - Datos Abiertos 2020"
  ) +
  theme_msp +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))

ggsave("figures/03_comparacion_provincia.png", g3, width = 10, height = 7, dpi = 300)
cat("   ✓ Guardado: figures/03_comparacion_provincia.png\n")

# ==============================================================================
# GRÁFICO 4: HEATMAP HORA × DÍA (Patrón simulado)
# ==============================================================================
cat("📊 Generando Gráfico 4: Heatmap Hora × Día...\n")

# Crear patrón circadiano simulado basado en literatura médica
# El dataset NO contiene datos horarios - esto es una ESTIMACIÓN
horas <- 0:23
dias <- c("Lunes", "Martes", "Miércoles", "Jueves", "Viernes", "Sábado", "Domingo")

# Patrón circadiano típico de emergencias (normalizado 0-1)
patron_hora <- c(
  # 00-05: Valle nocturno
  0.05, 0.04, 0.03, 0.03, 0.04, 0.06,
  # 06-11: Ascenso matutino
  0.15, 0.35, 0.55, 0.70, 0.80, 0.85,
  # 12-17: Pico vespertino
  0.75, 0.85, 0.90, 0.95, 1.00, 0.90,
  # 18-23: Descenso nocturno
  0.80, 0.65, 0.50, 0.35, 0.20, 0.10
)

# Factor de ajuste por día (fin de semana ligeramente mayor)
factor_dia <- c(1.0, 1.0, 1.0, 1.0, 1.05, 1.15, 1.10)

# Crear grid completo
df_heatmap <- expand.grid(
  hora = horas,
  dia = dias
) %>%
  mutate(
    dia = factor(dia, levels = dias),
    dia_num = as.numeric(dia),
    llegadas = patron_hora[hora + 1] * factor_dia[dia_num]
  )

g4 <- ggplot(df_heatmap, aes(x = hora, y = dia, fill = llegadas)) +
  geom_tile(color = "white", linewidth = 0.3) +
  scale_fill_viridis(option = "plasma", name = "Intensidad\n(normalizada)") +
  scale_x_continuous(breaks = seq(0, 23, 2), expand = c(0, 0)) +
  labs(
    title = "Patrón de Llegadas por Hora y Día de la Semana",
    subtitle = "Distribución circadiana típica de servicios de emergencia",
    x = "Hora del Día",
    y = NULL,
    caption = "⚠️ PATRÓN SIMULADO - El dataset MSP 2020 no contiene datos horarios\nBasado en: Emergency Medicine Journal & Sistema Manchester MSP"
  ) +
  theme_msp +
  theme(
    panel.grid = element_blank(),
    plot.caption = element_text(color = "#c0392b", face = "italic")
  )

ggsave("figures/04_heatmap_hora_dia.png", g4, width = 11, height = 6, dpi = 300)
cat("   ✓ Guardado: figures/04_heatmap_hora_dia.png\n")

# ==============================================================================
# GRÁFICO 5: RATIO DE HOSPITALIZACIÓN POR PROVINCIA
# ==============================================================================
cat("📊 Generando Gráfico 5: Ratio de Hospitalización...\n")

df_ratio <- df %>%
  group_by(provincia) %>%
  summarise(
    total_emergencia = sum(atenciones_emergencia),
    total_hosp = sum(hospitalizaciones),
    ratio = total_hosp / total_emergencia * 100,
    .groups = "drop"
  ) %>%
  filter(total_emergencia > 1000) %>%  # Excluir provincias con muy pocos datos
  arrange(desc(ratio)) %>%
  head(15) %>%
  mutate(provincia = factor(provincia, levels = rev(provincia)))

g5 <- ggplot(df_ratio, aes(x = ratio, y = provincia, fill = ratio)) +
  geom_col(show.legend = FALSE) +
  geom_text(aes(label = sprintf("%.1f%%", ratio)), hjust = -0.1, size = 3.5) +
  scale_x_continuous(expand = expansion(mult = c(0, 0.15))) +
  scale_fill_viridis(option = "magma", direction = -1) +
  labs(
    title = "Ratio de Hospitalización por Provincia",
    subtitle = "Porcentaje de atenciones de emergencia que requirieron hospitalización",
    x = "Ratio de Hospitalización (%)",
    y = NULL,
    caption = "Fuente: MSP Ecuador - Datos Abiertos 2020 | Nota: Solo provincias con >1,000 atenciones"
  ) +
  theme_msp

ggsave("figures/05_ratio_hospitalizacion.png", g5, width = 10, height = 7, dpi = 300)
cat("   ✓ Guardado: figures/05_ratio_hospitalizacion.png\n")

cat("\n✅ Todas las visualizaciones generadas exitosamente\n")
cat(sprintf("   Total de gráficos: 5\n"))
cat(sprintf("   Ubicación: figures/\n"))
