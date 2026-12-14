# =====================================================================
# Grupo3_comprobacion.R  --  Comprobacion reproducible en R
# Practica II (Temas 9 y 10) - Software para la Gestion de Bases de Datos
# ---------------------------------------------------------------------
# Script AUTONOMO: equivale a Grupo3_comprobacion.do (misma tabla de
# referencia de 28 escenarios, demostrando la equivalencia exacta R-Stata).
#
# Ejecucion desde la raiz del repositorio:
#   source("pruebas/Grupo3_comprobacion.R")
# =====================================================================

# --- PARAMETROS ------------------------------------------------------
INSTALAR <- TRUE                       # TRUE = instalar desde GitHub; FALSE = usar instalado
REPO     <- "maripr05-cloud/epi2x2"
# ---------------------------------------------------------------------

NOK   <- 0L
NFAIL <- 0L

chk <- function(desc, ok) {
  if (isTRUE(ok)) {
    NOK <<- NOK + 1L
    cat(sprintf("PASS  %s\n", desc))
  } else {
    NFAIL <<- NFAIL + 1L
    cat(sprintf("FAIL  %s\n", desc))
  }
}

reldif <- function(a, b) {
  if (is.na(a) && is.na(b)) return(0)
  if (is.na(a) || is.na(b)) return(Inf)
  abs(a - b) / (abs(b) + 1)
}

cat("R version:", R.version.string, "  fecha:", format(Sys.Date()), "\n")

# =====================================================================
# 1. Instalacion desde GitHub (sesion limpia)
# =====================================================================
cat("\n", strrep("-", 70), "\n1. Instalacion desde GitHub\n", strrep("-", 70), "\n", sep = "")
if (isTRUE(INSTALAR)) {
  if ("package:epi2x2" %in% search()) detach("package:epi2x2", unload = TRUE)
  if ("epi2x2" %in% rownames(installed.packages())) remove.packages("epi2x2")
  if (!requireNamespace("remotes", quietly = TRUE)) install.packages("remotes")
  remotes::install_github(REPO, upgrade = "never", quiet = TRUE)
}

ok_inst <- requireNamespace("epi2x2", quietly = TRUE)
chk("el paquete epi2x2 esta instalado", ok_inst)
if (!ok_inst) stop("No se pudo instalar epi2x2 desde GitHub.", call. = FALSE)
library(epi2x2)

# =====================================================================
# 2. Caso clinico comun: VP=11, FP=34, FN=2, VN=294
# =====================================================================
cat("\n", strrep("-", 70), "\n2. Caso clinico comun\n", strrep("-", 70), "\n", sep = "")
res_comun <- epi2x2(VP = 11, FP = 34, FN = 2, VN = 294)

chk("Sensibilidad e IC (valores de referencia)",
    reldif(res_comun["Sensibilidad", 1], 0.846153846) < 1e-7 &&
    reldif(res_comun["Sensibilidad", 2], 0.577653690) < 1e-7 &&
    reldif(res_comun["Sensibilidad", 3], 0.95674182)  < 1e-7)
chk("Especificidad e IC",
    reldif(res_comun["Especificidad", 1], 0.896341463) < 1e-7 &&
    reldif(res_comun["Especificidad", 2], 0.858637871) < 1e-7 &&
    reldif(res_comun["Especificidad", 3], 0.92486881)  < 1e-7)
chk("VPP e IC",
    reldif(res_comun["VPP", 1], 0.244444444) < 1e-7 &&
    reldif(res_comun["VPP", 2], 0.142354794) < 1e-7 &&
    reldif(res_comun["VPP", 3], 0.38673380)  < 1e-7)
chk("VPN e IC",
    reldif(res_comun["VPN", 1], 0.993243243) < 1e-7 &&
    reldif(res_comun["VPN", 2], 0.975702890) < 1e-7 &&
    reldif(res_comun["VPN", 3], 0.99814509)  < 1e-7)
chk("LR+ e IC (Katz)",
    reldif(res_comun["LR+", 1], 8.162895928)  < 1e-7 &&
    reldif(res_comun["LR+", 2], 5.506338352)  < 1e-7 &&
    reldif(res_comun["LR+", 3], 12.10112159)  < 1e-7)
chk("LR- e IC (Katz)",
    reldif(res_comun["LR-", 1], 0.171637886) < 1e-7 &&
    reldif(res_comun["LR-", 2], 0.047942853) < 1e-7 &&
    reldif(res_comun["LR-", 3], 0.61447248)  < 1e-7)
chk("OR diagnostico e IC (Woolf)",
    reldif(res_comun["OR diagnostico", 1], 47.558823529)  < 1e-7 &&
    reldif(res_comun["OR diagnostico", 2], 10.115455409)  < 1e-7 &&
    reldif(res_comun["OR diagnostico", 3], 223.60255708)  < 1e-7)
chk("Indice de Youden",
    reldif(res_comun["Indice de Youden (J)", 1], 0.742495310) < 1e-7)
chk("atributos recuperables: nivel y recuentos",
    identical(attr(res_comun, "nivel"), 0.95) &&
    identical(unname(attr(res_comun, "counts")), c(11, 34, 2, 294)))

# =====================================================================
# 3. Error controlado
# =====================================================================
cat("\n", strrep("-", 70), "\n3. Error controlado: recuento negativo\n", strrep("-", 70), "\n", sep = "")
err_msg <- tryCatch(
  { epi2x2(-1, 5, 5, 5); NULL },
  error = function(e) conditionMessage(e)
)
cat("Mensaje de error:", err_msg, "\n")
chk("recuento negativo -> error controlado", !is.null(err_msg) && grepl("negativo", err_msg))

# =====================================================================
# 4. Contraste externo con stats::prop.test (Wilson)
# =====================================================================
cat("\n", strrep("-", 70), "\n4. Contraste externo: stats::prop.test (Wilson)\n", strrep("-", 70), "\n", sep = "")
pares <- list(
  se  = list(row = "Sensibilidad",  x = 11,  n = 13),
  sp  = list(row = "Especificidad", x = 294, n = 328),
  ppv = list(row = "VPP",           x = 11,  n = 45),
  npv = list(row = "VPN",           x = 294, n = 296)
)
for (k in names(pares)) {
  ic_ext <- as.numeric(stats::prop.test(pares[[k]]$x, pares[[k]]$n, correct = FALSE)$conf.int)
  ok_ext <- reldif(ic_ext[1], res_comun[pares[[k]]$row, 2]) < 1e-6 &&
            reldif(ic_ext[2], res_comun[pares[[k]]$row, 3]) < 1e-6
  chk(sprintf("%s: IC de Wilson = stats::prop.test(..., correct = FALSE)", k), ok_ext)
}

# =====================================================================
# 5. Bateria de 28 escenarios contra la tabla de referencia (compartida con Stata)
# =====================================================================
cat("\n", strrep("-", 70), "\n5. Bateria de 28 escenarios (caso comun, casos limite, errores)\n", strrep("-", 70), "\n", sep = "")

escenarios_ref <- list(
  list(id = "E01_caso_comun", vp = "11", fp = "34", fn = "2", vn = "294", nivel = 0.95, haldane = FALSE, estado = "ok", ref = c(0.846153846154, 0.577653689805, 0.956741821642, 0.896341463415, 0.858637871428, 0.924868809516, 0.244444444444, 0.142354794338, 0.38673380057, 0.993243243243, 0.97570288964, 0.998145093719, 8.1628959276, 5.5063383517, 12.1011215928, 0.171637885924, 0.0479428532393, 0.614472479084, 47.5588235294, 10.1154554091, 223.60255708, 0.742495309568)),
  list(id = "E02_perfecta", vp = "50", fp = "0", fn = "0", vn = "50", nivel = 0.95, haldane = FALSE, estado = "ok", ref = c(1, 0.928652400867, 1, 1, 0.928652400867, 1, 1, 0.928652400867, 1, 1, 0.928652400867, 1, NA_real_, NA_real_, NA_real_, 0, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, 1)),
  list(id = "E03_vp_cero", vp = "0", fp = "10", fn = "5", vn = "20", nivel = 0.95, haldane = FALSE, estado = "ok", ref = c(0, 2.77555756156e-17, 0.434482464783, 0.666666666667, 0.487800516445, 0.807695019163, 0, 2.77555756156e-17, 0.277532799863, 0.8, 0.608690496305, 0.911394153132, 0, NA_real_, NA_real_, 1.5, 1.16466657662, 1.93188337775, 0, NA_real_, NA_real_, -0.333333333333)),
  list(id = "E04_fp_cero", vp = "15", fp = "0", fn = "5", vn = "30", nivel = 0.95, haldane = FALSE, estado = "ok", ref = c(0.75, 0.531299122381, 0.888138298592, 1, 0.886486606826, 1, 1, 0.796116698964, 1, 0.857142857143, 0.706244459134, 0.937397689206, NA_real_, NA_real_, NA_real_, 0.25, 0.117022957176, 0.534083238947, NA_real_, NA_real_, NA_real_, 0.75)),
  list(id = "E05_fn_cero", vp = "15", fp = "5", fn = "0", vn = "30", nivel = 0.95, haldane = FALSE, estado = "ok", ref = c(1, 0.796116698964, 1, 0.857142857143, 0.706244459134, 0.937397689206, 0.75, 0.531299122381, 0.888138298592, 1, 0.886486606826, 1, 7, 3.10933215846, 15.7590111004, 0, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, 0.857142857143)),
  list(id = "E06_vn_cero", vp = "15", fp = "5", fn = "5", vn = "0", nivel = 0.95, haldane = FALSE, estado = "ok", ref = c(0.75, 0.531299122381, 0.888138298592, 0, 2.77555756156e-17, 0.434482464783, 0.75, 0.531299122381, 0.888138298592, 0, 2.77555756156e-17, 0.434482464783, 0.75, 0.582333288312, 0.965941688875, NA_real_, NA_real_, NA_real_, 0, NA_real_, NA_real_, -0.25)),
  list(id = "E07_sin_enfermos", vp = "0", fp = "10", fn = "0", vn = "20", nivel = 0.95, haldane = FALSE, estado = "ok", ref = c(NA_real_, NA_real_, NA_real_, 0.666666666667, 0.487800516445, 0.807695019163, 0, 2.77555756156e-17, 0.277532799863, 1, 0.838874841947, 1, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_)),
  list(id = "E08_sin_sanos", vp = "10", fp = "0", fn = "5", vn = "0", nivel = 0.95, haldane = FALSE, estado = "ok", ref = c(0.666666666667, 0.417135477385, 0.848236755603, NA_real_, NA_real_, NA_real_, 1, 0.722467200137, 1, 0, 2.77555756156e-17, 0.434482464783, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_)),
  list(id = "E09_sin_positivos", vp = "0", fp = "0", fn = "5", vn = "20", nivel = 0.95, haldane = FALSE, estado = "ok", ref = c(0, 2.77555756156e-17, 0.434482464783, 1, 0.838874841947, 1, NA_real_, NA_real_, NA_real_, 0.8, 0.608690496305, 0.911394153132, NA_real_, NA_real_, NA_real_, 1, 1, 1, NA_real_, NA_real_, NA_real_, 0)),
  list(id = "E10_sin_negativos", vp = "10", fp = "5", fn = "0", vn = "0", nivel = 0.95, haldane = FALSE, estado = "ok", ref = c(1, 0.722467200137, 1, 0, 2.77555756156e-17, 0.434482464783, 0.666666666667, 0.417135477385, 0.848236755603, NA_real_, NA_real_, NA_real_, 1, 1, 1, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, 0)),
  list(id = "E11_una_celda", vp = "5", fp = "0", fn = "0", vn = "0", nivel = 0.95, haldane = FALSE, estado = "ok", ref = c(1, 0.565517535217, 1, NA_real_, NA_real_, NA_real_, 1, 0.565517535217, 1, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_)),
  list(id = "E12_haldane_perfecta", vp = "50", fp = "0", fn = "0", vn = "50", nivel = 0.95, haldane = TRUE, estado = "ok", ref = c(1, 0.928652400867, 1, 1, 0.928652400867, 1, 1, 0.928652400867, 1, 1, 0.928652400867, 1, 101, 6.40320366838, 1593.10878246, 0.00990099009901, 0.000627703525966, 0.156171824572, 10201, 198.532989027, 524146.64943, 1)),
  list(id = "E13_haldane_vp_cero", vp = "0", fp = "10", fn = "5", vn = "20", nivel = 0.95, haldane = TRUE, estado = "ok", ref = c(0, 2.77555756156e-17, 0.434482464783, 0.666666666667, 0.487800516445, 0.807695019163, 0, 2.77555756156e-17, 0.277532799863, 0.8, 0.608690496305, 0.911394153132, 0.246031746032, 0.0165512059289, 3.65723321402, 1.38617886179, 0.977978835854, 1.96475809744, 0.177489177489, 0.00893368067283, 3.5262518641, -0.333333333333)),
  list(id = "E14_haldane_sin_ceros", vp = "11", fp = "34", fn = "2", vn = "294", nivel = 0.95, haldane = TRUE, estado = "ok", ref = c(0.846153846154, 0.577653689805, 0.956741821642, 0.896341463415, 0.858637871428, 0.924868809516, 0.244444444444, 0.142354794338, 0.38673380057, 0.993243243243, 0.97570288964, 0.998145093719, 8.1628959276, 5.5063383517, 12.1011215928, 0.171637885924, 0.0479428532393, 0.614472479084, 47.5588235294, 10.1154554091, 223.60255708, 0.742495309568)),
  list(id = "E15_nivel_90", vp = "11", fp = "34", fn = "2", vn = "294", nivel = 0.9, haldane = FALSE, estado = "ok", ref = c(0.846153846154, 0.625336513402, 0.947709559553, 0.896341463415, 0.865338352588, 0.920859535976, 0.244444444444, 0.155571849891, 0.362303886665, 0.993243243243, 0.97978981319, 0.997761512519, 8.1628959276, 5.86613663556, 11.3589017891, 0.171637885924, 0.0588538149999, 0.500554872855, 47.5588235294, 12.9737270947, 174.34016293, 0.742495309568)),
  list(id = "E16_nivel_99", vp = "11", fp = "34", fn = "2", vn = "294", nivel = 0.99, haldane = FALSE, estado = "ok", ref = c(0.846153846154, 0.489036472352, 0.969331105684, 0.896341463415, 0.844848543943, 0.932117644105, 0.244444444444, 0.119768913045, 0.434795896531, 0.993243243243, 0.966179268488, 0.998679719288, 8.1628959276, 4.86560283079, 13.6946792087, 0.171637885924, 0.0321128796061, 0.917375341162, 47.5588235294, 6.21942941548, 363.673505141, 0.742495309568)),
  list(id = "E17_conteos_grandes", vp = "500000", fp = "200000", fn = "100000", vn = "900000", nivel = 0.95, haldane = FALSE, estado = "ok", ref = c(0.833333333333, 0.832388211695, 0.834274186711, 0.818181818182, 0.817459939723, 0.818901474317, 0.714285714286, 0.713226259508, 0.715342817163, 0.9, 0.899410473349, 0.900586453496, 4.58333333333, 4.56447713679, 4.60226742623, 0.203703703704, 0.202540609316, 0.20487347719, 22.5, 22.3131069378, 22.6884584658, 0.651515151515)),
  list(id = "E18_conteos_minimos", vp = "1", fp = "1", fn = "1", vn = "1", nivel = 0.95, haldane = FALSE, estado = "ok", ref = c(0.5, 0.0945312057342, 0.905468794266, 0.5, 0.0945312057342, 0.905468794266, 0.5, 0.0945312057342, 0.905468794266, 0.5, 0.0945312057342, 0.905468794266, 1, 0.140863494093, 7.09907138423, 1, 0.140863494093, 7.09907138423, 1, 0.0198425239681, 50.3968145184, 0)),
  list(id = "E19_notacion_cientifica", vp = "1e3", fp = "5", fn = "5", vn = "5", nivel = 0.95, haldane = FALSE, estado = "ok", ref = c(0.995024875622, 0.988406739268, 0.997873108076, 0.5, 0.236593090513, 0.763406909487, 0.995024875622, 0.988406739268, 0.997873108076, 0.5, 0.236593090513, 0.763406909487, 1.99004975124, 1.07073913369, 3.69865813979, 0.00995024875622, 0.00340710458936, 0.0290591168289, 200, 43.7666086778, 913.938758528, 0.495024875622)),
  list(id = "E20_todo_cero", vp = "0", fp = "0", fn = "0", vn = "0", nivel = 0.95, haldane = FALSE, estado = "error", ref = c(NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_)),
  list(id = "E21_negativo", vp = "-1", fp = "5", fn = "5", vn = "5", nivel = 0.95, haldane = FALSE, estado = "error", ref = c(NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_)),
  list(id = "E22_no_entero", vp = "2.5", fp = "3", fn = "4", vn = "5", nivel = 0.95, haldane = FALSE, estado = "error", ref = c(NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_)),
  list(id = "E23_texto", vp = "abc", fp = "3", fn = "4", vn = "5", nivel = 0.95, haldane = FALSE, estado = "error", ref = c(NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_)),
  list(id = "E24_NA", vp = "NA", fp = "3", fn = "4", vn = "5", nivel = 0.95, haldane = FALSE, estado = "error", ref = c(NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_)),
  list(id = "E25_Inf", vp = "Inf", fp = "3", fn = "4", vn = "5", nivel = 0.95, haldane = FALSE, estado = "error", ref = c(NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_)),
  list(id = "E26_falta_argumento", vp = "1", fp = "2", fn = "3", vn = "", nivel = 0.95, haldane = FALSE, estado = "error", ref = c(NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_)),
  list(id = "E27_nivel_invalido", vp = "11", fp = "34", fn = "2", vn = "294", nivel = 1.5, haldane = FALSE, estado = "error", ref = c(NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_)),
  list(id = "E28_nivel_porcentaje", vp = "11", fp = "34", fn = "2", vn = "294", nivel = 95, haldane = FALSE, estado = "error", ref = c(NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_, NA_real_))
)

parse_arg <- function(x) {
  if (x == "NA")  return(NA_real_)
  if (x == "Inf") return(Inf)
  if (x == "abc") return("abc")
  as.numeric(x)
}

extraer_22 <- function(m) {
  c(
    m["Sensibilidad", ],
    m["Especificidad", ],
    m["VPP", ],
    m["VPN", ],
    m["LR+", ],
    m["LR-", ],
    m["OR diagnostico", ],
    m["Indice de Youden (J)", 1]
  )
}

resultados_csv <- list()
errores_csv    <- list()

for (sc in escenarios_ref) {
  call_args <- list()
  if (sc$vp != "") call_args$VP <- parse_arg(sc$vp)
  if (sc$fp != "") call_args$FP <- parse_arg(sc$fp)
  if (sc$fn != "") call_args$FN <- parse_arg(sc$fn)
  if (sc$vn != "") call_args$VN <- parse_arg(sc$vn)
  call_args$nivel   <- sc$nivel
  call_args$haldane <- sc$haldane

  if (sc$estado == "error") {
    msg <- tryCatch(
      { invisible(utils::capture.output(do.call(epi2x2, call_args))); NULL },
      error = function(e) conditionMessage(e)
    )
    chk(sprintf("%s: error controlado", sc$id), !is.null(msg))
    errores_csv[[length(errores_csv) + 1L]] <- data.frame(
      escenario = sc$id,
      mensaje   = if (is.null(msg)) "SIN ERROR" else msg,
      stringsAsFactors = FALSE
    )
  } else {
    res_sc <- tryCatch(
      suppressWarnings({
        tmp <- NULL
        utils::capture.output(tmp <- do.call(epi2x2, call_args))
        tmp
      }),
      error = function(e) e
    )
    ok_run <- is.matrix(res_sc)
    chk(sprintf("%s: se ejecuta sin error", sc$id), ok_run)
    if (ok_run) {
      obs <- unname(extraer_22(res_sc))
      esp <- sc$ref
      bad <- 0L
      for (j in seq_along(obs)) {
        if (is.na(obs[j]) != is.na(esp[j])) {
          bad <- bad + 1L
        } else if (!is.na(obs[j]) && abs(round(obs[j], 4) - round(esp[j], 4)) > 1e-9) {
          bad <- bad + 1L
        }
      }
      chk(sprintf("%s: 22 valores = referencia (4 decimales)", sc$id), bad == 0L)
      resultados_csv[[length(resultados_csv) + 1L]] <- data.frame(
        escenario = sc$id,
        indicador = rownames(res_sc),
        estimador = round(res_sc[, 1], 4),
        ic_inf    = round(res_sc[, 2], 4),
        ic_sup    = round(res_sc[, 3], 4),
        row.names = NULL,
        stringsAsFactors = FALSE
      )
    }
  }
}

# Exportar tablas resumen CSV
out_dir <- if (dir.exists("pruebas")) "pruebas" else "."
write.csv(do.call(rbind, resultados_csv), file.path(out_dir, "resultados_R.csv"), row.names = FALSE)
write.csv(do.call(rbind, errores_csv),    file.path(out_dir, "errores_R.csv"),    row.names = FALSE)

# =====================================================================
# 6. Resumen
# =====================================================================
cat("\n", strrep("-", 70), "\nRESUMEN\n", strrep("-", 70), "\n", sep = "")
cat(sprintf("Comprobaciones: %d   correctas: %d   fallidas: %d\n", NOK + NFAIL, NOK, NFAIL))
if (NFAIL > 0L) {
  stop("Hay comprobaciones fallidas: revisar las lineas FAIL.", call. = FALSE)
} else {
  cat("TODO CORRECTO\n")
}
