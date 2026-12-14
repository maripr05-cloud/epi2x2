# epi2x2
# epi2x2

Herramienta dual en **R** y **Stata** para calcular indicadores de rendimiento diagnóstico y medidas de asociación en tablas de contingencia de $2 \times 2$ a partir de cuatro recuentos enteros (`VP`, `FP`, `FN`, `VN`)[cite: 6, 7].

## Estructura del repositorio

* `R/` y `man/`: paquete de R y documentación.
* `stata/`: archivos de red (`stata.toc`, `epi2x2.pkg`), comando (`epi2x2.ado`) y ayuda (`epi2x2.sthlp`).
* `tests/`: pruebas unitarias en R.
* `validation/`: escenarios de prueba (`escenarios.csv`), scripts de comparación y contraste.
* `README.md` y `MEMORIA.md`: documentación y memoria del proyecto.

## Instalación

### En R
```r
# install.packages("remotes")
remotes::install_github("maripr05-cloud/epi2x2")
library(epi2x2)
```

### En Stata
```stata
net install epi2x2, from("[https://raw.githubusercontent.com/maripr05-cloud/epi2x2/main/stata/](https://raw.githubusercontent.com/maripr05-cloud/epi2x2/main/stata/)") replace
```

## Uso, argumentos y resultados

Ambos entornos reciben los cuatro recuentos de la tabla $2 \times 2$[cite: 7, 8, 9]:
* `VP` (prueba $+$, enfermo/evento)[cite: 7]
* `FP` (prueba $+$, sano/no evento)[cite: 7]
* `FN` (prueba $-$, enfermo/evento)[cite: 7]
* `VN` (prueba $-$, sano/no evento)[cite: 7]

En R se usa `diagnostico_2x2(VP, FP, FN, VN, nivel = 0.95)` (muestra los resultados redondeados a 4 decimales y devuelve la matriz sin redondear de forma invisible)[cite: 6]. En Stata se usa `epi2x2 vp fp fn vn` (muestra los resultados y los deja guardados para reutilizar en otros comandos o *scripts*)[cite: 9].

## Indicadores y métodos

Los cálculos intermedios no se redondean; el redondeo a 4 decimales se aplica al mostrar los resultados finales con $z = \Phi^{-1}(0.975) \approx 1.959964$ (`qnorm(0.975)` en R e `invnormal(0.975)` en Stata)[cite: 6, 9]:

* **Sensibilidad ($Se$) y Especificidad ($Sp$):** $Se = VP/(VP+FN)$, $Sp = VN/(FP+VN)$, con IC 95 % de **Wilson**[cite: 6].
* **VPP y VPN:** $VPP = VP/(VP+FP)$, $VPN = VN/(FN+VN)$, con IC 95 % de **Wilson**[cite: 6].
* **Razones de verosimilitud:** $LR+ = Se/(1-Sp)$ y $LR- = (1-Se)/Sp$[cite: 6].
* **Odds ratio diagnóstico ($DOR$):** $DOR = (VP \cdot VN)/(FP \cdot FN) = LR+/LR-$, con IC 95 % logarítmico de **Woolf**[cite: 6].
* **Índice de Youden ($J$):** $J = Se + Sp - 1$[cite: 6].

Se eligen **Wilson** (frente a Wald o Clopper-Pearson) porque mantiene los límites dentro de $[0, 1]$ con buena cobertura y fórmula cerrada equivalente en R y Stata, y **Woolf** en escala logarítmica para el $DOR$ por su simetría aproximada tras aplicar $\ln(\cdot)$[cite: 6].

## Validación y casos límite

* **Errores críticos (detienen la ejecución):** entradas no numéricas, `NA`/`NaN`/`Inf`/`.`, valores negativos, decimales o tabla vacía ($VP+FP+FN+VN = 0$)[cite: 6].
* **Casos límite (aviso + `NA` en R o `.` en Stata donde corresponda):** denominadores cero ($VP+FN=0$, $FP+VN=0$, $VP+FP=0$, $FN+VN=0$) y ceros en celdas que dejan indefinidos $LR+$, $DOR$ o su IC de Woolf[cite: 6].

## Ejemplo (`VP = 11`, `FP = 34`, `FN = 2`, `VN = 294`)

```r
diagnostico_2x2(VP = 11, FP = 34, FN = 2, VN = 294)
```

```stata
epi2x2 11 34 2 294
```

Resultados esperados (4 decimales): $Se = 0.8462$ `[0.5777, 0.9567]`, $Sp = 0.8963$ `[0.8586, 0.9249]`, $VPP = 0.2444$ `[0.1424, 0.3867]`, $VPN = 0.9932$ `[0.9757, 0.9981]`, $LR+ = 8.1629$, $LR- = 0.1716$, $DOR = 47.5588$ `[10.1155, 223.6026]` y $J = 0.7425$[cite: 6]. Las pruebas adicionales y el contraste externo (p. ej., MedCalc o `epiR`) se recogen en `validation/` y en `MEMORIA.md`[cite: 6, 10, 11].

## Control de versiones

El desarrollo se gestiona en `https://github.com/maripr05-cloud/epi2x2` mediante *commits* progresivos y trabajo colaborativo en GitHub[cite: 9].

## Referencias

* Wilson, E. B. (1927). *JASA*, 22(158), 209–212[cite: 6].
* Woolf, B. (1955) / Glas et al. (2003). *Journal of Clinical Epidemiology*, 56(11), 1129–1135[cite: 6].
* Youden, W. J. (1950). *Cancer*, 3(1), 32–35[cite: 6].
* MedCalc Software y CASRAI (guías de intervalos de confianza para proporciones y pruebas diagnósticas)[cite: 6].
