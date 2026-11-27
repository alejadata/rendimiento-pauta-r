# Genera datos SIMULADOS de pauta diaria en Google Ads y Meta Ads.
# No corresponden a ninguna cuenta real. Semilla fija: siempre da el mismo archivo.
# Ejecutar desde la raíz del repositorio:  Rscript datos/generar_datos.R

set.seed(2026)

dias <- seq(as.Date("2026-08-01"), as.Date("2026-10-31"), by = "day")
ultima_semana <- max(dias) - 6

campanas <- read.csv(text = "
plataforma,campana,objetivo,presupuesto,cpm,ctr,cvr,ticket
Google Ads,busqueda_marca,ventas,25,36,0.090,0.060,70
Google Ads,busqueda_generica,ventas,60,18,0.045,0.025,75
Google Ads,busqueda_leads,leads,45,20,0.050,0.070,0
Google Ads,pmax_tienda,ventas,55,9,0.015,0.022,65
Meta Ads,prospeccion_ventas,ventas,50,6,0.012,0.018,60
Meta Ads,remarketing_ventas,ventas,20,9,0.020,0.045,65
Meta Ads,formulario_leads,leads,40,5,0.011,0.090,0
Meta Ads,video_leads,leads,30,4,0.008,0.050,0
", stringsAsFactors = FALSE)

filas <- list()
for (i in seq_len(nrow(campanas))) {
  k <- campanas[i, ]
  for (j in seq_along(dias)) {
    d <- dias[j]
    finde <- format(d, "%u") %in% c("6", "7")
    costo <- k$presupuesto * ifelse(finde, 0.8, 1) * rlnorm(1, 0, 0.12)
    ctr <- k$ctr
    cvr <- k$cvr
    # Cambios provocados en la última semana, para que las alertas los encuentren
    if (d >= ultima_semana && k$campana == "formulario_leads") cvr <- cvr * 0.40
    if (d >= ultima_semana && k$campana == "prospeccion_ventas") ctr <- ctr * 0.55
    if (d >= ultima_semana && k$campana == "busqueda_leads") cvr <- cvr * 1.60

    impresiones <- rpois(1, 1000 * costo / k$cpm)
    clics <- rbinom(1, impresiones, ctr * rlnorm(1, 0, 0.08))
    conversiones <- rbinom(1, clics, cvr)
    ingresos <- if (k$objetivo == "ventas" && conversiones > 0)
      sum(rlnorm(conversiones, log(k$ticket), 0.35)) else 0

    filas[[length(filas) + 1]] <- data.frame(
      fecha = d, plataforma = k$plataforma, campana = k$campana, objetivo = k$objetivo,
      impresiones = impresiones, clics = clics, costo_usd = round(costo, 2),
      conversiones = conversiones, ingresos_usd = round(ingresos, 2))
  }
}

pauta <- do.call(rbind, filas)
pauta <- pauta[order(pauta$fecha, pauta$plataforma, pauta$campana), ]
write.csv(pauta, "datos/pauta_diaria.csv", row.names = FALSE)
cat("Listo:", nrow(pauta), "filas.\n")
