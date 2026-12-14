# Ejecuta epi2x2() sin mostrar la tabla por consola y devuelve la matriz
calcular <- function(...) {
  res <- NULL
  utils::capture.output(res <- epi2x2(...))
  res
}

# Redondeo a 4 decimales (criterio de equivalencia R-Stata)
r4 <- function(x) round(unname(x), 4)
