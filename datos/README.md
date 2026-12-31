# Datos reales para practicar

En esta carpeta hay doce archivos con datos reales sobre la sociedad española. Nueve contienen series temporales y tres, datos de panel. Proceden de dos organismos públicos, el Instituto Nacional de Estadística (INE) y el Centro de Investigaciones Sociológicas (CIS), y del panel POLAT, de la Universitat Autònoma de Barcelona (UAB). Los del INE y el CIS se descargaron de sus páginas web el 29 de diciembre de 2026 y el panel POLAT, del repositorio CORA el 31 de diciembre de 2026.

> **Estos datos no son oficiales ni son obra de la autora del módulo.** Son una selección preparada para la docencia a partir de datos del INE, del CIS y del panel POLAT. Ninguna de estas instituciones participa en `tiempoSocial`, lo patrocina ni lo apoya. Para cifras oficiales y actualizadas, acuda siempre a la fuente.

| Archivo | Contenido | Periodo | Filas | Origen |
|---|---|---|---:|---|
| `matrimonios_mes` | Bodas civiles y religiosas | 2010-2025, por meses | 192 | INE |
| `nacimientos_mes` | Nacimientos, España y comunidades | 2016-2026, por meses | 130 | INE |
| `paro_trimestre` | Tasa de paro por edad y sexo | 2002-2026, por trimestres | 99 | INE |
| `fecundidad_edad` | Fecundidad por edad de la madre | 1975-2025, por años | 1.785 | INE |
| `internet_comunidades` | Uso de internet por comunidades | 2015-2025, por años | 220 | INE |
| `religiosidad_mes` | Autodefinición religiosa | 2019-2026, por meses | 91 | CIS |
| `religiosidad_trimestre` | Lo mismo, con la media de cada trimestre | 2019-2026, por trimestres | 31 | CIS |
| `ideologia_mes` | Escala de izquierda a derecha | 1985-2026, por meses | 497 | CIS |
| `ideologia_trimestre` | Escala de 1 a 10, con la media de cada trimestre | 1985-2026, por trimestres | 166 | CIS |
| `ecv_panel` | Panel de condiciones de vida, reducido | 2022-2025, por años | 140.339 | INE |
| `ecv_panel_4_anios` | El mismo panel, solo personas con cuatro entrevistas | 2022-2025, por años | 43.988 | INE |
| `panel_politico` | Panel de voto y actitudes políticas, reducido | 2010-2020, doce encuestas | 20.990 | UAB |

Cada archivo está en dos formatos con los mismos datos. El `.sav` guarda también la descripción de las variables y el orden de las categorías. El `.csv` es texto separado por comas, con punto decimal. Una celda vacía significa que no hay dato, no que valga cero.

Para usarlos, pulse en el nombre del archivo, descárguelo con el botón «Download raw file» y ábralo en jamovi.

## Condiciones de uso

La licencia GPL del módulo **no se aplica a esta carpeta**. Los datos conservan las condiciones de cada institución, que permiten copiarlos, modificarlos y difundirlos, también con fines comerciales, si se cita la fuente:

- **INE:** licencia [Creative Commons Reconocimiento 4.0 (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/deed.es), según su [aviso legal](https://www.ine.es/dyngs/AYU/index.htm?cid=125).
- **CIS:** [condiciones de reutilización de los datos del CIS](https://www.cis.es/es/condiciones-reutilizacion-datos-cis), conforme a la Ley 37/2007, de 16 de noviembre, sobre reutilización de la información del sector público.
- **Panel POLAT:** licencia [Creative Commons Reconocimiento 4.0 (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/deed.es), según su [ficha en el repositorio CORA](https://doi.org/10.34810/data1486).

Si usa o vuelve a difundir estos archivos, debe:

1. citar el origen con el texto que figura en cada apartado;
2. indicar los cambios que haya hecho;
3. no alterar el sentido de la información;
4. no dar a entender que el INE, el CIS o la UAB participan en su trabajo, lo patrocinan o lo apoyan.

El INE y el CIS piden mencionar la fecha de la última actualización cuando figure en el original. Los archivos descargados no la incluían, por eso se da la fecha de consulta.

## Cambios respecto a los originales

No se ha inventado, estimado ni corregido ningún dato. Se han elegido las filas y columnas útiles, se han puesto nombres cortos a las columnas, se han ordenado las filas, se han quitado los puntos de miles y se ha puesto punto decimal. Los signos que indican «sin dato» se han sustituido por celdas vacías. Se han abreviado algunos nombres de comunidades y se han redactado de nuevo algunas categorías, como «Soltería» en el estado civil.

En los archivos del CIS, los porcentajes se han redondeado a un decimal y los meses sin encuesta se han añadido como filas vacías. Los dos archivos por trimestres se han calculado a partir de los mensuales: cada fila es la media de los meses con encuesta.

En el panel POLAT se han elegido 14 de las 661 variables, se han agrupado los partidos y los niveles de estudios, se ha unido en una columna el recuerdo de voto de seis elecciones y se ha quitado una fila sin respuestas.

Hay seis columnas que no están en los originales: `generacion`, en el archivo de fecundidad, `etapa`, en los del CIS, `encuestas`, en los dos por trimestres, `edad` y `cuenta_hogar`, en los del panel de condiciones de vida, y `eleccion`, en el del panel político.

## Matrimonios por mes

**Archivos:** [`matrimonios_mes.csv`](matrimonios_mes.csv) y [`matrimonios_mes.sav`](matrimonios_mes.sav)

**Origen:** INE, Estadística de Matrimonios (Movimiento Natural de la Población), [tabla 37643](https://www.ine.es/jaxiT3/Tabla.htm?t=37643): «Matrimonios por comunidad autónoma de residencia del matrimonio, mes y forma de celebración».

**Cómo citarlo:**

> Elaboración propia con datos extraídos del sitio web del INE: www.ine.es. Tabla 37643, Matrimonios por comunidad autónoma de residencia del matrimonio, mes y forma de celebración. Consulta: 29 de diciembre de 2026.

| Variable | Qué es |
|---|---|
| `anio`, `mes` | Año y mes en que se celebró la boda |
| `matrimonios` | Total de matrimonios |
| `civiles` | Matrimonios civiles |
| `religiosos` | Matrimonios religiosos |

**Límites:** Solo se incluye el total nacional. El archivo cuenta bodas, no personas casadas ni parejas.

## Nacimientos por mes

**Archivos:** [`nacimientos_mes.csv`](nacimientos_mes.csv) y [`nacimientos_mes.sav`](nacimientos_mes.sav)

**Origen:** INE, Estimación Mensual de Nacimientos, [tabla 46682](https://www.ine.es/jaxiT3/Tabla.htm?t=46682): «Nacimientos mensuales y acumulados. Total nacional, CCAA y provincias».

**Cómo citarlo:**

> Elaboración propia con datos extraídos del sitio web del INE: www.ine.es. Tabla 46682, Nacimientos mensuales y acumulados. Total nacional, CCAA y provincias. Consulta: 29 de diciembre de 2026.

| Variable | Qué es |
|---|---|
| `anio`, `mes` | Año y mes del nacimiento. La serie acaba en octubre de 2026 |
| `nacimientos` | Total de España |
| `andalucia`, `aragon`… | Una columna por cada comunidad y ciudad autónoma |

**Límites:** Son estimaciones y las cifras recientes pueden revisarse. El año 2026 no está completo. La suma de las comunidades queda cada mes entre 28 y 199 nacimientos por debajo del total de España, diferencia que ya está en la tabla del INE.

## Paro por edad y sexo

**Archivos:** [`paro_trimestre.csv`](paro_trimestre.csv) y [`paro_trimestre.sav`](paro_trimestre.sav)

**Origen:** INE, Encuesta de Población Activa, [tabla 65219](https://www.ine.es/jaxiT3/Tabla.htm?t=65219): «Tasas de paro por sexo y grupo de edad».

**Cómo citarlo:**

> Elaboración propia con datos extraídos del sitio web del INE: www.ine.es. Encuesta de Población Activa, tabla 65219, Tasas de paro por sexo y grupo de edad. Consulta: 29 de diciembre de 2026.

| Variable | Qué es |
|---|---|
| `anio`, `trimestre` | Año y trimestre (T1 a T4). Acaba en el tercer trimestre de 2026 |
| `paro`, `paro_h`, `paro_m` | Tasa de paro total, de hombres y de mujeres |
| `paro_16_19`, `paro_16_19_h`, `paro_16_19_m`… | Lo mismo en cada grupo de edad, de cinco en cinco años hasta `paro_60_64` |

**Límites:** La tasa de paro se calcula sobre la población activa, no sobre toda la población. El INE usa desde 2021 una nueva base de población. En el primer trimestre de 2020 hizo menos entrevistas de las habituales. No se incluyen los grupos de 65 años o más.

## Fecundidad por edad

**Archivos:** [`fecundidad_edad.csv`](fecundidad_edad.csv) y [`fecundidad_edad.sav`](fecundidad_edad.sav)

**Origen:** INE, Indicadores Demográficos Básicos, [tabla 1406](https://www.ine.es/jaxiT3/Tabla.htm?t=1406): «Tasas de Fecundidad según orden del nacimiento y nacionalidad (española/extranjera) y edad de la madre».

**Cómo citarlo:**

> Elaboración propia con datos extraídos del sitio web del INE: www.ine.es. Tabla 1406, Tasas de Fecundidad según orden del nacimiento y nacionalidad (española/extranjera) y edad de la madre. Consulta: 29 de diciembre de 2026.

| Variable | Qué es |
|---|---|
| `anio` | Año del nacimiento |
| `edad` | Edad de la madre. El 15 incluye las menores y el 49, las mayores |
| `generacion` | Año de nacimiento aproximado de la madre: `anio` menos `edad` |
| `tasa` | Nacimientos por cada 1.000 mujeres de esa edad |
| `tasa_primer_hijo` | Lo mismo, solo con los primeros hijos |
| `tasa_espanola`, `tasa_extranjera` | La tasa de las mujeres españolas y la de las extranjeras, desde 2002 |

**Límites:** La columna `generacion` no está en la tabla del INE: se ha calculado restando la edad al año, así que es aproximada.

## Uso de internet por comunidades

**Archivos:** [`internet_comunidades.csv`](internet_comunidades.csv) y [`internet_comunidades.sav`](internet_comunidades.sav)

**Origen:** INE, Encuesta sobre equipamiento y uso de tecnologías de información y comunicación en los hogares, [tabla 45877](https://www.ine.es/jaxiT3/Tabla.htm?t=45877): «Proporción de personas (16 a 74 años) que utilizan Internet en los últimos tres meses por comunidades autónomas».

**Cómo citarlo:**

> Elaboración propia con datos extraídos del sitio web del INE: www.ine.es. Tabla 45877, Proporción de personas (16 a 74 años) que utilizan Internet en los últimos tres meses por comunidades autónomas. Consulta: 29 de diciembre de 2026.

| Variable | Qué es |
|---|---|
| `comunidad` | Comunidad o ciudad autónoma. «España» es el total nacional |
| `anio` | Año de la encuesta |
| `internet` | Porcentaje de personas de 16 a 74 años que usaron internet en los tres últimos meses |

**Límites:** Los datos proceden de una encuesta: los cambios pequeños pueden deberse a la muestra, sobre todo en Ceuta y Melilla.

## Religiosidad

**Archivos:** [`religiosidad_mes.csv`](religiosidad_mes.csv) y [`religiosidad_mes.sav`](religiosidad_mes.sav)

**Origen:** CIS, [serie F.1.04.01.103](https://www.cis.es/es/series/religiosidad-de-la-persona-entrevistada): «Religiosidad de la persona entrevistada».

**Cómo citarlo:**

> Origen de los datos: Centro de Investigaciones Sociológicas. Serie F.1.04.01.103, Religiosidad de la persona entrevistada. Consulta: 29 de diciembre de 2026.

| Variable | Qué es |
|---|---|
| `anio`, `mes` | Año y mes de la encuesta |
| `etapa` | Cómo se hizo: presencial, telefónica o telefónica ponderada por estudios |
| `catolico_practicante`, `catolico_no_practicante` | Porcentaje que se define así |
| `otra_religion` | Porcentaje de creyentes de otra religión |
| `agnostico`, `indiferente`, `ateo`, `no_contesta` | Porcentaje de cada respuesta |
| `entrevistas` | Número de entrevistas |

**Límites:** La forma de hacer la encuesta cambia durante la serie, como indica la columna `etapa`. Una parte de las diferencias puede deberse a ese cambio. Diciembre de 2019 y todos los agostos no tienen dato. En noviembre de 2023 hubo dos encuestas y se conserva la del estudio 3427, no la del 3430.

## Ideología

**Archivos:** [`ideologia_mes.csv`](ideologia_mes.csv) y [`ideologia_mes.sav`](ideologia_mes.sav)

**Origen:** CIS, [serie A.3.06.01.087](https://www.cis.es/es/series/escala-de-autoubicacion-ideologica-1-10-): «Escala de autoubicación ideológica (1-10)» y [serie A.3.06.01.032](https://www.cis.es/es/series/escala-de-autoubicacion-ideologica-0-10-ii-): «Escala de autoubicación ideológica (0-10)».

**Cómo citarlo:**

> Origen de los datos: Centro de Investigaciones Sociológicas. Series A.3.06.01.087, Escala de autoubicación ideológica (1-10) y A.3.06.01.032, Escala de autoubicación ideológica (0-10). Consulta: 29 de diciembre de 2026.

| Variable | Qué es |
|---|---|
| `anio`, `mes`, `etapa` | Año, mes y forma de hacer la encuesta |
| `media_1_10`, `media_0_10` | Media en cada escala. Más alta significa más a la derecha |
| `desviacion_1_10`, `desviacion_0_10` | Desviación típica: cuanto mayor, más repartidas las respuestas |
| `personas_1_10`, `personas_0_10` | Personas que se sitúan en la escala, con las que se calcula la media |
| `pos_1`… `pos_10` | Porcentaje que elige cada posición en la escala de 1 a 10 |
| `no_sabe`, `no_contesta` | Porcentaje sin posición, en la escala de 1 a 10 |

**Límites:** Las dos escalas no son equivalentes y no deben unirse en una sola serie, ni siquiera reescaladas. La forma de hacer la encuesta cambia en abril de 2020. Hay 50 meses sin dato en la escala de 1 a 10. No se incluye un dato suelto de julio de 1980 de la escala de 0 a 10.

## Religiosidad e ideología por trimestres

**Archivos:** [`religiosidad_trimestre.csv`](religiosidad_trimestre.csv), [`religiosidad_trimestre.sav`](religiosidad_trimestre.sav), [`ideologia_trimestre.csv`](ideologia_trimestre.csv) e [`ideologia_trimestre.sav`](ideologia_trimestre.sav)

**Origen:** elaboración propia a partir de dos series del CIS: [F.1.04.01.103](https://www.cis.es/es/series/religiosidad-de-la-persona-entrevistada), «Religiosidad de la persona entrevistada» y [A.3.06.01.087](https://www.cis.es/es/series/escala-de-autoubicacion-ideologica-1-10-), «Escala de autoubicación ideológica (1-10)».

**Cómo citarlo:**

> Elaboración propia a partir de datos del Centro de Investigaciones Sociológicas. Serie F.1.04.01.103, Religiosidad de la persona entrevistada. Consulta: 29 de diciembre de 2026.

> Elaboración propia a partir de datos del Centro de Investigaciones Sociológicas. Serie A.3.06.01.087, Escala de autoubicación ideológica (1-10). Consulta: 29 de diciembre de 2026.

Las columnas se llaman igual que en los archivos por meses, con estas diferencias:

| Variable | Qué es |
|---|---|
| `trimestre` | De T1 a T4. Sustituye a `mes` |
| Porcentajes, `media_1_10` y `desviacion_1_10` | Media de los meses con encuesta. Todos los meses cuentan lo mismo |
| `entrevistas`, `personas_1_10` | Suma de los meses del trimestre |
| `encuestas` | Número de meses con encuesta: uno, dos o tres |
| `etapa` | La de la mayoría de los meses del trimestre |

**Límites:** Estas medias no las publica el CIS. No hay ningún trimestre vacío, pero algunos se apoyan en una sola encuesta. La forma de hacer la encuesta cambia durante la serie, como indica la columna `etapa`. La escala de 0 a 10 no se incluye porque tiene muy pocos datos.

## Panel de condiciones de vida

**Archivos:** [`ecv_panel.csv`](ecv_panel.csv) y [`ecv_panel.sav`](ecv_panel.sav), con todas las entrevistas, y [`ecv_panel_4_anios.csv`](ecv_panel_4_anios.csv) y [`ecv_panel_4_anios.sav`](ecv_panel_4_anios.sav), solo con las personas entrevistadas los cuatro años.

**Origen:** INE, [Encuesta de Condiciones de Vida](https://www.ine.es/dyngs/INEbase/operacion.htm?c=Estadistica_C&cid=1254736176807&menu=resultados&idp=1254735976608), microdatos del fichero longitudinal 2022-2025, apartado «Microdatos». Se han unido los ficheros de personas y de hogares.

**Cómo citarlo:**

> Elaboración propia con datos extraídos del sitio web del INE: www.ine.es. Encuesta de Condiciones de Vida, microdatos del fichero longitudinal 2022-2025. Consulta: 29 de diciembre de 2026.

Son datos individuales que el INE publica ya anonimizados y ofrece entre sus [datos abiertos](https://www.ine.es/dyngs/DAB/es/index.htm?cid=1722). Los identificadores son los del fichero público. No deben usarse para intentar identificar a ninguna persona ni hogar.

Entre paréntesis, el nombre de la variable en el INE.

| Variable | Qué es y qué códigos tiene |
|---|---|
| `persona` | Identificador de la persona, el mismo todos los años (PB030) |
| `hogar` | Identificador del hogar (RB040) |
| `anio` | Año de la encuesta (PB010) |
| `edad` | Año de la encuesta menos año de nacimiento (PB140). El 86 significa 86 o más |
| `sexo` | 1 Hombre, 2 Mujer (PB150) |
| `estado_civil` | 1 Soltería, 2 Matrimonio, 3 Separación, 4 Viudedad, 5 Divorcio (PB190) |
| `situacion_laboral` | 1 Trabaja, 2 En paro, 3 Jubilación, 4 Incapacidad permanente, 5 Estudia, 6 Labores del hogar y cuidados, 8 Otra inactividad (PL032) |
| `salud` | 1 Muy buena, 2 Buena, 3 Regular, 4 Mala, 5 Muy mala (PH010) |
| `fin_de_mes` | 1 Con mucha dificultad, 2 Con dificultad, 3 Con cierta dificultad, 4 Con cierta facilidad, 5 Con facilidad, 6 Con mucha facilidad (HS120) |
| `cuenta_hogar` | 1 en una sola persona de cada hogar y año, 0 en las demás. Creada al preparar los archivos |

**Límites:** Los datos están **sin ponderar**, así que sus resultados no son estimaciones oficiales de la población. Quien abandona la encuesta no es igual que quien permanece, por lo que el archivo de cuatro años no representa bien al conjunto. La variable `fin_de_mes` es del hogar: para contar hogares se filtra por `cuenta_hogar == 1`. Hay respuestas que se contradicen entre años y se han dejado como están en el INE.

## Panel político

**Archivos:** [`panel_politico.csv`](panel_politico.csv) y [`panel_politico.sav`](panel_politico.sav)

**Origen:** Universitat Autònoma de Barcelona, [POLAT Panel. Spanish Political Attitudes Dataset (12 waves)](https://doi.org/10.34810/data1486), versión 4, repositorio CORA.

**Cómo citarlo:**

> Elaboración propia a partir de Pannico, R. et al. (2025). *POLAT Panel. Spanish Political Attitudes Dataset (12 waves)* (versión 4) [Conjunto de datos]. CORA. Repositori de Dades de Recerca. https://doi.org/10.34810/data1486. Licencia CC BY 4.0. Consulta: 31 de diciembre de 2026.

Los identificadores son los del archivo público. No deben usarse para intentar identificar a ninguna persona.

| Variable | Qué es |
|---|---|
| `persona` | Identificador de la persona, el mismo en todas las encuestas |
| `ola`, `anio` | Número de la encuesta, de 1 a 12, y año en que se hizo. En 2011 hubo dos |
| `sexo`, `edad`, `estudios` | Datos personales en cada encuesta |
| `interes_politica` | 1 Mucho, 2 Bastante, 3 Poco, 4 Nada |
| `ideologia` | De 0, extrema izquierda, a 10, extrema derecha |
| `satisfaccion_democracia` | De 0 a 10. Solo desde la ola 9 |
| `confianza_parlamento`, `confianza_partidos` | De 0 a 10. Desde la ola 3 |
| `manifestacion` | Si ha ido a una manifestación en los últimos seis meses |
| `eleccion` | Elecciones generales por las que se pregunta en esa ola |
| `voto` | Lo que recuerda haber hecho en esas elecciones. Sin dato en las olas 6 y 7 |

**Límites:** La muestra se tomó por internet entre personas que ya colaboraban con una empresa de encuestas, sin mayores de 58 años, y no es una muestra al azar. Los datos están sin ponderar. No sirven para calcular el porcentaje de voto de cada partido. En las olas 2, 9, 10 y 12 entraron personas nuevas y solo 222 contestaron las doce. El voto es el que se recuerda y «Nacionalistas y regionalistas» reúne partidos muy distintos.
