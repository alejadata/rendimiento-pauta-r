# 2. Evolucion semanal del costo por lead y del ROAS por plataforma.
source("scripts/00_funciones.R")

pauta <- leer_pauta()

# Bloques de 7 días contados hacia atrás desde la última fecha,
# para que la semana más reciente siempre esté completa.
atras <- as.integer(max(pauta$fecha) - pauta$fecha) %/% 7
pauta$semana <- max(pauta$fecha) - 7 * atras - 6
pauta <- pauta[pauta$semana >= min(pauta$fecha), ]

s <- agregar_metricas(totalizar(pauta, c("semana", "plataforma", "objetivo")))
s <- s[order(s$objetivo, s$plataforma, s$semana), ]

cat("Últimas 4 semanas\n")
print(s[s$semana > max(s$semana) - 28,
        c("semana", "plataforma", "objetivo", "costo_usd", "conversiones", "cpa_usd", "roas")],
      row.names = FALSE)

dibujar <- function(datos, columna, titulo, eje) {
  colores <- c("Google Ads" = "grey25", "Meta Ads" = "#FF4E1B")
  plot(range(datos$semana), c(0, max(datos[[columna]], na.rm = TRUE) * 1.15), type = "n",
       xlab = "Semana que inicia", ylab = eje, main = titulo, xaxt = "n")
  marcas <- sort(unique(datos$semana))
  axis.Date(1, at = marcas[seq(1, length(marcas), 2)], format = "%d/%m")
  for (p in names(colores)) {
    x <- datos[datos$plataforma == p, ]
    lines(x$semana, x[[columna]], col = colores[p], lwd = 2, type = "o", pch = 16)
  }
  legend("bottomleft", names(colores), col = colores, lwd = 2, bty = "n")
}

dir.create("salidas", showWarnings = FALSE)
png("salidas/02_tendencia_semanal.png", width = 1200, height = 520, res = 120)
par(mfrow = c(1, 2), mar = c(4, 4, 3, 1))
dibujar(s[s$objetivo == "leads", ], "cpa_usd", "Costo por lead", "USD")
dibujar(s[s$objetivo == "ventas", ], "roas", "ROAS", "Ingresos / inversión")
invisible(dev.off())

guardar_tabla(s, "02_tendencia_semanal.csv")
