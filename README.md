# tiempoSocial

**Módulo de jamovi para estudiar cómo cambian los fenómenos sociales con el tiempo, con menús y ayuda en castellano.**

> **Estado:** versión 0.4.2. Los instaladores están en el apartado [Releases](https://github.com/cristinacalvolopez/tiempoSocial/releases).

## Para qué sirve

[jamovi](https://www.jamovi.org) es un programa gratuito de análisis estadístico que se maneja con menús. `tiempoSocial` le añade un botón con seis análisis de series temporales y datos longitudinales. No hace falta saber programar.

Está pensado para estudiantes, docentes y personas que investigan en ciencias sociales sin ser especialistas en estadística. Los resultados pueden ir acompañados de una explicación, «Cómo se lee», y el módulo avisa de problemas frecuentes en los datos, como las fechas que faltan o los separadores de miles mal leídos.

| Menú | Qué permite hacer |
|---|---|
| 1. Explorar la serie | Dibujar una serie, ver su tendencia, comparar años y separar sus componentes |
| 2. Dependencia y estacionariedad | Medir cuánto se parece cada dato a los anteriores: correlograma, diferencias y pruebas ADF y KPSS |
| 3. Predecir y evaluar | Anticipar los próximos datos y comprobar el acierto: suavizado, modelo autorregresivo y ARIMA |
| 4. Cambios y acontecimientos | Comparar una serie antes y después de una fecha: medias, valores esperados, prueba de Chow y doble diferencia |
| 5. Trayectorias | Seguir a las mismas personas u hogares: entradas, salidas, abandono, efectos fijos y prueba de Hausman |
| 6. Edad, periodo y cohorte | Comparar edades, épocas y generaciones |

El módulo nace en la asignatura «Análisis Temporal de Fenómenos Sociológicos» de la UNED.

## Cómo descargarlo e instalarlo

1. Instale jamovi desde [www.jamovi.org](https://www.jamovi.org). Elija la versión «Solid»: el módulo se ha desarrollado con jamovi 2.7.41.
2. En [Releases](https://github.com/cristinacalvolopez/tiempoSocial/releases), descargue el archivo `.jmo` que corresponda a su ordenador:

   | Ordenador | Archivo terminado en |
   |---|---|
   | Windows | `Windows_y_Mac_Intel.jmo` |
   | Mac con procesador Intel | `Windows_y_Mac_Intel.jmo` |
   | Mac con procesador Apple (M1 y siguientes) | `Mac_Apple.jmo` |

3. El archivo no se abre con doble clic. En jamovi, abra la pestaña «Análisis» y pulse «Módulos», arriba a la derecha.
4. Elija «Biblioteca jamovi» y después «Carga lateral».
5. Pulse la flecha y busque el archivo `.jmo`.

En la pestaña «Análisis» aparecerá el botón **tiempoSocial**. Si jamovi dice que la instalación ha ido bien pero el botón no aparece, seguramente ha instalado el archivo de otro tipo de ordenador: elimínelo e instale el otro.

## Qué datos necesita

Puede usar sus datos en cualquier formato que abra jamovi, como CSV, Excel o SPSS, organizados así:

- **Series temporales** (menús 1 a 4): una fila por fecha, con una columna para el año, otra para el mes o el trimestre, si procede, y otra para lo que se mide.
- **Trayectorias** (menú 5): una fila por persona u hogar y año, con un identificador que no cambie.
- **Edad, periodo y cohorte** (menú 6): una fila por edad y año.

Los meses y los trimestres pueden estar en castellano, inglés, portugués, francés, italiano, catalán, gallego, alemán o euskera. También vale una sola columna con fechas completas, como `2020-03-01`, `3/1/2020`, `Mar 2020` o `2020Q1`: se pone en la casilla «Año». Los datos diarios, semanales o semestrales hay que agruparlos antes.

## Datos de ejemplo

El módulo incluye una **serie inventada**, [`biblioteca_inventada.csv`](data/biblioteca_inventada.csv): los préstamos mensuales de dos bibliotecas que no existen, entre 2010 y 2021. No son datos reales y solo sirven para practicar. En marzo de 2018, la primera biblioteca abre una sala de estudio y sus préstamos aumentan. La segunda sirve de comparación.

1. En jamovi, pulse las tres rayas de la esquina superior izquierda, «Abrir» y «Biblioteca de Datos». En la carpeta `tiempoSocial`, abra «Biblioteca inventada (datos ficticios)».
2. En «Análisis», pulse «tiempoSocial» y «1. Explorar la serie».
3. Ponga `prestamos` en «Qué se mide», `anio` en «Año» y `mes` en «Mes o trimestre».

Deben salir 144 datos, una media de 3025, un mínimo de 1341 en agosto de 2010 y un máximo de 4569 en mayo de 2021. La misma serie sirve para los menús 2, 3 y 4.

## Comprobaciones

Los resultados se han contrastado con R (`forecast`, `tseries`, `urca` y `plm`) y con Python (`statsmodels`). El módulo contiene solo código de R, sin código compilado. Se ha probado con jamovi 2.7.41 en un Mac con procesador Apple. No se ha probado todavía en Windows, en Linux ni en un Mac con Intel.

> Results have been checked against R (forecast, tseries, urca, plm) and Python (statsmodels). The module contains only R code, with no compiled code.

## Cómo citarlo

Si usa `tiempoSocial` en un trabajo, una publicación o una clase, cítelo así:

> Calvo López, C. (2026). *tiempoSocial: análisis temporal de fenómenos sociológicos en jamovi* [Software]. https://github.com/cristinacalvolopez/tiempoSocial

Añada el número de la versión que haya usado. En BibTeX:

```bibtex
@software{calvolopez_tiemposocial_2026,
  author = {Calvo López, Cristina},
  title  = {tiempoSocial: análisis temporal de fenómenos sociológicos en jamovi},
  year   = {2026},
  url    = {https://github.com/cristinacalvolopez/tiempoSocial}
}
```

GitHub ofrece también la cita en el botón «Cite this repository», a la derecha de esta página.

## Licencia

[GPL-3.0 o posterior](LICENSE). Puede usar, copiar, modificar y compartir `tiempoSocial` libremente, también con fines comerciales. Si distribuye el módulo o una versión modificada, debe conservar los avisos de autoría, indicar los cambios y mantener la misma licencia. Se pide además citarlo como se indica arriba.

## Autoría y contacto

Cristina Calvo López, Universidad Nacional de Educación a Distancia (UNED).

Para avisar de un error o proponer una mejora, abra una [incidencia](https://github.com/cristinacalvolopez/tiempoSocial/issues).
