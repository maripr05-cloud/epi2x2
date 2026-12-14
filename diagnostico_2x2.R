#' Indicadores diagnosticos a partir de una tabla 2x2
#'
#' Calcula los indicadores de rendimiento diagnostico a partir de los cuatro
#' recuentos de una tabla 2x2. Las proporciones (Se, Sp, VPP, VPN) llevan
#' IC de Wilson y el odds ratio diagnostico, IC logaritmico de Woolf.
#' Los calculos no se redondean; el redondeo a 4 decimales solo se aplica
#' al imprimir.
#'
#' Tabla de entrada:
#' \tabular{lll}{
#'             \tab Enfermo (D+) \tab Sano (D-) \cr
#'   Prueba +  \tab VP           \tab FP        \cr
#'   Prueba -  \tab FN           \tab VN
#' }
#'
#' @param VP Verdaderos positivos (enfermos con prueba positiva).
#' @param FP Falsos positivos (sanos con prueba positiva).
#' @param FN Falsos negativos (enfermos con prueba negativa).
#' @param VN Verdaderos negativos (sanos con prueba negativa).
#' @param nivel Nivel de confianza de los intervalos (por defecto 0.95).
#'
#' @details
#' Errores (la funcion se detiene): argumentos no numericos, NA, NaN o Inf;
#' recuentos negativos; recuentos decimales; tabla vacia (suma 0); `nivel`
#' fuera de (0, 1).
#'
#' Avisos (la funcion sigue y devuelve `NA` en lo que no se puede calcular):
#' denominadores 0 (sin enfermos, sin sanos, sin positivos o sin negativos);
#' especificidad 0 o 1 (LR no definida); FP = 0 o FN = 0 (DOR no definido);
#' VP = 0 o VN = 0 (DOR = 0 sin IC).
#'
#' @return De forma invisible, una matriz con las columnas `Estimador`,
#'   `IC inf` e `IC sup` y una fila por indicador, sin redondear.
#'
#' @export
#'
#' @examples
#' # Caso clinico comun
#' diagnostico_2x2(VP = 11, FP = 34, FN = 2, VN = 294)
#'
#' # Guardar el resultado para usarlo despues
#' res <- diagnostico_2x2(80, 20, 10, 90)
#' res["Sensibilidad", "Estimador"]
diagnostico_2x2 <- function(VP, FP, FN, VN, nivel = 0.95) {
  # --- Validacion ---
  a <- list(VP = VP, FP = FP, FN = FN, VN = VN)
  for (n in names(a)) {
    v <- a[[n]]
    if (!is.numeric(v) || length(v) != 1 || !is.finite(v))
      stop(n, " debe ser un unico numero finito (no texto, NA ni Inf).",
           call. = FALSE)
    if (v < 0)
      stop("No se admiten recuentos negativos: ", n, " = ", v, call. = FALSE)
    if (v != round(v))
      stop(n, " debe ser un recuento entero: ", v, call. = FALSE)
  }
  if (VP + FP + FN + VN == 0)
    stop("La tabla esta vacia (suma = 0).", call. = FALSE)
  if (!is.numeric(nivel) || length(nivel) != 1 || !is.finite(nivel) ||
      nivel <= 0 || nivel >= 1)
    stop("'nivel' debe estar entre 0 y 1.", call. = FALSE)

  # --- Proporcion con IC de Wilson (sin redondear) ---
  z <- stats::qnorm(1 - (1 - nivel) / 2)
  wilson <- function(x, n, nombre) {
    if (n == 0) {
      warning(nombre, " no definido: denominador 0.", call. = FALSE)
      return(c(NA_real_, NA_real_, NA_real_))
    }
    p <- x / n; d <- 1 + z^2 / n
    centro <- (p + z^2 / (2 * n)) / d
    semi <- z * sqrt(p * (1 - p) / n + z^2 / (4 * n^2)) / d
    c(p, max(0, centro - semi), min(1, centro + semi))
  }
  se  <- wilson(VP, VP + FN, "Sensibilidad")
  sp  <- wilson(VN, FP + VN, "Especificidad")
  vpp <- wilson(VP, VP + FP, "VPP")
  vpn <- wilson(VN, FN + VN, "VPN")
  ok  <- !is.na(se[1]) && !is.na(sp[1])   # hay enfermos y sanos

  # --- LR, DOR (Woolf) y Youden ---
  lrp <- if (ok && sp[1] < 1) se[1] / (1 - sp[1]) else NA_real_
  lrn <- if (ok && sp[1] > 0) (1 - se[1]) / sp[1] else NA_real_
  if (ok && sp[1] %in% c(0, 1))
    warning("LR+ o LR- no definido (especificidad 0 o 1): ",
            "division por cero.", call. = FALSE)

  dor <- c(NA_real_, NA_real_, NA_real_)
  if (ok && FP * FN == 0) {
    warning("DOR no definido: FP = 0 o FN = 0.", call. = FALSE)
  } else if (ok && VP * VN == 0) {
    dor[1] <- 0
    warning("DOR = 0; su IC de Woolf no esta definido ",
            "(VP = 0 o VN = 0).", call. = FALSE)
  } else if (ok) {
    l <- log(VP * VN / (FP * FN))
    s <- sqrt(1 / VP + 1 / FP + 1 / FN + 1 / VN)
    dor <- c(exp(l), exp(l - z * s), exp(l + z * s))
  }
  j <- if (ok) se[1] + sp[1] - 1 else NA_real_

  # --- Resultado y salida ---
  res <- rbind("Sensibilidad" = se, "Especificidad" = sp,
               "VPP" = vpp, "VPN" = vpn,
               "LR+" = c(lrp, NA, NA), "LR-" = c(lrn, NA, NA),
               "OR diagnostico" = dor, "Youden (J)" = c(j, NA, NA))
  dimnames(res)[[2]] <- c("Estimador", "IC inf", "IC sup")

  tabla <- matrix(c(VP, FN, FP, VN), 2,
                  dimnames = list(c("Prueba +", "Prueba -"),
                                  c("Enfermo", "Sano")))
  cat("\nTabla 2x2:\n"); print(tabla)
  cat(sprintf("\nIC %g%% | proporciones: Wilson | OR: Woolf\n\n",
              100 * nivel))
  print(round(res, 4))
  invisible(res)
}
