# Valores de referencia (persona 1, calculados en MedCalc), a 4 decimales

test_that("caso clinico comun (11, 34, 2, 294)", {
  r <- calcular(VP = 11, FP = 34, FN = 2, VN = 294)
  expect_equal(r4(r["Sensibilidad", ]),  c(0.8462, 0.5777, 0.9567))
  expect_equal(r4(r["Especificidad", ]), c(0.8963, 0.8586, 0.9249))
  expect_equal(r4(r["VPP", ]),           c(0.2444, 0.1424, 0.3867))
  expect_equal(r4(r["VPN", ]),           c(0.9932, 0.9757, 0.9981))
  expect_equal(r4(r["LR+", 1]), 8.1629)
  expect_equal(r4(r["LR-", 1]), 0.1716)
  expect_equal(r4(r["OR diagnostico", ]), c(47.5588, 10.1155, 223.6026))
  expect_equal(r4(r["Youden (J)", 1]), 0.7425)
})

test_that("escenario 2: prueba equilibrada (80, 20, 10, 90)", {
  r <- calcular(80, 20, 10, 90)
  expect_equal(r4(r["Sensibilidad", ]),  c(0.8889, 0.8074, 0.9385))
  expect_equal(r4(r["Especificidad", ]), c(0.8182, 0.7358, 0.8791))
  expect_equal(r4(r["OR diagnostico", ]), c(36, 15.9087, 81.4648))
  expect_equal(r4(r["Youden (J)", 1]), 0.7071)
})

test_that("la salida es una matriz 8 x 3 sin redondear", {
  r <- calcular(11, 34, 2, 294)
  expect_true(is.matrix(r))
  expect_equal(dim(r), c(8, 3))
  expect_equal(r["Sensibilidad", 1], 11 / 13)   # valor exacto, no 0.8462
})

test_that("la funcion muestra la tabla por consola", {
  expect_output(diagnostico_2x2(11, 34, 2, 294), "Tabla 2x2")
})
