{smcl}
{* *! version 1.0.0  12dec2026}{...}
{vieweralsosee "[R] ci" "help ci"}{...}
{vieweralsosee "[R] cc" "help cc"}{...}
{vieweralsosee "[R] roctab" "help roctab"}{...}
{viewerjumpto "Sintaxis" "epi2x2##syntax"}{...}
{viewerjumpto "Descripcion" "epi2x2##description"}{...}
{viewerjumpto "Opciones" "epi2x2##options"}{...}
{viewerjumpto "Interpretacion" "epi2x2##remarks"}{...}
{viewerjumpto "Metodos" "epi2x2##methods"}{...}
{viewerjumpto "Casos limite" "epi2x2##edge"}{...}
{viewerjumpto "Ejemplos" "epi2x2##examples"}{...}
{viewerjumpto "Resultados almacenados" "epi2x2##results"}{...}
{viewerjumpto "Equivalencia con R" "epi2x2##rtwin"}{...}
{viewerjumpto "Referencias" "epi2x2##references"}{...}
{title:Titulo}

{p2colset 5 16 18 2}{...}
{p2col:{hi:epi2x2} {hline 2}}Indicadores de rendimiento diagnostico y asociacion a partir de una tabla 2x2{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Sintaxis}

{p 8 16 2}
{cmd:epi2x2} {it:vp fp fn vn} [{cmd:,} {it:opciones}]

{synoptset 16 tabbed}{...}
{synopthdr}
{synoptline}
{synopt:{opt l:evel(#)}}nivel de confianza en porcentaje; por defecto {cmd:level(95)}{p_end}
{synopt:{opt hal:dane}}correccion de Haldane-Anscombe para LR+, LR- y OR{p_end}
{synoptline}
{p2colreset}{...}

{pstd}
Los cuatro argumentos son los recuentos de la tabla 2x2 y se escriben
{bf:siempre en este orden}:

{p2colset 9 18 20 2}{...}
{p2col:{it:vp}}verdaderos positivos: prueba positiva y enfermo (T+ y D+){p_end}
{p2col:{it:fp}}falsos positivos: prueba positiva y sano (T+ y D-){p_end}
{p2col:{it:fn}}falsos negativos: prueba negativa y enfermo (T- y D+){p_end}
{p2col:{it:vn}}verdaderos negativos: prueba negativa y sano (T- y D-){p_end}
{p2colreset}{...}

{pstd}
Deben ser numeros enteros no negativos. No se aceptan variables ni
expresiones; si se admite notacion cientifica (por ejemplo, {cmd:1e3}).


{marker description}{...}
{title:Descripcion}

{pstd}
{cmd:epi2x2} evalua una prueba diagnostica comparando su resultado con la
condicion real de enfermedad. Recibe los cuatro recuentos de la tabla de
contingencia{p_end}

{col 31}Enfermo (D+){col 47}Sano (D-)
{col 9}Prueba positiva (T+){col 31}     VP{col 47}     FP
{col 9}Prueba negativa (T-){col 31}     FN{col 47}     VN

{pstd}
y calcula, con intervalos de confianza cuando corresponde:

{phang2}o {bf:sensibilidad} y {bf:especificidad};{p_end}
{phang2}o {bf:valor predictivo positivo} (VPP) y {bf:negativo} (VPN);{p_end}
{phang2}o {bf:razones de verosimilitud} positiva (LR+) y negativa (LR-);{p_end}
{phang2}o {bf:odds ratio diagnostico} (OR);{p_end}
{phang2}o {bf:indice de Youden} (J), solo estimacion puntual.{p_end}

{pstd}
El comando valida los argumentos, trata de forma explicita los casos limite
(ver {help epi2x2##edge:Casos limite}), muestra una tabla de resultados y
guarda todo en {cmd:r()} para poder usarlo en otros comandos o scripts. Tiene un
gemelo en R con los mismos procedimientos (ver
{help epi2x2##rtwin:Equivalencia con R}).


{marker options}{...}
{title:Opciones}

{phang}
{opt level(#)} fija el nivel de confianza, en porcentaje, entre 10 y 99.99. Por
defecto es 95; el comando {bf:no} usa {cmd:c(level)}, de modo que el resultado no
depende de la configuracion de la sesion. En R equivale a
{cmd:conf.level = #/100}.

{phang}
{opt haldane} si alguna de las cuatro celdas es 0, suma 0.5 a las cuatro celdas
antes de calcular LR+, LR- y OR (y sus intervalos). No afecta a sensibilidad,
especificidad, VPP, VPN ni Youden, que usan siempre los recuentos originales.
Si no hay celdas a cero, la opcion no tiene efecto ({cmd:r(haldane_applied)}
valdra 0).


{marker remarks}{...}
{title:Guia de interpretacion}

{phang}{bf:Sensibilidad} = P(T+ | D+): proporcion de enfermos con prueba
positiva. {bf:Especificidad} = P(T- | D-): proporcion de sanos con prueba
negativa. Son propiedades de la prueba y no dependen de la prevalencia.{p_end}

{phang}{bf:VPP} = P(D+ | T+) y {bf:VPN} = P(D- | T-): probabilidad de enfermedad
(o de su ausencia) dado el resultado de la prueba. {bf:Si dependen de la
prevalencia} de la muestra: no son extrapolables a poblaciones con otra
prevalencia.{p_end}

{phang}{bf:LR+} indica cuantas veces es mas probable un resultado positivo en
un enfermo que en un sano; {bf:LR-}, cuantas veces es mas probable un
negativo en un enfermo que en un sano. Valores de LR+ muy superiores a 1 y de
LR- muy inferiores a 1 indican una prueba util; 1 indica una prueba sin valor
diagnostico.{p_end}

{phang}{bf:OR diagnostico} = LR+ / LR-: resume en un solo numero la
asociacion entre prueba y enfermedad; 1 significa ausencia de asociacion.{p_end}

{phang}{bf:Youden J} = Se + Sp - 1, entre -1 y 1; 0 equivale a una prueba
sin capacidad discriminante y 1 a una prueba perfecta.{p_end}


{marker methods}{...}
{title:Metodos}

{pstd}
Sea n1 = VP+FN (enfermos), n0 = FP+VN (sanos) y z el cuantil normal
1-(1-nivel)/2.

{phang}
{bf:Sensibilidad} = VP/n1; {bf:especificidad} = VN/n0; {bf:VPP} = VP/(VP+FP);
{bf:VPN} = VN/(FN+VN). Intervalo de {bf:Wilson} (score, sin correccion de
continuidad): centro = (p + z^2/2n)/(1 + z^2/n) y semiamplitud =
z*sqrt(p(1-p)/n + z^2/4n^2)/(1 + z^2/n), acotado a [0,1]. Se eligio porque
tiene mejor cobertura que el intervalo de Wald, no degenera cuando p = 0 o 1 y
es una formula cerrada identica en R y en Stata.

{phang}
{bf:LR+} = Se/(1-Sp) y {bf:LR-} = (1-Se)/Sp. Intervalo de {bf:Katz} en escala
logaritmica: exp(ln LR +/- z*EE), con EE = sqrt(1/VP - 1/n1 + 1/FP - 1/n0) para
LR+ y EE = sqrt(1/FN - 1/n1 + 1/VN - 1/n0) para LR-.

{phang}
{bf:OR diagnostico} = (VP*VN)/(FP*FN). Intervalo de {bf:Woolf}: exp(ln OR +/-
z*EE), con EE = sqrt(1/VP + 1/FP + 1/FN + 1/VN).

{phang}
{bf:Indice de Youden} J = Se + Sp - 1 (solo estimacion puntual).


{marker edge}{...}
{title:Validacion de argumentos y casos limite}

{pstd}
{bf:Errores.} El comando se detiene con codigo de retorno 198, muestra un
mensaje explicativo y no devuelve resultados cuando:

{phang2}o el numero de argumentos es distinto de cuatro;{p_end}
{phang2}o algun argumento no es numerico o es un valor perdido ({cmd:.}, {cmd:NA}, {cmd:Inf});{p_end}
{phang2}o algun recuento es negativo o no es entero;{p_end}
{phang2}o la tabla esta vacia (los cuatro recuentos suman 0);{p_end}
{phang2}o {cmd:level()} esta fuera del rango 10 a 99.99.{p_end}

{pstd}
{bf:Resultados no definidos.} Si un denominador es 0 el indicador se devuelve
como valor perdido ({cmd:.}) y se muestra un aviso; nunca se devuelve infinito:

{phang2}o VP+FN = 0 (no hay enfermos): sensibilidad, Youden y sus intervalos.{p_end}
{phang2}o FP+VN = 0 (no hay sanos): especificidad, Youden y sus intervalos.{p_end}
{phang2}o VP+FP = 0: VPP. FN+VN = 0: VPN.{p_end}
{phang2}o FP = 0: LR+ y OR. VN = 0: LR-. FN = 0: OR.{p_end}
{phang2}o Si el estimador existe pero alguna celda necesaria vale 0 (por
ejemplo VP = 0 en LR+), el intervalo, que se calcula en escala logaritmica, no
es calculable y queda como {cmd:.}.{p_end}

{pstd}
Con {opt haldane} y alguna celda a cero se aplica la correccion de
Haldane-Anscombe a LR+, LR- y OR, que pasan a estar definidos.


{marker examples}{...}
{title:Ejemplos}

{pstd}{bf:1. Caso clinico comun} (VP=11, FP=34, FN=2, VN=294){p_end}
{phang2}{cmd:. }{stata "epi2x2 11 34 2 294"}{p_end}

{pstd}Valores esperados (95%):{p_end}

{col 9}{ul:Indicador}{col 28}{ul:Estimador}{col 40}{ul:IC inf}{col 52}{ul:IC sup}
{col 9}Sensibilidad{col 28}0.8462{col 40}0.5777{col 52}0.9567
{col 9}Especificidad{col 28}0.8963{col 40}0.8586{col 52}0.9249
{col 9}VPP{col 28}0.2444{col 40}0.1424{col 52}0.3867
{col 9}VPN{col 28}0.9932{col 40}0.9757{col 52}0.9981
{col 9}LR+{col 28}8.1629{col 40}5.5063{col 52}12.1011
{col 9}LR-{col 28}0.1716{col 40}0.0479{col 52}0.6145
{col 9}OR diagnostico{col 28}47.5588{col 40}10.1155{col 52}223.6026
{col 9}Youden (J){col 28}0.7425

{pstd}{bf:2. Recuperar y reutilizar los resultados}{p_end}
{phang2}{cmd:. }{stata "display r(se)"}{p_end}
{phang2}{cmd:. }{stata "display r(se_lb)"}{p_end}
{phang2}{cmd:. }{stata "return list"}{p_end}

{pstd}{bf:3. Otro nivel de confianza}{p_end}
{phang2}{cmd:. }{stata "epi2x2 11 34 2 294, level(90)"}{p_end}

{pstd}{bf:4. Celdas a cero y correccion de Haldane-Anscombe}{p_end}
{phang2}{cmd:. }{stata "epi2x2 50 0 0 50"}{p_end}
{phang2}{cmd:. }{stata "epi2x2 50 0 0 50, haldane"}{p_end}

{pstd}{bf:5. Error controlado} (recuento negativo; el codigo de retorno es 198){p_end}
{phang2}{cmd:. }{stata "capture noisily epi2x2 -1 5 5 5"}{p_end}
{phang2}{cmd:. }{stata "display _rc"}{p_end}


{marker results}{...}
{title:Resultados almacenados}

{pstd}
{cmd:epi2x2} guarda lo siguiente en {cmd:r()}. Los indicadores no definidos
se guardan como valor perdido ({cmd:.}).

{synoptset 20 tabbed}{...}
{p2col 5 20 24 2: Escalares}{p_end}
{synopt:{cmd:r(tp)}}VP{p_end}
{synopt:{cmd:r(fp)}}FP{p_end}
{synopt:{cmd:r(fn)}}FN{p_end}
{synopt:{cmd:r(tn)}}VN{p_end}
{synopt:{cmd:r(level)}}nivel de confianza (%){p_end}
{synopt:{cmd:r(haldane)}}1 si se pidio {opt haldane}{p_end}
{synopt:{cmd:r(haldane_applied)}}1 si se aplico la correccion{p_end}
{synopt:{cmd:r(se)}}sensibilidad{p_end}
{synopt:{cmd:r(se_lb)}, {cmd:r(se_ub)}}limites inferior y superior del IC{p_end}
{synopt:{cmd:r(sp)}}especificidad{p_end}
{synopt:{cmd:r(sp_lb)}, {cmd:r(sp_ub)}}limites del IC de la especificidad{p_end}
{synopt:{cmd:r(ppv)}}valor predictivo positivo{p_end}
{synopt:{cmd:r(ppv_lb)}, {cmd:r(ppv_ub)}}limites del IC del VPP{p_end}
{synopt:{cmd:r(npv)}}valor predictivo negativo{p_end}
{synopt:{cmd:r(npv_lb)}, {cmd:r(npv_ub)}}limites del IC del VPN{p_end}
{synopt:{cmd:r(lrp)}}razon de verosimilitud positiva{p_end}
{synopt:{cmd:r(lrp_lb)}, {cmd:r(lrp_ub)}}limites del IC de LR+{p_end}
{synopt:{cmd:r(lrn)}}razon de verosimilitud negativa{p_end}
{synopt:{cmd:r(lrn_lb)}, {cmd:r(lrn_ub)}}limites del IC de LR-{p_end}
{synopt:{cmd:r(dor)}}odds ratio diagnostico{p_end}
{synopt:{cmd:r(dor_lb)}, {cmd:r(dor_ub)}}limites del IC del OR{p_end}
{synopt:{cmd:r(youden)}}indice de Youden{p_end}

{p2col 5 20 24 2: Macros}{p_end}
{synopt:{cmd:r(cmd)}}{cmd:epi2x2}{p_end}
{p2colreset}{...}


{marker rtwin}{...}
{title:Equivalencia con R}

{pstd}
El repositorio incluye un paquete de R con el mismo nombre que usa los mismos
procedimientos (Wilson, Katz, Woolf), los mismos criterios de validacion y los
mismos tratamientos de casos limite. Las estimaciones y los limites de los
intervalos coinciden hasta el cuarto decimal con los de este comando.

{phang2}R: {cmd:epi2x2::epi2x2(vp = 11, fp = 34, fn = 2, vn = 294)}{p_end}
{phang2}Stata: {cmd:epi2x2 11 34 2 294}{p_end}

{pstd}
Correspondencias: {cmd:level(95)} equivale a {cmd:conf.level = 0.95}; los
resultados no definidos son {cmd:.} en Stata y {cmd:NA} en R.


{marker references}{...}
{title:Referencias}

{phang}Wilson EB (1927). Probable inference, the law of succession, and
statistical inference. {it:Journal of the American Statistical Association}
22: 209-212.{p_end}
{phang}Newcombe RG (1998). Two-sided confidence intervals for the single
proportion: comparison of seven methods. {it:Statistics in Medicine} 17:
857-872.{p_end}
{phang}Katz D, Baptista J, Azen SP, Pike MC (1978). Obtaining confidence
intervals for the risk ratio in cohort studies. {it:Biometrics} 34:
469-474.{p_end}
{phang}Woolf B (1955). On estimating the relation between blood group and
disease. {it:Annals of Human Genetics} 19: 251-253.{p_end}
{phang}Deeks JJ, Altman DG (2004). Diagnostic tests 4: likelihood ratios.
{it:BMJ} 329: 168-169.{p_end}
{phang}Glas AS, Lijmer JG, Prins MH, Bonsel GJ, Bossuyt PMM (2003). The
diagnostic odds ratio: a single indicator of test performance. {it:Journal of
Clinical Epidemiology} 56: 1129-1135.{p_end}
{phang}Youden WJ (1950). Index for rating diagnostic tests. {it:Cancer} 3:
32-35.{p_end}


{title:Autores}

{pstd}Nombre1 Apellido1 y Nombre2 Apellido2. Practica II, Software para la
Gestion de Bases de Datos (Temas 9 y 10).{p_end}
{pstd}Repositorio y seguimiento de incidencias:
https://github.com/maripr05-cloud/epi2x2.git{p_end}


{title:Vease tambien}

{psee}Ayuda en linea: {helpb ci}, {helpb cc}, {helpb roctab}{p_end}
