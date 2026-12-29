explorarClass <- if (requireNamespace('jmvcore', quietly = TRUE)) R6::R6Class(
    'explorarClass', inherit = explorarBase, private = list(
    .d = NULL, .f = 1L,
    .etq = function(a, p) etq_fecha(a, p, private$.f),
    .avisar = function(..., bienvenida = NULL) {
        r <- self$results$aviso
        r$setContent(if (is.null(bienvenida)) caja_aviso(...) else caja_bienvenida(bienvenida))
        r$setVisible(TRUE)
    },
    .run = function() {
        o <- self$options
        if (is.null(o$valor) || is.null(o$anio)) {
            private$.avisar(bienvenida = c('<b>Para empezar</b>, arrastre a «Qué se mide» la variable que cambia con el tiempo y a «Año» la variable con los años. Si los datos son mensuales o trimestrales, añada también el mes o el trimestre.'))
            return()
        }
        x <- leer_serie(self$data, o$valor, o$anio, o$periodo, isTRUE(o$logaritmo))
        s <- x$s; f <- x$f; av <- x$av; hu <- x$hu
        private$.f <- f
        s$tend <- if (f == 1 || nrow(s) <= f) NA_real_ else as.numeric(stats::filter(s$v, c(.5, rep(1, f - 1), .5) / f, sides = 2))
        private$.d <- s
        r <- s[!is.na(s$v), ]; mi <- which.min(r$v); ma <- which.max(r$v)
        self$results$resumen$setRow(rowNo = 1, values = list(n = nrow(r), desde = private$.etq(r$a[1], r$p[1]), hasta = private$.etq(r$a[nrow(r)], r$p[nrow(r)]),
            media = mean(r$v), min = r$v[mi], cmin = private$.etq(r$a[mi], r$p[mi]), max = r$v[ma], cmax = private$.etq(r$a[ma], r$p[ma])))
        if (f == 1 && (o$comparar || o$tabla || o$componentes || o$tendencia)) av <- c(av, 'Con <b>datos anuales</b> no hay estacionalidad que estudiar: comparar años, la tabla de periodos, la línea de tendencia y los componentes necesitan datos mensuales o trimestrales.')
        corta <- f > 1 && nrow(s) < 2 * f
        if (corta && o$componentes) av <- c(av, 'Para separar los componentes hacen falta al menos <b>dos años completos</b>.')
        if (hu > 0 && o$componentes) av <- c(av, 'No se pueden separar los componentes mientras falten fechas.')
        if (f > 1 && o$comparar && nzchar(trimws(o$destacar)) && !(leer_anio(o$destacar) %in% r$a)) av <- c(av, sprintf('El año que ha pedido destacar no está en la serie, que va de %d a %d. Escríbalo con cuatro cifras.', min(r$a), max(r$a)))
        if (f > 1 && o$tendencia && nrow(s) <= f) av <- c(av, 'La línea de tendencia no se puede dibujar: hace falta <b>más de un año</b> de datos.')
        # con valores negativos, un % sobre la media no significa nada; con ceros o negativos no se puede multiplicar
        negativos <- !o$logaritmo && any(r$v < 0)
        if (f > 1 && o$tabla && negativos) av <- c(av, 'La serie tiene <b>valores negativos</b>: la diferencia con la media no se puede expresar en porcentaje.')
        sinmult <- o$componentes && o$tipo == 'multiplicativo' && any(r$v <= 0)
        if (f > 1 && sinmult) av <- c(av, 'La forma <b>multiplicativa</b> exige que todos los valores sean mayores que cero. Elija la aditiva.')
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
                p = if (f == 12) MESES[k] else paste('Trimestre', k), media = mean(x), dif = if (o$logaritmo) '' else if (negativos || mean(r$v) == 0) 'No procede' else paste0(num_es(100 * (mean(x) / mean(r$v) - 1), 1), '%'), min = min(x), max = max(x))) }
        }
        self$results$serieAyuda$setContent(caja_ayuda('El tiempo avanza de izquierda a derecha y la altura indica cuánto vale la variable en cada momento. Conviene mirar tres cosas: si la línea sube o baja a la larga, si repite el mismo dibujo cada año y si hay algún momento que rompe la pauta.',
            if (o$tendencia && f > 1 && nrow(s) > f) 'La línea gruesa es la media de un año completo alrededor de cada fecha. Al promediar todos los meses se borra la estacionalidad y queda el movimiento de fondo. Por eso no llega hasta los extremos.', if (!o$cero) 'El eje vertical no empieza necesariamente en cero: fíjese en las cifras antes de decir que un cambio es grande o pequeño.'))
        self$results$aniosAyuda$setContent(caja_ayuda('Cada línea es un año. Si las líneas tienen un dibujo parecido, hay estacionalidad. Una línea que se separa de las demás señala un año distinto. La tarea sociológica es explicar por qué.'))
        self$results$mesesAyuda$setContent(caja_ayuda('La columna de diferencia compara cada periodo con la media general. Un 50% indica que ese periodo está la mitad por encima de ella y un −50%, la mitad por debajo. El mínimo y el máximo avisan de si algún año se aparta mucho de lo habitual.'))
        self$results$compAyuda$setContent(caja_ayuda('De arriba abajo: los datos, la tendencia, la parte que se repite cada año y lo que queda sin explicar. Un resto grande en una fecha indica que ocurrió algo que ni la tendencia ni la época del año explican. Los datos y la tendencia tienen el mismo eje vertical, para que puedan compararse. Los otros dos gráficos tienen cada uno el suyo.',
            if (o$tipo == 'aditivo') 'En la forma aditiva, los componentes se suman y la estacionalidad se expresa en las mismas unidades que los datos.' else 'En la forma multiplicativa, los componentes se multiplican: una estacionalidad de 1,5 significa un 50% más que la tendencia.'))
    },
    .serie = function(image, ggtheme, theme, ...) {
        if (is.null(st <- image$state)) return(FALSE); s <- st$s
        g <- ggplot2::ggplot(s, ggplot2::aes(t, v))
        conT <- self$options$tendencia && st$f > 1
        g <- g + ggplot2::geom_line(colour = if (conT) '#8FB5A6' else VERDE, linewidth = if (conT) .6 else .8, na.rm = TRUE)
        if (conT) g <- g + ggplot2::geom_line(ggplot2::aes(y = tend), colour = NARANJA, linewidth = 1.3, na.rm = TRUE)
        g <- g + eje_anios(s) + ggplot2::scale_y_continuous(labels = num_es, limits = if (self$options$cero) c(min(0, s$v, na.rm = TRUE), NA) else NULL) + ggplot2::labs(x = NULL, y = if (self$options$logaritmo) paste(st$nom, '(logaritmo)') else st$nom) + tema()
        print(g); TRUE
    },
    .anios = function(image, ggtheme, theme, ...) {
        if (is.null(st <- image$state)) return(FALSE); s <- st$s[!is.na(st$s$v), ]
        q <- leer_anio(self$options$destacar); d <- s[s$a %in% q, ]
        eti <- if (st$f == 12) substr(MESES, 1, 3) else paste0('T', 1:4)
        g <- ggplot2::ggplot(s, ggplot2::aes(p, v, group = a)) + ggplot2::geom_line(colour = if (nrow(d)) GRIS else '#6FA593', linewidth = .6)
        if (nrow(d)) g <- g + ggplot2::geom_line(data = d, colour = NARANJA, linewidth = 1.4) + ggplot2::geom_point(data = d, colour = NARANJA, size = 2) +
            ggplot2::annotate('text', x = st$f + .15, y = d$v[which.max(d$p)], label = q, colour = NARANJA, hjust = 0, fontface = 'bold', size = 4.5)
        g <- g + ggplot2::scale_x_continuous(breaks = seq_len(st$f), labels = eti, expand = ggplot2::expansion(mult = c(.02, .08))) +
            ggplot2::scale_y_continuous(labels = num_es, limits = if (self$options$cero) c(min(0, s$v), NA) else NULL) + ggplot2::labs(x = NULL, y = st$nom) + tema()
        print(g); TRUE
    },
    .comp = function(image, ggtheme, theme, ...) {
        if (is.null(st <- image$state)) return(FALSE); s <- st$s; m <- self$options$tipo == 'multiplicativo'
        x <- stats::decompose(stats::ts(s$v, start = c(s$a[1], s$p[1]), frequency = st$f), type = if (m) 'multiplicative' else 'additive')
        n <- c('Datos', 'Tendencia', 'Estacionalidad', 'Resto')
        l <- data.frame(t = rep(s$t, 4), k = factor(rep(n, each = nrow(s)), n), v = c(s$v, x$trend, x$seasonal, x$random))
        eje <- data.frame(t = s$t[1], k = factor(rep('Tendencia', 2), n), v = range(s$v, if (!self$options$logaritmo && min(s$v) >= 0) 0))
        eje <- rbind(eje, transform(eje, k = factor('Datos', n)))
        g <- ggplot2::ggplot(l, ggplot2::aes(t, v, colour = k)) + ggplot2::geom_blank(data = eje) + ggplot2::geom_line(linewidth = .7, na.rm = TRUE, show.legend = FALSE) +
            ggplot2::facet_wrap(~k, ncol = 1, scales = 'free_y') + ggplot2::scale_colour_manual(values = c(TINTA, NARANJA, VERDE, '#7A6A9B')) +
            eje_anios(s) + ggplot2::scale_y_continuous(labels = function(z) num_es(z)) + ggplot2::labs(x = NULL, y = NULL) + tema()
        print(g); TRUE
    })
)
