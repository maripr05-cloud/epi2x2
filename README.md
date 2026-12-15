# epi2x2 — Herramienta Epidemiológica Dual (R + Stata)

**Grupo 3** · Software para la Gestión de Bases de Datos · Práctica II (Temas 9 y 10)  
**Repositorio:** `https://github.com/maripr05-cloud/epi2x2`

Herramienta estadística reproducible y documentada para calcular e interpretar indicadores de rendimiento diagnóstico y medidas de asociación a partir de una tabla de contingencia $2 \times 2$ con recuentos enteros: verdaderos positivos ($VP$), falsos positivos ($FP$), falsos negativos ($FN$) y verdaderos negativos ($VN$).

| | Enfermo / Evento ($D+$) | Sano / No evento ($D-$) |
|---|---|---|
| **Prueba positiva ($T+$)** | $VP$ | $FP$ |
| **Prueba negativa ($T-$)** | $FN$ | $VN$ |

---

## Estructura del repositorio

El repositorio integra en un mismo proyecto el paquete de **R** (en la raíz) y el comando instalable de **Stata** (en `stata/`), junto con las pruebas automáticas y los scripts de comprobación reproducible:

```text
epi2x2/
├── DESCRIPTION / NAMESPACE / LICENSE / .Rbuildignore / epi2x2.Rproj
├── README.md
├── R/
│   └── epi2x2.R                  # Función principal epi2x2() en R
├── man/
│   └── epi2x2.Rd                 # Documentación de ayuda (?epi2x2)
├── tests/
│   ├── testthat.R                # Lanzador de pruebas unitarias
│   └── testthat/
│       ├── helper.R              # Funciones auxiliares calcular() y r4()
│       ├── test-caso-clinico.R   # Caso común y contraste con stats::prop.test
│       ├── test-casos-limite.R   # Ceros, Haldane-Anscombe, niveles 90/99 %, 1e3
│       └── test-errores.R        # Validación de entradas inválidas
├── pruebas/
│   ├── Grupo3_comprobacion.R     # Batería reproducible de 28 escenarios en R
│   ├── captura_R.R               # Script para captura en sesión limpia
│   ├── resultados_R.csv          # Tabla resumen de resultados en R
│   └── errores_R.csv             # Registro de errores controlados en R
└── stata/
    ├── epi2x2.ado                # Comando rclass epi2x2 y subrutina _epi2x2_wilson
    ├── epi2x2.sthlp              # Ayuda integrada (help epi2x2)
    ├── epi2x2.pkg                # Manifiesto de instalación (net install)
    ├── stata.toc                 # Índice del repositorio para Stata
    └── Grupo3_comprobacion.do    # Batería reproducible de 28 escenarios en Stata
```

---

## Instalación y uso desde una sesión limpia

### En R

Instala el paquete directamente desde el repositorio de GitHub sin descargar archivos manualmente:

```r
# install.packages("remotes")
remotes::install_github("maripr05-cloud/epi2x2")
library(epi2x2)
?epi2x2

# Caso clínico común obligatorio (VP = 11, FP = 34, FN = 2, VN = 294)
epi2x2(VP = 11, FP = 34, FN = 2, VN = 294)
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

### Razones de verosimilitud: LR+ y LR− (con IC 95 % de Katz)

Las razones de verosimilitud resumen cuánto cambia la probabilidad de tener la enfermedad tras conocer el resultado de la prueba, combinando sensibilidad y especificidad en un único cociente según el manual de MedCalc:

$$LR+ = \frac{Se}{1 - Sp} = \frac{VP / (VP + FN)}{FP / (FP + VN)}$$

$$LR- = \frac{1 - Se}{Sp} = \frac{FN / (VP + FN)}{VN / (FP + VN)}$$

Un $LR+$ mayor que 1 indica que un resultado positivo aumenta la probabilidad de enfermedad, mientras que un $LR-$ cercano a 0 indica que un resultado negativo ayuda a descartarla.

### Asociación diagnóstica: Odds Ratio Diagnóstico (DOR) con IC 95 %

El odds ratio diagnóstico ($DOR$) mide la capacidad global de discriminación de la prueba en un solo número independiente de la prevalencia, comparando la razón de ventajas de un resultado positivo en enfermos frente a sanos, o de forma equivalente como el cociente entre $LR+$ y $LR-$ según la formulación estándar recogida a partir de Glas et al. (2003):

$$DOR = \frac{VP \cdot VN}{FP \cdot FN} = \frac{LR+}{LR-}$$

> **Corrección opcional de Haldane-Anscombe (`haldane`):** Tanto en R (`haldane = TRUE`) como en Stata (opción `haldane`), si existe al menos una celda igual a cero en la tabla, puede aplicarse la corrección $+0.5$ a las cuatro celdas **exclusivamente** para el cálculo de $LR+$, $LR-$ y $DOR$ (y sus IC). Las proporciones ($Se$, $Sp$, $VPP$, $VPN$) y el índice de Youden ($J$) se calculan siempre con los recuentos originales.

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

### ¿Por qué usamos los métodos logarítmicos de Katz (LR) y Woolf (DOR)?

Tanto las razones de verosimilitud como el odds ratio diagnóstico son cocientes positivos asimétricos que pueden ir desde $0$ hasta infinito, por lo que no tiene sentido calcular un intervalo simétrico directo alrededor del estimador puntual.

Al aplicar el logaritmo natural ($\ln LR+$, $\ln LR-$, $\ln DOR$), la distribución muestral se aproxima mejor a la normalidad y resulta simétrica, lo que permite construir los intervalos mediante los errores estándar de Katz (para $LR+$ y $LR-$) y de Woolf (para $DOR$) y devolverlos después a la escala original mediante la exponencial. Además, sus fórmulas cerradas garantizan que R y Stata obtengan exactamente los mismos decimales.

---

## Criterios de validación, errores y casos límite

| Situación | Tipo de respuesta | Qué debe hacer el programa (R y Stata) | Justificación estadística y computacional |
|---|---|---|---|
| Número de argumentos distinto de 4 | Error crítico (detener) | Lanzar mensaje de error (`stop()` en R / `rc = 198` en Stata). | Se requieren exactamente los cuatro recuentos ($VP$, $FP$, $FN$, $VN$). |
| Argumentos no numéricos o valores perdidos (`NA`, `NaN`, `Inf`, `.`) | Error crítico (detener) | Lanzar mensaje de error y detener el cálculo. | No es posible contar pacientes con textos, infinitos o valores ausentes. |
| Valores negativos (`< 0`) | Error crítico (detener) | Lanzar mensaje de error y detener el cálculo. | Los recuentos de una tabla $2 \times 2$ son frecuencias absolutas y nunca pueden ser negativos. |
| Números decimales (no enteros) | Error crítico (detener) | Lanzar mensaje de error y detener el cálculo. | Las frecuencias observadas de pacientes deben ser números enteros. |
| Tabla vacía (`VP + FP + FN + VN == 0`) | Error crítico (detener) | Lanzar mensaje de error y detener el cálculo. | Sin ninguna observación no existe muestra sobre la que calcular indicadores. |
| Nivel de confianza fuera de rango | Error crítico (detener) | Rechazar `nivel` fuera de `[0.10, 0.9999]` en R o `level()` fuera de `[10, 99.99]` en Stata. | Evita confusiones de escala (proporción vs. porcentaje) y niveles inválidos. |
| Sin enfermos (`VP + FN == 0`) | Aviso + `NA` / `.` parcial | Devolver `NA` (R) o `.` (Stata) en `Se`, `LR+`, `LR-`, `DOR`, `J` y sus IC; calcular `Sp`, `VPP` y `VPN` si procede. | División por cero al estimar la sensibilidad; sin enfermos no se evalúa la detección de enfermedad. |
| Sin sanos (`FP + VN == 0`) | Aviso + `NA` / `.` parcial | Devolver `NA` (R) o `.` (Stata) en `Sp`, `LR+`, `LR-`, `DOR`, `J` y sus IC; calcular `Se`, `VPP` y `VPN` si procede. | División por cero al estimar la especificidad; sin sanos no se evalúa el descarte. |
| Sin positivos en la prueba (`VP + FP == 0`) | Aviso + `NA` / `.` parcial | Devolver `NA` / `.` en `VPP` y su IC; calcular el resto con normalidad. | No hubo ningún test positivo, por lo que el denominador del VPP es cero. |
| Sin negativos en la prueba (`FN + VN == 0`) | Aviso + `NA` / `.` parcial | Devolver `NA` / `.` en `VPN` y su IC; calcular el resto con normalidad. | No hubo ningún test negativo, por lo que el denominador del VPN es cero. |
| Cero en `FP` (`FP == 0`, con `VN > 0`, sin `haldane`) | Aviso + `NA` / `.` en `LR+` y `DOR` | `Sp = 1` y `VPP = 1` (con IC de Wilson válido); `LR+` y `DOR` quedan indefinidos (`NA` / `.`). | Como $1 - Sp = 0$, dividir entre cero da infinito en `LR+` y `DOR`; Wilson sí calcula el IC de `Sp` y `VPP`. |
| Cero en `FN` (`FN == 0`, con `VP > 0`, sin `haldane`) | Aviso + `NA` / `.` en IC de `LR-` y en `DOR` | `Se = 1`, `VPN = 1` y `LR- = 0` (sin IC de Katz); `DOR` e IC de `DOR` quedan indefinidos (`NA` / `.`). | Al dividir entre `FN = 0`, el `DOR` y el término `1/FN` de Katz/Woolf no están definidos. |
| Cero en `VP` o `VN` (con `FP > 0` y `FN > 0`, sin `haldane`) | Aviso + `NA` / `.` en IC de `LR+`/`DOR` | `DOR = 0` (y `LR+ = 0` si `VP = 0`), pero sus IC logarítmicos quedan indefinidos (`NA` / `.`). | El logaritmo de `0` y la división `1/0` en los errores estándar de Katz y Woolf no existen. |

---

## Caso clínico común obligatorio (`VP = 11, FP = 34, FN = 2, VN = 294`)

Este caso corresponde al cuestionario de trastornos alimentarios evaluado en 341 mujeres. La tabla siguiente muestra los valores de referencia exactos que obtienen tanto el paquete de R (`epi2x2`) como el comando de Stata (`epi2x2`).

| Indicador | Estimación puntual | IC 95 % (Wilson / Katz / Woolf) | Valor en % |
|---|---|---|---|
| Sensibilidad | `0.8462` | `[0.5777, 0.9567]` | 84.62 % |
| Especificidad | `0.8963` | `[0.8586, 0.9249]` | 89.63 % |
| Valor Predictivo Positivo | `0.2444` | `[0.1424, 0.3867]` | 24.44 % |
| Valor Predictivo Negativo | `0.9932` | `[0.9757, 0.9981]` | 99.32 % |
| Razón de Verosimilitud Positiva (`LR+`) | `8.1629` | `[5.5063, 12.1011]` | — |
| Razón de Verosimilitud Negativa (`LR-`) | `0.1716` | `[0.0479, 0.6145]` | — |
| Odds Ratio Diagnóstico (`DOR`) | `47.5588` | `[10.1155, 223.6026]` | — |
| Índice de Youden (`J`) | `0.7425` | — | — |

Además del caso común, se evalúan escenarios adicionales ilustrativos:

1. **Escenario 2 — Prueba equilibrada (`VP = 80, FP = 20, FN = 10, VN = 90`):** verifica los cálculos con tamaños de grupo más grandes y equilibrados. Valores esperados: $Se = 0.8889$ `[0.8074, 0.9385]`, $Sp = 0.8182$ `[0.7358, 0.8791]`, $VPP = 0.8000$ `[0.7112, 0.8666]`, $VPN = 0.9000$ `[0.8256, 0.9448]`, $LR+ = 4.8889$ `[3.2670, 7.3160]`, $LR- = 0.1358$ `[0.0752, 0.2452]`, $DOR = 36.0000$ `[15.9087, 81.4648]` y $J = 0.7071$.
2. **Escenario 3 — Caso límite con cero en falsos positivos (`VP = 25, FP = 0, FN = 5, VN = 70`):** comprueba que los programas no se bloquean ni devuelven intervalos fuera de $[0, 1]$ cuando la especificidad es perfecta. Valores esperados: $Se = 0.8333$ `[0.6644, 0.9266]`, $Sp = 1.0000$ `[0.9480, 1.0000]`, $VPP = 1.0000$ `[0.8668, 1.0000]`, $VPN = 0.9333$ `[0.8532, 0.9712]`, $LR+ =$ indefinido (`NA` / `.`), $LR- = 0.1667$ `[0.0749, 0.3710]`, $DOR =$ indefinido (`NA` / `.`) y $J = 0.8333$, junto con avisos explicativos.
3. **Escenario 4 — Error controlado (`VP = -1, FP = 5, FN = 5, VN = 5`):** comprueba la detención de la ejecución con un mensaje claro indicando que no se admiten recuentos negativos (`stop()` en R y código de retorno `rc = 198` en Stata).

---

## Comprobación reproducible y pruebas automáticas

Ambas implementaciones incluyen verificación automatizada para garantizar la equivalencia numérica exacta (hasta el 4.º decimal) y el control de errores:

* **Batería compartida de 28 escenarios (R y Stata):**
  * En **R:** `source("pruebas/Grupo3_comprobacion.R")` instala el paquete desde GitHub en sesión limpia, contrasta el caso común contra `stats::prop.test(..., correct = FALSE)`, ejecuta los 28 escenarios (E01–E19 válidos y E20–E28 errores controlados) y exporta `pruebas/resultados_R.csv` y `pruebas/errores_R.csv`.
  * En **Stata:** `do stata/Grupo3_comprobacion.do` desinstala e instala `epi2x2` desde GitHub, contrasta frente a `cii proportions, wilson` y `cci, woolf`, evalúa exactamente la misma tabla de 28 escenarios (63 comprobaciones totales) y genera `Grupo3_comprobacion.log`.
* **Pruebas unitarias en R (`testthat`):**
  * `tests/testthat/test-caso-clinico.R`: caso clínico común, contraste externo con `stats::prop.test`, estructura de matriz $8 \times 3$ sin redondeo intermedio y salida por consola.
  * `tests/testthat/test-casos-limite.R`: prueba perfecta, corrección de Haldane-Anscombe (`+0.5`) con y sin ceros, ceros marginales, niveles 90 % y 99 %, conteos grandes y notación científica (`1e3`).
  * `tests/testthat/test-errores.R`: recuentos inválidos (`0/0/0/0`, negativos, decimales, texto, `NA`, `NaN`, `Inf`, vectores, argumentos faltantes) y opciones `nivel` y `haldane` fuera de rango.

---

## Implementación en R: código de la función (`R/epi2x2.R`)

La función principal `epi2x2()` recibe los cuatro recuentos de la tabla (`VP`, `FP`, `FN` y `VN`), un nivel de confianza opcional en proporción (`nivel = 0.95`, rango `[0.10, 0.9999]`) y la opción `haldane = FALSE`. Valida los argumentos, trata los casos límite según la tabla anterior, calcula todos los indicadores **sin redondear los resultados intermedios** (el redondeo a cuatro decimales solo se aplica al imprimir) y devuelve de forma invisible una matriz $8 \times 3$ con atributos `counts`, `nivel`, `haldane` y `haldane_applied`.

```r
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
```

### Ejemplos de uso y comprobación en R

```r
# Caso clínico común
epi2x2(VP = 11, FP = 34, FN = 2, VN = 294)

# Escenario 2: prueba equilibrada
epi2x2(VP = 80, FP = 20, FN = 10, VN = 90)

# Escenario 3: cero en falsos positivos (devuelve NA en LR+ y DOR con aviso)
epi2x2(VP = 25, FP = 0, FN = 5, VN = 70)

# Caso límite con corrección de Haldane-Anscombe (+0.5)
epi2x2(VP = 50, FP = 0, FN = 0, VN = 50, haldane = TRUE)

# Escenario 4: error controlado (detiene la ejecución por recuento negativo)
epi2x2(VP = -1, FP = 5, FN = 5, VN = 5)

# Ejecutar pruebas unitarias y batería reproducible de 28 escenarios
testthat::test_dir("tests/testthat")
source("pruebas/Grupo3_comprobacion.R")
```

---

## Implementación en Stata: comando `epi2x2` (`stata/epi2x2.ado`)

Para replicar exactamente los mismos cálculos en Stata sin pérdida de precisión intermedia, la herramienta se implementa como un comando instalable `rclass` (`epi2x2.ado`) con la subrutina interna `_epi2x2_wilson`, acompañado de `stata.toc`, `epi2x2.pkg` y el archivo de ayuda `epi2x2.sthlp` (`help epi2x2`). Recibe los cuatro recuentos (`vp fp fn vn`) y las opciones `level()` (en porcentaje, de `10` a `99.99`, por defecto `95`) y `haldane`.

Todos los resultados quedan almacenados en `r()` sin redondeo intermedio (`r(se)`, `r(se_lb)`, `r(se_ub)`, `r(sp)`, `r(sp_lb)`, `r(sp_ub)`, `r(ppv)`, `r(ppv_lb)`, `r(ppv_ub)`, `r(npv)`, `r(npv_lb)`, `r(npv_ub)`, `r(lrp)`, `r(lrp_lb)`, `r(lrp_ub)`, `r(lrn)`, `r(lrn_lb)`, `r(lrn_ub)`, `r(dor)`, `r(dor_lb)`, `r(dor_ub)`, `r(youden)`, además de `r(tp)`, `r(fp)`, `r(fn)`, `r(tn)`, `r(level)`, `r(haldane)`, `r(haldane_applied)` y `r(cmd)`).

```stata
*! version 1.0.0  12dec2026
*! epi2x2: Indicadores de rendimiento diagnostico y asociacion a partir de una tabla 2x2
*! Practica II (Temas 9 y 10) - Software para la Gestion de Bases de Datos

program define epi2x2, rclass
    version 14.0
    syntax [anything(name=args)] [, Level(real 95) HALdane]

    *--- 1. Validacion del nivel de confianza (en porcentaje: 10 a 99.99) ---
    if (missing(`level') | `level' < 10 | `level' > 99.99) {
        display as error "Error: level() debe estar entre 10 y 99.99 (porcentaje)."
        exit 198
    }

    *--- 2. Validacion del numero de argumentos ---
    local n_args : word count `args'
    if (`n_args' != 4) {
        display as error "Error: se requieren exactamente 4 argumentos (vp fp fn vn). Recibidos: `n_args'."
        exit 198
    }

    *--- 3. Validacion de tipo, missing, no negatividad y enteros ---
    local nombres "vp fp fn vn"
    tempname tp fp fn tn
    local sc_list "`tp' `fp' `fn' `tn'"

    forvalues i = 1/4 {
        local tok : word `i' of `args'
        local nom : word `i' of `nombres'
        local sc  : word `i' of `sc_list'

        capture confirm number `tok'
        if (_rc != 0) {
            display as error "Error: `nom' debe ser un numero entero no negativo (recibido: `tok')."
            exit 198
        }

        scalar `sc' = real("`tok'")
        if (missing(`sc')) {
            display as error "Error: `nom' contiene un valor perdido (recibido: `tok')."
            exit 198
        }
        if (`sc' < 0) {
            display as error "Error: `nom' no puede ser negativo (recibido: `tok')."
            exit 198
        }
        if (floor(`sc') != `sc') {
            display as error "Error: `nom' debe ser un numero entero (recibido: `tok')."
            exit 198
        }
    }

    *--- 4. Comprobar tabla vacia ---
    tempname n_tot n1 n0 t_pos t_neg z
    scalar `n_tot' = `tp' + `fp' + `fn' + `tn'
    if (`n_tot' == 0) {
        display as error "Error: la tabla esta vacia (los cuatro recuentos suman 0)."
        exit 198
    }

    scalar `n1'    = `tp' + `fn'
    scalar `n0'    = `fp' + `tn'
    scalar `t_pos' = `tp' + `fp'
    scalar `t_neg' = `fn' + `tn'
    scalar `z'     = invnormal(1 - (1 - `level'/100) / 2)

    *--- 5. Proporciones con IC de Wilson (sin redondeo intermedio) ---
    tempname se se_lb se_ub sp sp_lb sp_ub
    tempname ppv ppv_lb ppv_ub npv npv_lb npv_ub

    _epi2x2_wilson `tp' `n1' `z' "Sensibilidad"
    scalar `se'    = r(est)
    scalar `se_lb' = r(lb)
    scalar `se_ub' = r(ub)

    _epi2x2_wilson `tn' `n0' `z' "Especificidad"
    scalar `sp'    = r(est)
    scalar `sp_lb' = r(lb)
    scalar `sp_ub' = r(ub)

    _epi2x2_wilson `tp' `t_pos' `z' "VPP"
    scalar `ppv'    = r(est)
    scalar `ppv_lb' = r(lb)
    scalar `ppv_ub' = r(ub)

    _epi2x2_wilson `tn' `t_neg' `z' "VPN"
    scalar `npv'    = r(est)
    scalar `npv_lb' = r(lb)
    scalar `npv_ub' = r(ub)

    *--- 6. Indice de Youden (siempre con recuentos originales) ---
    tempname youden
    if (!missing(`se') & !missing(`sp')) {
        scalar `youden' = `se' + `sp' - 1
    }
    else {
        scalar `youden' = .
        display as text "Aviso: Indice de Youden (J) no definido (faltan enfermos o sanos)."
    }

    *--- 7. Preparacion para LR+, LR- y OR (opcion haldane) ---
    local hal_opt = ("`haldane'" != "")
    local has_zero = (`tp' == 0 | `fp' == 0 | `fn' == 0 | `tn' == 0)
    local hal_app = (`hal_opt' == 1 & `has_zero' == 1)

    tempname a b c d m1 m0
    if (`hal_app' == 1) {
        scalar `a' = `tp' + 0.5
        scalar `b' = `fp' + 0.5
        scalar `c' = `fn' + 0.5
        scalar `d' = `tn' + 0.5
        display as text "Aviso: aplicada correccion de Haldane-Anscombe (+0.5) para LR+, LR- y OR."
    }
    else {
        scalar `a' = `tp'
        scalar `b' = `fp'
        scalar `c' = `fn'
        scalar `d' = `tn'
    }
    scalar `m1' = `a' + `c'
    scalar `m0' = `b' + `d'

    *--- 8. LR+ e IC de Katz ---
    tempname lrp lrp_lb lrp_ub var_lrp se_lrp
    if (`m1' > 0 & `m0' > 0 & `b' > 0) {
        scalar `lrp' = (`a' / `m1') / (`b' / `m0')
        if (`a' > 0) {
            scalar `var_lrp' = max(0, 1/`a' - 1/`m1' + 1/`b' - 1/`m0')
            scalar `se_lrp'  = sqrt(`var_lrp')
            scalar `lrp_lb'  = exp(ln(`lrp') - `z' * `se_lrp')
            scalar `lrp_ub'  = exp(ln(`lrp') + `z' * `se_lrp')
        }
        else {
            scalar `lrp_lb' = .
            scalar `lrp_ub' = .
            display as text "Aviso: IC de LR+ no calculable (VP = 0)."
        }
    }
    else {
        scalar `lrp'    = .
        scalar `lrp_lb' = .
        scalar `lrp_ub' = .
        display as text "Aviso: LR+ no definido (denominador igual a 0)."
    }

    *--- 9. LR- e IC de Katz ---
    tempname lrn lrn_lb lrn_ub var_lrn se_lrn
    if (`m1' > 0 & `m0' > 0 & `d' > 0) {
        scalar `lrn' = (`c' / `m1') / (`d' / `m0')
        if (`c' > 0) {
            scalar `var_lrn' = max(0, 1/`c' - 1/`m1' + 1/`d' - 1/`m0')
            scalar `se_lrn'  = sqrt(`var_lrn')
            scalar `lrn_lb'  = exp(ln(`lrn') - `z' * `se_lrn')
            scalar `lrn_ub'  = exp(ln(`lrn') + `z' * `se_lrn')
        }
        else {
            scalar `lrn_lb' = .
            scalar `lrn_ub' = .
            display as text "Aviso: IC de LR- no calculable (FN = 0)."
        }
    }
    else {
        scalar `lrn'    = .
        scalar `lrn_lb' = .
        scalar `lrn_ub' = .
        display as text "Aviso: LR- no definido (denominador igual a 0)."
    }

    *--- 10. Odds Ratio diagnostico (DOR) e IC de Woolf ---
    tempname dor dor_lb dor_ub se_dor
    if (`b' > 0 & `c' > 0) {
        scalar `dor' = (`a' * `d') / (`b' * `c')
        if (`a' > 0 & `d' > 0) {
            scalar `se_dor' = sqrt(1/`a' + 1/`b' + 1/`c' + 1/`d')
            scalar `dor_lb' = exp(ln(`dor') - `z' * `se_dor')
            scalar `dor_ub' = exp(ln(`dor') + `z' * `se_dor')
        }
        else {
            scalar `dor_lb' = .
            scalar `dor_ub' = .
            display as text "Aviso: IC de OR diagnostico no calculable (VP = 0 o VN = 0)."
        }
    }
    else {
        scalar `dor'    = .
        scalar `dor_lb' = .
        scalar `dor_ub' = .
        display as text "Aviso: OR diagnostico no definido (FP = 0 o FN = 0)."
    }

    *--- 11. Salida formateada (4 decimales en pantalla; sin redondear en r()) ---
    local pct = trim(string(`level', "%6.2f"))
    display as text ""
    display as text "{hline 66}"
    display as text "  epi2x2  |  VP=" as result `tp' as text "  FP=" as result `fp' ///
        as text "  FN=" as result `fn' as text "  VN=" as result `tn' ///
        as text "  (N=" as result `n_tot' as text ", IC `pct'%)"
    display as text "{hline 66}"
    display as text "  Indicador                 Estimador      IC `pct'% (Inf - Sup)"
    display as text "{hline 66}"
    display as text "  Sensibilidad              " as result %10.4f `se'     "     [" %9.4f `se_lb'  ", " %9.4f `se_ub'  "]"
    display as text "  Especificidad             " as result %10.4f `sp'     "     [" %9.4f `sp_lb'  ", " %9.4f `sp_ub'  "]"
    display as text "  VPP                       " as result %10.4f `ppv'    "     [" %9.4f `ppv_lb' ", " %9.4f `ppv_ub' "]"
    display as text "  VPN                       " as result %10.4f `npv'    "     [" %9.4f `npv_lb' ", " %9.4f `npv_ub' "]"
    display as text "  LR+                       " as result %10.4f `lrp'    "     [" %9.4f `lrp_lb' ", " %9.4f `lrp_ub' "]"
    display as text "  LR-                       " as result %10.4f `lrn'    "     [" %9.4f `lrn_lb' ", " %9.4f `lrn_ub' "]"
    display as text "  OR diagnostico            " as result %10.4f `dor'    "     [" %9.4f `dor_lb' ", " %9.4f `dor_ub' "]"
    display as text "  Indice de Youden (J)      " as result %10.4f `youden'
    display as text "{hline 66}"

    *--- 12. Resultados almacenados en r() ---
    return scalar tp              = `tp'
    return scalar fp              = `fp'
    return scalar fn              = `fn'
    return scalar tn              = `tn'
    return scalar level           = `level'
    return scalar haldane         = `hal_opt'
    return scalar haldane_applied = `hal_app'

    return scalar se              = `se'
    return scalar se_lb           = `se_lb'
    return scalar se_ub           = `se_ub'

    return scalar sp              = `sp'
    return scalar sp_lb           = `sp_lb'
    return scalar sp_ub           = `sp_ub'

    return scalar ppv             = `ppv'
    return scalar ppv_lb          = `ppv_lb'
    return scalar ppv_ub          = `ppv_ub'

    return scalar npv             = `npv'
    return scalar npv_lb          = `npv_lb'
    return scalar npv_ub          = `npv_ub'

    return scalar lrp             = `lrp'
    return scalar lrp_lb          = `lrp_lb'
    return scalar lrp_ub          = `lrp_ub'

    return scalar lrn             = `lrn'
    return scalar lrn_lb          = `lrn_lb'
    return scalar lrn_ub          = `lrn_ub'

    return scalar dor             = `dor'
    return scalar dor_lb          = `dor_lb'
    return scalar dor_ub          = `dor_ub'

    return scalar youden          = `youden'
    return local  cmd             "epi2x2"
end

program define _epi2x2_wilson, rclass
    args x_sc n_sc z_sc nombre
    tempname x n z p d centro semi
    scalar `x' = scalar(`x_sc')
    scalar `n' = scalar(`n_sc')
    scalar `z' = scalar(`z_sc')

    if (`n' == 0) {
        display as text "Aviso: `nombre' no definido (denominador = 0)."
        return scalar est = .
        return scalar lb  = .
        return scalar ub  = .
        exit
    }

    scalar `p'      = `x' / `n'
    scalar `d'      = 1 + (`z'^2) / `n'
    scalar `centro' = (`p' + (`z'^2) / (2 * `n')) / `d'
    scalar `semi'   = `z' * sqrt(`p' * (1 - `p') / `n' + (`z'^2) / (4 * `n'^2)) / `d'

    return scalar est = `p'
    return scalar lb  = max(0, `centro' - `semi')
    return scalar ub  = min(1, `centro' + `semi')
end
```

### Ejemplos de salida en consola (Stata)

Caso clínico común (`epi2x2 11 34 2 294`):

```stata
------------------------------------------------------------------
  epi2x2  |  VP=11  FP=34  FN=2  VN=294  (N=341, IC 95.00%)
------------------------------------------------------------------
  Indicador                 Estimador      IC 95.00% (Inf - Sup)
------------------------------------------------------------------
  Sensibilidad                  0.8462     [   0.5777,    0.9567]
  Especificidad                 0.8963     [   0.8586,    0.9249]
  VPP                           0.2444     [   0.1424,    0.3867]
  VPN                           0.9932     [   0.9757,    0.9981]
  LR+                           8.1629     [   5.5063,   12.1011]
  LR-                           0.1716     [   0.0479,    0.6145]
  OR diagnostico               47.5588     [  10.1155,  223.6026]
  Indice de Youden (J)          0.7425
------------------------------------------------------------------
```

Escenario 2 — Prueba equilibrada (`epi2x2 80 20 10 90`):

```stata
------------------------------------------------------------------
  epi2x2  |  VP=80  FP=20  FN=10  VN=90  (N=200, IC 95.00%)
------------------------------------------------------------------
  Indicador                 Estimador      IC 95.00% (Inf - Sup)
------------------------------------------------------------------
  Sensibilidad                  0.8889     [   0.8074,    0.9385]
  Especificidad                 0.8182     [   0.7358,    0.8791]
  VPP                           0.8000     [   0.7112,    0.8666]
  VPN                           0.9000     [   0.8256,    0.9448]
  LR+                           4.8889     [   3.2670,    7.3160]
  LR-                           0.1358     [   0.0752,    0.2452]
  OR diagnostico               36.0000     [  15.9087,   81.4648]
  Indice de Youden (J)          0.7071
------------------------------------------------------------------
```

Escenario 3 — Cero en falsos positivos (`epi2x2 25 0 5 70`):

```stata
Aviso: LR+ no definido (denominador igual a 0).
Aviso: OR diagnostico no definido (FP = 0 o FN = 0).

------------------------------------------------------------------
  epi2x2  |  VP=25  FP=0  FN=5  VN=70  (N=100, IC 95.00%)
------------------------------------------------------------------
  Indicador                 Estimador      IC 95.00% (Inf - Sup)
------------------------------------------------------------------
  Sensibilidad                  0.8333     [   0.6644,    0.9266]
  Especificidad                 1.0000     [   0.9480,    1.0000]
  VPP                           1.0000     [   0.8668,    1.0000]
  VPN                           0.9333     [   0.8532,    0.9712]
  LR+                                .     [        .,         .]
  LR-                           0.1667     [   0.0749,    0.3710]
  OR diagnostico                     .     [        .,         .]
  Indice de Youden (J)          0.8333
------------------------------------------------------------------
```

Error controlado (`epi2x2 -1 5 5 5`):

```stata
Error: vp no puede ser negativo (recibido: -1).
r(198);
```

Comprobación reproducible completa en Stata:

```stata
do stata/Grupo3_comprobacion.do
```

---

## Referencias bibliográficas

- **Agresti, A.** (2002). *Categorical Data Analysis* (2.ª ed.). John Wiley & Sons.
- **Altman, D. G.** (1999). *Practical Statistics for Medical Research*. Chapman & Hall/CRC.
- **Altman, D. G., Machin, D., Bryant, T. N., & Gardner, M. J.** (Eds.) (2000). *Statistics with Confidence* (2.ª ed.). BMJ Books.
- **CASRAI Editorial Board** (2026). *Confidence Interval for a Proportion: Wald vs. Wilson vs. Clopper-Pearson*. CASRAI Research Methods & Statistics Guides.
- **Clopper, C. J., & Pearson, E. S.** (1934). The use of confidence or fiducial limits illustrated in the case of the binomial. *Biometrika*, 26(4), 404–413.
- **Deeks, J. J., & Altman, D. G.** (2004). Diagnostic tests 4: likelihood ratios. *BMJ*, 329, 168–169.
- **Fleiss, J. L., Levin, B., & Paik, M. C.** (2003). *Statistical Methods for Rates and Proportions* (3.ª ed.). John Wiley & Sons.
- **Glas, A. S., Lijmer, J. G., Prins, M. H., Bonsel, G. J., & Bossuyt, P. M. M.** (2003). The diagnostic odds ratio: a single indicator of test performance. *Journal of Clinical Epidemiology*, 56(11), 1129–1135.
- **Katz, D., Baptista, J., Azen, S. P., & Pike, M. C.** (1978). Obtaining confidence intervals for the risk ratio in cohort studies. *Biometrics*, 34(3), 469–474.
- **Kleinbaum, D. G., Kupper, L. L., & Morgenstern, H.** (1982). *Epidemiologic Research: Principles and Quantitative Methods*. Van Nostrand Reinhold.
- **MedCalc Software** (2026). *Diagnostic test — Statistical Manual* y *Diagnostic test evaluation — Online Calculator*.
- **Newcombe, R. G.** (1998). Two-sided confidence intervals for the single proportion: comparison of seven methods. *Statistics in Medicine*, 17, 857–872.
- **RDocumentation** — *epiR::epi.tests (versión 2.0.96): Sensitivity, specificity and predictive value of a diagnostic test*.
- **Seed, P. T.** — *DIAGT: Stata module to report summary statistics for diagnostic tests compared to true disease status*. Statistical Software Components S423401, IDEAS / RePEc.
- **Wilson, E. B.** (1927). Probable inference, the law of succession, and statistical inference. *Journal of the American Statistical Association*, 22(158), 209–212.
- **Woolf, B.** (1955). On estimating the relation between blood group and disease. *Annals of Human Genetics*, 19, 251–253.
- **Youden, W. J.** (1950). Index for rating diagnostic tests. *Cancer*, 3(1), 32–35.
