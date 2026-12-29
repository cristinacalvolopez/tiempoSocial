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
            private$.avisar(bienvenida = c('<b>Para empezar</b>, arrastre a «Qué se mide» la variable que cambia con el tiempo y a «Año» la variable con los años. Si los datos son mensuales o trimestrales, añada también el mes o el trimestre.'))
            return()
        }
        todos <- c('resumen', 'dif', 'difAyuda', 'frente', 'frenteAyuda', 'corr', 'corrAyuda', 'tabla', 'tramos', 'medias', 'tramosAyuda', 'pruebas', 'conclusion', 'pruebasAyuda')
        x <- leer_serie(self$data, o$valor, o$anio, o$periodo)
        s <- x$s; f <- x$f; av <- x$av
        per <- switch(as.character(f), '12' = 'mes', '4' = 'trimestre', 'año')
        # serie que se analiza: tal cual o en diferencias
        q <- o$serie
        if (f == 1 && q %in% c('difa', 'ambas')) {
            av <- c(av, if (q == 'difa') 'Con <b>datos anuales</b>, el dato anterior ya es el del año anterior. Se ha calculado esa diferencia.' else 'Con <b>datos anuales</b> solo hay una diferencia posible, la del año anterior. Se ha calculado esa.')
            q <- 'dif1'
        }
        y <- s$v
        if (q %in% c('difa', 'ambas')) y <- if (nrow(s) > f) difiere(y, f) else rep(NA_real_, nrow(s))
        if (q %in% c('dif1', 'ambas')) y <- if (nrow(s) > 1) difiere(y, 1) else NA_real_
        s$y <- y
        nomq <- switch(q, dif1 = 'Diferencia con el dato anterior', difa = 'Diferencia con el año anterior', ambas = 'Las dos diferencias', 'Sin cambios')
        con <- which(!is.na(y)); n <- length(con)
        if (n < 10) {
            private$.avisar(av, sprintf('La serie es <b>demasiado corta</b>: quedan %d datos y hacen falta al menos diez para estudiar la dependencia.', n))
            private$.ocultar(todos); return()
        }
        if (stats::sd(y[con]) < 1e-9 * max(1, abs(mean(y[con])))) {
            private$.avisar(av, 'Todos los datos de la serie que se analiza son <b>iguales</b>. Si nada varía, no hay dependencia que medir.')
            private$.ocultar(todos); return()
        }
        z <- s[min(con):max(con), ]; N <- nrow(z); hu <- sum(is.na(z$y))
        if (hu > 0) av <- c(av, 'Al faltar fechas, las autocorrelaciones se calculan solo con las parejas de fechas que tienen dato. Léalas con prudencia.')
        if (n < 30) av <- c(av, sprintf('La serie tiene <b>pocos datos</b> (%d). Los resultados orientan, pero no permiten conclusiones firmes.', n))
        lim <- stats::qnorm(.975) / sqrt(n)
        m <- min(switch(as.character(f), '12' = 36L, '4' = 16L, 10L), N %/% 3)
        r <- autocor(z$y, max(m, if (N >= 2 * f) f + 1 else 1))
        ra <- if (f > 1 && N >= 2 * f) r[f] else NA
        R$resumen$setRow(rowNo = 1, values = list(serie = nomq, n = n, r1 = num_es(r[1], 2), ra = if (is.na(ra)) '' else num_es(ra, 2), lim = paste0('\u00b1', num_es(lim, 2))))
        # hay pauta anual si la distancia de un anio destaca sobre sus vecinas; si no, puede ser solo la tendencia
        anual <- f > 1 && !is.na(ra) && ra > lim && ra > r[f - 1] && ra > r[f + 1]
        if (f == 1) R$resumen$getColumn('ra')$setVisible(FALSE)
        # jamovi no entiende los parentesis en las condiciones del .r.yaml: estas dos se deciden aqui
        if (!o$ayuda || !(o$correlograma || o$valores)) private$.ocultar('corrAyuda')
        if (!o$ayuda) private$.ocultar('difAyuda')
        nom <- if (q == 'no') o$valor else paste0(o$valor, ' (diferencia)')

        # antes y despues de la diferencia
        if (q == 'no') private$.ocultar('dif', 'difAyuda') else {
            R$dif$setState(list(s = s[c('a', 't', 'v', 'y')], nom = c('Datos originales', nomq)))
            R$difAyuda$setContent(caja_ayuda(paste0('Arriba están los datos y debajo, lo que cambian. ', switch(q,
                dif1 = paste0('Cada punto de la línea de abajo es el valor de un ', per, ' menos el del ', per, ' anterior. Por encima de cero, la serie ha subido; por debajo, ha bajado.'),
                difa = paste0('Cada punto de la línea de abajo es el valor de un ', per, ' menos el del mismo ', per, ' del año anterior. Así desaparece lo que se repite todos los años. Por encima de cero, la serie ha subido respecto al año anterior; por debajo, ha bajado.'),
                ambas = paste0('Primero se resta el mismo ', per, ' del año anterior y después, el dato anterior. Se quitan así la estacionalidad y la tendencia. El resultado indica si el cambio de un año a otro se acelera o se frena.'))),
                'Desde aquí, todos los resultados se refieren a la línea de abajo. Ya no hablan de cuánto hay, sino de cuánto cambia.'))
        }

        # cada dato frente a uno anterior
        k <- if (o$distancia == 'anio' && f > 1) f else 1L
        if (o$distancia == 'anio' && f == 1 && o$frente) av <- c(av, 'Con datos anuales, «Un año antes» y «El dato anterior» son lo mismo.')
        ant <- if (k == 1) paste(per, 'anterior') else paste('mismo', per, 'del año anterior')
        if (k > 1 && N < 2 * f) {
            if (o$frente) av <- c(av, 'Para comparar cada dato con el de un año antes hacen falta al menos <b>dos años</b>.')
            private$.ocultar('frente', 'frenteAyuda')
        } else {
            R$frente$setTitle(paste0('Cada ', per, ' frente al ', ant))
            R$frente$setState(list(x = z$y[seq_len(N - k)], y = z$y[-seq_len(k)], r = r[k], ex = paste0(nom, ', ', ant), ey = paste0(nom, ', cada ', per)))
        }
        R$frenteAyuda$setContent(caja_ayuda(paste0('Cada punto es un ', per, '. Hacia la derecha está el valor del ', ant, ' y hacia arriba, el de ese ', per, '. Si los puntos forman una banda que sube, a un valor alto le suele seguir otro alto: la serie tiene memoria. Si la banda baja, a un valor alto le suele seguir uno bajo. Si forman una nube sin dirección, conocer el dato pasado no ayuda a saber el siguiente. Los puntos muy alejados de los demás son momentos excepcionales.'),
            'La autocorrelación resume esa relación en un número. Va de \u22121 a 1 y cerca de 0 indica que no la hay. Que un dato se parezca al anterior no significa que lo cause.'))

        # correlograma
        R$corr$setState(list(r = r[seq_len(m)], lim = lim, f = f, per = per))
        unidad <- switch(per, mes = 'meses', trimestre = 'trimestres', 'años')
        R$corrAyuda$setContent(caja_ayuda(paste0('Cada barra es una autocorrelación. La primera compara cada dato con el anterior; la segunda, con el de dos ', unidad, ' antes, y así sucesivamente.', if (f > 1) ' En naranja están las distancias de años completos.' else '',
            ' La banda gris marca lo que podría deberse al azar. Con muchas barras, es normal que alguna salga por poco de la banda.'),
            paste0('Si las barras bajan muy despacio, la serie tiene una tendencia o cambia de nivel poco a poco.', if (f > 1) ' Si las barras naranjas destacan sobre las demás, hay estacionalidad.' else '', ' Si casi todas quedan dentro de la banda, la serie apenas tiene memoria.')))
        if (f > 1 && m < f && o$correlograma) av <- c(av, 'El correlograma <b>no llega a un año</b> de distancia, porque hay pocos datos. No permite ver si hay estacionalidad.')
        if (o$valores) for (j in seq_len(m)) R$tabla$addRow(rowKey = j, values = list(k = j, r = num_es(r[j], 2), fuera = if (abs(r[j]) > lim) 'Sí' else 'No'))

        # tramos
        if (o$comparar) {
            g <- hacer_tramos(N, f)
            if (is.null(g)) {
                av <- c(av, if (f == 1) 'Para comparar tramos hacen falta al menos <b>diez años</b>.' else 'Para comparar tramos hacen falta al menos <b>cuatro años completos</b>.')
                private$.ocultar('tramos', 'medias', 'tramosAyuda')
            } else {
                z$g <- g; tr <- lapply(split(z, z$g), function(b) list(b = b, m = mean(b$y, na.rm = TRUE), d = stats::sd(b$y, na.rm = TRUE)))
                R$tramos$setState(list(z = z[c('a', 't', 'y', 'g')], nom = nom, tr = do.call(rbind, lapply(tr, function(w) data.frame(a = w$b$t[1], b = w$b$t[nrow(w$b)], m = w$m, d = w$d)))))
                for (j in seq_along(tr)) { b <- tr[[j]]$b; R$medias$addRow(rowKey = j, values = list(tramo = as.character(j), desde = etq_fecha(b$a[1], b$p[1], f), hasta = etq_fecha(b$a[nrow(b)], b$p[nrow(b)], f), media = tr[[j]]$m, dt = tr[[j]]$d)) }
                sobra <- sum(is.na(g))
                R$tramosAyuda$setContent(caja_ayuda('La serie se divide en tramos seguidos, de duración igual o parecida. La línea naranja es la media de cada uno y la franja muestra su variación habitual: una desviación típica por encima y otra por debajo. En una serie estacionaria, las líneas quedan a una altura parecida y las franjas tienen un ancho similar. Si no es así, la media o la variación cambian con el tiempo.',
                    paste0('Un solo acontecimiento excepcional puede ensanchar la franja de su tramo.', if (f > 1) ' Cada tramo contiene años completos, para que la época del año no altere la comparación. Por eso, este gráfico no permite ver la estacionalidad.' else '', if (sobra > 0) paste0(' ', if (sobra == 1) 'El último dato no completa un año y no entra en ningún tramo.' else sprintf('Los últimos %d datos no completan un año y no entran en ningún tramo.', sobra)) else '')))
            }
        }

        # ADF y KPSS
        if (o$pruebas) {
            A <- if (n < 25 || hu > 0) NULL else tryCatch(list(a = prueba_adf(z$y), k = prueba_kpss(z$y)), error = function(e) NULL)
            if (is.null(A)) {
                av <- c(av, if (hu > 0) 'Las pruebas ADF y KPSS no se pueden calcular mientras falten fechas.' else if (n < 25) 'Las pruebas ADF y KPSS necesitan al menos <b>25 datos</b>.' else 'Las pruebas ADF y KPSS no se han podido calcular con esta serie, porque sus datos siguen una pauta casi exacta.')
                private$.ocultar('pruebas', 'conclusion', 'pruebasAyuda')
            } else {
                ea <- A$a$e < A$a$lim; ek <- A$k$e < A$k$lim
                R$pruebas$setRow(rowNo = 1, values = list(p = 'ADF', parte = 'No es estacionaria', e = num_es(A$a$e, 2), l = paste('es menor que', num_es(A$a$lim, 2)), k = A$a$k, d = if (ea) 'Se rechaza' else 'Se mantiene'))
                R$pruebas$setRow(rowNo = 2, values = list(p = 'KPSS', parte = 'Es estacionaria', e = num_es(A$k$e, 3), l = paste('es mayor que', num_es(A$k$lim, 3)), k = A$k$k, d = if (ek) 'Se mantiene' else 'Se rechaza'))
                t <- if (ea && ek) '<b>Las dos pruebas coinciden: la serie se comporta como estacionaria.</b> No se aprecia que su nivel cambie de forma duradera.'
                    else if (!ea && !ek) paste0('<b>Las dos pruebas coinciden: la serie no parece estacionaria.</b> Su nivel cambia con el tiempo. ', if (q == 'no') 'Puede repetir el análisis con una de las diferencias.' else 'Puede probar con otra de las diferencias.')
                    else if (ea) '<b>Las pruebas no coinciden.</b> ADF indica que la serie es estacionaria y KPSS, que no lo es. Suele ocurrir si hay una tendencia suave o un cambio brusco de nivel. Decida con los gráficos y explique por qué.'
                    else '<b>Las pruebas no permiten decidir.</b> Las dos mantienen su punto de partida y esos puntos de partida son opuestos. Los datos son pocos o la serie está en un caso intermedio. Decida con los gráficos y explique por qué.'
                if (anual) t <- paste0(t, '</p><p><b>Atención a la estacionalidad.</b> Estas pruebas no la tienen en cuenta. La autocorrelación con el ', paste('mismo', per, 'del año anterior'), ' es de ', num_es(ra, 2), ' y destaca sobre las distancias vecinas: parte de la serie se repite cada año. Una serie así no es estacionaria en sentido estricto, porque su media depende de la época del año.')
                R$conclusion$setContent(paste0('<div style="max-width:640px"><p>', t, '</p></div>'))
                R$pruebasAyuda$setContent(caja_ayuda('Cada prueba parte de una idea y la mantiene mientras los datos no la contradigan con claridad. ADF (Dickey-Fuller aumentada) parte de que la serie no es estacionaria. KPSS parte de lo contrario. Por eso se leen juntas: la conclusión es más firme si las dos llevan al mismo sitio.',
                    'La columna «Se rechaza si» indica a partir de qué resultado se abandona el punto de partida, con un 5% de riesgo de equivocarse. Las pruebas ayudan a decidir, pero no sustituyen al gráfico ni al conocimiento del fenómeno.'))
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
            ggplot2::scale_colour_manual(values = c(VERDE, NARANJA)) + eje_anios(s) + ggplot2::scale_y_continuous(labels = function(z) num_es(z)) + ggplot2::labs(x = NULL, y = NULL) + tema()
        print(g); TRUE
    },
    .frente = function(image, ggtheme, theme, ...) {
        if (is.null(st <- image$state)) return(FALSE)
        d <- stats::na.omit(data.frame(x = st$x, y = st$y)); b <- stats::cov(d$x, d$y) / stats::var(d$x)
        g <- ggplot2::ggplot(d, ggplot2::aes(x, y)) + ggplot2::geom_point(colour = VERDE, alpha = .55, size = 2.2)
        if (is.finite(b)) g <- g + ggplot2::annotate('segment', x = min(d$x), xend = max(d$x), y = mean(d$y) + b * (min(d$x) - mean(d$x)), yend = mean(d$y) + b * (max(d$x) - mean(d$x)), colour = NARANJA, linewidth = 1.2)
        g <- g + ggplot2::scale_x_continuous(labels = function(z) num_es(z)) + ggplot2::scale_y_continuous(labels = function(z) num_es(z)) +
            ggplot2::labs(x = st$ex, y = st$ey, subtitle = paste('Autocorrelación:', num_es(st$r, 2))) + tema() + ggplot2::theme(panel.grid.major.x = ggplot2::element_line(colour = '#E3E8E6', linewidth = .4), plot.subtitle = ggplot2::element_text(colour = NARANJA, face = 'bold'))
        print(g); TRUE
    },
    .corr = function(image, ggtheme, theme, ...) {
        if (is.null(st <- image$state)) return(FALSE)
        m <- length(st$r); d <- data.frame(k = seq_len(m), r = st$r, anio = st$f > 1 & seq_len(m) %% st$f == 0)
        paso <- if (st$f == 12) (if (m > 18) 6 else 3) else if (st$f == 4) (if (m > 8) 2 else 1) else 1
        g <- ggplot2::ggplot(d, ggplot2::aes(k, r)) + ggplot2::annotate('rect', xmin = 0, xmax = m + 1, ymin = -st$lim, ymax = st$lim, fill = GRIS, alpha = .45) +
            ggplot2::geom_hline(yintercept = 0, colour = '#56625D', linewidth = .5) + ggplot2::geom_segment(ggplot2::aes(xend = k, yend = 0, colour = anio), linewidth = if (m > 20) 2.6 else 4, show.legend = FALSE) +
            ggplot2::scale_colour_manual(values = c('FALSE' = VERDE, 'TRUE' = NARANJA)) + ggplot2::scale_x_continuous(breaks = seq(if (paso == 1) 1 else paso, max(m, paso), by = paso), expand = ggplot2::expansion(mult = 0)) +
            ggplot2::scale_y_continuous(labels = function(z) num_es(z, 1), breaks = seq(-1, 1, .5), limits = c(min(-.5, d$r, -st$lim), 1)) +
            ggplot2::labs(x = paste('Distancia en', switch(st$per, mes = 'meses', trimestre = 'trimestres', 'años')), y = 'Autocorrelación') + tema()
        print(g); TRUE
    },
    .tramos = function(image, ggtheme, theme, ...) {
        if (is.null(st <- image$state)) return(FALSE); z <- st$z
        g <- ggplot2::ggplot(z, ggplot2::aes(t, y)) + ggplot2::geom_rect(data = st$tr, ggplot2::aes(xmin = a, xmax = b, ymin = m - d, ymax = m + d), inherit.aes = FALSE, fill = NARANJA, alpha = .16) +
            ggplot2::geom_line(colour = '#6FA593', linewidth = .7, na.rm = TRUE) + ggplot2::geom_segment(data = st$tr, ggplot2::aes(x = a, xend = b, y = m, yend = m), inherit.aes = FALSE, colour = NARANJA, linewidth = 1.5) +
            eje_anios(z) + ggplot2::scale_y_continuous(labels = function(z) num_es(z)) + ggplot2::labs(x = NULL, y = st$nom) + tema()
        print(g); TRUE
    })
)
