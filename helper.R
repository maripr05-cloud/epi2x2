# Ejecuta diagnostico_2x2() sin mostrar la tabla por consola
# y devuelve la matriz de resultados.
calcular <- function(...) {
  res <- NULL
  utils::capture.output(res <- diagnostico_2x2(...))
  res
}

# Redondea a 4 decimales (criterio de coincidencia del enunciado)
r4 <- function(x) round(unname(x), 4)
