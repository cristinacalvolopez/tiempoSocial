generacionesClass <- if (requireNamespace('jmvcore', quietly = TRUE)) R6::R6Class(
    'generacionesClass', inherit = generacionesBase, private = list(
    .avisar = function(..., bienvenida = NULL) { r <- self$results$aviso; r$setContent(if (is.null(bienvenida)) caja_aviso(...) else caja_bienvenida(bienvenida)); r$setVisible(TRUE) },
    .ocultar = function(...) for (k in c(...)) self$results[[k]]$setVisible(FALSE),
    .run = function() {
        o <- self$options; R <- self$results
        if (is.null(o$valor) || is.null(o$edad) || is.null(o$anio)) { private$.avisar(bienvenida = c('<b>Para empezar</b>, arrastre a «Qué se mide» la variable que le interesa, a «Edad» la edad y a «Año» el año. La generación se calcula sola: es el año menos la edad.')); return() }
        todos <- c('mapa', 'mapaAyuda', 'epocas', 'epocasAyuda', 'cohortes', 'cohortesAyuda', 'tabla'); av <- character()
        d <- data.frame(v = jmvcore::toNumeric(self$data[[o$valor]]) / o$divisor, e = round(jmvcore::toNumeric(self$data[[o$edad]])), a = leer_anio(self$data[[o$anio]])); d <- d[stats::complete.cases(d) & is.finite(d$v), ]
        if (nrow(d) == 0 || length(unique(d$e)) < 2 || length(unique(d$a)) < 2) { private$.avisar('Hacen falta al menos <b>dos edades y dos años</b> con datos.'); private$.ocultar(todos); return() }
        if (anyDuplicated(d[c('e', 'a')])) { av <- c(av, 'Hay varias filas con la misma edad y el mismo año. Se usa su <b>media</b>, sin ponderar.'); d <- stats::aggregate(v ~ e + a, d, mean) }
        d$g <- d$a - d$e; aa <- sort(unique(d$a)); gg <- sort(unique(d$g))
        ya <- leer_lista(o$anios); if (length(m <- setdiff(ya, aa))) av <- c(av, paste0('No hay datos de estos años: ', paste(m, collapse = ', '), '.')); ya <- intersect(ya, aa)
        if (!length(ya)) ya <- unique(aa[round(seq(1, length(aa), length.out = min(3, length(aa))))])
        # generaciones: las pedidas o, si no, las terminadas en 0 o 5 con mas edades observadas
        yg <- leer_lista(o$generaciones); if (length(m <- setdiff(yg, gg))) av <- c(av, paste0('No hay datos de estas generaciones: ', paste(m, collapse = ', '), '.')); yg <- intersect(yg, gg)
        nE <- length(unique(d$e)); desde <- min(d$e)
        completa <- function(g) { w <- d[d$g == g, ]; min(w$e) == desde && all(diff(sort(w$e)) == 1) }
        if (!length(yg)) { q <- gg[gg %% 10 == 0]; q <- q[vapply(q, function(g) (!o$acumular || completa(g)) && sum(d$g == g) >= min(10, nE / 2), TRUE)]; yg <- if (length(q)) utils::head(q, 5) else gg[which.max(table(d$g))] }
        if (length(yg) > 6) { av <- c(av, 'Se dibujan como mucho <b>seis generaciones</b>, para que el gráfico se entienda.'); yg <- yg[1:6] }
        if (length(ya) > 6) { av <- c(av, 'Se dibujan como mucho <b>seis años</b>, para que el gráfico se entienda.'); ya <- ya[1:6] }
        if (o$acumular && any(mal <- !vapply(yg, completa, TRUE))) { av <- c(av, paste0('Estas generaciones no tienen datos desde la primera edad y no se pueden sumar: ', paste(yg[mal], collapse = ', '), '.')); yg <- yg[!mal] }
        R$mapa$setState(list(d = d, yg = yg, nom = o$valor))
        R$mapaAyuda$setContent(caja_ayuda('De izquierda a derecha avanza el año y de abajo arriba, la edad. Cuanto más oscuro es el color, mayor es el valor. Una franja horizontal oscura indica un efecto de la edad; una vertical, de la época. Las líneas naranjas siguen a las generaciones, que recorren el mapa en diagonal.',
            'Los tres efectos no se pueden separar por completo, porque la generación es el año menos la edad. Diga cuál parece pesar más y por qué.'))
        R$epocas$setState(list(d = d[d$a %in% ya, ], nom = o$valor)); R$epocasAyuda$setContent(caja_ayuda('Cada línea es un año y muestra el valor de cada edad en esa época. Son personas distintas: quienes tenían 20 años y quienes tenían 40 pertenecen a generaciones diferentes.'))
        if (length(yg)) {
            s <- d[d$g %in% yg, ]; s <- s[order(s$g, s$e), ]; if (o$acumular) s$v <- stats::ave(s$v, s$g, FUN = cumsum)
            R$cohortes$setState(list(d = s, nom = if (o$acumular) paste(o$valor, '(suma)') else o$valor))
            R$cohortesAyuda$setContent(caja_ayuda(paste0('Cada línea es una generación, identificada por su año aproximado de nacimiento, y muestra ', if (o$acumular) 'cuánto suma hasta cada edad.' else 'su valor a cada edad.'), 'Compare las líneas a la misma edad. Las de las generaciones jóvenes acaban antes, porque su futuro no ha ocurrido todavía. No suponga cómo van a seguir.'))
            if (o$tabla) { dg <- if (max(abs(s$v)) >= 100) 1 else 2; for (g in yg) R$tabla$addColumn(name = paste0('g', g), title = as.character(g), superTitle = 'Generación', type = 'text')
                ed <- sort(unique(s$e)); ed <- ed[ed %% 5 == 0]; for (e in ed) { val <- list(edad = as.integer(e)); for (g in yg) { w <- s$v[s$g == g & s$e == e]; val[[paste0('g', g)]] <- if (length(w)) num_es(w, dg) else '' }; R$tabla$addRow(rowKey = e, values = val) } }
        } else private$.ocultar('cohortes', 'cohortesAyuda', 'tabla')
        if (length(av)) private$.avisar(av)
    },
    .mapa = function(image, ggtheme, theme, ...) {
        if (is.null(st <- image$state)) return(FALSE); d <- st$d; l <- d[d$g %in% st$yg, ]
        g <- ggplot2::ggplot(d, ggplot2::aes(a, e)) + ggplot2::geom_tile(ggplot2::aes(fill = v)) + ggplot2::scale_fill_gradientn(colours = c('#FFFFFF', '#8FBFAE', VERDE, '#062E22'), labels = function(z) num_es(z)) +
            ggplot2::geom_line(data = l, ggplot2::aes(group = g), colour = NARANJA, linewidth = 1) + ggplot2::labs(x = NULL, y = 'Edad', fill = st$nom) + tema() + ggplot2::theme(panel.grid.major.y = ggplot2::element_blank())
        print(g); TRUE
    },
    .epocas = function(image, ggtheme, theme, ...) private$.lineas(image, 'a'),
    .cohortes = function(image, ggtheme, theme, ...) private$.lineas(image, 'g'),
    .lineas = function(image, que) {
        if (is.null(st <- image$state)) return(FALSE); d <- st$d; d$k <- factor(d[[que]])
        col <- c(TINTA, NARANJA, VERDE, '#7A6A9B', '#6FA593', '#B08A3C')[seq_along(levels(d$k))]; f <- do.call(rbind, lapply(split(d, d$k), function(w) w[which.max(w$e), ]))
        g <- ggplot2::ggplot(d, ggplot2::aes(e, v, colour = k, linetype = k)) + ggplot2::geom_line(linewidth = 1.1) + ggplot2::scale_colour_manual(values = col) + ggplot2::scale_y_continuous(labels = function(z) num_es(z, if (max(abs(d$v)) < 10) 1 else 0)) +
            ggplot2::labs(x = 'Edad', y = st$nom, colour = NULL, linetype = NULL) + tema() + ggplot2::theme(legend.position = 'top', legend.key.width = ggplot2::unit(1.2, 'cm'))
        print(g); TRUE
    })
)
