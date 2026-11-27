# Funciones compartidas por los demás scripts.

leer_pauta <- function(ruta = "datos/pauta_diaria.csv") {
  p <- read.csv(ruta, stringsAsFactors = FALSE)
  p$fecha <- as.Date(p$fecha)
  p
}

# Suma las columnas base por los grupos indicados.
totalizar <- function(datos, grupos) {
  aggregate(datos[, c("impresiones", "clics", "costo_usd", "conversiones", "ingresos_usd")],
            by = datos[, grupos, drop = FALSE], FUN = sum)
}

dividir <- function(a, b) ifelse(b > 0, a / b, NA_real_)

# Las métricas se calculan sobre los totales (cociente de sumas),
# nunca promediando los porcentajes diarios.
agregar_metricas <- function(t) {
  t$ctr_pct <- round(100 * dividir(t$clics, t$impresiones), 2)
  t$cpc_usd <- round(dividir(t$costo_usd, t$clics), 2)
  t$cpm_usd <- round(1000 * dividir(t$costo_usd, t$impresiones), 2)
  t$cvr_pct <- round(100 * dividir(t$conversiones, t$clics), 2)
  t$cpa_usd <- round(dividir(t$costo_usd, t$conversiones), 2)
  t$roas <- round(dividir(t$ingresos_usd, t$costo_usd), 2)
  if ("objetivo" %in% names(t)) t$roas[t$objetivo == "leads"] <- NA
  t
}

guardar_tabla <- function(tabla, nombre) {
  dir.create("salidas", showWarnings = FALSE)
  write.csv(tabla, file.path("salidas", nombre), row.names = FALSE, na = "")
}
