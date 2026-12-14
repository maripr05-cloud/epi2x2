#' Indicadores epidemiologicos y de rendimiento diagnostico (tabla 2x2)
#'
#' Calcula los indicadores de rendimiento diagnostico y asociacion a partir
#' de los cuatro recuentos de una tabla de contingencia 2x2: sensibilidad,
#' especificidad, VPP y VPN con intervalos de confianza de Wilson; razones de
#' verosimilitud positiva (LR+) y negativa (LR-) con intervalos de confianza
#' de Katz; odds ratio diagnostico (OR) con intervalo de confianza de Woolf;
#' e indice de Youden (J). Los calculos internos se realizan sin redondeo
#' intermedio; el redondeo a 4 decimales solo se aplica al imprimir.
#'
#' Tabla de entrada:
#' \tabular{lll}{
#'             \tab Enfermo (D+) \tab Sano (D-) \cr
#'   Prueba +  \tab VP           \tab FP        \cr
#'   Prueba -  \tab FN           \tab VN
#' }
#'
#' @param VP Verdaderos positivos (enfermos con prueba positiva). Entero >= 0.
#' @param FP Falsos positivos (sanos con prueba positiva). Entero >= 0.
#' @param FN Falsos negativos (enfermos con prueba negativa). Entero >= 0.
#' @param VN Verdaderos negativos (sanos con prueba negativa). Entero >= 0.
#' @param nivel Nivel de confianza en proporcion, dentro de `[0.10, 0.9999]`
#'   (por defecto `0.95`, equivalente al 95 por ciento).
#' @param haldane Logico. Si es `TRUE` y existe al menos un cero en la tabla,
#'   aplica la correccion de Haldane-Anscombe (+0.5 a las cuatro celdas)
#'   exclusivamente para el calculo de LR+, LR- y OR diagnostico. Las
#'   proporciones (Se, Sp, VPP, VPN) y el indice de Youden se calculan siempre
#'   con los recuentos originales. Por defecto `FALSE`.
#'
#' @details
#' **Errores controlados** (la funcion se detiene con `stop()`): falta algun
#' argumento; argumentos no numericos, vectores de longitud distinta de 1,
#' `NA`, `NaN` o `Inf`; recuentos negativos o no enteros; tabla vacia
#' (`VP + FP + FN + VN == 0`); `nivel` fuera de `[0.10, 0.9999]`; o `haldane`
#' no logico.
#'
#' **Casos limite** (la funcion emite un `warning()` y devuelve `NA` en el
#' indicador o intervalo no definido): denominadores nulos en proporciones;
#' ceros en denominadores de LR+, LR- u OR; o VP = 0, FN = 0 o VN = 0 en los
#' intervalos logaritmicos de Katz o Woolf cuando `haldane = FALSE`.
#'
#' @return De forma invisible, una matriz numerica de 8 filas por 3 columnas
#'   (`Estimador`, `IC inf`, `IC sup`) con los valores sin redondear y
#'   atributos `counts`, `nivel`, `haldane` y `haldane_applied`.
#'
#' @export
#'
#' @examples
#' # Caso clinico comun (VP = 11, FP = 34, FN = 2, VN = 294)
#' epi2x2(VP = 11, FP = 34, FN = 2, VN = 294)
#'
#' # Nivel de confianza del 99 por ciento
#' epi2x2(11, 34, 2, 294, nivel = 0.99)
#'
#' # Caso limite con ceros aplicando correccion de Haldane-Anscombe (+0.5)
#' epi2x2(50, 0, 0, 50, haldane = TRUE)
#'
#' # Recuperar resultados sin redondear
#' res <- epi2x2(11, 34, 2, 294)
#' res["Sensibilidad", ]
epi2x2 <- function(VP, FP, FN, VN, nivel = 0.95, haldane = FALSE) {
  # --- 1. Validacion de argumentos obligatorios ---
  if (missing(VP) || missing(FP) || missing(FN) || missing(VN)) {
    stop("Error: se requieren exactamente 4 argumentos (VP, FP, FN, VN).",
         call. = FALSE)
  }

  # --- 2. Validacion de nivel de confianza y opcion haldane ---
  if (!is.numeric(nivel) || length(nivel) != 1L || !is.finite(nivel) ||
      nivel < 0.10 || nivel > 0.9999) {
    stop("Error: 'nivel' debe ser un numero en [0.10, 0.9999] (proporcion, p. ej. 0.95).",
         call. = FALSE)
  }
  if (!is.logical(haldane) || length(haldane) != 1L || is.na(haldane)) {
    stop("Error: 'haldane' debe ser TRUE o FALSE.", call. = FALSE)
  }

  # --- 3. Validacion de recuentos ---
  args <- list(VP = VP, FP = FP, FN = FN, VN = VN)
  for (nom in names(args)) {
    v <- args[[nom]]
    if (!is.numeric(v) || length(v) != 1L || !is.finite(v)) {
      stop("Error: ", nom, " debe ser un unico numero finito (no texto, NA, NaN ni Inf).",
           call. = FALSE)
    }
    if (v < 0) {
      stop("Error: ", nom, " no puede ser negativo (recibido: ", v, ").",
           call. = FALSE)
    }
    if (floor(v) != v) {
      stop("Error: ", nom, " debe ser un numero entero (recibido: ", v, ").",
           call. = FALSE)
    }
  }

  n_tot <- VP + FP + FN + VN
  if (n_tot == 0) {
    stop("Error: la tabla esta vacia (los cuatro recuentos suman 0).",
         call. = FALSE)
  }

  # --- 4. Cuantil normal y proporciones con IC de Wilson ---
  z <- stats::qnorm(1 - (1 - nivel) / 2)

  wilson <- function(x, n, nombre) {
    if (n == 0) {
      warning(nombre, " no definido (denominador = 0).", call. = FALSE)
      return(c(NA_real_, NA_real_, NA_real_))
    }
    p <- x / n
    d <- 1 + (z^2) / n
    centro <- (p + (z^2) / (2 * n)) / d
    semi <- z * sqrt(p * (1 - p) / n + (z^2) / (4 * n^2)) / d
    c(p, max(0, centro - semi), min(1, centro + semi))
  }

  se  <- wilson(VP, VP + FN, "Sensibilidad")
  sp  <- wilson(VN, FP + VN, "Especificidad")
  ppv <- wilson(VP, VP + FP, "VPP")
  npv <- wilson(VN, FN + VN, "VPN")

  # --- 5. Indice de Youden (siempre con recuentos originales) ---
  if (!is.na(se[1]) && !is.na(sp[1])) {
    youden <- se[1] + sp[1] - 1
  } else {
    youden <- NA_real_
    warning("Indice de Youden (J) no definido (faltan enfermos o sanos).",
            call. = FALSE)
  }

  # --- 6. Correccion opcional de Haldane-Anscombe (+0.5) ---
  has_zero <- (VP == 0 || FP == 0 || FN == 0 || VN == 0)
  hal_applied <- isTRUE(haldane) && has_zero

  if (hal_applied) {
    a <- VP + 0.5
    b <- FP + 0.5
    c_val <- FN + 0.5
    d <- VN + 0.5
  } else {
    a <- as.numeric(VP)
    b <- as.numeric(FP)
    c_val <- as.numeric(FN)
    d <- as.numeric(VN)
  }
  m1 <- a + c_val
  m0 <- b + d

  # --- 7. LR+ e IC de Katz ---
  if (m1 > 0 && m0 > 0 && b > 0) {
    lrp_est <- (a / m1) / (b / m0)
    if (a > 0) {
      var_lrp <- max(0, 1 / a - 1 / m1 + 1 / b - 1 / m0)
      se_lrp <- sqrt(var_lrp)
      lrp <- c(lrp_est,
               exp(log(lrp_est) - z * se_lrp),
               exp(log(lrp_est) + z * se_lrp))
    } else {
      warning("IC de LR+ no calculable (VP = 0).", call. = FALSE)
      lrp <- c(lrp_est, NA_real_, NA_real_)
    }
  } else {
    warning("LR+ no definido (denominador igual a 0).", call. = FALSE)
    lrp <- c(NA_real_, NA_real_, NA_real_)
  }

  # --- 8. LR- e IC de Katz ---
  if (m1 > 0 && m0 > 0 && d > 0) {
    lrn_est <- (c_val / m1) / (d / m0)
    if (c_val > 0) {
      var_lrn <- max(0, 1 / c_val - 1 / m1 + 1 / d - 1 / m0)
      se_lrn <- sqrt(var_lrn)
      lrn <- c(lrn_est,
               exp(log(lrn_est) - z * se_lrn),
               exp(log(lrn_est) + z * se_lrn))
    } else {
      warning("IC de LR- no calculable (FN = 0).", call. = FALSE)
      lrn <- c(lrn_est, NA_real_, NA_real_)
    }
  } else {
    warning("LR- no definido (denominador igual a 0).", call. = FALSE)
    lrn <- c(NA_real_, NA_real_, NA_real_)
  }

  # --- 9. Odds Ratio diagnostico (DOR) e IC de Woolf ---
  if (b > 0 && c_val > 0) {
    dor_est <- (a * d) / (b * c_val)
    if (a > 0 && d > 0) {
      se_dor <- sqrt(1 / a + 1 / b + 1 / c_val + 1 / d)
      dor <- c(dor_est,
               exp(log(dor_est) - z * se_dor),
               exp(log(dor_est) + z * se_dor))
    } else {
      warning("IC de OR diagnostico no calculable (VP = 0 o VN = 0).",
              call. = FALSE)
      dor <- c(dor_est, NA_real_, NA_real_)
    }
  } else {
    warning("OR diagnostico no definido (FP = 0 o FN = 0).", call. = FALSE)
    dor <- c(NA_real_, NA_real_, NA_real_)
  }

  # --- 10. Matriz de resultados (sin redondeo intermedio) ---
  res <- rbind(
    "Sensibilidad"         = se,
    "Especificidad"        = sp,
    "VPP"                  = ppv,
    "VPN"                  = npv,
    "LR+"                  = lrp,
    "LR-"                  = lrn,
    "OR diagnostico"       = dor,
    "Indice de Youden (J)" = c(youden, NA_real_, NA_real_)
  )
  colnames(res) <- c("Estimador", "IC inf", "IC sup")
  attr(res, "counts") <- c(VP = VP, FP = FP, FN = FN, VN = VN)
  attr(res, "nivel") <- nivel
  attr(res, "haldane") <- isTRUE(haldane)
  attr(res, "haldane_applied") <- hal_applied

  # --- 11. Salida formateada por consola (4 decimales) ---
  tabla <- matrix(
    c(VP, FN, FP, VN),
    nrow = 2L,
    dimnames = list(c("Prueba +", "Prueba -"), c("Enfermo (D+)", "Sano (D-)"))
  )
  cat("\nTabla 2x2:\n")
  print(tabla)
  cat(sprintf(
    "\nIC %.2f%% | Proporciones: Wilson | LR+/LR-: Katz | OR: Woolf%s\n\n",
    100 * nivel,
    if (hal_applied) " | Haldane-Anscombe (+0.5)" else ""
  ))
  print(round(res, 4))

  invisible(res)
}
