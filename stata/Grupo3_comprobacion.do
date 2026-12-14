* =====================================================================
* Grupo3_comprobacion.do  --  Comprobacion reproducible de la implementacion en Stata
* Practica II (Temas 9 y 10) - Software para la Gestion de Bases de Datos
* ---------------------------------------------------------------------
* Script AUTONOMO: no necesita ningun otro archivo. Ejecutar de una vez:
*   do Grupo3_comprobacion.do
*
* Que hace (por bloques):
*   1. Instala el comando epi2x2 desde GitHub (sesion limpia) con net install.
*   2. Caso clinico comun (VP=11, FP=34, FN=2, VN=294) con comprobacion de r().
*   3. Error controlado (para la captura de pantalla).
*   4. Contraste EXTERNO con comandos nativos de Stata: cii proportions, wilson
*      (Se, Sp, VPP, VPN) y cci, woolf (OR).
*   5. Bateria de 28 escenarios (caso comun, casos limite, errores) contra una
*      tabla de referencia incrustada, a 4 decimales. La MISMA tabla esta
*      incrustada en GrupoX_comprobacion.R, lo que demuestra la equivalencia
*      R-Stata.
*   6. Resumen. Deja el log Grupo3_comprobacion.log en el directorio actual.
* Requiere Stata 14 o superior y conexion a Internet (para net install).
* =====================================================================
version 14
clear all
set more off
set linesize 100

*--- PARAMETROS ------------------------------------------------------
local INSTALAR 1     // 1 = instalar desde GitHub; 0 = usar el comando ya instalado
local URL "https://raw.githubusercontent.com/maripr05-cloud/epi2x2/main/stata/"
local CMD "epi2x2"
*---------------------------------------------------------------------

capture log close _all
capture noisily log using "Grupo3_comprobacion.log", replace text
di as text "Stata " c(stata_version) "   fecha: " c(current_date)

global NOK 0
global NFAIL 0
capture program drop _chk
program define _chk
    args desc ok
    if `ok' == 1 {
        global NOK = $NOK + 1
        di as result "PASS  " as text "`desc'"
    }
    else {
        global NFAIL = $NFAIL + 1
        di as error "FAIL  `desc'"
    }
end

*=====================================================================
* 1. Instalacion desde GitHub (sesion limpia)
*=====================================================================
di as text _n "{hline 70}" _n "1. Instalacion desde GitHub" _n "{hline 70}"
if `INSTALAR' == 1 {
    capture ado uninstall `CMD'
    capture noisily which `CMD'          // debe decir que NO existe (sesion limpia)
    capture noisily net install `CMD', from("`URL'") replace
}
capture which `CMD'
local ok = (_rc == 0)
_chk "el comando `CMD' esta instalado" `ok'
if `ok' == 0 {
    di as error "No se pudo instalar `CMD'. Comprobar la URL del repositorio y la conexion a Internet."
    capture log close
    exit 111
}
which `CMD'

*=====================================================================
* 2. Caso clinico comun: VP=11, FP=34, FN=2, VN=294
*=====================================================================
di as text _n "{hline 70}" _n "2. Caso clinico comun" _n "{hline 70}"
`CMD' 11 34 2 294

local ok = reldif(r(se),     0.846153846) < 1e-7 & reldif(r(se_lb),  0.577653690) < 1e-7 & reldif(r(se_ub), 0.95674182) < 1e-7
_chk "Sensibilidad e IC (valores de referencia)" `ok'
local ok = reldif(r(sp),     0.896341463) < 1e-7 & reldif(r(sp_lb),  0.858637871) < 1e-7 & reldif(r(sp_ub), 0.92486881) < 1e-7
_chk "Especificidad e IC" `ok'
local ok = reldif(r(ppv),    0.244444444) < 1e-7 & reldif(r(ppv_lb), 0.142354794) < 1e-7 & reldif(r(ppv_ub), 0.38673380) < 1e-7
_chk "VPP e IC" `ok'
local ok = reldif(r(npv),    0.993243243) < 1e-7 & reldif(r(npv_lb), 0.975702890) < 1e-7 & reldif(r(npv_ub), 0.99814509) < 1e-7
_chk "VPN e IC" `ok'
local ok = reldif(r(lrp),    8.162895928) < 1e-7 & reldif(r(lrp_lb), 5.506338352) < 1e-7 & reldif(r(lrp_ub), 12.10112159) < 1e-7
_chk "LR+ e IC (Katz)" `ok'
local ok = reldif(r(lrn),    0.171637886) < 1e-7 & reldif(r(lrn_lb), 0.047942853) < 1e-7 & reldif(r(lrn_ub), 0.61447248) < 1e-7
_chk "LR- e IC (Katz)" `ok'
local ok = reldif(r(dor),   47.558823529) < 1e-7 & reldif(r(dor_lb), 10.115455409) < 1e-7 & reldif(r(dor_ub), 223.60255708) < 1e-7
_chk "OR diagnostico e IC (Woolf)" `ok'
local ok = reldif(r(youden), 0.742495310) < 1e-7
_chk "Indice de Youden" `ok'
local ok = (r(level) == 95) & (r(tp) == 11) & (r(fp) == 34) & (r(fn) == 2) & (r(tn) == 294)
_chk "resultados recuperables en r(): nivel y recuentos" `ok'

*=====================================================================
* 3. Error controlado
*=====================================================================
di as text _n "{hline 70}" _n "3. Error controlado: recuento negativo" _n "{hline 70}"
capture noisily `CMD' -1 5 5 5
local rc = _rc
di as text "Codigo de retorno: `rc'"
local ok = (`rc' == 198)
_chk "recuento negativo -> error controlado (rc 198)" `ok'

*=====================================================================
* 4. Contraste externo con comandos nativos de Stata
*=====================================================================
di as text _n "{hline 70}" _n "4. Contraste externo: cii proportions (Wilson) y cci (Woolf)" _n "{hline 70}"
quietly `CMD' 11 34 2 294
foreach k in se_lb se_ub sp_lb sp_ub ppv_lb ppv_ub npv_lb npv_ub dor dor_lb dor_ub {
    local e_`k' = r(`k')
}
foreach par in "13 11 se" "328 294 sp" "45 11 ppv" "296 294 npv" {
    tokenize `par'
    capture quietly cii proportions `1' `2', wilson
    if _rc capture quietly cii `1' `2', wilson
    if _rc {
        di as text "(cii no disponible: se omite el contraste de `3')"
    }
    else {
        local ok = reldif(r(lb), `e_`3'_lb') < 1e-6 & reldif(r(ub), `e_`3'_ub') < 1e-6
        _chk "`3': IC de Wilson = cii proportions, wilson" `ok'
    }
}
capture quietly cci 11 34 2 294, woolf
if _rc {
    di as text "(cci no disponible: se omite el contraste del OR)"
}
else {
    local ok = reldif(r(or), `e_dor') < 1e-6 & reldif(r(lb_or), `e_dor_lb') < 1e-6 & reldif(r(ub_or), `e_dor_ub') < 1e-6
    _chk "OR e IC de Woolf = cci, woolf" `ok'
}

*=====================================================================
* 5. Bateria de 28 escenarios contra la tabla de referencia
*=====================================================================
di as text _n "{hline 70}" _n "5. Bateria de escenarios (caso comun, casos limite, errores)" _n "{hline 70}"
clear
quietly input str30 id str12 vp str12 fp str12 fn str12 vn double conf double hal str5 estado double se double se_lb double se_ub double sp double sp_lb double sp_ub double ppv double ppv_lb double ppv_ub double npv double npv_lb double npv_ub double lrp double lrp_lb double lrp_ub double lrn double lrn_lb double lrn_ub double dor double dor_lb double dor_ub double youden
    "E01_caso_comun" "11" "34" "2" "294" 95 0 "ok" 0.846153846154 0.577653689805 0.956741821642 0.896341463415 0.858637871428 0.924868809516 0.244444444444 0.142354794338 0.38673380057 0.993243243243 0.97570288964 0.998145093719 8.1628959276 5.5063383517 12.1011215928 0.171637885924 0.0479428532393 0.614472479084 47.5588235294 10.1154554091 223.60255708 0.742495309568
    "E02_perfecta" "50" "0" "0" "50" 95 0 "ok" 1 0.928652400867 1 1 0.928652400867 1 1 0.928652400867 1 1 0.928652400867 1 . . . 0 . . . . . 1
    "E03_vp_cero" "0" "10" "5" "20" 95 0 "ok" 0 2.77555756156e-17 0.434482464783 0.666666666667 0.487800516445 0.807695019163 0 2.77555756156e-17 0.277532799863 0.8 0.608690496305 0.911394153132 0 . . 1.5 1.16466657662 1.93188337775 0 . . -0.333333333333
    "E04_fp_cero" "15" "0" "5" "30" 95 0 "ok" 0.75 0.531299122381 0.888138298592 1 0.886486606826 1 1 0.796116698964 1 0.857142857143 0.706244459134 0.937397689206 . . . 0.25 0.117022957176 0.534083238947 . . . 0.75
    "E05_fn_cero" "15" "5" "0" "30" 95 0 "ok" 1 0.796116698964 1 0.857142857143 0.706244459134 0.937397689206 0.75 0.531299122381 0.888138298592 1 0.886486606826 1 7 3.10933215846 15.7590111004 0 . . . . . 0.857142857143
    "E06_vn_cero" "15" "5" "5" "0" 95 0 "ok" 0.75 0.531299122381 0.888138298592 0 2.77555756156e-17 0.434482464783 0.75 0.531299122381 0.888138298592 0 2.77555756156e-17 0.434482464783 0.75 0.582333288312 0.965941688875 . . . 0 . . -0.25
    "E07_sin_enfermos" "0" "10" "0" "20" 95 0 "ok" . . . 0.666666666667 0.487800516445 0.807695019163 0 2.77555756156e-17 0.277532799863 1 0.838874841947 1 . . . . . . . . . .
    "E08_sin_sanos" "10" "0" "5" "0" 95 0 "ok" 0.666666666667 0.417135477385 0.848236755603 . . . 1 0.722467200137 1 0 2.77555756156e-17 0.434482464783 . . . . . . . . . .
    "E09_sin_positivos" "0" "0" "5" "20" 95 0 "ok" 0 2.77555756156e-17 0.434482464783 1 0.838874841947 1 . . . 0.8 0.608690496305 0.911394153132 . . . 1 1 1 . . . 0
    "E10_sin_negativos" "10" "5" "0" "0" 95 0 "ok" 1 0.722467200137 1 0 2.77555756156e-17 0.434482464783 0.666666666667 0.417135477385 0.848236755603 . . . 1 1 1 . . . . . . 0
    "E11_una_celda" "5" "0" "0" "0" 95 0 "ok" 1 0.565517535217 1 . . . 1 0.565517535217 1 . . . . . . . . . . . . .
    "E12_haldane_perfecta" "50" "0" "0" "50" 95 1 "ok" 1 0.928652400867 1 1 0.928652400867 1 1 0.928652400867 1 1 0.928652400867 1 101 6.40320366838 1593.10878246 0.00990099009901 0.000627703525966 0.156171824572 10201 198.532989027 524146.64943 1
    "E13_haldane_vp_cero" "0" "10" "5" "20" 95 1 "ok" 0 2.77555756156e-17 0.434482464783 0.666666666667 0.487800516445 0.807695019163 0 2.77555756156e-17 0.277532799863 0.8 0.608690496305 0.911394153132 0.246031746032 0.0165512059289 3.65723321402 1.38617886179 0.977978835854 1.96475809744 0.177489177489 0.00893368067283 3.5262518641 -0.333333333333
    "E14_haldane_sin_ceros" "11" "34" "2" "294" 95 1 "ok" 0.846153846154 0.577653689805 0.956741821642 0.896341463415 0.858637871428 0.924868809516 0.244444444444 0.142354794338 0.38673380057 0.993243243243 0.97570288964 0.998145093719 8.1628959276 5.5063383517 12.1011215928 0.171637885924 0.0479428532393 0.614472479084 47.5588235294 10.1154554091 223.60255708 0.742495309568
    "E15_nivel_90" "11" "34" "2" "294" 90 0 "ok" 0.846153846154 0.625336513402 0.947709559553 0.896341463415 0.865338352588 0.920859535976 0.244444444444 0.155571849891 0.362303886665 0.993243243243 0.97978981319 0.997761512519 8.1628959276 5.86613663556 11.3589017891 0.171637885924 0.0588538149999 0.500554872855 47.5588235294 12.9737270947 174.34016293 0.742495309568
    "E16_nivel_99" "11" "34" "2" "294" 99 0 "ok" 0.846153846154 0.489036472352 0.969331105684 0.896341463415 0.844848543943 0.932117644105 0.244444444444 0.119768913045 0.434795896531 0.993243243243 0.966179268488 0.998679719288 8.1628959276 4.86560283079 13.6946792087 0.171637885924 0.0321128796061 0.917375341162 47.5588235294 6.21942941548 363.673505141 0.742495309568
    "E17_conteos_grandes" "500000" "200000" "100000" "900000" 95 0 "ok" 0.833333333333 0.832388211695 0.834274186711 0.818181818182 0.817459939723 0.818901474317 0.714285714286 0.713226259508 0.715342817163 0.9 0.899410473349 0.900586453496 4.58333333333 4.56447713679 4.60226742623 0.203703703704 0.202540609316 0.20487347719 22.5 22.3131069378 22.6884584658 0.651515151515
    "E18_conteos_minimos" "1" "1" "1" "1" 95 0 "ok" 0.5 0.0945312057342 0.905468794266 0.5 0.0945312057342 0.905468794266 0.5 0.0945312057342 0.905468794266 0.5 0.0945312057342 0.905468794266 1 0.140863494093 7.09907138423 1 0.140863494093 7.09907138423 1 0.0198425239681 50.3968145184 0
    "E19_notacion_cientifica" "1e3" "5" "5" "5" 95 0 "ok" 0.995024875622 0.988406739268 0.997873108076 0.5 0.236593090513 0.763406909487 0.995024875622 0.988406739268 0.997873108076 0.5 0.236593090513 0.763406909487 1.99004975124 1.07073913369 3.69865813979 0.00995024875622 0.00340710458936 0.0290591168289 200 43.7666086778 913.938758528 0.495024875622
    "E20_todo_cero" "0" "0" "0" "0" 95 0 "error" . . . . . . . . . . . . . . . . . . . . . .
    "E21_negativo" "-1" "5" "5" "5" 95 0 "error" . . . . . . . . . . . . . . . . . . . . . .
    "E22_no_entero" "2.5" "3" "4" "5" 95 0 "error" . . . . . . . . . . . . . . . . . . . . . .
    "E23_texto" "abc" "3" "4" "5" 95 0 "error" . . . . . . . . . . . . . . . . . . . . . .
    "E24_NA" "NA" "3" "4" "5" 95 0 "error" . . . . . . . . . . . . . . . . . . . . . .
    "E25_Inf" "Inf" "3" "4" "5" 95 0 "error" . . . . . . . . . . . . . . . . . . . . . .
    "E26_falta_argumento" "1" "2" "3" "" 95 0 "error" . . . . . . . . . . . . . . . . . . . . . .
    "E27_nivel_invalido" "11" "34" "2" "294" 150 0 "error" . . . . . . . . . . . . . . . . . . . . . .
    "E28_nivel_fraccion" "11" "34" "2" "294" 0.95 0 "error" . . . . . . . . . . . . . . . . . . . . . .
end

local vars "se se_lb se_ub sp sp_lb sp_ub ppv ppv_lb ppv_ub npv npv_lb npv_ub lrp lrp_lb lrp_ub lrn lrn_lb lrn_ub dor dor_lb dor_ub youden"
local N = _N
forvalues i = 1/`N' {
    local id = id[`i']
    local args ""
    foreach v in vp fp fn vn {
        local x = `v'[`i']
        if `"`x'"' != "" local args `args' `x'
    }
    local opts level(`=conf[`i']')
    if hal[`i'] == 1 local opts `opts' haldane
    local est = estado[`i']
    capture quietly `CMD' `args', `opts'
    local rc = _rc
    if "`est'" == "error" {
        local ok = (`rc' == 198)
        _chk "`id': error controlado (rc 198)" `ok'
    }
    else {
        local ok = (`rc' == 0)
        _chk "`id': se ejecuta sin error" `ok'
        if `rc' == 0 {
            local bad 0
            foreach v of local vars {
                local obs = r(`v')
                local esp = `v'[`i']
                if round(`obs', 1e-4) != round(`esp', 1e-4) local bad = `bad' + 1
            }
            local ok = (`bad' == 0)
            _chk "`id': 22 valores = referencia (4 decimales)" `ok'
        }
    }
}

*=====================================================================
* 6. Resumen
*=====================================================================
di as text _n "{hline 70}" _n "RESUMEN" _n "{hline 70}"
local total = $NOK + $NFAIL
di as text "Comprobaciones: " as result `total' as text "   correctas: " as result $NOK as text "   fallidas: " as result $NFAIL
if $NFAIL > 0 {
    di as error "Hay comprobaciones fallidas: revisar las lineas FAIL."
}
else {
    di as result "TODO CORRECTO"
}
capture log close
if $NFAIL > 0 exit 9
