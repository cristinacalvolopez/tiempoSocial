acontecimientosClass <- if (requireNamespace('jmvcore', quietly = TRUE)) R6::R6Class(
    'acontecimientosClass', inherit = acontecimientosBase, private = list(
    .avisar = function(..., bienvenida = NULL) { r <- self$results$aviso; r$setContent(if (is.null(bienvenida)) caja_aviso(...) else caja_bienvenida(bienvenida)); r$setVisible(TRUE) },
    .ocultar = function(...) for (k in c(...)) self$results[[k]]$setVisible(FALSE),
    .run = function() {
        o <- self$options; R <- self$results
        todos <- c('medias', 'grafico', 'mediasAyuda', 'esperado', 'graficoEsp', 'esperadoAyuda', 'chow', 'chowAyuda', 'doble', 'graficoDoble', 'dobleAyuda')
        para <- function(...) { private$.avisar(...); private$.ocultar(todos) }
        if (is.null(o$valor) || is.null(o$anio)) { private$.avisar(bienvenida = c('<b>Para empezar</b>, arrastre a «Qué se mide» la variable que cambia con el tiempo y a «Año» la variable con los años. Si los datos son mensuales o trimestrales, añada también el mes o el trimestre. Después, escriba la fecha del acontecimiento.')); return() }
        x <- leer_serie(self$data, o$valor, o$anio, o$periodo); s <- x$s; f <- x$f; av <- x$av
        per <- switch(as.character(f), '12' = 'mes', '4' = 'trimestre', 'año')
        if (!nzchar(trimws(o$fanio))) return(para(av, 'Escriba el <b>año del acontecimiento</b>, por ejemplo 2020.', if (f > 1) paste0('Puede añadir el ', per, '. Si no lo hace, se toma el primero del año.')))
        fa <- leer_anio(o$fanio); # el mes puede ir en su casilla o junto al anio (marzo de 2020)
        fj <- leer_periodo(o$fanio); fp <- if (f == 1) 1L else if (nzchar(trimws(o$fper))) suppressWarnings(as.integer(leer_periodo(o$fper))) else if (!is.na(fj)) as.integer(fj) else 1L
        if (is.na(fa)) return(para(av, 'No se reconoce el año del acontecimiento. Escríbalo con cuatro cifras.'))
        if (is.na(fp) || fp < 1 || fp > f) return(para(av, paste0('No se reconoce el ', per, ' del acontecimiento. Escriba ', if (f == 12) 'su nombre o un número del 1 al 12.' else 'un número del 1 al 4.')))
        k <- match(fa * f + fp - 1L, s$i)
        if (is.na(k) || k == 1) return(para(av, sprintf('La fecha del acontecimiento debe quedar <b>dentro de la serie</b>, que va de %s a %s.', etq_fecha(s$a[1], s$p[1], f), etq_fecha(s$a[nrow(s)], s$p[nrow(s)], f))))
        # anios completos a cada lado, para que la epoca del anio no altere la comparacion
        w <- min(o$ventana, (k - 1) %/% f, (nrow(s) - k + 1) %/% f)
        if (w < 1) return(para(av, 'Hace falta al menos <b>un año completo</b> antes del acontecimiento y otro después.'))
        if (w < o$ventana) av <- c(av, sprintf('No hay %d años completos a los dos lados. Se %s.', o$ventana, if (w == 1) 'compara un año antes con un año después' else sprintf('comparan %d años antes con %d después', w, w)))
        ia <- (k - w * f):(k - 1); id <- k:(k + w * f - 1)
        if (f == 1 && w < 3) av <- c(av, sprintf('Con datos anuales, cada tramo tiene solo <b>%s</b>. Amplíe los años que se comparan, si puede.', cuantos(w, 'dato', 'datos')))
        if (anyNA(s$v[c(ia, id)])) av <- c(av, 'Faltan fechas en los tramos que se comparan. Si faltan meses distintos en cada tramo, la época del año puede alterar la comparación.')
        ma <- mean(s$v[ia], na.rm = TRUE); md <- mean(s$v[id], na.rm = TRUE); fe <- function(j) etq_fecha(s$a[j], s$p[j], f)
        if (is.nan(ma) || is.nan(md)) return(para(av, 'No hay datos en uno de los dos tramos.'))
        pct <- function(b, a) if (is.na(a) || a <= 0) 'No procede' else paste0(num_es(100 * (b / a - 1), 1), '%')
        dg <- if (stats::median(abs(s$v), na.rm = TRUE) >= 100) 0 else 2; ne <- function(z) num_es(z, dg)
        R$medias$setRow(rowNo = 1, values = list(tramo = 'Antes', desde = fe(ia[1]), hasta = fe(utils::tail(ia, 1)), n = sum(!is.na(s$v[ia])), media = ne(ma), dif = '', pct = ''))
        R$medias$setRow(rowNo = 2, values = list(tramo = 'Después', desde = fe(id[1]), hasta = fe(utils::tail(id, 1)), n = sum(!is.na(s$v[id])), media = ne(md), dif = ne(md - ma), pct = pct(md, ma)))
        tr <- data.frame(a = c(s$t[ia[1]], s$t[id[1]]), b = c(s$t[utils::tail(ia, 1)], s$t[utils::tail(id, 1)]), m = c(ma, md))
        corte <- s$t[k] - .5 / f
        R$grafico$setState(list(s = s[c('a', 't', 'v')], tr = tr, corte = corte, nom = o$valor))
        R$mediasAyuda$setContent(caja_ayuda(paste0('La línea discontinua marca el acontecimiento. Las naranjas son la media de cada tramo. El dato de esa fecha ya cuenta como «después».', if (f > 1) ' Los dos tramos contienen años completos, para que la época del año no altere la comparación.' else ''),
            '<b>Que un cambio coincida con un acontecimiento no demuestra que se deba a él.</b> Pudieron ocurrir otras cosas a la vez, o la serie podía estar cambiando desde antes. Conviene preguntarse qué más pasó en esas fechas.'))
        # lo esperado: recta de todo lo anterior, con la pauta de cada mes, prolongada
        d <- data.frame(v = s$v, t = seq_len(nrow(s)), p = factor(s$p, seq_len(f)))
        base <- if (f > 1) v ~ t + p else v ~ t
        np <- f + 1; pre <- sum(!is.na(s$v[seq_len(k - 1)]))
        if (o$esperado) {
            if (pre < max(np + 3, 2 * f, 5) || (f > 1 && any(table(d$p[seq_len(k - 1)][!is.na(d$v[seq_len(k - 1)])]) == 0))) { av <- c(av, 'Antes del acontecimiento hay <b>muy pocos datos</b> para calcular lo que cabía esperar.'); private$.ocultar('esperado', 'graficoEsp', 'esperadoAyuda') }
            else {
                aj <- stats::lm(base, d[seq_len(k - 1), ]); es <- as.numeric(stats::predict(aj, d[id, ])); ok <- !is.na(s$v[id]); me <- mean(es[ok])
                R$esperado$setRow(rowNo = 1, values = list(real = ne(md), esp = ne(me), dif = ne(md - me), pct = pct(md, me)))
                R$graficoEsp$setState(list(s = s[c('a', 't', 'v')], e = data.frame(t = s$t[id], v = es), corte = corte, desde = s$a[ia[1]] - 3, nom = o$valor))
                R$esperadoAyuda$setContent(caja_ayuda(paste0('Comparar medias no basta si la serie ya subía o bajaba. Aquí se usa todo lo anterior al acontecimiento para trazar su dirección', if (f > 1) paste0(' y la pauta de cada ', per) else '', ' y se prolonga, como si nada hubiera ocurrido. En naranja está lo esperado y en verde, lo real.'),
                    'La diferencia depende de una suposición: que la serie habría seguido en línea recta. Cuanto más lejos del acontecimiento, menos creíble es.'))
            }
        }
        if (o$chow) {
            u <- c(ia, id); b <- d[u, ]; b$g <- rep(0:1, each = w * f); b$t <- b$t - min(b$t); b <- b[!is.na(b$v), ]
            if (min(table(factor(b$g, 0:1))) <= np || w < 2 && f > 1) { av <- c(av, 'Para la prueba de Chow hacen falta más datos a cada lado. Amplíe los años que se comparan.'); private$.ocultar('chow', 'chowAyuda') }
            else {
                m0 <- stats::lm(base, b); r1 <- sum(vapply(0:1, function(q) stats::deviance(stats::lm(base, b[b$g == q, ])), 1)); r0 <- stats::deviance(m0); g2 <- nrow(b) - 2 * np
                if (r1 <= 1e-12 * sum(b$v^2)) { av <- c(av, 'La prueba de Chow no se puede calcular con esta serie, porque sus datos siguen una pauta casi exacta.'); private$.ocultar('chow', 'chowAyuda') } else {
                F <- ((r0 - r1) / np) / (r1 / g2); p <- stats::pf(F, np, g2, lower.tail = FALSE)
                R$chow$setRow(rowNo = 1, values = list(F = num_es(F, 2), g1 = as.integer(np), g2 = as.integer(g2), p = p, d = if (p < .05) 'La pauta cambia' else 'No se aprecia un cambio'))
                R$chowAyuda$setContent(caja_ayuda(paste0('La prueba calcula una sola pauta para todo el periodo y otra distinta para cada tramo. ', if (f > 1) paste0('La pauta incluye la tendencia y el valor de cada ', per, '. ') else 'La pauta es la tendencia. ', 'Si las dos por separado describen mucho mejor los datos, algo cambió. Se considera así cuando p es menor que 0,05.'),
                    'La prueba supone que los datos son independientes. En una serie casi nunca lo son, así que tiende a ver más cambios de los que hay. Un resultado dudoso debe tomarse como tal.'))
                }
            }
        }
        if (o$doble) {
            if (is.null(o$otra)) { av <- c(av, 'Para la doble diferencia, añada una <b>serie de comparación</b>: otra que no haya vivido el acontecimiento o que lo haya vivido con menos fuerza.'); private$.ocultar('doble', 'graficoDoble', 'dobleAyuda') }
            else if ({ s2 <- leer_serie(self$data, o$otra, o$anio, o$periodo)$s; v2 <- s2$v[match(s$i, s2$i)]; all(is.na(v2[ia])) || all(is.na(v2[id])) }) {
                av <- c(av, 'La serie de comparación <b>no tiene datos</b> en uno de los dos tramos. No se puede calcular la doble diferencia.'); private$.ocultar('doble', 'graficoDoble', 'dobleAyuda')
            }
            else {
                if (anyNA(v2[c(ia, id)])) av <- c(av, 'A la serie de comparación le faltan fechas en los tramos que se comparan. Si faltan meses distintos en cada tramo, la época del año puede alterar la doble diferencia.')
                a2 <- mean(v2[ia], na.rm = TRUE); d2 <- mean(v2[id], na.rm = TRUE)
                R$doble$setRow(rowNo = 1, values = list(serie = o$valor, antes = ne(ma), despues = ne(md), cambio = ne(md - ma)))
                R$doble$setRow(rowNo = 2, values = list(serie = o$otra, antes = ne(a2), despues = ne(d2), cambio = ne(d2 - a2)))
                R$doble$setRow(rowNo = 3, values = list(serie = 'Doble diferencia', antes = '', despues = '', cambio = ne((md - ma) - (d2 - a2))))
                R$graficoDoble$setState(list(l = data.frame(a = rep(s$a, 2), t = rep(s$t, 2), v = c(s$v, v2), k = factor(rep(c(o$valor, o$otra), each = nrow(s)), unique(c(o$valor, o$otra)))), corte = corte, desde = s$a[ia[1]] - 2, hasta = s$t[utils::tail(id, 1)]))
                R$dobleAyuda$setContent(caja_ayuda('La serie de comparación muestra lo que pudo ocurrir de todos modos. Al cambio de la primera se le resta el cambio de la segunda. Lo que queda es la doble diferencia.',
                    'Solo es una buena estimación si las dos series iban en paralelo antes del acontecimiento. Compruébelo en el gráfico. Tampoco sirve si el acontecimiento afectó también a la serie de comparación.'))
            }
        }
        if (length(av)) private$.avisar(av)
    },
    .grafico = function(image, ggtheme, theme, ...) {
        if (is.null(st <- image$state)) return(FALSE)
        g <- ggplot2::ggplot(st$s, ggplot2::aes(t, v)) + ggplot2::geom_line(colour = '#6FA593', linewidth = .7, na.rm = TRUE) + ggplot2::geom_vline(xintercept = st$corte, linetype = 2, colour = '#56625D') +
            ggplot2::geom_segment(data = st$tr, ggplot2::aes(x = a, xend = b, y = m, yend = m), inherit.aes = FALSE, colour = NARANJA, linewidth = 1.8) + eje_anios(st$s) + ggplot2::scale_y_continuous(labels = function(z) num_es(z)) + ggplot2::labs(x = NULL, y = st$nom) + tema()
        print(g); TRUE
    },
    .graficoEsp = function(image, ggtheme, theme, ...) {
        if (is.null(st <- image$state)) return(FALSE); s <- st$s[st$s$a >= st$desde & st$s$t <= max(st$e$t), ]
        g <- ggplot2::ggplot(s, ggplot2::aes(t, v)) + ggplot2::geom_vline(xintercept = st$corte, linetype = 2, colour = '#56625D') + ggplot2::geom_line(data = st$e, colour = NARANJA, linewidth = 1.3) +
            ggplot2::geom_line(colour = VERDE, linewidth = .9, na.rm = TRUE) + eje_anios(s) + ggplot2::scale_y_continuous(labels = function(z) num_es(z)) + ggplot2::labs(x = NULL, y = st$nom) + tema()
        print(g); TRUE
    },
    .graficoDoble = function(image, ggtheme, theme, ...) {
        if (is.null(st <- image$state)) return(FALSE); l <- st$l[st$l$a >= st$desde & st$l$t <= st$hasta, ]
        g <- ggplot2::ggplot(l, ggplot2::aes(t, v, colour = k)) + ggplot2::geom_vline(xintercept = st$corte, linetype = 2, colour = '#56625D') + ggplot2::geom_line(linewidth = 1, na.rm = TRUE) + ggplot2::scale_colour_manual(values = c(VERDE, NARANJA)) +
            eje_anios(l) + ggplot2::scale_y_continuous(labels = function(z) num_es(z)) + ggplot2::labs(x = NULL, y = NULL, colour = NULL) + tema() + ggplot2::theme(legend.position = 'top')
        print(g); TRUE
    })
)
