# tiempoSocial

[Castellano](README.md)

**A jamovi module to study how social phenomena change over time, with menus and help texts in English and Spanish.**

## What it is for

[jamovi](https://www.jamovi.org) is a free statistics program that works with menus. `tiempoSocial` adds a button with six analyses for time series and longitudinal data. No programming is needed.

It is intended for students, teachers and researchers in the social sciences who are not specialists in statistics. Results can be shown with a short text, “How to read it”, and the module warns about frequent problems, such as missing dates, series that are too short or a misread thousands separator.

| Menu | What it does |
|---|---|
| 1. Explore the series | Plots a series, shows its trend, compares years and separates its components |
| 2. Dependence and stationarity | Measures how similar each observation is to the previous ones: correlogram, differences, ADF and KPSS tests |
| 3. Forecast and evaluate | Anticipates the next observations and checks the forecast: smoothing, autoregressive model and ARIMA |
| 4. Changes and events | Compares a series before and after a date: means, expected values, Chow test and difference in differences |
| 5. Trajectories | Follows the same people or households: entries, exits, dropout, fixed effects and Hausman test |
| 6. Age, period and cohort | Compares ages, periods and generations |

The module was created for the course *Análisis Temporal de Fenómenos Sociológicos* at UNED, the Spanish national distance education university.

## Language

The module follows the language of jamovi: Spanish if jamovi is in Spanish and English in any other case. To change it, open the settings (the three dots at the top right of jamovi).

## Installation

1. Install jamovi from [www.jamovi.org](https://www.jamovi.org). On Windows and Mac, choose the “Solid” version: the module was developed with jamovi 2.7.41. On Linux, install the version from [Flathub](https://flathub.org/apps/org.jamovi.jamovi), from the 28 series.
2. In [Releases](https://github.com/cristinacalvolopez/tiempoSocial/releases), download the `.jmo` file for your computer: `Windows_y_Mac_Intel.jmo` for Windows and Intel Macs, `Mac_Apple.jmo` for Macs with an Apple processor and `Linux.jmo` for Linux.
3. In jamovi, open the “Analyses” tab, click “Modules” at the top right, then “jamovi library” and “Sideload”.
4. Click the arrow and choose the `.jmo` file.

## Example data

The module includes three real datasets from the Instituto Nacional de Estadística (INE, Spain), with variable names and categories in English. Each one also has a version in Spanish. In jamovi, click the three lines at the top left, “Open” and “Data Library”, and open the `tiempoSocial` folder.

| Dataset | Menus | What to assign |
|---|---|---|
| Marriages per month (Spain, 2010-2025) | 1 to 4 | `marriages` to “What is measured”, `year` to “Year” and `month` to “Month or quarter” |
| Living conditions panel (Spain, 2022-2025) | 5 | `person` to “Person or household”, `year` to “Year” and `employment` to “Situation studied” |
| Fertility rates by age (Spain, 1975-2025) | 6 | `rate` to “What is measured”, `age` to “Age” and `year` to “Year” |

These are the values you should get:

- **Menu 1:** 192 observations, a mean of 13642, a minimum of 300 in April 2020 and a maximum of 27576 in September 2017.
- **Menu 2:** autocorrelations of 0.56 with the previous observation and 0.83 with the previous year.
- **Menu 3:** with the default options, a mean error of 2,274 marriages (16.5%) in the forecast for 2025.
- **Menu 4:** measure `religious` instead of `marriages` and enter 2020 and March as the date of the event. The mean falls by 54.2%, from 3,153 to 1,443 marriages per month.
- **Menu 5:** enter `Unemployed` in “Categories that count”. In 2022, 9.9% were unemployed, but 18.2% were at least once in the four years.
- **Menu 6:** the map shows how fertility moves to later ages.

The panel is unweighted: its results are for practice and are not estimates for the population. Sources, licence and changes made are in [DATA_SOURCES.md](inst/DATA_SOURCES.md). INE does not take part in, sponsor or endorse this module.

The [`datos`](datos/) folder has more real data on Spain, from INE, the Centro de Investigaciones Sociológicas (CIS) and the POLAT political panel (Universitat Autònoma de Barcelona), with names and documentation in Spanish.

## Using your own data

- **Time series** (menus 1 to 4): one row per date, with a column for the year, another for the month or quarter, if any, and another for what is measured.
- **Trajectories** (menu 5): one row per person or household and year, with an identifier that does not change. Waves numbered 1, 2, 3 are also accepted.
- **Age, period and cohort** (menu 6): one row per age and year.

Months and quarters can be numbers or names in English, Spanish, Portuguese, French, Italian, Catalan, Galician, German or Basque. A single column with full dates also works, such as `2020-03-01`, `3/1/2020`, `Mar 2020` or `2020Q1`: assign it to “Year”. If the order of day and month is ambiguous, day first is assumed. Daily, weekly and half-yearly data must be aggregated first.

## Checks

Results have been checked against R (forecast, tseries, urca, plm) and Python (statsmodels). The module contains only R code, with no compiled code. It has been tested with jamovi 2.7.41 on a Mac with an Apple processor, but not yet on Windows, on Linux or on an Intel Mac.

## How to cite it

> Calvo López, C. (2026). *tiempoSocial: análisis temporal de fenómenos sociológicos en jamovi* [Software]. https://github.com/cristinacalvolopez/tiempoSocial

Please add the version you used. If you use the example data, cite INE as well.

## Licence

[GPL-3.0 or later](LICENSE) for the module. The data keep the terms of the institutions that publish them: see [DATA_SOURCES.md](inst/DATA_SOURCES.md) and, for the `datos` folder, its [README](datos/README.md).

## Author and contact

Cristina Calvo López, Universidad Nacional de Educación a Distancia (UNED). To report an error or suggest an improvement, open an [issue](https://github.com/cristinacalvolopez/tiempoSocial/issues).
