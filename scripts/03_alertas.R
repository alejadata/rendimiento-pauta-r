# 3. Alertas: últimos 7 días frente a los 28 anteriores, separando cambios reales del azar.
source("scripts/00_funciones.R")

dias_recientes <- 7
dias_base <- 28
cambio_minimo <- 25   # en %: por debajo de esto no vale la pena actuar
alfa <- 0.01          # exigencia estadística, después de corregir (Holm)

pauta <- leer_pauta()
corte <- max(pauta$fecha) - dias_recientes
recientes <- totalizar(pauta[pauta$fecha > corte, ], "campana")
base <- totalizar(pauta[pauta$fecha > corte - dias_base & pauta$fecha <= corte, ], "campana")
stopifnot(identical(recientes$campana, base$campana))

comparar <- function(i) {
  r <- recientes[i, ]
  b <- base[i, ]
  # CTR: proporción de impresiones que terminan en clic
  p_ctr <- prop.test(c(r$clics, b$clics), c(r$impresiones, b$impresiones))$p.value
  # Conversiones por dólar invertido (equivale a vigilar el CPA)
  p_cpa <- poisson.test(c(r$conversiones, b$conversiones),
                        c(r$costo_usd, b$costo_usd))$p.value
  data.frame(
    campana = r$campana,
    metrica = c("CTR (%)", "CPA o CPL (USD)"),
    antes = c(100 * b$clics / b$impresiones, dividir(b$costo_usd, b$conversiones)),
    ahora = c(100 * r$clics / r$impresiones, dividir(r$costo_usd, r$conversiones)),
    p = c(p_ctr, p_cpa))
}

a <- do.call(rbind, lapply(seq_len(nrow(recientes)), comparar))
a$cambio_pct <- round(100 * (a$ahora / a$antes - 1), 1)
a$p_ajustado <- signif(p.adjust(a$p, "holm"), 2)

mejora <- ifelse(a$metrica == "CTR (%)", a$cambio_pct > 0, a$cambio_pct < 0)
real <- a$p_ajustado < alfa & abs(a$cambio_pct) >= cambio_minimo
a$estado <- ifelse(!real, "sin cambio claro", ifelse(mejora, "MEJORA", "ALERTA"))
a$antes <- round(a$antes, 2)
a$ahora <- round(a$ahora, 2)
a$p <- NULL

a <- a[order(a$estado == "sin cambio claro", a$estado, a$p_ajustado), ]
print(a, row.names = FALSE)

cat("\nResumen\n")
print(table(a$estado))

guardar_tabla(a, "03_alertas.csv")
