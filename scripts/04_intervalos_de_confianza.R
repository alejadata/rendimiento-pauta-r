# 4. Cuánta certeza hay detrás de cada CPA y ROAS (remuestreo bootstrap de días).
source("scripts/00_funciones.R")

set.seed(123)
repeticiones <- 5000

pauta <- leer_pauta()
pauta <- pauta[pauta$fecha > max(pauta$fecha) - 28, ]
cat("Últimos 28 días. Intervalos del 95 %.\n\n")

intervalo <- function(d) {
  esventas <- d$objetivo[1] == "ventas"
  sims <- replicate(repeticiones, {
    i <- sample(nrow(d), replace = TRUE)
    if (esventas) sum(d$ingresos_usd[i]) / sum(d$costo_usd[i])
    else sum(d$costo_usd[i]) / sum(d$conversiones[i])
  })
  valor <- if (esventas) sum(d$ingresos_usd) / sum(d$costo_usd)
           else sum(d$costo_usd) / sum(d$conversiones)
  limites <- quantile(sims, c(0.025, 0.975))
  data.frame(campana = d$campana[1],
             metrica = if (esventas) "ROAS" else "CPL (USD)",
             valor = round(valor, 2),
             inferior = round(limites[[1]], 2),
             superior = round(limites[[2]], 2))
}

ic <- do.call(rbind, lapply(split(pauta, pauta$campana), intervalo))
ic <- ic[order(ic$metrica, -ic$valor), ]
print(ic, row.names = FALSE)

guardar_tabla(ic, "04_intervalos_de_confianza.csv")
