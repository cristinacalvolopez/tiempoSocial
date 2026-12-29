predecirClass <- if (requireNamespace('jmvcore', quietly = TRUE)) R6::R6Class(
    'predecirClass', inherit = predecirBase, private = list(
    .avisar = function(..., bienvenida = NULL) { r <- self$results$aviso; r$setContent(if (is.null(bienvenida)) caja_aviso(...) else caja_bienvenida(bienvenida)); r$setVisible(TRUE) },
    .ocultar = function(...) for (k in c(...)) self$results[[k]]$setVisible(FALSE),
    .run = function() {
        o <- self$options; R <- self$results
        if (is.null(o$valor) || is.null(o$anio)) {
            private$.avisar(bienvenida = c(.('<b>To begin</b>, drag the variable that changes over time to “What is measured” and the variable with the years to “Year”. If the data are monthly or quarterly, add the month or quarter as well.')))
            return()
        }
        todos <- c('resumen', 'grafico', 'graficoAyuda', 'tabla', 'tablaAyuda', 'comparacion', 'comparacionAyuda', 'modelos', 'modelosAyuda', 'residuos', 'residuosAyuda')
        para <- function(...) { private$.avisar(...); private$.ocultar(todos) }
        x <- leer_serie(self, self$data, o$valor, o$anio, o$periodo); s <- x$s; f <- x$f; av <- x$av
        if (x$hu > 0) return(para(av, .('Forecasting is not possible while <b>dates are missing</b>, because these techniques need a series without gaps. You can use a stretch that is complete or look for a series without interruptions.')))
        per <- periodo_txt(self, f)
        h <- o$anios * f
        # con que datos se calcula la prediccion: hasta el anio pedido, o todos menos los reservados
        q <- trimws(o$hasta)
        if (nzchar(q)) {
            u <- leer_anio(q)
            if (is.na(u) || u < min(s$a) || u > max(s$a)) return(para(av, sprintf(.('The last year you entered is not in the series, which runs from %d to %d. Write it with four digits.'), min(s$a), max(s$a))))
            n1 <- max(which(s$a == u))
        } else n1 <- if (o$reservar) nrow(s) - h else nrow(s)
        if (n1 < max(3 * f, 10)) return(para(av, sprintf(if (f > 1) .('The series is <b>too short</b> to forecast: %d observations would be left and at least %d are needed, three full years. Ask for fewer years of forecast or do not hold back data.') else .('The series is <b>too short</b> to forecast: %d observations would be left and at least %d are needed. Ask for fewer years of forecast or do not hold back data.'), as.integer(max(0, n1)), as.integer(max(3 * f, 10)))))
        if (stats::sd(s$v[seq_len(n1)]) < 1e-9 * max(1, abs(mean(s$v[seq_len(n1)])))) return(para(av, .('All the observations are <b>equal</b>. If nothing varies, there is nothing to forecast.')))
        if (f == 1 && n1 < 20) av <- c(av, sprintf(.('The series has <b>few observations</b> (%d). The forecast is only a guide: with so little past, almost any future is possible.'), n1))
        if (f > 1 && n1 < 5 * f) av <- c(av, .('The forecast rests on <b>less than five years</b>. The results are a guide, but they do not allow firm conclusions.'))
        z <- s$v[seq_len(n1)]; i <- s$i[n1] + seq_len(h)
        fut <- data.frame(a = i %/% f, p = i %% f + 1L); fut$t <- fut$a + (fut$p - 1) / f; fut$real <- s$v[match(i, s$i)]
        hay <- any(!is.na(fut$real))
        nom <- c(repetir = if (f == 1) .('Repeat the last observation') else .('Repeat the last year'), suavizado = .('Smoothing'), autorregresivo = .('Autoregressive'), arima = 'ARIMA')
        P <- tryCatch(predice(z, f, h, o$metodo), error = function(e) NULL)
        if (is.null(P)) return(para(av, .('The forecast could not be calculated with this method and these data. Try another forecasting method.')))
        fut[c('m', 'l', 'u')] <- P[c('m', 'l', 'u')]
        E <- evalua(self, fut)
        R$resumen$setRow(rowNo = 1, values = list(metodo = if (o$metodo == 'arima') paste('ARIMA', P$nom) else nom[[o$metodo]], usa = pon(.('{from} to {to}'), from = etq_corta(self, s$a[1], s$p[1], f), to = etq_corta(self, s$a[n1], s$p[n1], f)),
            predice = pon(.('{from} to {to}'), from = etq_corta(self, fut$a[1], fut$p[1], f), to = etq_corta(self, fut$a[h], fut$p[h], f)), error = E$e, pct = E$p, dentro = E$d))
        if (!hay) for (k in c('error', 'pct', 'dentro')) R$resumen$getColumn(k)$setVisible(FALSE)
        R$grafico$setTitle(if (hay) .('What was expected and what happened') else .('What can be expected'))
        R$grafico$setState(list(s = s[c('a', 't', 'v')], fut = fut, n1 = n1, nom = o$valor, hay = hay))
        como <- switch(o$metodo,
            repetir = if (f == 1) .('Everything is assumed to stay as in the last observation. It is the simplest benchmark: a complicated technique is only worthwhile if it makes smaller errors.') else pon(.('Each {period} is assumed to equal the same {period} of the last year. It is the simplest benchmark: a complicated technique is only worthwhile if it makes smaller errors.'), period = per),
            suavizado = frases(.('Smoothing sums up the past, giving more weight to recent data than to old data.'), if (f > 1) .('In this way it calculates the level, the trend and the seasonality and extends them forward.') else .('In this way it calculates the level and the trend and extends them forward.')),
            autorregresivo = frases(.('The autoregressive model forecasts each change from the previous one.'), if (f > 1) pon(.('Here, the change is the difference from the same {period} of the previous year.'), period = per), if (P$phi > 0) sprintf(.('In this series, each change keeps %s%% of the previous one. Near 100%%, the series remembers a lot; near 0, it forgets at once.'), num_es(self, 100 * P$phi, 0)) else .('In this series, a larger change than usual tends to be followed by a smaller one: the movement is offset instead of continuing.')),
            arima = .('ARIMA combines three ideas: what the series keeps of its past, the differences that make it stationary and the recent errors. The model is the candidate with the lowest BIC.'))
        R$graficoAyuda$setContent(caja_ayuda(self, frases(if (hay) .('The green line shows the actual data. The dashed line marks the moment from which the forecast is made and the orange line, the forecast.') else .('The green line shows the data. The orange line marks the forecast.'), .('The band is the 95% interval: if the future behaves like the past, the actual value should fall inside it 95 times out of 100. It widens with distance, because less and less is known.')), como,
            .('A forecast is not fortune-telling: it assumes that nothing important will change. If the actual data leave the band, something has changed. The module cannot say what it was.')))
        dg <- if (stats::median(abs(z)) >= 100) 0 else 1; ne <- function(w) num_es(self, w, dg)
        for (k in seq_len(h)) R$tabla$addRow(rowKey = k, values = list(fecha = etq_fecha(self, fut$a[k], fut$p[k], f), pred = ne(fut$m[k]), inf = ne(fut$l[k]), sup = ne(fut$u[k]), real = if (is.na(fut$real[k])) '' else ne(fut$real[k]), dif = if (is.na(fut$real[k])) '' else ne(fut$real[k] - fut$m[k])))
        if (!hay) for (k in c('real', 'dif')) R$tabla$getColumn(k)$setVisible(FALSE)
        R$tablaAyuda$setContent(caja_ayuda(self, frases(.('The interval lies between “From” and “To”.'), if (hay) .('The difference is the actual value minus the forecast: if positive, there was more than expected; if negative, less.') else .('There are no actual data to compare with yet.')), if (hay && any(fut$real > 0 & fut$real < .1 * mean(z), na.rm = TRUE)) .('The mean error in % is very high because some actual value is very small. In that case, the mean error without the percentage is a better guide.'), if (min(z) >= 0 && any(fut$l < 0)) .('Some limits are negative, although the variable may not allow it. This is a consequence of the calculation: read them as zero.')))
        # comparacion de las formas de predecir
        if (o$comparar) {
            if (!hay) { av <- c(av, .('<b>Actual data</b> are needed to compare the forecasting methods. Tick “Hold back data for checking” or enter a last year earlier than the end of the series.')); private$.ocultar('comparacion', 'comparacionAyuda') }
            else {
                for (m in names(nom)) { Q <- if (m == o$metodo) P else tryCatch(predice(z, f, h, m), error = function(e) NULL); if (is.null(Q)) next
                    g <- fut; g[c('m', 'l', 'u')] <- Q[c('m', 'l', 'u')]; e <- evalua(self, g); R$comparacion$addRow(rowKey = m, values = list(metodo = if (m == 'arima') paste('ARIMA', Q$nom) else nom[[m]], error = e$e, pct = e$p, dentro = e$d)) }
                R$comparacionAyuda$setContent(caja_ayuda(self, .('They all use the same data and forecast the same dates. The mean error shows how far they are from the actual data, whether above or below. The smaller, the better.'), .('The method that wins here may lose in another period. If the difference is small, choose the one that is easiest to explain.')))
            }
        }
        C <- if (o$modelos) tryCatch(candidatos(z, f), error = function(e) NULL)
        if (o$modelos && is.null(C)) { av <- c(av, .('The <b>ARIMA</b> models could not be calculated with this series, because its values follow an almost exact pattern.')); private$.ocultar('modelos', 'modelosAyuda') }
        if (!is.null(C)) {
            C <- C[order(sapply(C, `[[`, 'bic'))]
            for (k in seq_along(C)) R$modelos$addRow(rowKey = k, values = list(modelo = C[[k]]$nom, aic = num_es(self, C[[k]]$aic, 1), bic = num_es(self, C[[k]]$bic, 1), nota = if (k == 1) .('Lowest BIC') else ''))
            R$modelosAyuda$setContent(caja_ayuda(self, .('AIC and BIC reward fit and penalize complexity. A lower value is better, but only models of the same series and with the same differences can be compared. BIC penalizes more and tends to prefer simple models.'),
                frases(.('The numbers in the first brackets show how many previous observations are used, how many differences are taken and how many recent errors are taken into account.'), if (f > 1) .('The second brackets say the same for the previous year.'))))
        }
        if (o$residuos) {
            L <- if (f > 1) min(2 * f, n1 %/% 5) else min(10, n1 %/% 5)
            if (o$metodo %in% c('repetir', 'suavizado') || L <= P$np) {
                av <- c(av, if (L <= P$np) .('The series is too short for the Ljung-Box test.') else .('The Ljung-Box test is available with the “Autoregressive” and “ARIMA” methods.')); private$.ocultar('residuos', 'residuosAyuda')
            } else {
                b <- stats::Box.test(P$res, lag = L, type = 'Ljung-Box', fitdf = P$np)
                R$residuos$setRow(rowNo = 1, values = list(ret = L, q = num_es(self, b$statistic, 2), gl = as.integer(b$parameter), p = b$p.value, d = if (b$p.value < .05) .('Some memory is left unexplained') else .('No memory is apparent')))
                R$residuosAyuda$setContent(caja_ayuda(self, .('The residuals are the part of the data that the model does not explain. If the model has made good use of the past, no memory should be left in them. The test starts from that idea. If p is below 0.05, there is still dependence: the model can be improved and its interval should be read with caution.')))
            }
        }
        if (length(av)) private$.avisar(av)
    },
    .grafico = function(image, ggtheme, theme, ...) {
        if (is.null(st <- image$state)) return(FALSE); s <- st$s; b <- st$fut
        # se dibujan como mucho los ocho ultimos anios antes de la prediccion, para que se vea bien
        s <- s[s$a >= s$a[st$n1] - 7 & s$t <= max(b$t), ]; corte <- (st$s$t[st$n1] + b$t[1]) / 2
        g <- ggplot2::ggplot(s, ggplot2::aes(t, v)) + ggplot2::geom_ribbon(data = b, ggplot2::aes(x = t, ymin = l, ymax = u), inherit.aes = FALSE, fill = NARANJA, alpha = .18) +
            ggplot2::geom_line(colour = VERDE, linewidth = .9) + ggplot2::geom_line(data = b, ggplot2::aes(t, m), inherit.aes = FALSE, colour = NARANJA, linewidth = 1.3) +
            ggplot2::geom_vline(xintercept = corte, linetype = 2, colour = '#56625D') + eje_anios(data.frame(a = c(s$a, b$a))) + ggplot2::scale_y_continuous(labels = function(z) num_es(self, z)) + ggplot2::labs(x = NULL, y = st$nom) + tema()
        print(g); TRUE
    })
)
