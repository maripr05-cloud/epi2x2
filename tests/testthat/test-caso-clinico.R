test_that("caso clinico comun (11, 34, 2, 294) coincide con referencia", {
  r <- calcular(VP = 11, FP = 34, FN = 2, VN = 294)
  expect_equal(r4(r["Sensibilidad", ]),         c(0.8462, 0.5777, 0.9567))
  expect_equal(r4(r["Especificidad", ]),        c(0.8963, 0.8586, 0.9249))
  expect_equal(r4(r["VPP", ]),                  c(0.2444, 0.1424, 0.3867))
  expect_equal(r4(r["VPN", ]),                  c(0.9932, 0.9757, 0.9981))
  expect_equal(r4(r["LR+", ]),                  c(8.1629, 5.5063, 12.1011))
  expect_equal(r4(r["LR-", ]),                  c(0.1716, 0.0479, 0.6145))
  expect_equal(r4(r["OR diagnostico", ]),       c(47.5588, 10.1155, 223.6026))
  expect_equal(r4(r["Indice de Youden (J)", 1]), 0.7425)
})

test_that("contraste externo con stats::prop.test (Wilson sin correccion)", {
  r <- calcular(11, 34, 2, 294)
  pares <- list(
    Sensibilidad  = c(11, 13),
    Especificidad = c(294, 328),
    VPP           = c(11, 45),
    VPN           = c(294, 296)
  )
  for (nom in names(pares)) {
    ic_ref <- as.numeric(stats::prop.test(pares[[nom]][1], pares[[nom]][2],
                                          correct = FALSE)$conf.int)
    expect_equal(unname(r[nom, 2:3]), ic_ref, tolerance = 1e-6)
  }
})

test_that("la salida es una matriz 8 x 3 sin redondeo intermedio", {
  r <- calcular(11, 34, 2, 294)
  expect_true(is.matrix(r))
  expect_equal(dim(r), c(8L, 3L))
  expect_equal(r["Sensibilidad", 1], 11 / 13)
  expect_equal(attr(r, "nivel"), 0.95)
  expect_false(attr(r, "haldane_applied"))
})

test_that("la funcion imprime la tabla y los indicadores en consola", {
  expect_output(epi2x2(11, 34, 2, 294), "Tabla 2x2")
})
