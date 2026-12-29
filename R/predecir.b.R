predecirClass <- if (requireNamespace('jmvcore', quietly = TRUE)) R6::R6Class(
    'predecirClass', inherit = predecirBase, private = list(
    .avisar = function(..., bienvenida = NULL) { r <- self$results$aviso; r$setContent(if (is.null(bienvenida)) caja_aviso(...) else caja_bienvenida(bienvenida)); r$setVisible(TRUE) },
    .ocultar = function(...) for (k in c(...)) self$results[[k]]$setVisible(FALSE),
    .run = function() {
        o <- self$options; R <- self$results
        if (is.null(o$valor) || is.null(o$anio)) {
            private$.avisar(bienvenida = c('<b>Para empezar</b>, arrastre a «Qué se mide» la variable que cambia con el tiempo y a «Año» la variable con los años. Si los datos son mensuales o trimestrales, añada también el mes o el trimestre.'))
            return()
        }
        todos <- c('resumen', 'grafico', 'graficoAyuda', 'tabla', 'tablaAyuda', 'comparacion', 'comparacionAyuda', 'modelos', 'modelosAyuda', 'residuos', 'residuosAyuda')
        para <- function(...) { private$.avisar(...); private$.ocultar(todos) }
        x <- leer_serie(self$data, o$valor, o$anio, o$periodo); s <- x$s; f <- x$f; av <- x$av
        if (x$hu > 0) return(para(av, 'No se puede predecir mientras <b>falten fechas</b>, porque estas técnicas necesitan una serie sin huecos. Puede usar un tramo que esté completo o buscar una serie sin interrupciones.'))
        per <- switch(as.character(f), '12' = 'mes', '4' = 'trimestre', 'año')
        h <- o$anios * f
        # con que datos se calcula la prediccion: hasta el anio pedido, o todos menos los reservados
        q <- trimws(o$hasta)
        if (nzchar(q)) {
            u <- leer_anio(q)
            if (is.na(u) || u < min(s$a) || u > max(s$a)) return(para(av, sprintf('El último año que ha escrito no está en la serie, que va de %d a %d. Escríbalo con cuatro cifras.', min(s$a), max(s$a))))
            n1 <- max(which(s$a == u))
        } else n1 <- if (o$reservar) nrow(s) - h else nrow(s)
        if (n1 < max(3 * f, 10)) return(para(av, sprintf('La serie es <b>demasiado corta</b> para predecir: quedarían %d datos y hacen falta al menos %d%s. Pida menos años de predicción o no reserve datos.', max(0, n1), max(3 * f, 10), if (f > 1) ', tres años completos' else '')))
        if (stats::sd(s$v[seq_len(n1)]) < 1e-9 * max(1, abs(mean(s$v[seq_len(n1)])))) return(para(av, 'Todos los datos son <b>iguales</b>. Si nada varía, no hay nada que predecir.'))
        if (f == 1 && n1 < 20) av <- c(av, sprintf('La serie tiene <b>pocos datos</b> (%d). La predicción solo orienta: con tan poco pasado, casi cualquier futuro es posible.', n1))
        if (f > 1 && n1 < 5 * f) av <- c(av, 'La predicción se apoya en <b>menos de cinco años</b>. Los resultados orientan, pero no permiten conclusiones firmes.')
        z <- s$v[seq_len(n1)]; i <- s$i[n1] + seq_len(h)
        fut <- data.frame(a = i %/% f, p = i %% f + 1L); fut$t <- fut$a + (fut$p - 1) / f; fut$real <- s$v[match(i, s$i)]
        hay <- any(!is.na(fut$real))
        nom <- c(repetir = if (f == 1) 'Repetir el último dato' else 'Repetir el último año', suavizado = 'Suavizado', autorregresivo = 'Autorregresivo', arima = 'ARIMA')
        P <- tryCatch(predice(z, f, h, o$metodo), error = function(e) NULL)
        if (is.null(P)) return(para(av, 'No se ha podido calcular la predicción con esta forma y estos datos. Pruebe con otra forma de predecir.'))
        fut[c('m', 'l', 'u')] <- P[c('m', 'l', 'u')]
        E <- evalua(fut)
        R$resumen$setRow(rowNo = 1, values = list(metodo = if (o$metodo == 'arima') paste('ARIMA', P$nom) else nom[[o$metodo]], usa = paste(etq_corta(s$a[1], s$p[1], f), 'a', etq_corta(s$a[n1], s$p[n1], f)),
            predice = paste(etq_corta(fut$a[1], fut$p[1], f), 'a', etq_corta(fut$a[h], fut$p[h], f)), error = E$e, pct = E$p, dentro = E$d))
        if (!hay) for (k in c('error', 'pct', 'dentro')) R$resumen$getColumn(k)$setVisible(FALSE)
        R$grafico$setTitle(if (hay) 'Lo que se esperaba y lo que ocurrió' else 'Lo que cabe esperar')
        R$grafico$setState(list(s = s[c('a', 't', 'v')], fut = fut, n1 = n1, nom = o$valor, hay = hay))
        como <- switch(o$metodo,
            repetir = if (f == 1) 'Se supone que todo seguirá como en el último dato. Es la referencia más sencilla: una técnica complicada solo merece la pena si se equivoca menos.' else paste0('Se supone que cada ', per, ' será igual que el mismo ', per, ' del último año. Es la referencia más sencilla: una técnica complicada solo merece la pena si se equivoca menos.'),
            suavizado = paste0('El suavizado resume el pasado dando más peso a lo reciente que a lo antiguo. ', if (f > 1) 'Calcula así el nivel, la tendencia y la estacionalidad y los prolonga hacia delante.' else 'Calcula así el nivel y la tendencia y los prolonga hacia delante.'),
            autorregresivo = paste0('El modelo autorregresivo predice cada cambio a partir del anterior. ', if (f > 1) paste0('Aquí el cambio es la diferencia con el mismo ', per, ' del año anterior. ') else '', if (P$phi > 0) sprintf('En esta serie, cada cambio conserva un %s%% del anterior. Cerca del 100%%, la serie recuerda mucho; cerca de 0, olvida enseguida.', num_es(100 * P$phi, 0)) else 'En esta serie, a un cambio mayor de lo habitual le suele seguir otro menor: el movimiento se compensa en lugar de continuar.'),
            arima = 'ARIMA combina tres ideas: lo que la serie conserva de su pasado, las diferencias que la hacen estacionaria y los errores recientes. El modelo es el que tiene el BIC más bajo entre los candidatos.')
        R$graficoAyuda$setContent(caja_ayuda(paste0('La línea verde son los datos', if (hay) ' reales. La discontinua marca' else '. La naranja marca', if (hay) ' el momento desde el que se predice y la naranja,' else '', ' la predicción. La franja es el intervalo del 95%: si el futuro se comporta como el pasado, el dato real debería caer dentro 95 de cada 100 veces. Se ensancha al alejarse, porque cada vez se sabe menos.'), como,
            'Una predicción no adivina: supone que nada importante cambiará. Si los datos reales se salen de la franja, algo ha cambiado. El módulo no puede decir qué ha sido.'))
        dg <- if (stats::median(abs(z)) >= 100) 0 else 1; ne <- function(w) num_es(w, dg)
        for (k in seq_len(h)) R$tabla$addRow(rowKey = k, values = list(fecha = etq_fecha(fut$a[k], fut$p[k], f), pred = ne(fut$m[k]), inf = ne(fut$l[k]), sup = ne(fut$u[k]), real = if (is.na(fut$real[k])) '' else ne(fut$real[k]), dif = if (is.na(fut$real[k])) '' else ne(fut$real[k] - fut$m[k])))
        if (!hay) for (k in c('real', 'dif')) R$tabla$getColumn(k)$setVisible(FALSE)
        R$tablaAyuda$setContent(caja_ayuda(paste0('Entre «Desde» y «Hasta» está el intervalo.', if (hay) ' La diferencia es el dato real menos la predicción: si es positiva, hubo más de lo esperado; si es negativa, menos.' else ' Todavía no hay datos reales con los que comparar.'), if (hay && any(fut$real > 0 & fut$real < .1 * mean(z), na.rm = TRUE)) 'El error medio en % es muy alto porque algún dato real es muy pequeño. En ese caso orienta mejor el error medio sin porcentaje.', if (min(z) >= 0 && any(fut$l < 0)) 'Algún límite es negativo, aunque la variable no pueda serlo. Es una consecuencia del cálculo: léalo como cero.'))
        # comparacion de las formas de predecir
        if (o$comparar) {
            if (!hay) { av <- c(av, 'Para comparar las formas de predecir hacen falta <b>datos reales</b>. Marque «Reservar datos para comprobar» o escriba un último año anterior al final de la serie.'); private$.ocultar('comparacion', 'comparacionAyuda') }
            else {
                for (m in names(nom)) { Q <- if (m == o$metodo) P else tryCatch(predice(z, f, h, m), error = function(e) NULL); if (is.null(Q)) next
                    g <- fut; g[c('m', 'l', 'u')] <- Q[c('m', 'l', 'u')]; e <- evalua(g); R$comparacion$addRow(rowKey = m, values = list(metodo = if (m == 'arima') paste('ARIMA', Q$nom) else nom[[m]], error = e$e, pct = e$p, dentro = e$d)) }
                R$comparacionAyuda$setContent(caja_ayuda('Todas usan los mismos datos y predicen las mismas fechas. El error medio indica cuánto se alejan de los datos reales, sin importar si es por arriba o por abajo. Cuanto menor, mejor.', 'La que gana aquí puede perder en otro periodo. Si la diferencia es pequeña, conviene elegir la más sencilla de explicar.'))
            }
        }
        C <- if (o$modelos) tryCatch(candidatos(z, f), error = function(e) NULL)
        if (o$modelos && is.null(C)) { av <- c(av, 'No se han podido calcular los modelos <b>ARIMA</b> con esta serie, porque sus datos siguen una pauta casi exacta.'); private$.ocultar('modelos', 'modelosAyuda') }
        if (!is.null(C)) {
            C <- C[order(sapply(C, `[[`, 'bic'))]
            for (k in seq_along(C)) R$modelos$addRow(rowKey = k, values = list(modelo = C[[k]]$nom, aic = num_es(C[[k]]$aic, 1), bic = num_es(C[[k]]$bic, 1), nota = if (k == 1) 'BIC más bajo' else ''))
            R$modelosAyuda$setContent(caja_ayuda('AIC y BIC premian el ajuste y penalizan la complicación. Un valor más bajo es mejor, pero solo se comparan modelos de la misma serie y con las mismas diferencias. El BIC penaliza más y suele preferir modelos sencillos.',
                paste0('Los números del primer paréntesis indican cuántos datos anteriores se usan, cuántas diferencias se hacen y cuántos errores recientes se tienen en cuenta.', if (f > 1) ' El segundo paréntesis dice lo mismo para el año anterior.' else '')))
        }
        if (o$residuos) {
            L <- if (f > 1) min(2 * f, n1 %/% 5) else min(10, n1 %/% 5)
            if (o$metodo %in% c('repetir', 'suavizado') || L <= P$np) {
                av <- c(av, if (L <= P$np) 'La serie es demasiado corta para la prueba de Ljung-Box.' else 'La prueba de Ljung-Box se ofrece con las formas «Autorregresivo» y «ARIMA».'); private$.ocultar('residuos', 'residuosAyuda')
            } else {
                b <- stats::Box.test(P$res, lag = L, type = 'Ljung-Box', fitdf = P$np)
                R$residuos$setRow(rowNo = 1, values = list(ret = L, q = num_es(b$statistic, 2), gl = as.integer(b$parameter), p = b$p.value, d = if (b$p.value < .05) 'Queda memoria sin explicar' else 'No se aprecia memoria'))
                R$residuosAyuda$setContent(caja_ayuda('Los residuos son la parte de los datos que el modelo no explica. Si el modelo ha aprovechado bien el pasado, no debería quedar en ellos ninguna memoria. La prueba parte de esa idea. Si p es menor que 0,05, todavía hay dependencia: el modelo se puede mejorar y su intervalo debe leerse con prudencia.'))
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
            ggplot2::geom_vline(xintercept = corte, linetype = 2, colour = '#56625D') + eje_anios(data.frame(a = c(s$a, b$a))) + ggplot2::scale_y_continuous(labels = function(z) num_es(z)) + ggplot2::labs(x = NULL, y = st$nom) + tema()
        print(g); TRUE
    })
)
