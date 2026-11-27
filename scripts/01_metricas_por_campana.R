# 1. CTR, CPC, CPM, tasa de conversión, CPL/CPA y ROAS por campaña.
source("scripts/00_funciones.R")

pauta <- leer_pauta()
cat("Periodo:", format(min(pauta$fecha)), "a", format(max(pauta$fecha)), "\n\n")

t <- agregar_metricas(totalizar(pauta, c("plataforma", "campana", "objetivo")))
t <- t[order(t$objetivo, t$cpa_usd), ]

cat("Campañas de ventas (cpa = costo por compra)\n")
print(t[t$objetivo == "ventas",
        c("campana", "costo_usd", "conversiones", "cpa_usd", "roas", "ctr_pct", "cvr_pct")],
      row.names = FALSE)
cat("\nCampañas de leads (cpa = costo por lead)\n")
print(t[t$objetivo == "leads",
        c("campana", "costo_usd", "conversiones", "cpa_usd", "ctr_pct", "cvr_pct")],
      row.names = FALSE)

por_plataforma <- agregar_metricas(totalizar(pauta, c("plataforma", "objetivo")))
cat("\nPor plataforma y objetivo\n")
print(por_plataforma[, c("plataforma", "objetivo", "costo_usd", "conversiones",
                         "cpa_usd", "roas")], row.names = FALSE)

total <- sum(pauta$costo_usd)
cat(sprintf("\nInversión total: %.2f USD | ROAS de las campañas de ventas: %.2f\n", total,
            sum(pauta$ingresos_usd) / sum(pauta$costo_usd[pauta$objetivo == "ventas"])))

guardar_tabla(t, "01_metricas_por_campana.csv")
