# Rendimiento de pauta en Google Ads y Meta Ads con R

Calcula **CTR, CPC, CPM, tasa de conversión, CPL/CPA y ROAS** por campaña, sigue su evolución semanal y avisa cuando un cambio es **demasiado grande para atribuirlo al azar**.

Los scripts usan solo R base, sin paquetes adicionales.

## Los datos

`datos/pauta_diaria.csv` tiene una fila por día y campaña, del 1 de agosto al 31 de octubre de 2026: `fecha`, `plataforma`, `campana`, `objetivo` (`ventas` o `leads`), `impresiones`, `clics`, `costo_usd`, `conversiones` e `ingresos_usd`.

> **Importante:** los datos son **simulados**. No corresponden a ninguna cuenta ni cliente real. Los genera `datos/generar_datos.R` con semilla fija y provoca a propósito tres cambios en la última semana. Los valores no son referencias del mercado.

Para usar tus datos, exporta tus campañas y deja el archivo con esas mismas columnas.

## Cómo usarlo

Desde la carpeta del repositorio (en RStudio: `Session > Set Working Directory`):

```bash
Rscript scripts/01_metricas_por_campana.R
Rscript scripts/02_tendencia_semanal.R
Rscript scripts/03_alertas.R
Rscript scripts/04_intervalos_de_confianza.R
```

Las tablas y el gráfico quedan en `salidas/`.

| Script | Qué responde |
|---|---|
| `00_funciones.R` | Funciones compartidas: lectura y cálculo de métricas |
| `01_metricas_por_campana.R` | ¿Cómo le fue a cada campaña y plataforma? |
| `02_tendencia_semanal.R` | ¿Cómo evolucionan el costo por lead y el ROAS? |
| `03_alertas.R` | ¿Qué cambió de verdad en los últimos 7 días? |
| `04_intervalos_de_confianza.R` | ¿Cuánta certeza hay detrás de cada CPL y ROAS? |

## Resultados de referencia

- Inversión total: **28.230,20 USD**. ROAS de las campañas de ventas: **4,73** (Google Ads 5,25; Meta Ads 3,68).
- Alerta 1: el CTR de `prospeccion_ventas` cae **47,6 %**.
- Alerta 2: el costo por lead de `formulario_leads` sube **118,3 %**.
- `busqueda_leads` baja su costo por lead **31,5 %** (era el tercer cambio provocado), pero con una semana de datos **no alcanza** el nivel de exigencia (p ajustado 0,066).
- El CPA de `prospeccion_ventas` se duplica y tampoco se marca: son muy pocas compras para asegurarlo. La caída del CTR sí es clara.

![Costo por lead y ROAS por semana](salidas/02_tendencia_semanal.png)

## Decisiones de método

- Las métricas se calculan como **cociente de totales**, no como promedio de porcentajes diarios.
- Las alertas exigen dos cosas: un cambio de al menos **25 %** y un p ajustado (Holm) menor que **0,01**. Ambos umbrales se ajustan al inicio del script.
- Las pruebas suponen observaciones independientes y los intervalos remuestrean días sueltos. En cuentas reales suele haber más variación (estacionalidad, subastas, retrasos en la atribución), así que conviene leerlos como una guía.
- Las conversiones recientes pueden seguir llegando días después: revisa la ventana de atribución antes de actuar.

## In English

R scripts (base R only) for paid media analysis: campaign KPIs, weekly trends, statistically grounded alerts and bootstrap confidence intervals. All data is simulated.

## Autoría

Material de Alejandra González. Más sobre mi trabajo en analítica de datos: [alejadata.pro](https://alejadata.pro/). Licencia [MIT](LICENSE).
