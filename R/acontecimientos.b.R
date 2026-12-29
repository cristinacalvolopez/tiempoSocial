acontecimientosClass <- if (requireNamespace('jmvcore', quietly = TRUE)) R6::R6Class(
    'acontecimientosClass', inherit = acontecimientosBase, private = list(
    .avisar = function(..., bienvenida = NULL) { r <- self$results$aviso; r$setContent(if (is.null(bienvenida)) caja_aviso(...) else caja_bienvenida(bienvenida)); r$setVisible(TRUE) },
    .ocultar = function(...) for (k in c(...)) self$results[[k]]$setVisible(FALSE),
    .run = function() {
        o <- self$options; R <- self$results
        todos <- c('medias', 'grafico', 'mediasAyuda', 'esperado', 'graficoEsp', 'esperadoAyuda', 'chow', 'chowAyuda', 'doble', 'graficoDoble', 'dobleAyuda')
        para <- function(...) { private$.avisar(...); private$.ocultar(todos) }
        if (is.null(o$valor) || is.null(o$anio)) { private$.avisar(bienvenida = c(.('<b>To begin</b>, drag the variable that changes over time to “What is measured” and the variable with the years to “Year”. If the data are monthly or quarterly, add the month or quarter as well. Then enter the date of the event.'))); return() }
        x <- leer_serie(self, self$data, o$valor, o$anio, o$periodo); s <- x$s; f <- x$f; av <- x$av
        per <- periodo_txt(self, f)
        if (!nzchar(trimws(o$fanio))) return(para(av, .('Enter the <b>year of the event</b>, for example 2020.'), if (f > 1) pon(.('You can add the {period}. Otherwise, the first of the year is taken.'), period = per)))
        fa <- leer_anio(o$fanio); # el mes puede ir en su casilla o junto al anio (marzo de 2020)
        fj <- leer_periodo(o$fanio); fp <- if (f == 1) 1L else if (nzchar(trimws(o$fper))) suppressWarnings(as.integer(leer_periodo(o$fper))) else if (!is.na(fj)) as.integer(fj) else 1L
        if (is.na(fa)) return(para(av, .('The year of the event is not recognized. Write it with four digits.')))
        if (is.na(fp) || fp < 1 || fp > f) return(para(av, if (f == 12) .('The month of the event is not recognized. Enter its name or a number from 1 to 12.') else if (f == 4) .('The quarter of the event is not recognized. Enter a number from 1 to 4.') else .('The year of the event is not recognized. Write it with four digits.')))
        k <- match(fa * f + fp - 1L, s$i)
        if (is.na(k) || k == 1) return(para(av, sprintf(.('The date of the event must fall <b>within the series</b>, which runs from %s to %s.'), etq_fecha(self, s$a[1], s$p[1], f), etq_fecha(self, s$a[nrow(s)], s$p[nrow(s)], f))))
        # anios completos a cada lado, para que la epoca del anio no altere la comparacion
        w <- min(o$ventana, (k - 1) %/% f, (nrow(s) - k + 1) %/% f)
        if (w < 1) return(para(av, .('At least <b>one full year</b> before the event and another after it are needed.')))
        if (w < o$ventana) av <- c(av, if (w == 1) sprintf(.('There are not %d full years on both sides. One year before is compared with one year after.'), o$ventana) else pon(.('There are not {asked} full years on both sides. {used} years before are compared with {used} after.'), asked = o$ventana, used = w))
        ia <- (k - w * f):(k - 1); id <- k:(k + w * f - 1)
        if (f == 1 && w < 3) av <- c(av, if (w == 1) .('With annual data, each segment has only <b>1 observation</b>. Increase the number of years compared, if you can.') else pon(.('With annual data, each segment has only <b>{n} observations</b>. Increase the number of years compared, if you can.'), n = w))
        if (anyNA(s$v[c(ia, id)])) av <- c(av, .('Dates are missing in the segments compared. If different months are missing in each segment, the time of year may distort the comparison.'))
        ma <- mean(s$v[ia], na.rm = TRUE); md <- mean(s$v[id], na.rm = TRUE); fe <- function(j) etq_fecha(self, s$a[j], s$p[j], f)
        if (is.nan(ma) || is.nan(md)) return(para(av, .('There are no data in one of the two segments.')))
        pct <- function(b, a) if (is.na(a) || a <= 0) .('Not applicable') else paste0(num_es(self, 100 * (b / a - 1), 1), '%')
        dg <- if (stats::median(abs(s$v), na.rm = TRUE) >= 100) 0 else 2; ne <- function(z) num_es(self, z, dg)
        R$medias$setRow(rowNo = 1, values = list(tramo = .('Before'), desde = fe(ia[1]), hasta = fe(utils::tail(ia, 1)), n = sum(!is.na(s$v[ia])), media = ne(ma), dif = '', pct = ''))
        R$medias$setRow(rowNo = 2, values = list(tramo = .('After'), desde = fe(id[1]), hasta = fe(utils::tail(id, 1)), n = sum(!is.na(s$v[id])), media = ne(md), dif = ne(md - ma), pct = pct(md, ma)))
        tr <- data.frame(a = c(s$t[ia[1]], s$t[id[1]]), b = c(s$t[utils::tail(ia, 1)], s$t[utils::tail(id, 1)]), m = c(ma, md))
        corte <- s$t[k] - .5 / f
        R$grafico$setState(list(s = s[c('a', 't', 'v')], tr = tr, corte = corte, nom = o$valor))
        R$mediasAyuda$setContent(caja_ayuda(self, frases(.('The dashed line marks the event. The orange lines are the mean of each segment. The observation on that date already counts as “after”.'), if (f > 1) .('Both segments contain full years, so that the time of year does not distort the comparison.')),
            .('<b>That a change coincides with an event does not prove that the event caused it.</b> Other things may have happened at the same time, or the series may already have been changing. Ask what else happened around those dates.')))
        # lo esperado: recta de todo lo anterior, con la pauta de cada mes, prolongada
        d <- data.frame(v = s$v, t = seq_len(nrow(s)), p = factor(s$p, seq_len(f)))
        base <- if (f > 1) v ~ t + p else v ~ t
        np <- f + 1; pre <- sum(!is.na(s$v[seq_len(k - 1)]))
        if (o$esperado) {
            if (pre < max(np + 3, 2 * f, 5) || (f > 1 && any(table(d$p[seq_len(k - 1)][!is.na(d$v[seq_len(k - 1)])]) == 0))) { av <- c(av, .('There are <b>too few observations</b> before the event to calculate what could be expected.')); private$.ocultar('esperado', 'graficoEsp', 'esperadoAyuda') }
            else {
                aj <- stats::lm(base, d[seq_len(k - 1), ]); es <- as.numeric(stats::predict(aj, d[id, ])); ok <- !is.na(s$v[id]); me <- mean(es[ok])
                R$esperado$setRow(rowNo = 1, values = list(real = ne(md), esp = ne(me), dif = ne(md - me), pct = pct(md, me)))
                R$graficoEsp$setState(list(s = s[c('a', 't', 'v')], e = data.frame(t = s$t[id], v = es), corte = corte, desde = s$a[ia[1]] - 3, nom = o$valor))
                R$esperadoAyuda$setContent(caja_ayuda(self, if (f > 1) pon(.('Comparing means is not enough if the series was already rising or falling. Here, everything before the event is used to trace its direction and the pattern of each {period}, and both are extended as if nothing had happened. What was expected is in orange and what happened, in green.'), period = per) else .('Comparing means is not enough if the series was already rising or falling. Here, everything before the event is used to trace its direction, which is extended as if nothing had happened. What was expected is in orange and what happened, in green.'),
                    .('The difference depends on an assumption: that the series would have continued in a straight line. The further from the event, the less credible this is.')))
            }
        }
        if (o$chow) {
            u <- c(ia, id); b <- d[u, ]; b$g <- rep(0:1, each = w * f); b$t <- b$t - min(b$t); b <- b[!is.na(b$v), ]
            if (min(table(factor(b$g, 0:1))) <= np || w < 2 && f > 1) { av <- c(av, .('The Chow test needs more observations on each side. Increase the number of years compared.')); private$.ocultar('chow', 'chowAyuda') }
            else {
                m0 <- stats::lm(base, b); r1 <- sum(vapply(0:1, function(q) stats::deviance(stats::lm(base, b[b$g == q, ])), 1)); r0 <- stats::deviance(m0); g2 <- nrow(b) - 2 * np
                if (r1 <= 1e-12 * sum(b$v^2)) { av <- c(av, .('The Chow test cannot be calculated with this series, because its values follow an almost exact pattern.')); private$.ocultar('chow', 'chowAyuda') } else {
                F <- ((r0 - r1) / np) / (r1 / g2); p <- stats::pf(F, np, g2, lower.tail = FALSE)
                R$chow$setRow(rowNo = 1, values = list(F = num_es(self, F, 2), g1 = as.integer(np), g2 = as.integer(g2), p = p, d = if (p < .05) .('The pattern changes') else .('No change is apparent')))
                R$chowAyuda$setContent(caja_ayuda(self, frases(.('The test calculates a single pattern for the whole period and a different one for each segment.'), if (f > 1) pon(.('The pattern includes the trend and the value of each {period}.'), period = per) else .('The pattern is the trend.'), .('If the two separate patterns describe the data much better, something changed. This is taken to be so when p is below 0.05.')),
                    .('The test assumes that the observations are independent. In a series they almost never are, so it tends to see more changes than there really are. A doubtful result should be treated as such.')))
                }
            }
        }
        if (o$doble) {
            if (is.null(o$otra)) { av <- c(av, .('For the difference in differences, add a <b>comparison series</b>: one that did not experience the event or experienced it less strongly.')); private$.ocultar('doble', 'graficoDoble', 'dobleAyuda') }
            else if ({ s2 <- leer_serie(self, self$data, o$otra, o$anio, o$periodo)$s; v2 <- s2$v[match(s$i, s2$i)]; all(is.na(v2[ia])) || all(is.na(v2[id])) }) {
                av <- c(av, .('The comparison series <b>has no data</b> in one of the two segments. The difference in differences cannot be calculated.')); private$.ocultar('doble', 'graficoDoble', 'dobleAyuda')
            }
            else {
                if (anyNA(v2[c(ia, id)])) av <- c(av, .('Dates are missing from the comparison series in the segments compared. If different months are missing in each segment, the time of year may distort the difference in differences.'))
                a2 <- mean(v2[ia], na.rm = TRUE); d2 <- mean(v2[id], na.rm = TRUE)
                R$doble$setRow(rowNo = 1, values = list(serie = o$valor, antes = ne(ma), despues = ne(md), cambio = ne(md - ma)))
                R$doble$setRow(rowNo = 2, values = list(serie = o$otra, antes = ne(a2), despues = ne(d2), cambio = ne(d2 - a2)))
                R$doble$setRow(rowNo = 3, values = list(serie = .('Difference in differences'), antes = '', despues = '', cambio = ne((md - ma) - (d2 - a2))))
                R$graficoDoble$setState(list(l = data.frame(a = rep(s$a, 2), t = rep(s$t, 2), v = c(s$v, v2), k = factor(rep(c(o$valor, o$otra), each = nrow(s)), unique(c(o$valor, o$otra)))), corte = corte, desde = s$a[ia[1]] - 2, hasta = s$t[utils::tail(id, 1)]))
                R$dobleAyuda$setContent(caja_ayuda(self, .('The comparison series shows what might have happened anyway. The change in the second series is subtracted from the change in the first. What remains is the difference in differences.'),
                    .('It is a good estimate only if the two series ran in parallel before the event. Check this in the plot. Nor is it useful if the event also affected the comparison series.')))
            }
        }
        if (length(av)) private$.avisar(av)
    },
    .grafico = function(image, ggtheme, theme, ...) {
        if (is.null(st <- image$state)) return(FALSE)
        g <- ggplot2::ggplot(st$s, ggplot2::aes(t, v)) + ggplot2::geom_line(colour = '#6FA593', linewidth = .7, na.rm = TRUE) + ggplot2::geom_vline(xintercept = st$corte, linetype = 2, colour = '#56625D') +
            ggplot2::geom_segment(data = st$tr, ggplot2::aes(x = a, xend = b, y = m, yend = m), inherit.aes = FALSE, colour = NARANJA, linewidth = 1.8) + eje_anios(st$s) + ggplot2::scale_y_continuous(labels = function(z) num_es(self, z)) + ggplot2::labs(x = NULL, y = st$nom) + tema()
        print(g); TRUE
    },
    .graficoEsp = function(image, ggtheme, theme, ...) {
        if (is.null(st <- image$state)) return(FALSE); s <- st$s[st$s$a >= st$desde & st$s$t <= max(st$e$t), ]
        g <- ggplot2::ggplot(s, ggplot2::aes(t, v)) + ggplot2::geom_vline(xintercept = st$corte, linetype = 2, colour = '#56625D') + ggplot2::geom_line(data = st$e, colour = NARANJA, linewidth = 1.3) +
            ggplot2::geom_line(colour = VERDE, linewidth = .9, na.rm = TRUE) + eje_anios(s) + ggplot2::scale_y_continuous(labels = function(z) num_es(self, z)) + ggplot2::labs(x = NULL, y = st$nom) + tema()
        print(g); TRUE
    },
    .graficoDoble = function(image, ggtheme, theme, ...) {
        if (is.null(st <- image$state)) return(FALSE); l <- st$l[st$l$a >= st$desde & st$l$t <= st$hasta, ]
        g <- ggplot2::ggplot(l, ggplot2::aes(t, v, colour = k)) + ggplot2::geom_vline(xintercept = st$corte, linetype = 2, colour = '#56625D') + ggplot2::geom_line(linewidth = 1, na.rm = TRUE) + ggplot2::scale_colour_manual(values = c(VERDE, NARANJA)) +
            eje_anios(l) + ggplot2::scale_y_continuous(labels = function(z) num_es(self, z)) + ggplot2::labs(x = NULL, y = NULL, colour = NULL) + tema() + ggplot2::theme(legend.position = 'top')
        print(g); TRUE
    })
)
