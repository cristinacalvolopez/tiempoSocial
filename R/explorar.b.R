explorarClass <- if (requireNamespace('jmvcore', quietly = TRUE)) R6::R6Class(
    'explorarClass', inherit = explorarBase, private = list(
    .d = NULL, .f = 1L,
    .etq = function(a, p) etq_fecha(self, a, p, private$.f),
    .avisar = function(..., bienvenida = NULL) {
        r <- self$results$aviso
        r$setContent(if (is.null(bienvenida)) caja_aviso(...) else caja_bienvenida(bienvenida))
        r$setVisible(TRUE)
    },
    .run = function() {
        o <- self$options
        if (is.null(o$valor) || is.null(o$anio)) {
            private$.avisar(bienvenida = c(.('<b>To begin</b>, drag the variable that changes over time to “What is measured” and the variable with the years to “Year”. If the data are monthly or quarterly, add the month or quarter as well.')))
            return()
        }
        x <- leer_serie(self, self$data, o$valor, o$anio, o$periodo, isTRUE(o$logaritmo))
        s <- x$s; f <- x$f; av <- x$av; hu <- x$hu
        private$.f <- f
        s$tend <- if (f == 1 || nrow(s) <= f) NA_real_ else as.numeric(stats::filter(s$v, c(.5, rep(1, f - 1), .5) / f, sides = 2))
        private$.d <- s
        r <- s[!is.na(s$v), ]; mi <- which.min(r$v); ma <- which.max(r$v)
        self$results$resumen$setRow(rowNo = 1, values = list(n = nrow(r), desde = private$.etq(r$a[1], r$p[1]), hasta = private$.etq(r$a[nrow(r)], r$p[nrow(r)]),
            media = mean(r$v), min = r$v[mi], cmin = private$.etq(r$a[mi], r$p[mi]), max = r$v[ma], cmax = private$.etq(r$a[ma], r$p[ma])))
        if (f == 1 && (o$comparar || o$tabla || o$componentes || o$tendencia)) av <- c(av, .('With <b>annual data</b> there is no seasonality to study: comparing years, the table of periods, the trend line and the components all need monthly or quarterly data.'))
        corta <- f > 1 && nrow(s) < 2 * f
        if (corta && o$componentes) av <- c(av, .('At least <b>two full years</b> are needed to separate the components.'))
        if (hu > 0 && o$componentes) av <- c(av, .('The components cannot be separated while dates are missing.'))
        if (f > 1 && o$comparar && nzchar(trimws(o$destacar)) && !(leer_anio(o$destacar) %in% r$a)) av <- c(av, sprintf(.('The year you asked to highlight is not in the series, which runs from %d to %d. Write it with four digits.'), min(r$a), max(r$a)))
        if (f > 1 && o$tendencia && nrow(s) <= f) av <- c(av, .('The trend line cannot be drawn: <b>more than one year</b> of data is needed.'))
        # con valores negativos, un % sobre la media no significa nada; con ceros o negativos no se puede multiplicar
        negativos <- !o$logaritmo && any(r$v < 0)
        if (f > 1 && o$tabla && negativos) av <- c(av, .('The series has <b>negative values</b>: the difference from the mean cannot be expressed as a percentage.'))
        sinmult <- o$componentes && o$tipo == 'multiplicativo' && any(r$v <= 0)
        if (f > 1 && sinmult) av <- c(av, .('The <b>multiplicative</b> form requires all values to be greater than zero. Choose the additive form.'))
        # lo que no se puede calcular no deja un apartado vacio
        if (f == 1) for (k in c('anios', 'aniosAyuda', 'meses', 'mesesAyuda')) self$results[[k]]$setVisible(FALSE)
        if (f == 1 || corta || hu > 0 || sinmult) for (k in c('comp', 'compAyuda')) self$results[[k]]$setVisible(FALSE)
        if (length(av)) private$.avisar(av)
        st <- list(s = s, f = f, nom = o$valor)
        self$results$serie$setState(st)
        if (f > 1) {
            self$results$anios$setState(st)
            if (!corta && hu == 0 && !sinmult) self$results$comp$setState(st)
            if (o$tabla) for (k in seq_len(f)) { x <- r$v[r$p == k]; if (length(x)) self$results$meses$addRow(rowKey = k, values = list(
                p = if (f == 12) meses(self)[k] else pon(.('Quarter {n}'), n = k), media = mean(x), dif = if (o$logaritmo) '' else if (negativos || mean(r$v) == 0) .('Not applicable') else paste0(num_es(self, 100 * (mean(x) / mean(r$v) - 1), 1), '%'), min = min(x), max = max(x))) }
        }
        self$results$serieAyuda$setContent(caja_ayuda(self, .('Time runs from left to right and the height shows the value of the variable at each moment. Look at three things: whether the line rises or falls in the long run, whether it repeats the same shape every year and whether any moment breaks the pattern.'),
            if (o$tendencia && f > 1 && nrow(s) > f) .('The thick line is the mean of a full year around each date. Averaging over all the months removes the seasonality and leaves the underlying movement. That is why it does not reach the two ends.'), if (!o$cero) .('The vertical axis does not necessarily start at zero: check the figures before calling a change large or small.')))
        self$results$aniosAyuda$setContent(caja_ayuda(self, .('Each line is a year. If the lines have a similar shape, there is seasonality. A line that stands apart from the others points to an unusual year. The sociological task is to explain why.')))
        self$results$mesesAyuda$setContent(caja_ayuda(self, .('The difference column compares each period with the overall mean. A figure of 50% means that the period is half as high again as the mean, and −50% that it is half the mean. The minimum and maximum show whether any year is far from the usual level.')))
        self$results$compAyuda$setContent(caja_ayuda(self, .('From top to bottom: the data, the trend, the part that repeats every year and what is left unexplained. A large remainder on a date means that something happened that neither the trend nor the time of year explains. The data and the trend share the same vertical axis, so that they can be compared. The other two plots each have their own.'),
            if (o$tipo == 'aditivo') .('In the additive form, the components are added together and the seasonality is expressed in the same units as the data.') else .('In the multiplicative form, the components are multiplied: a seasonality of 1.5 means 50% more than the trend.')))
    },
    .serie = function(image, ggtheme, theme, ...) {
        if (is.null(st <- image$state)) return(FALSE); s <- st$s
        g <- ggplot2::ggplot(s, ggplot2::aes(t, v))
        conT <- self$options$tendencia && st$f > 1
        g <- g + ggplot2::geom_line(colour = if (conT) '#8FB5A6' else VERDE, linewidth = if (conT) .6 else .8, na.rm = TRUE)
        if (conT) g <- g + ggplot2::geom_line(ggplot2::aes(y = tend), colour = NARANJA, linewidth = 1.3, na.rm = TRUE)
        g <- g + eje_anios(s) + ggplot2::scale_y_continuous(labels = function(z) num_es(self, z), limits = if (self$options$cero) c(min(0, s$v, na.rm = TRUE), NA) else NULL) + ggplot2::labs(x = NULL, y = if (self$options$logaritmo) pon(.('{variable} (logarithm)'), variable = st$nom) else st$nom) + tema()
        print(g); TRUE
    },
    .anios = function(image, ggtheme, theme, ...) {
        if (is.null(st <- image$state)) return(FALSE); s <- st$s[!is.na(st$s$v), ]
        q <- leer_anio(self$options$destacar); d <- s[s$a %in% q, ]
        eti <- if (st$f == 12) meses_eje(self) else paste0(.('Q'), 1:4)
        g <- ggplot2::ggplot(s, ggplot2::aes(p, v, group = a)) + ggplot2::geom_line(colour = if (nrow(d)) GRIS else '#6FA593', linewidth = .6)
        if (nrow(d)) g <- g + ggplot2::geom_line(data = d, colour = NARANJA, linewidth = 1.4) + ggplot2::geom_point(data = d, colour = NARANJA, size = 2) +
            ggplot2::annotate('text', x = st$f + .15, y = d$v[which.max(d$p)], label = q, colour = NARANJA, hjust = 0, fontface = 'bold', size = 4.5)
        g <- g + ggplot2::scale_x_continuous(breaks = seq_len(st$f), labels = eti, expand = ggplot2::expansion(mult = c(.02, .08))) +
            ggplot2::scale_y_continuous(labels = function(z) num_es(self, z), limits = if (self$options$cero) c(min(0, s$v), NA) else NULL) + ggplot2::labs(x = NULL, y = st$nom) + tema()
        print(g); TRUE
    },
    .comp = function(image, ggtheme, theme, ...) {
        if (is.null(st <- image$state)) return(FALSE); s <- st$s; m <- self$options$tipo == 'multiplicativo'
        x <- stats::decompose(stats::ts(s$v, start = c(s$a[1], s$p[1]), frequency = st$f), type = if (m) 'multiplicative' else 'additive')
        n <- c(.('Data'), .('Trend'), .('Seasonality'), .('Remainder'))
        l <- data.frame(t = rep(s$t, 4), k = factor(rep(n, each = nrow(s)), n), v = c(s$v, x$trend, x$seasonal, x$random))
        eje <- data.frame(t = s$t[1], k = factor(rep(.('Trend'), 2), n), v = range(s$v, if (!self$options$logaritmo && min(s$v) >= 0) 0))
        eje <- rbind(eje, transform(eje, k = factor(.('Data'), n)))
        g <- ggplot2::ggplot(l, ggplot2::aes(t, v, colour = k)) + ggplot2::geom_blank(data = eje) + ggplot2::geom_line(linewidth = .7, na.rm = TRUE, show.legend = FALSE) +
            ggplot2::facet_wrap(~k, ncol = 1, scales = 'free_y') + ggplot2::scale_colour_manual(values = c(TINTA, NARANJA, VERDE, '#7A6A9B')) +
            eje_anios(s) + ggplot2::scale_y_continuous(labels = function(z) num_es(self, z)) + ggplot2::labs(x = NULL, y = NULL) + tema()
        print(g); TRUE
    })
)
