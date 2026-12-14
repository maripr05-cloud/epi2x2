# Casos limite: la funcion NO se detiene, avisa y devuelve NA donde toca

test_that("FP = 0: Sp = 1, LR+ y DOR quedan NA con aviso", {
  w <- capture_warnings(r <- calcular(25, 0, 5, 70))
  expect_match(w, "LR", all = FALSE)
  expect_match(w, "DOR", all = FALSE)
  expect_equal(r4(r["Especificidad", 1]), 1)
  expect_equal(r4(r["Especificidad", 2]), 0.9480)
  expect_true(is.na(r["LR+", 1]))
  expect_equal(r4(r["LR-", 1]), 0.1667)
  expect_true(all(is.na(r["OR diagnostico", ])))
  expect_equal(r4(r["Youden (J)", 1]), 0.8333)
})

test_that("FN = 0: Se = 1, LR- = 0 y DOR NA con aviso", {
  w <- capture_warnings(r <- calcular(20, 5, 0, 75))
  expect_match(w, "DOR", all = FALSE)
  expect_equal(r4(r["Sensibilidad", 1]), 1)
  expect_equal(r4(r["LR-", 1]), 0)
  expect_true(is.na(r["OR diagnostico", 1]))
})

test_that("VP = 0: DOR = 0 sin IC", {
  w <- capture_warnings(r <- calcular(0, 10, 5, 85))
  expect_match(w, "DOR = 0", all = FALSE)
  expect_equal(r4(r["OR diagnostico", 1]), 0)
  expect_true(all(is.na(r["OR diagnostico", 2:3])))
})

test_that("sin enfermos (VP + FN = 0): Se, LR, DOR y J en NA", {
  w <- capture_warnings(r <- calcular(0, 10, 0, 90))
  expect_match(w, "Sensibilidad", all = FALSE)
  expect_true(all(is.na(r[c("Sensibilidad", "LR+", "LR-",
                            "OR diagnostico", "Youden (J)"), 1])))
  expect_equal(r4(r["Especificidad", 1]), 0.9)
})

test_that("sin sanos (FP + VN = 0): Sp en NA", {
  w <- capture_warnings(r <- calcular(10, 0, 5, 0))
  expect_match(w, "Especificidad", all = FALSE)
  expect_true(is.na(r["Especificidad", 1]))
  expect_equal(r4(r["Sensibilidad", 1]), 0.6667)
})

test_that("sin positivos o sin negativos: VPP o VPN en NA", {
  w <- capture_warnings(r <- calcular(0, 0, 5, 95))
  expect_match(w, "VPP", all = FALSE)
  expect_true(is.na(r["VPP", 1]))
  w <- capture_warnings(r <- calcular(5, 95, 0, 0))
  expect_match(w, "VPN", all = FALSE)
  expect_true(is.na(r["VPN", 1]))
})

test_that("los IC de Wilson nunca se salen de [0, 1]", {
  r <- suppressWarnings(calcular(25, 0, 5, 70))
  ic <- r[c("Sensibilidad", "Especificidad", "VPP", "VPN"), 2:3]
  expect_true(all(ic >= 0 & ic <= 1))
})
