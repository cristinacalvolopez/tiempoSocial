# Idiomas. Los textos estan en ingles dentro de .() y su traduccion, en jamovi/i18n. Las funciones que muestran textos reciben self,
# porque jamovi sabe por el que idioma toca. pon() rellena los huecos de una frase: pon('{n} years', n = 3)
pon <- function(texto, ...) { v <- list(...); for (k in names(v)) texto <- gsub(paste0('{', k, '}'), as.character(v[[k]]), texto, fixed = TRUE); texto }
frases <- function(...) paste(c(...), collapse = ' ')
lista_textos <- function(x) strsplit(x, ';', fixed = TRUE)[[1]]
meses <- function(self) lista_textos(.('January;February;March;April;May;June;July;August;September;October;November;December'))
meses_eje <- function(self) lista_textos(.('Jan;Feb;Mar;Apr;May;Jun;Jul;Aug;Sep;Oct;Nov;Dec'))
meses_fecha <- function(self) lista_textos(.('Jan.;Feb.;Mar.;Apr.;May;June;July;Aug.;Sept.;Oct.;Nov.;Dec.'))
periodo_txt <- function(self, f) if (f == 12) .('month') else if (f == 4) .('quarter') else .('year')
periodos_txt <- function(self, f) if (f == 12) .('months') else if (f == 4) .('quarters') else .('years')
VERDE <- '#0F6B4F'; GRIS <- '#B9C2BE'; NARANJA <- '#C8551B'; TINTA <- '#26332E'

# Tres primeras letras de cada mes en castellano, ingles, portugues, frances, italiano, catalan, gallego, aleman y euskera
MESES3 <- list(c('ene','jan','gen','xan','urt'), c('feb','fev','ots'), c('mar'), c('abr','apr','avr','api'), c('may','mai','mag','mei'), c('jun','giu','xun','eka'),
    c('jul','lug','xul','uzt'), c('ago','aug','aou','abu'), c('sep','set','ira'), c('oct','out','ott','okt','urr'), c('nov','aza'), c('dic','dec','dez','des','abe'))
sin_tildes <- function(x) chartr('\u00e1\u00e9\u00ed\u00f3\u00fa\u00e0\u00e8\u00ec\u00f2\u00f9\u00e2\u00ea\u00ee\u00f4\u00fb\u00e4\u00eb\u00ef\u00f6\u00fc\u00e3\u00f5\u00f1\u00e7', 'aeiouaeiouaeiouaeiouaonc', tolower(trimws(as.character(x))))
# Mes de un nombre ("Enero", "Jan", "15 march", "juil."). NA si no lo es
mes_nombre <- function(u) {
    u <- sub('^[0-9]{1,2}[ .-]+(de )?', '', u); a <- substr(u, 1, 3); m <- rep(NA_real_, length(u))
    for (k in 1:12) m[a %in% MESES3[[k]]] <- k
    m[grepl('^juin', u)] <- 6; m[grepl('^juil', u)] <- 7; m
}
# Lee meses y trimestres: "Enero", "January", "M01", "T3", "Q3", "3T", "III", "Third quarter", "2016M01", "Jan 2020", "2020-03-01", 1..12...
# Devuelve p (numero) y tipo: 'mes', 'trimestre', 'otro' (semestres y semanas, que no se usan) o '' si es un numero suelto
leer_periodos <- function(x) {
    # se lee cada texto distinto una sola vez; las fechas con barras se interpretan mirando toda la columna
    todo <- sin_tildes(x); t <- unique(todo); p <- rep(NA_real_, length(t)); tipo <- rep('', length(t))
    num <- function(z) suppressWarnings(as.numeric(z))
    # fechas completas: 2020-03-01, 01/03/2020 o 3/1/2020
    iso <- '^(1[89]|20)[0-9]{2}([-/.])([0-9]{1,2})\\2[0-9]{1,2}([t ].*)?$'; k <- grepl(iso, t); p[k] <- num(sub(iso, '\\3', t[k])); tipo[k] <- 'mes'
    dma <- '^([0-9]{1,2})([-/.])([0-9]{1,2})\\2(1[89]|20)[0-9]{2}( .*)?$'; k <- grepl(dma, t)
    if (any(k)) {
        d1 <- num(sub(dma, '\\1', t[k])); d2 <- num(sub(dma, '\\3', t[k]))
        # orden ingles (mes/dia) si el segundo numero pasa de 12 o si es el unico que no cambia
        ingles <- any(d2 > 12) || (!any(d1 > 12) && length(unique(d2)) == 1 && length(unique(d1)) > 1)
        p[k] <- if (ingles) d1 else d2; tipo[k] <- 'mes'
    }
    junto <- '^(1[89]|20)[0-9]{2}(0[1-9]|1[0-2])([0-3][0-9])?$'; k <- grepl(junto, t); p[k] <- num(sub(junto, '\\2', t[k])); tipo[k] <- 'mes'
    # lo demas: se quita el anio y se mira lo que queda
    r <- which(tipo == '' & !is.na(t)); u <- gsub('(^|[^0-9])(1[89]|20)[0-9]{2}(?![0-9])', '\\1', t[r], perl = TRUE); con <- nchar(u) < nchar(t[r])
    u <- gsub('^[-/. ,_()]+|[-/. ,_()]+$', '', u)
    m <- mes_nombre(u); q <- rep(NA_real_, length(u))
    f1 <- '^([1-4]) ?(t|q|er|o|a|st|nd|rd|th|e|\u00ba|\u00b0|\u00aa|\\.)([^a-z0-9].*|rim.*|uart.*)?$'; k <- grepl(f1, u); q[k] <- num(sub(f1, '\\1', u[k]))
    rom <- match(sub('[ .]*(t|q|trim.*|quart.*)?$', '', u), c('i', 'ii', 'iii', 'iv')); q <- ifelse(is.na(q), rom, q)
    ord <- match(substr(u, 1, 3), c('pri', 'seg', 'ter', 'cua', 'fir', 'sec', 'thi', 'fou')); ord <- (ord - 1) %% 4 + 1; q <- ifelse(is.na(q) & grepl('trim|quart', u), ord, q)
    f2 <- '^(t|q|trim[a-z]*|quart[a-z]*|qtr|kv)[ ._-]*0?([1-4])$'; k <- grepl(f2, u); q[k] <- num(sub(f2, '\\2', u[k]))
    f3 <- '^(m|mes|month|mois|mese)[ ._-]*0?([0-9]{1,2})$'; k <- grepl(f3, u); m[k & is.na(m)] <- num(sub(f3, '\\2', u[k & is.na(m)]))
    otro <- grepl('^(s|h|w)[ ._-]*[0-9]{1,2}$|^[12] ?(s|h)$|semes|half|week|seman', u)
    n <- ifelse(grepl('^[0-9]{1,2}$', u), num(u), NA)
    p[r] <- ifelse(otro, NA, ifelse(!is.na(m), m, ifelse(!is.na(q), q, n)))
    # 2020-03 es un mes; un 3 suelto puede ser un mes o un trimestre
    tipo[r] <- ifelse(otro, 'otro', ifelse(!is.na(m), 'mes', ifelse(!is.na(q), 'trimestre', ifelse(!is.na(n) & con, 'mes', ''))))
    i <- match(todo, t); list(p = p[i], tipo = tipo[i])
}
leer_periodo <- function(x) leer_periodos(x)$p
# Meses dentro de la columna del anio ("2020-03-01", "Jan 2020", "2020Q1"). NULL si solo hay anios
periodo_en_anio <- function(x, a) {
    r <- leer_periodos(x); k <- !is.na(a) & !is.na(x)
    if (!any(k)) return(NULL)
    if (all(r$tipo[k] == 'otro')) return(r)
    p <- r$p[k]
    if (anyNA(p) || any(p < 1 | p > 12) || length(unique(p)) < 2) return(NULL)
    if (all(p == (a[k] + 1) %% 100)) return(NULL) # cursos: 2009-10, 2010-11
    r
}
leer_anio <- function(x) {
    t <- as.character(x)
    suppressWarnings(as.integer(ifelse(grepl('(1[89]|20)[0-9]{2}', t), sub('^.*?((1[89]|20)[0-9]{2}).*$', '\\1', t, perl = TRUE), NA)))
}
# 'seguro': decimales de tres cifras junto a enteros grandes (7.485 y 300). 'posible': casi todo con tres decimales
parece_miles <- function(v) {
    v <- v[!is.na(v)]
    if (length(v) < 5) return('no')
    dec <- abs(v - round(v)) > 1e-9
    if (mean(dec) <= .5 || any(abs(v * 1000 - round(v * 1000)) > 1e-6) || stats::median(v) >= 1000) return('no')
    tres <- mean(abs(v * 100 - round(v * 100)) > 1e-6)
    if (tres > .5 && any(!dec & v >= 100)) 'seguro' else if (tres > .75 && min(v) >= 1) 'posible' else 'no'
}
# Numeros con los signos del idioma, que se toman del ejemplo 1,234.5 traducido
num_es <- function(self, x, d = NULL) {
    ej <- .('1,234.5'); dec <- substr(ej, nchar(ej) - 1, nchar(ej) - 1); mil <- substr(ej, 2, nchar(ej) - 5)
    if (is.null(d)) d <- if (max(abs(x), na.rm = TRUE) >= 100) 0 else 1
    sub('^-', '\u2212', sub('^-(0([^0-9]0*)?)$', '\\1', formatC(x, format = 'f', digits = d, big.mark = mil, decimal.mark = dec)))
}
tema <- function() ggplot2::theme_minimal(base_size = 13) + ggplot2::theme(
    panel.grid.minor = ggplot2::element_blank(), panel.grid.major.x = ggplot2::element_blank(),
    panel.grid.major.y = ggplot2::element_line(colour = '#E3E8E6', linewidth = .4),
    text = ggplot2::element_text(colour = TINTA), axis.text = ggplot2::element_text(colour = '#56625D'),
    plot.background = ggplot2::element_rect(fill = 'white', colour = NA), strip.text = ggplot2::element_text(hjust = 0, face = 'bold'))
etq_fecha <- function(self, a, p, f) if (f == 12) pon(.('{month} {year}'), month = meses(self)[p], month_lower = tolower(meses(self)[p]), year = a) else if (f == 4) pon(.('{year}, quarter {quarter}'), year = a, quarter = p) else as.character(a)
texto_html <- function(x) gsub('>', '&gt;', gsub('<', '&lt;', gsub('&', '&amp;', x, fixed = TRUE), fixed = TRUE), fixed = TRUE)
caja_aviso <- function(...) paste0('<div style="border-left:4px solid #C8551B;padding:6px 12px;max-width:640px"><p>', paste(c(...), collapse = '</p><p>'), '</p></div>')
# Lee fechas y valores, avisa de lo que falla y devuelve la serie completa y en orden. La usan todos los menus.
# s: i (posicion), a (anio), p (periodo), v (valor), t (fecha decimal); f: 12, 4 o 1; av: avisos; hu: fechas que faltan
leer_serie <- function(self, datos, valor, anio, periodo = NULL, logaritmo = FALSE) {
    v <- jmvcore::toNumeric(datos[[valor]]); v[!is.finite(v)] <- NA # una columna calculada puede dar infinitos
    a <- leer_anio(datos[[anio]])
    av <- character()
    per <- if (is.null(periodo)) periodo_en_anio(datos[[anio]], a) else leer_periodos(datos[[periodo]])
    if (any(per$tipo == 'otro' & !is.na(a))) jmvcore::reject(.('The data look weekly or half-yearly. The module works with annual, quarterly or monthly data: aggregate them first, for example with the mean of each month or year.'))
    if (is.null(periodo) && !is.null(per)) av <- c(av, pon(.('The months or quarters have been read from the variable “{variable}”, which contains full dates.'), variable = texto_html(anio)))
    p <- if (is.null(per)) rep(1L, length(v)) else per$p
    ok <- !is.na(a) & !is.na(p)
    if (!any(ok) && any(!is.na(a))) jmvcore::reject(.('The years are recognized, but not the months or quarters. Write them by name (January), as a number (1) or as Q1.'))
    if (!any(ok)) jmvcore::reject(.('No year or period is recognized. Check that the variable in “Year” contains four-digit years.'))
    if (any(!ok)) av <- c(av, if (sum(!ok) == 1) .('<b>1 row without a recognizable date</b> has not been used.') else pon(.('<b>{n} rows without a recognizable date</b> have not been used.'), n = sum(!ok)))
    d <- data.frame(a = a[ok], p = as.integer(p[ok]), v = v[ok])
    if (all(is.na(d$v))) jmvcore::reject(pon(.('The variable “{variable}” contains no numbers. Check that you have chosen the right column.'), variable = valor))
    if (anyDuplicated(d[c('a', 'p')])) jmvcore::reject(.('There are several rows for the same date. A series needs a single observation per date: filter the data first (for example, a single region), add the month or quarter or, if the data are daily, aggregate them by month.'))
    f <- if (is.null(per)) 1L else if (max(d$p) > 4 || any(per$tipo == 'mes')) 12L else 4L
    if (max(d$p) > 12 || min(d$p) < 1) jmvcore::reject(.('Periods must be months (1 to 12) or quarters (1 to 4).'))
    # fechas o meses separados de tres en tres (enero, abril, julio y octubre): son trimestres
    if (f == 12 && length(m3 <- sort(unique(d$p))) == 4 && all(diff(m3) == 3)) { d$p <- match(d$p, m3); f <- 4L; av <- c(av, .('There is one observation every three months. They are treated as <b>quarters</b>.')) }
    pm <- parece_miles(d$v)
    if (pm == 'seguro') av <- c(av, .('<b>Check the thousands separator.</b> jamovi seems to have read a full stop that separates thousands as a decimal point: 7.485, meaning more than seven thousand, has become a little over seven. The results below are not valid. Make a copy of the original file, remove the full stops with a text editor and open it again.'))
    if (pm == 'posible') av <- c(av, .('<b>Check the thousands separator.</b> Almost all the values have three decimal places. If they are large numbers in the original file, such as 34.123 for more than thirty-four thousand, jamovi has read the full stop as a decimal point: remove the full stops in a copy of the file and open it again. If the decimals are correct, ignore this warning.'))
    if (logaritmo) { if (any(d$v <= 0, na.rm = TRUE)) jmvcore::reject(.('Logarithms require all values to be greater than zero.')); d$v <- log(d$v) }
    i <- (d$a * f + d$p - 1L)
    todo <- seq(min(i), max(i))
    s <- data.frame(i = todo, a = todo %/% f, p = todo %% f + 1L, v = d$v[match(todo, i)])
    s$t <- s$a + (s$p - 1) / f
    hu <- sum(is.na(s$v))
    if (hu > 0) av <- c(av, if (hu == 1) .('<b>1 date is missing</b> within the series. It appears as a gap in the plot.') else pon(.('<b>{n} dates are missing</b> within the series. They appear as gaps in the plot.'), n = hu))
    list(s = s, f = f, av = av, hu = hu)
}
caja_ayuda <- function(self, ...) paste0('<div style="background:#F1F6F3;padding:8px 14px;max-width:640px"><p><b>', .('How to read it.'), '</b> ', paste(c(...), collapse = '</p><p>'), '</p></div>')
eje_anios <- function(s) { an <- diff(range(s$a)) + 1; ggplot2::scale_x_continuous(breaks = seq(min(s$a), max(s$a), by = max(1, ceiling(an / 9))), expand = ggplot2::expansion(mult = c(.01, .03))) }

# --- Menu 2 -----------------------------------------------------------------------------------------
# Diferencia que respeta la longitud: las primeras fechas quedan vacias
difiere <- function(x, k) c(rep(NA_real_, k), x[-seq_len(k)] - x[seq_len(length(x) - k)])
# Autocorrelaciones de 1 a m. Es la funcion acf de R; con huecos usa las parejas de fechas disponibles
autocor <- function(x, m) as.numeric(stats::acf(x, lag.max = m, plot = FALSE, na.action = stats::na.pass)$acf)[-1]
# Divide n datos en tramos de anios completos (f datos por anio). Devuelve NULL si no salen al menos dos
hacer_tramos <- function(n, f) {
    u <- n %/% f; k <- min(4, u %/% (if (f == 1) 5 else 2))
    if (k < 2) return(NULL)
    c(rep(seq_len(k), times = diff(floor(seq(0, u, length.out = k + 1))) * f), rep(NA, n - u * f))
}
# Dickey-Fuller aumentada con constante. Retardos por AIC, valor limite del 5% de MacKinnon (2010)
prueba_adf <- function(x) {
    n <- length(x); m <- min(ceiling(12 * (n / 100)^.25), n %/% 2 - 2); dx <- diff(x)
    ajusta <- function(k, desde) {
        j <- desde:length(dx)
        X <- cbind(1, x[j], if (k > 0) vapply(seq_len(k), function(q) dx[j - q], numeric(length(j))))
        z <- stats::lm.fit(X, dx[j]); if (z$rank < ncol(X)) stop('singular')
        s2 <- sum(z$residuals^2) / (length(j) - ncol(X)); if (s2 < 1e-12 * stats::var(dx)) stop('singular')
        list(t = z$coefficients[[2]] / sqrt(s2 * chol2inv(z$qr$qr[, seq_len(ncol(X)), drop = FALSE])[2, 2]), aic = length(j) * log(sum(z$residuals^2) / length(j)) + 2 * ncol(X), n = length(j))
    }
    k <- which.min(vapply(0:m, function(k) ajusta(k, m + 1)$aic, 1)) - 1
    z <- ajusta(k, k + 1)
    list(e = z$t, k = k, lim = -2.86154 - 2.8903 / z$n - 4.234 / z$n^2 - 40.04 / z$n^3)
}
# KPSS de nivel, con la ventana corta habitual en R. Valor limite del 5%: 0,463
prueba_kpss <- function(x) {
    n <- length(x); e <- x - mean(x); l <- trunc(4 * (n / 100)^.25)
    s2 <- sum(e^2) / n + 2 / n * sum(vapply(seq_len(l), function(i) (1 - i / (l + 1)) * sum(e[-seq_len(i)] * e[seq_len(n - i)]), 1))
    list(e = sum(cumsum(e)^2) / n^2 / s2, k = l, lim = .463)
}

# --- Menu 3 -----------------------------------------------------------------------------------------
nombre_arima <- function(o, S, f) paste0('(', paste(o, collapse = ','), ')', if (f > 1) paste0('(', paste(S, collapse = ','), ')'))
# Modelos ARIMA candidatos. Las diferencias son las mismas en todos, para poder comparar AIC y BIC
candidatos <- function(z, f) {
    D <- as.integer(f > 1); w <- if (D) diff(z, f) else z
    d <- if (D) as.integer(tryCatch({ k <- prueba_kpss(w); isTRUE(k$e >= k$lim) }, error = function(e) TRUE)) else 1L
    O <- list(c(1, d, 0), c(0, d, 1), c(1, d, 1), c(2, d, 0)); if (d == 1) O <- c(O, list(c(0, 1, 0)))
    C <- lapply(O, function(o) tryCatch({
        m <- suppressWarnings(stats::arima(stats::ts(z, frequency = f), order = o, seasonal = list(order = c(0, D, D), period = f), method = 'ML'))
        list(m = m, nom = nombre_arima(o, c(0, D, D), f), aic = stats::AIC(m), bic = m$aic + (log(m$nobs) - 2) * (length(m$coef) + 1), np = length(m$coef))
    }, error = function(e) NULL))
    C <- C[!vapply(C, is.null, TRUE)]; if (!length(C)) stop('sin modelos'); C
}
# Prediccion a h periodos. m: prediccion; l y u: intervalo del 95%; res: residuos; np: parametros
predice <- function(z, f, h, metodo) {
    y <- stats::ts(z, frequency = f); q <- stats::qnorm(.975)
    if (metodo == 'repetir') {
        e <- diff(z, f); se <- sqrt(mean(e^2)) * sqrt((seq_len(h) - 1) %/% f + 1); m <- rep(utils::tail(z, f), length.out = h)
        return(list(m = m, l = m - q * se, u = m + q * se, res = e, np = 0))
    }
    if (metodo == 'suavizado') {
        w <- suppressWarnings(if (f > 1) stats::HoltWinters(y) else stats::HoltWinters(y, gamma = FALSE))
        p <- unclass(stats::predict(w, h, prediction.interval = TRUE, level = .95))
        if (any(!is.finite(p))) stop('suavizado')
        return(list(m = as.numeric(p[, 'fit']), l = as.numeric(p[, 'lwr']), u = as.numeric(p[, 'upr']), res = as.numeric(stats::residuals(w)), np = 0))
    }
    if (metodo == 'autorregresivo') {
        # AR(1) con constante sobre la diferencia anual (o con el dato anterior si los datos son anuales)
        n <- length(z); t1 <- seq_len(n) / f; t2 <- (n + seq_len(h)) / f
        w <- stats::arima(y, order = if (f > 1) c(1, 0, 0) else c(1, 1, 0), seasonal = list(order = c(0, as.integer(f > 1), 0), period = f), xreg = cbind(deriva = t1), method = 'ML')
        p <- stats::predict(w, h, newxreg = cbind(deriva = t2)); m <- as.numeric(p$pred); se <- as.numeric(p$se)
        return(list(m = m, l = m - q * se, u = m + q * se, res = as.numeric(stats::residuals(w)), np = 1, phi = w$coef[['ar1']]))
    }
    C <- candidatos(z, f); w <- C[[which.min(vapply(C, function(k) k$bic, 1))]]
    p <- stats::predict(w$m, h); m <- as.numeric(p$pred); se <- as.numeric(p$se)
    list(m = m, l = m - q * se, u = m + q * se, res = as.numeric(stats::residuals(w$m)), np = w$np, nom = w$nom)
}
# Error medio absoluto, el mismo en %, y cuantas veces acierta el intervalo
evalua <- function(self, b) {
    b <- b[!is.na(b$real), ]; if (!nrow(b)) return(list(e = '', p = '', d = ''))
    e <- abs(b$real - b$m)
    list(e = num_es(self, mean(e), if (stats::median(abs(b$real)) >= 100) 0 else 2), p = if (any(b$real <= 0)) .('Not applicable') else paste0(num_es(self, 100 * mean(e / b$real), 1), '%'), d = pon(.('{hits} of {total}'), hits = sum(b$real >= b$l & b$real <= b$u), total = nrow(b)))
}
etq_corta <- function(self, a, p, f) if (f == 12) paste(meses_fecha(self)[p], a) else if (f == 4) paste0(.('Q'), p, ' ', a) else as.character(a)

# --- Menus 5 y 6 ------------------------------------------------------------------------------------
# Que filas estan en las categorias escritas (nombres o codigos separados por ;). NA si no hay dato
en_categorias <- function(self, x, texto, nombre) {
    pide <- trimws(strsplit(texto, ';', fixed = TRUE)[[1]]); pide <- pide[nzchar(pide)]
    e <- as.character(x); cod <- if (is.factor(x)) tryCatch(as.character(jmvcore::toNumeric(x)), error = function(z) e) else e
    n <- function(z) chartr('\u00e1\u00e9\u00ed\u00f3\u00fa', 'aeiou', tolower(trimws(z)))
    falta <- pide[!(n(pide) %in% n(e)) & !(pide %in% cod)]
    if (length(falta)) jmvcore::reject(pon(.('The category “{category}” is not in {variable}. The categories are: {list}. Write them in the same way, separated by semicolons.'), category = falta[1], variable = nombre, list = ver_categorias(x)))
    r <- n(e) %in% n(pide) | cod %in% pide; r[is.na(x) | !nzchar(e)] <- NA; r
}
ver_categorias <- function(x) { v <- if (is.factor(x)) levels(droplevels(x)) else as.character(sort(unique(x))); paste(utils::head(v[nzchar(v)], 12), collapse = '; ') }
pct_es <- function(self, x, d = 1) if (length(x) != 1 || !is.finite(x)) '' else paste0(num_es(self, 100 * x, d), '%')
ent_es <- function(self, x) { ej <- .('1,234.5'); formatC(x, format = 'd', big.mark = substr(ej, 2, nchar(ej) - 5), decimal.mark = substr(ej, nchar(ej) - 1, nchar(ej) - 1)) }
# Panel: y (0/1) frente a x (0/1), con el anio como control. Efectos fijos con errores agrupados por persona
panel_xy <- function(id, an, y, x) {
    g <- match(id, unique(id)); n <- max(g); Ti <- tabulate(g, n); N <- length(y)
    med <- function(M) rowsum(M, g, reorder = FALSE) / Ti
    A <- if (length(unique(an)) > 1) stats::model.matrix(~factor(an))[, -1, drop = FALSE] else matrix(0, N, 0)
    X <- cbind(x = x, A); mX <- med(X); my <- med(matrix(y)); Xw <- X - mX[g, , drop = FALSE]; yw <- y - my[g]
    XX <- solve(crossprod(Xw)); b <- drop(XX %*% crossprod(Xw, yw)); e <- drop(yw - Xw %*% b); K <- ncol(X)
    S <- rowsum(Xw * e, g, reorder = FALSE); V <- XX %*% crossprod(S) %*% XX * n / (n - 1)
    s2 <- sum(e^2) / (N - n - K)
    # efectos aleatorios de Swamy-Arora para paneles incompletos (Baltagi y Chang), como los calcula plm
    Zb <- cbind(1, mX); q <- qr(Zb * sqrt(Ti)); rb <- qr.resid(q, my * sqrt(Ti)); ZR <- Zb[, q$pivot[seq_len(q$rank)], drop = FALSE] # sin huecos, los anios repiten la constante
    tr <- sum(diag(solve(crossprod(ZR * sqrt(Ti)), crossprod(ZR * Ti))))
    s2u <- max(0, (sum(rb^2) - (n - q$rank) * s2) / (N - tr))
    th <- 1 - sqrt(s2 / (Ti * s2u + s2)); Z <- cbind(1, X) - th[g] * cbind(1, mX)[g, ]; yz <- y - th[g] * my[g]
    ZZ <- solve(crossprod(Z)); br <- drop(ZZ %*% crossprod(Z, yz)); s2r <- sum((yz - Z %*% br)^2) / (N - K - 1)
    list(fe = b[[1]], se = sqrt(V[1, 1]), v = s2 * XX[1, 1], re = br[[2]], vr = s2r * ZZ[2, 2])
}
leer_lista <- function(t) { v <- suppressWarnings(as.integer(trimws(strsplit(t, '[;, ]+')[[1]]))); unique(v[!is.na(v)]) }
