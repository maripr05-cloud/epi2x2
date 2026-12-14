# Errores controlados: la funcion se detiene con un mensaje claro

test_that("recuentos negativos", {
  expect_error(diagnostico_2x2(-5, 10, 2, 50), "negativos")
})

test_that("recuentos decimales", {
  expect_error(diagnostico_2x2(10.5, 10, 2, 50), "entero")
})

test_that("NA, NaN, Inf y texto", {
  expect_error(diagnostico_2x2(NA, 10, 2, 50), "numero finito")
  expect_error(diagnostico_2x2(10, NaN, 2, 50), "numero finito")
  expect_error(diagnostico_2x2(10, 10, Inf, 50), "numero finito")
  expect_error(diagnostico_2x2(10, 10, 2, "50"), "numero finito")
})

test_that("mas de un valor por argumento", {
  expect_error(diagnostico_2x2(c(1, 2), 10, 2, 50), "unico")
})

test_that("tabla vacia", {
  expect_error(diagnostico_2x2(0, 0, 0, 0), "vacia")
})

test_that("nivel de confianza fuera de (0, 1)", {
  expect_error(diagnostico_2x2(11, 34, 2, 294, nivel = 95), "nivel")
  expect_error(diagnostico_2x2(11, 34, 2, 294, nivel = 0), "nivel")
})
