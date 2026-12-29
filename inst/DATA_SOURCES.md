# Sources of the example data / Fuentes de los datos de ejemplo

The example datasets are not covered by the GPL licence of the module. They come from the Instituto Nacional de Estadística (INE, Spain), which publishes them under the [Creative Commons Attribution 4.0 licence](https://creativecommons.org/licenses/by/4.0/) ([legal notice](https://www.ine.es/dyngs/AYU/index.htm?cid=125)). INE does not take part in, sponsor or endorse this module. They were downloaded on 29 December 2026.

| Files | Source |
|---|---|
| `marriages_month.csv`, `matrimonios_mes.csv` | INE, Estadística de Matrimonios, [table 37643](https://www.ine.es/jaxiT3/Tabla.htm?t=37643) |
| `fertility_age.csv`, `fecundidad_edad.csv` | INE, Indicadores Demográficos Básicos, [table 1406](https://www.ine.es/jaxiT3/Tabla.htm?t=1406) |
| `living_conditions_panel.csv`, `panel_condiciones_vida.csv` | INE, [Encuesta de Condiciones de Vida](https://www.ine.es/dyngs/INEbase/operacion.htm?c=Estadistica_C&cid=1254736176807&menu=resultados&idp=1254735976608), anonymised public microdata, longitudinal file 2022-2025 |

How to cite them / Cómo citarlos: «Elaboración propia con datos extraídos del sitio web del INE: www.ine.es».

**Changes made.** Rows and columns were selected, columns were given short names and thousands separators were removed. In the English files, column names, months and categories were translated. `generation` is the year minus the age. `age` in the panel is the survey year minus the year of birth and `one_per_household` marks one person per household and year. The panel keeps people interviewed in all four years, from one household in ten, taken at regular intervals from the ordered list of identifiers. No value was invented, estimated or corrected.

**Limits.** The panel is unweighted and leaves out those who dropped out of the survey, so its results are not estimates for the population. The identifiers must not be used to try to identify any person or household.

**Cambios.** Se han elegido filas y columnas, se han puesto nombres cortos y se han quitado los separadores de miles. En los archivos en inglés se han traducido los nombres de las columnas, los meses y las categorías. Del panel se conservan las personas entrevistadas los cuatro años, de uno de cada diez hogares. No se ha inventado, estimado ni corregido ningún valor. El panel está sin ponderar: sus resultados no son estimaciones de la población.
