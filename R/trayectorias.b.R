trayectoriasClass <- if (requireNamespace('jmvcore', quietly = TRUE)) R6::R6Class(
    'trayectoriasClass', inherit = trayectoriasBase, private = list(
    .avisar = function(..., bienvenida = NULL) { r <- self$results$aviso; r$setContent(if (is.null(bienvenida)) caja_aviso(...) else caja_bienvenida(bienvenida)); r$setVisible(TRUE) },
    .ocultar = function(...) for (k in c(...)) self$results[[k]]$setVisible(FALSE),
    .run = function() {
        o <- self$options; R <- self$results
        todos <- c('agregado', 'personal', 'personalAyuda', 'entradas', 'entradasAyuda', 'dibujo', 'dibujoAyuda', 'abandono', 'abandonoAyuda', 'fijos', 'fijosAyuda', 'hausman', 'hausmanAyuda')
        para <- function(...) { private$.avisar(...); private$.ocultar(todos) }
        if (is.null(o$id) || is.null(o$anio) || is.null(o$situacion)) { private$.avisar(bienvenida = c(.('<b>To begin</b>, drag the identifier to “Person or household”, the year of the interview to “Year” and the variable that may change, for example employment status, to “Situation studied”.'))); return() }
        x <- self$data[[o$situacion]]
        if (all(is.na(x))) return(para(pon(.('The variable “{variable}” has no data.'), variable = texto_html(o$situacion))))
        if (!nzchar(trimws(o$cuenta))) return(para(.('In “Categories that count”, enter the situation you want to follow. If there are several, separate them with semicolons.'), pon(.('{variable} contains: {list}.'), variable = texto_html(o$situacion), list = texto_html(ver_categorias(x)))))
        av <- .('<b>Unweighted data.</b> The module gives every row the same weight. The results describe those who responded and are not an estimate for the whole population.')
        a <- leer_anio(self$data[[o$anio]])
        # paneles con oleadas (1, 2, 3 o Wave 1) en lugar de anios
        if (all(is.na(a))) { a <- suppressWarnings(as.integer(sub('^[^0-9]*([0-9]{1,2})[^0-9]*$', '\\1', as.character(self$data[[o$anio]])))); if (any(!is.na(a))) av <- c(av, .('The variable in “Year” does not contain four-digit years. Its numbers are treated as <b>waves</b> of the survey.')) }
        d <- data.frame(id = as.character(self$data[[o$id]]), a = a, y = en_categorias(self, x, o$cuenta, o$situacion))
        todo <- d; d <- d[!is.na(d$y) & !is.na(d$a) & !is.na(d$id), ]
        if (anyDuplicated(d[c('id', 'a')])) return(para(.('There are <b>several rows for the same person or household and the same year</b>. If you are studying households, filter the data first to leave one row per household, for example with <i>one_per_household == 1</i>.')))
        A <- sort(unique(d$a)); k <- length(A)
        if (k < 2) return(para(.('More than <b>one year</b> is needed to follow anyone.')))
        ids <- unique(d$id); W <- matrix(NA, length(ids), k); W[cbind(match(d$id, ids), match(d$a, A))] <- d$y
        if (max(rowSums(!is.na(W))) < 2) return(para(.('No person or household appears <b>more than once</b>. These data come from repeated surveys and do not allow trajectories to be followed.')))
        lleno <- rowSums(is.na(W)) == 0; C <- W[lleno, , drop = FALSE]
        if (o$completas && nrow(C) == 0) { av <- c(av, .('Nobody has an answer in <b>every year</b>. All cases are used and complete trajectories are not summarized.')) }
        U <- if (o$completas && nrow(C) > 0) C else W
        for (j in seq_len(k)) { v <- U[!is.na(U[, j]), j]; R$agregado$addRow(rowKey = j, values = list(anio = as.character(A[j]), n = ent_es(self, length(v)), si = ent_es(self, sum(v)), pct = pct_es(self, mean(v)))) }
        if (nrow(C) > 0) {
            s <- rowSums(C); R$personal$setRow(rowNo = 1, values = list(n = ent_es(self, nrow(C)), alguna = pct_es(self, mean(s > 0)), siempre = pct_es(self, mean(s == k)), nunca = pct_es(self, mean(s == 0)), mueve = pct_es(self, mean(s > 0 & s < k))))
            R$personalAyuda$setContent(caja_ayuda(self, .('The first table is what a series would show: how many there are each year. The second follows the same cases. “At least once” counts those who were in the situation for at least one year and “Always” those who were in it every year.'),
                .('If “At least once” is much larger than the percentage for each year, they are not always the same cases. If “Always” is close to it, they are.')))
        } else private$.ocultar('personal', 'personalAyuda')
        for (j in seq_len(k - 1)) { b <- U[!is.na(U[, j]) & !is.na(U[, j + 1]), , drop = FALSE]; p <- b[, j]; q <- b[, j + 1]; en <- sum(!p & q); sa <- sum(p & !q)
            R$entradas$addRow(rowKey = j, values = list(de = pon(.('{from} to {to}'), from = A[j], to = A[j + 1]), entran = ent_es(self, en), salen = ent_es(self, sa), saldo = sub('^-', '\u2212', ent_es(self, en - sa)), sigue = pct_es(self, mean(q[p])), sale = pct_es(self, mean(!q[p])), entra = pct_es(self, mean(q[!p])))) }
        if (any(diff(A) != 1)) av <- c(av, .('The years are not consecutive. There may have been changes between two interviews that cannot be seen.'))
        R$entradasAyuda$setContent(caja_ayuda(self, .('The balance is the net change, the only thing a series shows. Entries and exits show how many people have moved. A balance close to zero may hide many changes.'), .('The last three columns measure risk. Compare the percentage of those who stay in the situation with that of those who enter it: the larger the gap, the more it matters to have been in it already.')))
        if (o$dibujo) {
            m <- if (nrow(C) > 0) C[rowSums(C) > 0, , drop = FALSE] else C
            if (nrow(m) == 0) private$.ocultar('dibujo', 'dibujoAyuda') else {
                # eleccion fija y repartida, sin depender del azar ni cambiar el de la sesion
                if (nrow(m) > 40) m <- m[round(seq(1, nrow(m), length.out = 40)), , drop = FALSE]
                m <- m[do.call(order, c(list(rowSums(m)), lapply(seq_len(k), function(j) m[, j]))), , drop = FALSE]
                R$dibujo$setTitle(pon(.('{n} trajectories'), n = nrow(m))); R$dibujo$setState(list(m = m, A = A))
                R$dibujoAyuda$setContent(caja_ayuda(self, .('Each column is a person or household and each row a year. Years in the situation are shown in orange. Only cases that were in it at some point are drawn, chosen at regular intervals from the file.'), .('Look at the shapes: a single year, several in a row, back and forth or every year. The same situation can be experienced in very different ways.')))
            }
        }
        if (o$abandono) {
            pr <- unique(todo$id[todo$a %in% A[1]]); y1 <- todo$y[todo$a %in% A[1]][match(pr, todo$id[todo$a %in% A[1]])]
            for (j in seq_len(k)) { q <- pr %in% todo$id[todo$a %in% A[j]]; R$abandono$addRow(rowKey = j, values = list(anio = as.character(A[j]), n = ent_es(self, sum(q)), todos = pct_es(self, mean(q)), si = pct_es(self, mean(q[y1 %in% TRUE])), no = pct_es(self, mean(q[y1 %in% FALSE])))) }
            R$abandonoAyuda$setContent(caja_ayuda(self, pon(.('Those who responded in {year} are followed. The last two columns separate them by their situation in that year.'), year = A[1]), .('If one group drops out more than another, those who remain do not represent those who started well. Results based on complete trajectories have this limitation, and it should be stated.')))
        }
        if (o$fijos || o$aleatorios) {
            if (is.null(o$explica) || !nzchar(trimws(o$xsi))) { av <- c(av, .('To compare each person with themselves, add a variable to “Possible influence” and enter the category of interest, for example “Unemployed”, in “Influencing category”.')); private$.ocultar('fijos', 'fijosAyuda', 'hausman', 'hausmanAyuda') }
            else {
                z <- self$data[[o$explica]]; e <- todo; e$x <- en_categorias(self, z, o$xsi, o$explica)
                if (nzchar(trimws(o$xno))) { w <- en_categorias(self, z, o$xno, o$explica); e$x[!(e$x %in% TRUE) & !(w %in% TRUE)] <- NA }
                e <- e[stats::complete.cases(e), ]; g <- match(e$id, unique(e$id)); n <- max(g); sx <- tapply(e$x, g, mean); mu <- which(sx > 0 & sx < 1)
                P <- if (length(mu) < 10) NULL else panel_xy(e$id, e$a, e$y * 1, e$x * 1)
                if (is.null(P)) { av <- c(av, .('Very few people move from one category to another in “Possible influence”. They cannot be compared with themselves.')); private$.ocultar('fijos', 'fijosAyuda', 'hausman', 'hausmanAyuda') }
                else {
                    nx <- trimws(o$xsi); nn <- if (nzchar(trimws(o$xno))) trimws(o$xno) else .('All others')
                    R$fijos$getColumn('no')$setTitle(nn); R$fijos$getColumn('si')$setTitle(nx)
                    m0 <- mean(e$y[!e$x]); m1 <- mean(e$y[e$x]); q <- e[g %in% mu, ]; gq <- as.character(q$id)
                    c0 <- mean(tapply(q$y[!q$x], gq[!q$x], mean)); c1 <- mean(tapply(q$y[q$x], gq[q$x], mean)); pu <- function(v) num_es(self, 100 * v, 1)
                    R$fijos$addRow(rowKey = 1, values = list(que = .('Different people'), no = pct_es(self, m0), si = pct_es(self, m1), dif = pu(m1 - m0), ic = '', n = ent_es(self, n)))
                    R$fijos$addRow(rowKey = 2, values = list(que = .('The same person'), no = pct_es(self, c0), si = pct_es(self, c1), dif = pu(c1 - c0), ic = '', n = ent_es(self, length(mu))))
                    R$fijos$addRow(rowKey = 3, values = list(que = .('Fixed effects'), no = '', si = '', dif = pu(P$fe), ic = pon(.('{from} to {to}'), from = pu(P$fe - 1.96 * P$se), to = pu(P$fe + 1.96 * P$se)), n = ent_es(self, length(mu))))
                    R$fijosAyuda$setContent(caja_ayuda(self, .('The first row compares different people. The second compares each person with themselves: their situation when they were in one category and when they were in the other. This removes everything about them that does not change, such as their origin or childhood, even if it was not measured.'),
                        .('The third makes the same comparison and also removes what changed for everyone each year. If the difference is much smaller than in the first row, a good part of it already existed.'), .('It is informative only about those who change. Nor does it remove what changed at the same time in the life of each person, so it does not prove a cause.')))
                    if (o$aleatorios) {
                        dv <- P$v - P$vr
                        if (dv <= 0) { av <- c(av, .('The Hausman test cannot be calculated with these data.')); private$.ocultar('hausman', 'hausmanAyuda') }
                        else { H <- (P$fe - P$re)^2 / dv; p <- stats::pchisq(H, 1, lower.tail = FALSE)
                            R$hausman$setRow(rowNo = 1, values = list(fe = pu(P$fe), re = pu(P$re), h = num_es(self, H, 2), gl = 1L, p = p, d = if (p < .05) .('Fixed effects preferred') else .('Either can be used')))
                            R$hausmanAyuda$setContent(caja_ayuda(self, .('Random effects combine the comparison between people and within each person. They are more precise, but they assume that what has not been measured is unrelated to the influence studied. The test compares the two results. If they are very different and p is below 0.05, that assumption does not hold and fixed effects should be used.'))) }
                    }
                }
            }
        }
        private$.avisar(av)
    },
    .dibujo = function(image, ggtheme, theme, ...) {
        if (is.null(st <- image$state)) return(FALSE); m <- st$m
        d <- data.frame(x = rep(seq_len(nrow(m)), ncol(m)), a = factor(rep(st$A, each = nrow(m)), rev(st$A)), y = factor(ifelse(as.vector(m), .('In the situation'), .('Not in it')), c(.('In the situation'), .('Not in it'))))
        g <- ggplot2::ggplot(d, ggplot2::aes(x, a, fill = y)) + ggplot2::geom_tile(colour = 'white', linewidth = .9) + ggplot2::scale_fill_manual(values = c(NARANJA, '#E3E8E6'), drop = FALSE) + ggplot2::scale_x_continuous(breaks = NULL) +
            ggplot2::labs(x = .('Each column is a case'), y = NULL, fill = NULL) + tema() + ggplot2::theme(legend.position = 'top', panel.grid.major.y = ggplot2::element_blank())
        print(g); TRUE
    })
)
