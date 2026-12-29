dependenciaClass <- if (requireNamespace('jmvcore', quietly = TRUE)) R6::R6Class(
    'dependenciaClass', inherit = dependenciaBase, private = list(
    .avisar = function(..., bienvenida = NULL) {
        r <- self$results$aviso
        r$setContent(if (is.null(bienvenida)) caja_aviso(...) else caja_bienvenida(bienvenida))
        r$setVisible(TRUE)
    },
    .ocultar = function(...) for (k in c(...)) self$results[[k]]$setVisible(FALSE),
    .run = function() {
        o <- self$options; R <- self$results
        if (is.null(o$valor) || is.null(o$anio)) {
            private$.avisar(bienvenida = c(.('<b>To begin</b>, drag the variable that changes over time to “What is measured” and the variable with the years to “Year”. If the data are monthly or quarterly, add the month or quarter as well.')))
            return()
        }
        todos <- c('resumen', 'dif', 'difAyuda', 'frente', 'frenteAyuda', 'corr', 'corrAyuda', 'tabla', 'tramos', 'medias', 'tramosAyuda', 'pruebas', 'conclusion', 'pruebasAyuda')
        x <- leer_serie(self, self$data, o$valor, o$anio, o$periodo)
        s <- x$s; f <- x$f; av <- x$av
        per <- periodo_txt(self, f); pers <- periodos_txt(self, f)
        # serie que se analiza: tal cual o en diferencias
        q <- o$serie
        if (f == 1 && q %in% c('difa', 'ambas')) {
            av <- c(av, if (q == 'difa') .('With <b>annual data</b>, the previous observation is already that of the previous year. That difference has been calculated.') else .('With <b>annual data</b> only one difference is possible, that from the previous year. It is the one calculated.'))
            q <- 'dif1'
        }
        y <- s$v
        if (q %in% c('difa', 'ambas')) y <- if (nrow(s) > f) difiere(y, f) else rep(NA_real_, nrow(s))
        if (q %in% c('dif1', 'ambas')) y <- if (nrow(s) > 1) difiere(y, 1) else NA_real_
        s$y <- y
        nomq <- switch(q, dif1 = .('Difference from previous value'), difa = .('Difference from previous year'), ambas = .('Both differences'), .('Unchanged'))
        con <- which(!is.na(y)); n <- length(con)
        if (n < 10) {
            private$.avisar(av, sprintf(.('The series is <b>too short</b>: %d observations are left and at least ten are needed to study dependence.'), n))
            private$.ocultar(todos); return()
        }
        if (stats::sd(y[con]) < 1e-9 * max(1, abs(mean(y[con])))) {
            private$.avisar(av, .('All the observations in the series analyzed are <b>equal</b>. If nothing varies, there is no dependence to measure.'))
            private$.ocultar(todos); return()
        }
        z <- s[min(con):max(con), ]; N <- nrow(z); hu <- sum(is.na(z$y))
        if (hu > 0) av <- c(av, .('As dates are missing, the autocorrelations are calculated only with the pairs of dates that have data. Read them with caution.'))
        if (n < 30) av <- c(av, sprintf(.('The series has <b>few observations</b> (%d). The results are a guide, but they do not allow firm conclusions.'), n))
        lim <- stats::qnorm(.975) / sqrt(n)
        m <- min(switch(as.character(f), '12' = 36L, '4' = 16L, 10L), N %/% 3)
        r <- autocor(z$y, max(m, if (N >= 2 * f) f + 1 else 1))
        ra <- if (f > 1 && N >= 2 * f) r[f] else NA
        R$resumen$setRow(rowNo = 1, values = list(serie = nomq, n = n, r1 = num_es(self, r[1], 2), ra = if (is.na(ra)) '' else num_es(self, ra, 2), lim = paste0('\u00b1', num_es(self, lim, 2))))
        # hay pauta anual si la distancia de un anio destaca sobre sus vecinas; si no, puede ser solo la tendencia
        anual <- f > 1 && !is.na(ra) && ra > lim && ra > r[f - 1] && ra > r[f + 1]
        if (f == 1) R$resumen$getColumn('ra')$setVisible(FALSE)
        # jamovi no entiende los parentesis en las condiciones del .r.yaml: estas dos se deciden aqui
        if (!o$ayuda || !(o$correlograma || o$valores)) private$.ocultar('corrAyuda')
        if (!o$ayuda) private$.ocultar('difAyuda')
        nom <- if (q == 'no') o$valor else pon(.('{variable} (difference)'), variable = o$valor)

        # antes y despues de la diferencia
        if (q == 'no') private$.ocultar('dif', 'difAyuda') else {
            R$dif$setState(list(s = s[c('a', 't', 'v', 'y')], nom = c(.('Original data'), nomq)))
            R$difAyuda$setContent(caja_ayuda(self, frases(.('The data are at the top and their changes below.'), pon(switch(q,
                dif1 = .('Each point on the lower line is the value of one {period} minus that of the previous {period}. Above zero, the series has risen; below, it has fallen.'),
                difa = .('Each point on the lower line is the value of one {period} minus that of the same {period} of the previous year. This removes what repeats every year. Above zero, the series has risen since the previous year; below, it has fallen.'),
                ambas = .('First the same {period} of the previous year is subtracted and then the previous observation. This removes the seasonality and the trend. The result shows whether the change from one year to the next is speeding up or slowing down.')), period = per)),
                .('From here on, all the results refer to the lower line. They no longer describe how much there is, but how much it changes.')))
        }

        # cada dato frente a uno anterior
        k <- if (o$distancia == 'anio' && f > 1) f else 1L
        if (o$distancia == 'anio' && f == 1 && o$frente) av <- c(av, .('With annual data, “One year before” and “The previous observation” are the same.'))
        ant <- pon(if (k == 1) .('previous {period}') else .('same {period} of the previous year'), period = per)
        if (k > 1 && N < 2 * f) {
            if (o$frente) av <- c(av, .('At least <b>two years</b> are needed to compare each observation with the one a year before.'))
            private$.ocultar('frente', 'frenteAyuda')
        } else {
            R$frente$setTitle(pon(.('Each {period} against the {earlier}'), period = per, earlier = ant))
            R$frente$setState(list(x = z$y[seq_len(N - k)], y = z$y[-seq_len(k)], r = r[k], ex = paste0(nom, ', ', ant), ey = pon(.('{variable}, each {period}'), variable = nom, period = per)))
        }
        R$frenteAyuda$setContent(caja_ayuda(self, pon(.('Each point is one {period}. Its position from left to right shows the value of the {earlier} and its height, the value of that {period}. If the points form a rising band, a high value tends to be followed by another high one: the series has memory. If the band falls, a high value tends to be followed by a low one. If they form a shapeless cloud, knowing the past value does not help to know the next one. Points very far from the others are exceptional moments.'), period = per, earlier = ant),
            .('Autocorrelation sums up that relationship in one number. It runs from \u22121 to 1, and a value near 0 means there is none. That an observation resembles the previous one does not mean that one causes the other.')))

        # correlograma
        R$corr$setState(list(r = r[seq_len(m)], lim = lim, f = f))
        R$corrAyuda$setContent(caja_ayuda(self, frases(pon(.('Each bar is an autocorrelation. The first compares each observation with the previous one; the second, with the one two {periods} before, and so on.'), periods = pers), if (f > 1) .('Lags of full years are shown in orange.'),
            .('The gray band marks what could be due to chance. With many bars, it is normal for one or another to fall just outside the band.')),
            frases(.('If the bars fall very slowly, the series has a trend or its level changes little by little.'), if (f > 1) .('If the orange bars stand out from the others, there is seasonality.'), .('If almost all of them stay within the band, the series has hardly any memory.'))))
        if (f > 1 && m < f && o$correlograma) av <- c(av, .('The correlogram <b>does not reach a lag of one year</b>, because there are few observations. It cannot show whether there is seasonality.'))
        if (o$valores) for (j in seq_len(m)) R$tabla$addRow(rowKey = j, values = list(k = j, r = num_es(self, r[j], 2), fuera = if (abs(r[j]) > lim) .('Yes') else .('No')))

        # tramos
        if (o$comparar) {
            g <- hacer_tramos(N, f)
            if (is.null(g)) {
                av <- c(av, if (f == 1) .('At least <b>ten years</b> are needed to compare segments.') else .('At least <b>four full years</b> are needed to compare segments.'))
                private$.ocultar('tramos', 'medias', 'tramosAyuda')
            } else {
                z$g <- g; tr <- lapply(split(z, z$g), function(b) list(b = b, m = mean(b$y, na.rm = TRUE), d = stats::sd(b$y, na.rm = TRUE)))
                R$tramos$setState(list(z = z[c('a', 't', 'y', 'g')], nom = nom, tr = do.call(rbind, lapply(tr, function(w) data.frame(a = w$b$t[1], b = w$b$t[nrow(w$b)], m = w$m, d = w$d)))))
                for (j in seq_along(tr)) { b <- tr[[j]]$b; R$medias$addRow(rowKey = j, values = list(tramo = as.character(j), desde = etq_fecha(self, b$a[1], b$p[1], f), hasta = etq_fecha(self, b$a[nrow(b)], b$p[nrow(b)], f), media = tr[[j]]$m, dt = tr[[j]]$d)) }
                sobra <- sum(is.na(g))
                R$tramosAyuda$setContent(caja_ayuda(self, .('The series is divided into consecutive segments of equal or similar length. The orange line is the mean of each one and the band shows its usual variation: one standard deviation above and one below. In a stationary series, the lines are at a similar height and the bands have a similar width. If not, the mean or the variation changes over time.'),
                    frases(.('A single exceptional event can widen the band of its segment.'), if (f > 1) .('Each segment contains full years, so that the time of year does not distort the comparison. For that reason, this plot does not show the seasonality.'), if (sobra == 1) .('The last observation does not complete a year and is not included in any segment.') else if (sobra > 1) sprintf(.('The last %d observations do not complete a year and are not included in any segment.'), sobra))))
            }
        }

        # ADF y KPSS
        if (o$pruebas) {
            A <- if (n < 25 || hu > 0) NULL else tryCatch(list(a = prueba_adf(z$y), k = prueba_kpss(z$y)), error = function(e) NULL)
            if (is.null(A)) {
                av <- c(av, if (hu > 0) .('The ADF and KPSS tests cannot be calculated while dates are missing.') else if (n < 25) .('The ADF and KPSS tests need at least <b>25 observations</b>.') else .('The ADF and KPSS tests could not be calculated with this series, because its values follow an almost exact pattern.'))
                private$.ocultar('pruebas', 'conclusion', 'pruebasAyuda')
            } else {
                ea <- A$a$e < A$a$lim; ek <- A$k$e < A$k$lim
                R$pruebas$setRow(rowNo = 1, values = list(p = 'ADF', parte = .('It is not stationary'), e = num_es(self, A$a$e, 2), l = pon(.('it is below {limit}'), limit = num_es(self, A$a$lim, 2)), k = A$a$k, d = if (ea) .('Rejected') else .('Kept')))
                R$pruebas$setRow(rowNo = 2, values = list(p = 'KPSS', parte = .('It is stationary'), e = num_es(self, A$k$e, 3), l = pon(.('it is above {limit}'), limit = num_es(self, A$k$lim, 3)), k = A$k$k, d = if (ek) .('Kept') else .('Rejected')))
                t <- if (ea && ek) .('<b>The two tests agree: the series behaves as stationary.</b> There is no sign of a lasting change in its level.')
                    else if (!ea && !ek) frases(.('<b>The two tests agree: the series does not look stationary.</b> Its level changes over time.'), if (q == 'no') .('You can repeat the analysis with one of the differences.') else .('You can try another of the differences.'))
                    else if (ea) .('<b>The tests disagree.</b> ADF indicates that the series is stationary and KPSS that it is not. This often happens when there is a gentle trend or a sudden change of level. Decide with the plots and explain why.')
                    else .('<b>The tests do not settle the question.</b> Both keep their starting point, and those starting points are opposites. There are few observations or the series is a borderline case. Decide with the plots and explain why.')
                if (anual) t <- paste0(t, '</p><p>', pon(.('<b>Beware of seasonality.</b> These tests do not take it into account. The autocorrelation with the same {period} of the previous year is {value} and stands out from the neighboring lags: part of the series repeats every year. Such a series is not stationary in the strict sense, because its mean depends on the time of year.'), period = per, value = num_es(self, ra, 2)))
                R$conclusion$setContent(paste0('<div style="max-width:640px"><p>', t, '</p></div>'))
                R$pruebasAyuda$setContent(caja_ayuda(self, .('Each test starts from an idea and keeps it unless the data clearly contradict it. ADF (augmented Dickey-Fuller) starts from the idea that the series is not stationary. KPSS starts from the opposite. That is why they are read together: the conclusion is firmer if both lead to the same place.'),
                    .('The “Rejected if” column shows the result beyond which the starting point is abandoned, with a 5% risk of rejecting it wrongly. The tests help you decide, but they do not replace the plot or knowledge of the phenomenon.')))
            }
        }
        if (length(av)) private$.avisar(av)
    },
    .dif = function(image, ggtheme, theme, ...) {
        if (is.null(st <- image$state)) return(FALSE); s <- st$s
        l <- data.frame(t = rep(s$t, 2), k = factor(rep(st$nom, each = nrow(s)), st$nom), v = c(s$v, s$y))
        cero <- data.frame(k = factor(st$nom[2], st$nom), h = 0)
        g <- ggplot2::ggplot(l, ggplot2::aes(t, v, colour = k)) + ggplot2::geom_hline(data = cero, ggplot2::aes(yintercept = h), colour = '#56625D', linewidth = .5) +
            ggplot2::geom_line(linewidth = .7, na.rm = TRUE, show.legend = FALSE) + ggplot2::facet_wrap(~k, ncol = 1, scales = 'free_y') +
            ggplot2::scale_colour_manual(values = c(VERDE, NARANJA)) + eje_anios(s) + ggplot2::scale_y_continuous(labels = function(z) num_es(self, z)) + ggplot2::labs(x = NULL, y = NULL) + tema()
        print(g); TRUE
    },
    .frente = function(image, ggtheme, theme, ...) {
        if (is.null(st <- image$state)) return(FALSE)
        d <- stats::na.omit(data.frame(x = st$x, y = st$y)); b <- stats::cov(d$x, d$y) / stats::var(d$x)
        g <- ggplot2::ggplot(d, ggplot2::aes(x, y)) + ggplot2::geom_point(colour = VERDE, alpha = .55, size = 2.2)
        if (is.finite(b)) g <- g + ggplot2::annotate('segment', x = min(d$x), xend = max(d$x), y = mean(d$y) + b * (min(d$x) - mean(d$x)), yend = mean(d$y) + b * (max(d$x) - mean(d$x)), colour = NARANJA, linewidth = 1.2)
        g <- g + ggplot2::scale_x_continuous(labels = function(z) num_es(self, z)) + ggplot2::scale_y_continuous(labels = function(z) num_es(self, z)) +
            ggplot2::labs(x = st$ex, y = st$ey, subtitle = pon(.('Autocorrelation: {value}'), value = num_es(self, st$r, 2))) + tema() + ggplot2::theme(panel.grid.major.x = ggplot2::element_line(colour = '#E3E8E6', linewidth = .4), plot.subtitle = ggplot2::element_text(colour = NARANJA, face = 'bold'))
        print(g); TRUE
    },
    .corr = function(image, ggtheme, theme, ...) {
        if (is.null(st <- image$state)) return(FALSE)
        m <- length(st$r); d <- data.frame(k = seq_len(m), r = st$r, anio = st$f > 1 & seq_len(m) %% st$f == 0)
        paso <- if (st$f == 12) (if (m > 18) 6 else 3) else if (st$f == 4) (if (m > 8) 2 else 1) else 1
        g <- ggplot2::ggplot(d, ggplot2::aes(k, r)) + ggplot2::annotate('rect', xmin = 0, xmax = m + 1, ymin = -st$lim, ymax = st$lim, fill = GRIS, alpha = .45) +
            ggplot2::geom_hline(yintercept = 0, colour = '#56625D', linewidth = .5) + ggplot2::geom_segment(ggplot2::aes(xend = k, yend = 0, colour = anio), linewidth = if (m > 20) 2.6 else 4, show.legend = FALSE) +
            ggplot2::scale_colour_manual(values = c('FALSE' = VERDE, 'TRUE' = NARANJA)) + ggplot2::scale_x_continuous(breaks = seq(if (paso == 1) 1 else paso, max(m, paso), by = paso), expand = ggplot2::expansion(mult = 0)) +
            ggplot2::scale_y_continuous(labels = function(z) num_es(self, z, 1), breaks = seq(-1, 1, .5), limits = c(min(-.5, d$r, -st$lim), 1)) +
            ggplot2::labs(x = pon(.('Lag in {periods}'), periods = periodos_txt(self, st$f)), y = .('Autocorrelation')) + tema()
        print(g); TRUE
    },
    .tramos = function(image, ggtheme, theme, ...) {
        if (is.null(st <- image$state)) return(FALSE); z <- st$z
        g <- ggplot2::ggplot(z, ggplot2::aes(t, y)) + ggplot2::geom_rect(data = st$tr, ggplot2::aes(xmin = a, xmax = b, ymin = m - d, ymax = m + d), inherit.aes = FALSE, fill = NARANJA, alpha = .16) +
            ggplot2::geom_line(colour = '#6FA593', linewidth = .7, na.rm = TRUE) + ggplot2::geom_segment(data = st$tr, ggplot2::aes(x = a, xend = b, y = m, yend = m), inherit.aes = FALSE, colour = NARANJA, linewidth = 1.5) +
            eje_anios(z) + ggplot2::scale_y_continuous(labels = function(z) num_es(self, z)) + ggplot2::labs(x = NULL, y = st$nom) + tema()
        print(g); TRUE
    })
)
