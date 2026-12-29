trayectoriasClass <- if (requireNamespace('jmvcore', quietly = TRUE)) R6::R6Class(
    'trayectoriasClass', inherit = trayectoriasBase, private = list(
    .avisar = function(..., bienvenida = NULL) { r <- self$results$aviso; r$setContent(if (is.null(bienvenida)) caja_aviso(...) else caja_bienvenida(bienvenida)); r$setVisible(TRUE) },
    .ocultar = function(...) for (k in c(...)) self$results[[k]]$setVisible(FALSE),
    .run = function() {
        o <- self$options; R <- self$results
        todos <- c('agregado', 'personal', 'personalAyuda', 'entradas', 'entradasAyuda', 'dibujo', 'dibujoAyuda', 'abandono', 'abandonoAyuda', 'fijos', 'fijosAyuda', 'hausman', 'hausmanAyuda')
        para <- function(...) { private$.avisar(...); private$.ocultar(todos) }
        if (is.null(o$id) || is.null(o$anio) || is.null(o$situacion)) { private$.avisar(bienvenida = c('<b>Para empezar</b>, arrastre a «Persona u hogar» el identificador, a «Año» el año de la entrevista y a «Situación que se estudia» la variable que puede cambiar, por ejemplo la situación laboral.')); return() }
        x <- self$data[[o$situacion]]
        if (all(is.na(x))) return(para(paste0('La variable «', texto_html(o$situacion), '» no tiene ningún dato.')))
        if (!nzchar(trimws(o$cuenta))) return(para('Escriba en «Categorías que cuentan» la situación que quiere seguir. Si son varias, sepárelas con punto y coma.', paste0('En ', texto_html(o$situacion), ' hay: ', texto_html(ver_categorias(x)), '.')))
        av <- '<b>Datos sin ponderar.</b> El módulo da el mismo peso a cada fila. Los resultados describen a quienes han respondido y no son una estimación para toda la población.'
        a <- leer_anio(self$data[[o$anio]])
        # paneles con oleadas (1, 2, 3 o Wave 1) en lugar de anios
        if (all(is.na(a))) { a <- suppressWarnings(as.integer(sub('^[^0-9]*([0-9]{1,2})[^0-9]*$', '\\1', as.character(self$data[[o$anio]])))); if (any(!is.na(a))) av <- c(av, 'La variable «Año» no contiene años de cuatro cifras. Sus números se tratan como <b>oleadas</b> de la encuesta.') }
        d <- data.frame(id = as.character(self$data[[o$id]]), a = a, y = en_categorias(x, o$cuenta, o$situacion))
        todo <- d; d <- d[!is.na(d$y) & !is.na(d$a) & !is.na(d$id), ]
        if (anyDuplicated(d[c('id', 'a')])) return(para('Hay <b>varias filas para la misma persona u hogar y el mismo año</b>. Si estudia hogares, filtre antes los datos para dejar una fila por hogar, por ejemplo con <i>cuenta_hogar == 1</i>.'))
        A <- sort(unique(d$a)); k <- length(A)
        if (k < 2) return(para('Hace falta más de <b>un año</b> para seguir a alguien.'))
        ids <- unique(d$id); W <- matrix(NA, length(ids), k); W[cbind(match(d$id, ids), match(d$a, A))] <- d$y
        if (max(rowSums(!is.na(W))) < 2) return(para('Ninguna persona u hogar aparece <b>más de una vez</b>. Estos datos son de encuestas repetidas y no permiten seguir trayectorias.'))
        lleno <- rowSums(is.na(W)) == 0; C <- W[lleno, , drop = FALSE]
        if (o$completas && nrow(C) == 0) { av <- c(av, 'Nadie tiene respuesta en <b>todos los años</b>. Se usan todos los casos y no se resumen las trayectorias completas.') }
        U <- if (o$completas && nrow(C) > 0) C else W
        for (j in seq_len(k)) { v <- U[!is.na(U[, j]), j]; R$agregado$addRow(rowKey = j, values = list(anio = as.character(A[j]), n = ent_es(length(v)), si = ent_es(sum(v)), pct = pct_es(mean(v)))) }
        if (nrow(C) > 0) {
            s <- rowSums(C); R$personal$setRow(rowNo = 1, values = list(n = ent_es(nrow(C)), alguna = pct_es(mean(s > 0)), siempre = pct_es(mean(s == k)), nunca = pct_es(mean(s == 0)), mueve = pct_es(mean(s > 0 & s < k))))
            R$personalAyuda$setContent(caja_ayuda('La primera tabla es lo que mostraría una serie: cuántos hay cada año. La segunda sigue a los mismos casos. «Alguna vez» cuenta a quienes pasaron por la situación al menos un año y «Siempre», a quienes estuvieron en ella todos los años.',
                'Si «Alguna vez» es mucho mayor que el porcentaje de cada año, no son siempre los mismos. Si «Siempre» se acerca a él, sí lo son.'))
        } else private$.ocultar('personal', 'personalAyuda')
        for (j in seq_len(k - 1)) { b <- U[!is.na(U[, j]) & !is.na(U[, j + 1]), , drop = FALSE]; p <- b[, j]; q <- b[, j + 1]; en <- sum(!p & q); sa <- sum(p & !q)
            R$entradas$addRow(rowKey = j, values = list(de = paste(A[j], 'a', A[j + 1]), entran = ent_es(en), salen = ent_es(sa), saldo = sub('^-', '\u2212', ent_es(en - sa)), sigue = pct_es(mean(q[p])), sale = pct_es(mean(!q[p])), entra = pct_es(mean(q[!p])))) }
        if (any(diff(A) != 1)) av <- c(av, 'Los años no son seguidos. Entre dos entrevistas pudo haber cambios que no se ven.')
        R$entradasAyuda$setContent(caja_ayuda('El saldo es el cambio neto, lo único que se aprecia en una serie. Las entradas y las salidas muestran cuánta gente se ha movido. Un saldo cercano a cero puede esconder muchos cambios.', 'Las tres últimas columnas miden el riesgo. Compare el porcentaje de quienes siguen en la situación con el de quienes entran: cuanto mayor es la distancia, más pesa haber estado ya en ella.'))
        if (o$dibujo) {
            m <- if (nrow(C) > 0) C[rowSums(C) > 0, , drop = FALSE] else C
            if (nrow(m) == 0) private$.ocultar('dibujo', 'dibujoAyuda') else {
                # eleccion fija y repartida, sin depender del azar ni cambiar el de la sesion
                if (nrow(m) > 40) m <- m[round(seq(1, nrow(m), length.out = 40)), , drop = FALSE]
                m <- m[do.call(order, c(list(rowSums(m)), lapply(seq_len(k), function(j) m[, j]))), , drop = FALSE]
                R$dibujo$setTitle(paste(nrow(m), 'trayectorias')); R$dibujo$setState(list(m = m, A = A))
                R$dibujoAyuda$setContent(caja_ayuda('Cada columna es una persona u hogar y cada fila, un año. En naranja están los años en la situación. Solo se dibujan casos que pasaron por ella alguna vez, elegidos a intervalos regulares del archivo.', 'Fíjese en las formas: un solo año, varios seguidos, idas y vueltas o los años completos. La misma situación puede vivirse de maneras muy distintas.'))
            }
        }
        if (o$abandono) {
            pr <- unique(todo$id[todo$a %in% A[1]]); y1 <- todo$y[todo$a %in% A[1]][match(pr, todo$id[todo$a %in% A[1]])]
            for (j in seq_len(k)) { q <- pr %in% todo$id[todo$a %in% A[j]]; R$abandono$addRow(rowKey = j, values = list(anio = as.character(A[j]), n = ent_es(sum(q)), todos = pct_es(mean(q)), si = pct_es(mean(q[y1 %in% TRUE])), no = pct_es(mean(q[y1 %in% FALSE])))) }
            R$abandonoAyuda$setContent(caja_ayuda(paste0('Se sigue a quienes respondieron en ', A[1], '. Las dos últimas columnas los separan según su situación de ese año.'), 'Si un grupo abandona más que otro, quienes quedan no representan bien a quienes empezaron. Los resultados con trayectorias completas tienen ese límite y conviene decirlo.'))
        }
        if (o$fijos || o$aleatorios) {
            if (is.null(o$explica) || !nzchar(trimws(o$xsi))) { av <- c(av, 'Para comparar a cada persona consigo misma, añada una variable en «Qué puede influir» y escriba en «Categoría que influye» la que le interesa, por ejemplo «En paro».'); private$.ocultar('fijos', 'fijosAyuda', 'hausman', 'hausmanAyuda') }
            else {
                z <- self$data[[o$explica]]; e <- todo; e$x <- en_categorias(z, o$xsi, o$explica)
                if (nzchar(trimws(o$xno))) { w <- en_categorias(z, o$xno, o$explica); e$x[!(e$x %in% TRUE) & !(w %in% TRUE)] <- NA }
                e <- e[stats::complete.cases(e), ]; g <- match(e$id, unique(e$id)); n <- max(g); sx <- tapply(e$x, g, mean); mu <- which(sx > 0 & sx < 1)
                P <- if (length(mu) < 10) NULL else panel_xy(e$id, e$a, e$y * 1, e$x * 1)
                if (is.null(P)) { av <- c(av, 'Muy pocas personas cambian de una categoría a otra en «Qué puede influir». No se puede comparar a cada una consigo misma.'); private$.ocultar('fijos', 'fijosAyuda', 'hausman', 'hausmanAyuda') }
                else {
                    nx <- trimws(o$xsi); nn <- if (nzchar(trimws(o$xno))) trimws(o$xno) else 'El resto'
                    R$fijos$getColumn('no')$setTitle(nn); R$fijos$getColumn('si')$setTitle(nx)
                    m0 <- mean(e$y[!e$x]); m1 <- mean(e$y[e$x]); q <- e[g %in% mu, ]; gq <- as.character(q$id)
                    c0 <- mean(tapply(q$y[!q$x], gq[!q$x], mean)); c1 <- mean(tapply(q$y[q$x], gq[q$x], mean)); pu <- function(v) num_es(100 * v, 1)
                    R$fijos$addRow(rowKey = 1, values = list(que = 'Personas distintas', no = pct_es(m0), si = pct_es(m1), dif = pu(m1 - m0), ic = '', n = ent_es(n)))
                    R$fijos$addRow(rowKey = 2, values = list(que = 'La misma persona', no = pct_es(c0), si = pct_es(c1), dif = pu(c1 - c0), ic = '', n = ent_es(length(mu))))
                    R$fijos$addRow(rowKey = 3, values = list(que = 'Efectos fijos', no = '', si = '', dif = pu(P$fe), ic = paste(pu(P$fe - 1.96 * P$se), 'a', pu(P$fe + 1.96 * P$se)), n = ent_es(length(mu))))
                    R$fijosAyuda$setContent(caja_ayuda('La primera fila compara a personas distintas. La segunda, a cada persona consigo misma: su situación cuando estaba en una categoría y cuando estaba en la otra. Así se descuenta todo lo que en ella no cambia, como su origen o su infancia, aunque no se haya medido.',
                        'La tercera hace la misma comparación y descuenta además lo que cambió para todo el mundo cada año. Si la diferencia se reduce mucho respecto a la primera fila, buena parte de ella ya existía antes.', 'Solo informa sobre quienes cambian. Tampoco descuenta lo que cambió a la vez en la vida de cada persona, así que no demuestra una causa.'))
                    if (o$aleatorios) {
                        dv <- P$v - P$vr
                        if (dv <= 0) { av <- c(av, 'La prueba de Hausman no se puede calcular con estos datos.'); private$.ocultar('hausman', 'hausmanAyuda') }
                        else { H <- (P$fe - P$re)^2 / dv; p <- stats::pchisq(H, 1, lower.tail = FALSE)
                            R$hausman$setRow(rowNo = 1, values = list(fe = pu(P$fe), re = pu(P$re), h = num_es(H, 2), gl = 1L, p = p, d = if (p < .05) 'Mejor efectos fijos' else 'Puede usarse cualquiera'))
                            R$hausmanAyuda$setContent(caja_ayuda('Los efectos aleatorios combinan la comparación entre personas y dentro de cada una. Son más precisos, pero suponen que lo que no se ha medido no tiene relación con lo que influye. La prueba compara los dos resultados. Si son muy distintos y p es menor que 0,05, esa suposición no se sostiene y conviene usar los efectos fijos.')) }
                    }
                }
            }
        }
        private$.avisar(av)
    },
    .dibujo = function(image, ggtheme, theme, ...) {
        if (is.null(st <- image$state)) return(FALSE); m <- st$m
        d <- data.frame(x = rep(seq_len(nrow(m)), ncol(m)), a = factor(rep(st$A, each = nrow(m)), rev(st$A)), y = factor(ifelse(as.vector(m), 'En la situación', 'Fuera de ella'), c('En la situación', 'Fuera de ella')))
        g <- ggplot2::ggplot(d, ggplot2::aes(x, a, fill = y)) + ggplot2::geom_tile(colour = 'white', linewidth = .9) + ggplot2::scale_fill_manual(values = c(NARANJA, '#E3E8E6'), drop = FALSE) + ggplot2::scale_x_continuous(breaks = NULL) +
            ggplot2::labs(x = 'Cada columna es un caso', y = NULL, fill = NULL) + tema() + ggplot2::theme(legend.position = 'top', panel.grid.major.y = ggplot2::element_blank())
        print(g); TRUE
    })
)
