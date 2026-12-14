test_that("errores controlados en recuentos invalidos", {
  expect_error(epi2x2(0, 0, 0, 0), "vacia")
  expect_error(epi2x2(-1, 5, 5, 5), "negativo")
  expect_error(epi2x2(2.5, 3, 4, 5), "entero")
  expect_error(epi2x2("abc", 3, 4, 5), "numero finito")
  expect_error(epi2x2(NA, 3, 4, 5), "numero finito")
  expect_error(epi2x2(NaN, 3, 4, 5), "numero finito")
  expect_error(epi2x2(Inf, 3, 4, 5), "numero finito")
  expect_error(epi2x2(c(1, 2), 3, 4, 5), "numero finito")
  expect_error(epi2x2(1, 2, 3), "4 argumentos")
})

test_that("errores controlados en nivel y haldane", {
  expect_error(epi2x2(11, 34, 2, 294, nivel = 1.5), "nivel")
  expect_error(epi2x2(11, 34, 2, 294, nivel = 95), "nivel")
  expect_error(epi2x2(11, 34, 2, 294, nivel = 0), "nivel")
  expect_error(epi2x2(11, 34, 2, 294, haldane = "si"), "haldane")
  expect_error(epi2x2(11, 34, 2, 294, haldane = NA), "haldane")
})
