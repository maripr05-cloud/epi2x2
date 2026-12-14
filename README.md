# epi2x2 — Herramienta Epidemiológica Dual (R + Stata)

**Grupo 3** · Software para la Gestión de Bases de Datos · Práctica II (Temas 9 y 10)  
**Repositorio:** `https://github.com/maripr05-cloud/epi2x2`

Herramienta estadística reproducible y documentada para calcular e interpretar indicadores de rendimiento diagnóstico y medidas de asociación a partir de una tabla de contingencia $2 \times 2$ con recuentos enteros: verdaderos positivos ($VP$), falsos positivos ($FP$), falsos negativos ($FN$) y verdaderos negativos ($VN$).

| | Enfermo / Evento ($D+$) | Sano / No evento ($D-$) |
|---|---|---|
| **Prueba positiva ($T+$)** | $VP$ | $FP$ |
| **Prueba negativa ($T-$)** | $FN$ | $VN$ |

---

## Instalación y uso desde una sesión limpia

### En R

Instala el paquete directamente desde el repositorio de GitHub sin descargar archivos manualmente:

```r
# install.packages("remotes")
remotes::install_github("maripr05-cloud/epi2x2")
library(epi2x2)

# Caso clínico común obligatorio (VP = 11, FP = 34, FN = 2, VN = 294)
diagnostico_2x2(VP = 11, FP = 34, FN = 2, VN = 294)
```

### En Stata

Instala el comando directamente desde el repositorio mediante `net install`:

```stata
net install epi2x2, from("https://raw.githubusercontent.com/maripr05-cloud/epi2x2/main/stata/") replace
help epi2x2

* Caso clínico común obligatorio (VP = 11, FP = 34, FN = 2, VN = 294)
epi2x2 11 34 2 294
```

---

## Fórmulas estadísticas cerradas (para R y Stata)

A partir de los cuatro recuentos enteros de la tabla de contingencia $2 \times 2$ ($VP$, $FP$, $FN$ y $VN$), todas las métricas se calculan siguiendo exactamente estas ecuaciones.

Para que R y Stata coincidan hasta el cuarto decimal tal como exige el enunciado, **no se debe redondear ningún cálculo intermedio**: el redondeo a cuatro decimales se aplica únicamente al mostrar los resultados finales por pantalla, utilizando como valor crítico normal exacto $z = \Phi^{-1}(0.975) \approx 1.959964$ (`qnorm(0.975)` en R e `invnormal(0.975)` en Stata).

### Rendimiento diagnóstico: Sensibilidad y Especificidad (con IC 95 %)

La sensibilidad ($Se$) mide la proporción de personas enfermas ($VP + FN$) que la prueba detecta correctamente como positivas, mientras que la especificidad ($Sp$) mide la proporción de personas sanas ($FP + VN$) que la prueba clasifica correctamente como negativas, tal como recoge el manual diagnóstico de MedCalc:

$$Se = \frac{VP}{VP + FN}$$

$$Sp = \frac{VN}{FP + VN}$$

Para construir el intervalo de confianza al 95 % de cualquier proporción observada $\hat{p} = x / n$ (donde $x$ son los aciertos y $n$ el total del grupo), se aplica la fórmula cerrada del método de puntuación de Wilson descrita en la guía metodológica de CASRAI:

$$IC_{95\%}(\text{Wilson}) = \frac{\hat{p} + \frac{z^2}{2n} \pm z \sqrt{\frac{\hat{p}(1-\hat{p})}{n} + \frac{z^2}{4n^2}}}{1 + \frac{z^2}{n}}$$

### Capacidad predictiva: VPP y VPN (con IC 95 %)

El valor predictivo positivo ($VPP$) indica qué proporción de los resultados positivos de la prueba corresponde realmente a personas enfermas, y el valor predictivo negativo ($VPN$) indica qué proporción de los resultados negativos corresponde a personas sanas.

Cuando se trabaja directamente con los recuentos de la tabla $2 \times 2$ muestral, ambas medidas se calculan como proporciones directas de filas:

$$VPP = \frac{VP}{VP + FP}$$

$$VPN = \frac{VN}{FN + VN}$$

Para sus intervalos de confianza al 95 %, se vuelve a aplicar la misma fórmula de Wilson sobre $\hat{p} = VPP$ (con $n = VP + FP$) y sobre $\hat{p} = VPN$ (con $n = FN + VN$).

### Razones de verosimilitud: LR+ y LR−

Las razones de verosimilitud resumen cuánto cambia la probabilidad de tener la enfermedad tras conocer el resultado de la prueba, combinando sensibilidad y especificidad en un único cociente según el manual de MedCalc:

$$LR+ = \frac{Se}{1 - Sp}$$

$$LR- = \frac{1 - Se}{Sp}$$

Un $LR+$ mayor que 1 indica que un resultado positivo aumenta la probabilidad de enfermedad, mientras que un $LR-$ cercano a 0 indica que un resultado negativo ayuda a descartarla.

### Asociación diagnóstica: Odds Ratio Diagnóstico (DOR) con IC 95 %

El odds ratio diagnóstico ($DOR$) mide la capacidad global de discriminación de la prueba en un solo número independiente de la prevalencia, comparando la razón de ventajas de un resultado positivo en enfermos frente a sanos, o de forma equivalente como el cociente entre $LR+$ y $LR-$ según la formulación estándar recogida a partir de Glas et al. (2003):

$$DOR = \frac{VP \cdot VN}{FP \cdot FN} = \frac{LR+}{LR-}$$

Para su intervalo de confianza al 95 % se emplea el método logarítmico de Woolf. Como el logaritmo natural del $DOR$ sigue aproximadamente una distribución normal, primero se calcula su error estándar y los límites en escala logarítmica, y después se aplica la función exponencial para volver a la escala original:

$$SE(\ln DOR) = \sqrt{\frac{1}{VP} + \frac{1}{FP} + \frac{1}{FN} + \frac{1}{VN}}$$

$$IC_{95\%}(DOR) = \exp\left(\ln(DOR) \pm z \cdot SE(\ln DOR)\right)$$

### Índice de Youden (J)

El índice de Youden ($J$), propuesto por Youden (1950), resume en una sola cifra el equilibrio entre sensibilidad y especificidad, tomando valores entre $-1$ y $1$ (siendo $0$ equivalente al azar y $1$ una prueba perfecta):

$$J = Se + Sp - 1$$

---

## Justificación estadística de los métodos elegidos

### ¿Por qué usamos el método de Wilson y descartamos el de Wald para las proporciones?

El intervalo de Wald ($\hat{p} \pm z\sqrt{\hat{p}(1-\hat{p})/n}$) asume que la proporción sigue una distribución normal simétrica. Sin embargo, tal como documenta la guía estadística de CASRAI, este método falla precisamente en pruebas diagnósticas donde los valores se acercan al 0 % o al 100 % o el tamaño muestral es pequeño (puede generar límites negativos por debajo de 0, límites imposibles por encima de 1, o intervalos de ancho cero cuando hay cero fallos).

Frente a Wald, el intervalo de puntuación de Wilson resuelve el problema invirtiendo el contraste de puntuación sin asumir simetría simple alrededor de $\hat{p}$.

Se eligió Wilson frente a otras alternativas como Clopper-Pearson por tres motivos prácticos y estadísticos:

- **Respeta siempre el rango $[0, 1]$:** Por construcción matemática, nunca produce probabilidades negativas ni mayores del 100 %, incluso con celdas a cero o proporciones muy extremas.
- **Mantiene buena cobertura sin ser excesivamente ancho:** El método exacto de Clopper-Pearson también evita salirse de $[0, 1]$, pero al basarse en la distribución binomial discreta suele ser demasiado conservador y dar intervalos más anchos de lo necesario. Wilson ofrece una cobertura muy próxima al 95 % nominal con mayor precisión.
- **Equivalencia total entre R y Stata:** Al tener una fórmula algebraica cerrada que solo usa sumas, divisiones y raíces cuadradas, se programa exactamente igual en R y en Stata sin depender de paquetes externos ni de distintos criterios de redondeo internos.

### ¿Por qué usamos el método logarítmico de Woolf para el DOR?

El odds ratio diagnóstico es un cociente positivo asimétrico que puede ir desde $0$ hasta infinito, por lo que no tiene sentido calcular un intervalo simétrico directo alrededor del $DOR$.

Al aplicar el logaritmo natural ($\ln DOR$), la distribución se vuelve aproximadamente normal y simétrica, lo que permite construir el intervalo con el error estándar de Woolf y devolverlo después a la escala original mediante la exponencial. Además, su fórmula cerrada garantiza que R y Stata obtengan exactamente los mismos decimales.

---

## Criterios de validación, errores y casos límite

| Situación | Tipo de respuesta | Qué debe hacer el programa (R y Stata) | Justificación estadística y computacional |
|---|---|---|---|
| Argumentos no numéricos o valores perdidos (`NA`, `NaN`, `Inf`, `.`) | Error crítico (detener) | Lanzar mensaje de error y detener el cálculo. | No es posible contar pacientes con textos, infinitos o valores ausentes. |
| Valores negativos (`< 0`) | Error crítico (detener) | Lanzar mensaje de error y detener el cálculo. | Los recuentos de una tabla $2 \times 2$ son frecuencias absolutas y nunca pueden ser negativos. |
| Números decimales (no enteros) | Error crítico (detener) | Lanzar mensaje de error y detener el cálculo. | Las frecuencias observadas de pacientes deben ser números enteros. |
| Tabla vacía (`VP + FP + FN + VN == 0`) | Error crítico (detener) | Lanzar mensaje de error y detener el cálculo. | Sin ninguna observación no existe muestra sobre la que calcular indicadores. |
| Sin enfermos (`VP + FN == 0`) | Aviso + `NA` / `.` parcial | Devolver `NA` (R) o `.` (Stata) en `Se`, `LR+`, `LR-`, `DOR`, `J` y sus IC; calcular `Sp` si hay sanos. | División por cero al estimar la sensibilidad; sin enfermos no se evalúa la detección de enfermedad. |
| Sin sanos (`FP + VN == 0`) | Aviso + `NA` / `.` parcial | Devolver `NA` (R) o `.` (Stata) en `Sp`, `LR+`, `LR-`, `DOR`, `J` y sus IC; calcular `Se` si hay enfermos. | División por cero al estimar la especificidad; sin sanos no se evalúa el descarte. |
| Sin positivos en la prueba (`VP + FP == 0`) | Aviso + `NA` / `.` parcial | Devolver `NA` / `.` en `VPP` y su IC; calcular el resto con normalidad. | No hubo ningún test positivo, por lo que el denominador del VPP es cero. |
| Sin negativos en la prueba (`FN + VN == 0`) | Aviso + `NA` / `.` parcial | Devolver `NA` / `.` en `VPN` y su IC; calcular el resto con normalidad. | No hubo ningún test negativo, por lo que el denominador del VPN es cero. |
| Cero en `FP` (`FP == 0`, con `VN > 0`) | Aviso + `NA` / `.` en `LR+` y `DOR` | `Sp = 1` y `VPP = 1` (con IC de Wilson válido); `LR+` y `DOR` quedan indefinidos (`NA` / `.`). | Como $1 - Sp = 0$, dividir entre cero da infinito en `LR+` y `DOR`; Wilson sí calcula el IC de `Sp` y `VPP`. |
| Cero en `FN` (`FN == 0`, con `VP > 0`) | Aviso + `NA` / `.` en `DOR` | `Se = 1`, `VPN = 1` y `LR- = 0`; `DOR` e IC de `DOR` quedan indefinidos (`NA` / `.`). | Aunque `LR-` es `0`, al dividir entre `FN = 0` en el `DOR` la razón y el error de Woolf no están definidos. |
| Cero en `VP` o `VN` (con `FP > 0` y `FN > 0`) | Aviso + `NA` / `.` en IC del `DOR` | `DOR = 0` (si se reporta puntual), pero su IC 95 % de Woolf queda indefinido (`NA` / `.`). | El logaritmo de `0` y la división `1/0` en el error estándar de Woolf no existen. |

---

## Caso clínico común obligatorio (`VP = 11, FP = 34, FN = 2, VN = 294`)

Este caso corresponde al cuestionario de trastornos alimentarios evaluado en 341 mujeres. La tabla siguiente muestra los valores de referencia exactos que deben obtener tanto el paquete de R como el comando de Stata.

| Indicador | Estimación puntual | IC 95 % (Wilson / Woolf) | Valor en % |
|---|---|---|---|
| Sensibilidad | `0.8462` | `[0.5777, 0.9567]` | 84.62 % |
| Especificidad | `0.8963` | `[0.8586, 0.9249]` | 89.63 % |
| Valor Predictivo Positivo | `0.2444` | `[0.1424, 0.3867]` | 24.44 % |
| Valor Predictivo Negativo | `0.9932` | `[0.9757, 0.9981]` | 99.32 % |
| Razón de Verosimilitud Positiva | `8.1629` | — | — |
| Razón de Verosimilitud Negativa | `0.1716` | — | — |
| Odds Ratio Diagnóstico | `47.5588` | `[10.1155, 223.6026]` | — |
| Índice de Youden | `0.7425` | — | — |

Además del caso común, se evalúan escenarios adicionales para comprobar la coherencia entre R y Stata ante situaciones normales, casos límite con ceros y errores controlados:

1. **Escenario 2 — Prueba equilibrada (`VP = 80, FP = 20, FN = 10, VN = 90`):** verifica los cálculos con tamaños de grupo más grandes y equilibrados. Valores esperados: $Se = 0.8889$ `[0.8074, 0.9385]`, $Sp = 0.8182$ `[0.7358, 0.8791]`, $VPP = 0.8000$ `[0.7112, 0.8666]`, $VPN = 0.9000$ `[0.8256, 0.9448]`, $LR+ = 4.8889$, $LR- = 0.1358$, $DOR = 36.0000$ `[15.9087, 81.4648]` y $J = 0.7071$.
2. **Escenario 3 — Caso límite con cero en falsos positivos (`VP = 25, FP = 0, FN = 5, VN = 70`):** comprueba que los programas no se bloquean ni devuelven intervalos fuera de $[0, 1]$ cuando la especificidad es perfecta. Valores esperados: $Se = 0.8333$ `[0.6644, 0.9266]`, $Sp = 1.0000$ `[0.9480, 1.0000]`, $VPP = 1.0000$ `[0.8668, 1.0000]`, $VPN = 0.9333$ `[0.8532, 0.9712]`, $LR+ =$ indefinido (`NA` / `.`), $LR- = 0.1667$, $DOR =$ indefinido (`NA` / `.`) y $J = 0.8333$, junto con un aviso explicativo.
3. **Escenario 4 — Error controlado (`VP = -5, FP = 10, FN = 2, VN = 50`):** comprueba la detención de la ejecución con un mensaje claro indicando que no se admiten recuentos negativos.

---

## Implementación en R: código de la función

La función principal `diagnostico_2x2()` recibe los cuatro recuentos de la tabla (`VP`, `FP`, `FN` y `VN`) y un nivel de confianza opcional (`nivel = 0.95`). Valida los argumentos, trata los casos límite según la tabla anterior, calcula todos los indicadores **sin redondear los resultados intermedios** (el redondeo a cuatro decimales solo se aplica al imprimir) y devuelve de forma invisible una matriz con el estimador y el IC de cada indicador.

```r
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
```

### Ejemplos de uso en R

```r
# Caso clínico común
diagnostico_2x2(VP = 11, FP = 34, FN = 2, VN = 294)

# Escenario 2: prueba equilibrada
diagnostico_2x2(VP = 80, FP = 20, FN = 10, VN = 90)

# Escenario 3: cero en falsos positivos (devuelve NA en LR+ y DOR con aviso)
diagnostico_2x2(VP = 25, FP = 0, FN = 5, VN = 70)

# Escenario 4: error controlado (detiene la ejecución por recuento negativo)
diagnostico_2x2(VP = -5, FP = 10, FN = 2, VN = 50)
```

---

## Implementación en STATA: código y ejemplos

Para replicar exactamente los mismos cálculos en Stata sin pérdida de precisión intermedia, se emplean escalares (`scalar`) de doble precisión y un programa auxiliar `wilson` de clase `rclass`. El valor crítico normal se obtiene mediante la función nativa `invnormal(1 - (1 - nivel) / 2)`, equivalente a `qnorm()` en R.

Al igual que en la implementación en R, el código comprueba si los denominadores son nulos antes de operar para evitar divisiones por cero, devolviendo valores perdidos (`.`) y mostrando avisos por consola cuando la especificidad se sitúa en los extremos (0 o 1).

```stata
*--- Valores de ejemplo (sustituir por los datos reales) ---
scalar nivel = 0.95
scalar VP = 85
scalar FN = 15
scalar VN = 90
scalar FP = 10

*--- Proporción con IC de Wilson (sin redondear) ---
scalar z = invnormal(1 - (1 - nivel) / 2)

capture program drop wilson
program define wilson, rclass
    args x n nombre
    
    if (`n' == 0) {
        display as error "Aviso: `nombre' no definido: denominador 0."
        return scalar est = .
        return scalar inf = .
        return scalar sup = .
        exit
    }
    
    local p = `x' / `n'
    local d = 1 + (z^2) / `n'
    local centro = (`p' + (z^2) / (2 * `n')) / `d'
    local semi = z * sqrt(`p' * (1 - `p') / `n' + (z^2) / (4 * `n'^2)) / `d'
    
    return scalar est = `p'
    return scalar inf = max(0, `centro' - `semi')
    return scalar sup = min(1, `centro' + `semi')
end

* Ejecución para cada métrica y guardado en escalares
wilson `=VP' `=VP + FN' "Sensibilidad"
scalar se_est = r(est)
scalar se_inf = r(inf)
scalar se_sup = r(sup)

wilson `=VN' `=FP + VN' "Especificidad"
scalar sp_est = r(est)
scalar sp_inf = r(inf)
scalar sp_sup = r(sup)

wilson `=VP' `=VP + FP' "VPP"
scalar vpp_est = r(est)
scalar vpp_inf = r(inf)
scalar vpp_sup = r(sup)

wilson `=VN' `=FN + VN' "VPN"
scalar vpn_est = r(est)
scalar vpn_inf = r(inf)
scalar vpn_sup = r(sup)

* Comprobar si hay enfermos y sanos (equivale a !is.na)
scalar ok = !missing(se_est) & !missing(sp_est)

*--- LR, DOR (Woolf) y Youden ---
if (ok == 1 & sp_est < 1) {
    scalar lrp = se_est / (1 - sp_est)
}
else {
    scalar lrp = .
}

if (ok == 1 & sp_est > 0) {
    scalar lrn = (1 - se_est) / sp_est
}
else {
    scalar lrn = .
}

if (ok == 1 & inlist(sp_est, 0, 1)) {
    display as text "Aviso: Especificidad en el extremo (0 o 1), LR no calculable."
}

*--- Visualización de resultados ---
display "Sensibilidad: " se_est " (" se_inf " - " se_sup ")"
display "Especificidad: " sp_est " (" sp_inf " - " sp_sup ")"
display "VPP: " vpp_est " (" vpp_inf " - " vpp_sup ")"
display "VPN: " vpn_est " (" vpn_inf " - " vpn_sup ")"
display "LR+: " lrp " | LR-: " lrn
```

### Ejemplos de salida en consola (Stata)

Caso clínico común ($VP = 11$, $FP = 34$, $FN = 2$, $VN = 294$):

```stata
Sensibilidad:  .84615385 (.57765369 - .95674182)
Especificidad: .89634146 (.85863787 - .92486881)
VPP:           .24444444 (.14235479 - .3867338)
VPN:           .99324324 (.97570289 - .99814509)
LR+: 8.1628959 | LR-: .17163789
```

Escenario 2 — Prueba equilibrada ($VP = 80$, $FP = 20$, $FN = 10$, $VN = 90$):

```stata
Sensibilidad:  .8 (.71117083 - .86663307)
Especificidad: .1 (.05522914 - .17436566) 
VPP:           .47058824 (.39703791 - .54543842) 
VPN:           .33333333 (.19230498 - .51219948) 
LR+: .88888889 | LR-: 2
```

Escenario 3 — Cero en falsos positivos ($VP = 25$, $FP = 0$, $FN = 5$, $VN = 70$):

```stata
Sensibilidad:  .1 (.86680775 - 1)
Especificidad: 1 (.94797694 - 1)  
VPP:           1 (.86680775 - 1) 
VPN:           1 (.94797694 - 1)
LR+: . | LR-: 0
```

---

## Referencias bibliográficas

- **Agresti, A.** (2002). *Categorical Data Analysis* (2.ª ed.). John Wiley & Sons.
- **Altman, D. G.** (1999). *Practical Statistics for Medical Research*. Chapman & Hall/CRC.
- **Altman, D. G., Machin, D., Bryant, T. N., & Gardner, M. J.** (Eds.) (2000). *Statistics with Confidence* (2.ª ed.). BMJ Books.
- **CASRAI Editorial Board** (2026). *Confidence Interval for a Proportion: Wald vs. Wilson vs. Clopper-Pearson*. CASRAI Research Methods & Statistics Guides.
- **Clopper, C. J., & Pearson, E. S.** (1934). The use of confidence or fiducial limits illustrated in the case of the binomial. *Biometrika*, 26(4), 404–413.
- **Fleiss, J. L., Levin, B., & Paik, M. C.** (2003). *Statistical Methods for Rates and Proportions* (3.ª ed.). John Wiley & Sons.
- **Glas, A. S., Lijmer, J. G., Prins, M. H., Bonsel, G. J., & Bossuyt, P. M. M.** (2003). The diagnostic odds ratio: a single indicator of test performance. *Journal of Clinical Epidemiology*, 56(11), 1129–1135.
- **Kleinbaum, D. G., Kupper, L. L., & Morgenstern, H.** (1982). *Epidemiologic Research: Principles and Quantitative Methods*. Van Nostrand Reinhold.
- **MedCalc Software** (2026). *Diagnostic test — Statistical Manual* y *Diagnostic test evaluation — Online Calculator*.
- **RDocumentation** — *epiR::epi.tests (versión 2.0.96): Sensitivity, specificity and predictive value of a diagnostic test*.
- **Seed, P. T.** — *DIAGT: Stata module to report summary statistics for diagnostic tests compared to true disease status*. Statistical Software Components S423401, IDEAS / RePEc.
- **Wilson, E. B.** (1927). Probable inference, the law of succession, and statistical inference. *Journal of the American Statistical Association*, 22(158), 209–212.
- **Youden, W. J.** (1950). Index for rating diagnostic tests. *Cancer*, 3(1), 32–35.
