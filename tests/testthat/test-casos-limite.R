test_that("prueba perfecta sin haldane: Se=Sp=VPP=VPN=1, LR+=DOR=NA, LR-=0", {
  w <- capture_warnings(r <- calcular(50, 0, 0, 50))
  expect_true(length(w) >= 1L)
  expect_equal(r4(r["Sensibilidad", 1]), 1)
  expect_equal(r4(r["Especificidad", 1]), 1)
  expect_true(is.na(r["LR+", 1]))
  expect_equal(r4(r["LR-", 1]), 0)
  expect_true(all(is.na(r["LR-", 2:3])))
  expect_true(all(is.na(r["OR diagnostico", ])))
  expect_equal(r4(r["Indice de Youden (J)", 1]), 1)
})

test_that("correccion de Haldane-Anscombe (+0.5) en tabla perfecta y con VP=0", {
  r1 <- calcular(50, 0, 0, 50, haldane = TRUE)
  expect_true(attr(r1, "haldane_applied"))
  expect_equal(r4(r1["Sensibilidad", 1]), 1)
  expect_equal(r4(r1["LR+", ]), c(101.0000, 6.4032, 1593.1088))
  expect_equal(r4(r1["LR-", ]), c(0.0099, 0.0006, 0.1562))
  expect_equal(r4(r1["OR diagnostico", ]), c(10201.0000, 198.5330, 524146.6494))

  r2 <- calcular(0, 10, 5, 20, haldane = TRUE)
  expect_equal(r4(r2["LR+", ]), c(0.2460, 0.0166, 3.6572))
  expect_equal(r4(r2["LR-", ]), c(1.3862, 0.9780, 1.9648))
  expect_equal(r4(r2["OR diagnostico", ]), c(0.1775, 0.0089, 3.5263))
})

test_that("haldane = TRUE sin ceros no modifica ningun calculo", {
  r0 <- calcular(11, 34, 2, 294, haldane = FALSE)
  r1 <- calcular(11, 34, 2, 294, haldane = TRUE)
  expect_false(attr(r1, "haldane_applied"))
  expect_equal(as.numeric(r0), as.numeric(r1))
})

test_that("casos con ceros marginales (sin enfermos, sin sanos, sin positivos, sin negativos)", {
  r_se <- suppressWarnings(calcular(0, 10, 0, 20))
  expect_true(is.na(r_se["Sensibilidad", 1]))
  expect_true(is.na(r_se["Indice de Youden (J)", 1]))

  r_ss <- suppressWarnings(calcular(10, 0, 5, 0))
  expect_true(is.na(r_ss["Especificidad", 1]))

  r_sp <- suppressWarnings(calcular(0, 0, 5, 20))
  expect_true(is.na(r_sp["VPP", 1]))
  expect_equal(r4(r_sp["LR-", ]), c(1, 1, 1))

  r_sn <- suppressWarnings(calcular(10, 5, 0, 0))
  expect_true(is.na(r_sn["VPN", 1]))
  expect_equal(r4(r_sn["LR+", ]), c(1, 1, 1))
})

test_that("niveles de confianza 90 y 99, conteos grandes y notacion cientifica", {
  r90 <- calcular(11, 34, 2, 294, nivel = 0.90)
  expect_equal(r4(r90["Sensibilidad", 2:3]), c(0.6253, 0.9477))

  r99 <- calcular(11, 34, 2, 294, nivel = 0.99)
  expect_equal(r4(r99["Sensibilidad", 2:3]), c(0.4890, 0.9693))

  r_big <- calcular(500000, 200000, 100000, 900000)
  expect_equal(r4(r_big["OR diagnostico", 1]), 22.5)

  r_sci <- calcular(1e3, 5, 5, 5)
  expect_equal(r4(r_sci["OR diagnostico", 1]), 200)
})
