# CHAOS;CHILD ES v1.0.1

Actualización no oficial para Steam en Windows. Requiere Committee of Zero 2.2.0.

## Cambios desde v1.0.0

### Traducción y revisión
- Se modificaron 335 líneas en 58 scripts respecto al ZIP publicado. Se revisaron el prólogo, la apertura del capítulo 1, los diálogos de rutas, los TIPS y las etiquetas de sistema, hablantes, guardado, capítulos, mapa, logros y reproductor musical.
- Se corrigieron formulaciones, puntuación, concordancia y terminología del glosario, incluidos «delirio», «normi», «del lado equivocado», nombres de casos y títulos. Se conservaron las intervenciones en inglés que forman parte del diálogo.
- La cobertura sigue en 46.446 de 46.541 ranuras. Las 95 restantes son datos técnicos o vacíos clasificados. Hay 1.862 entradas revisadas contextualmente y 44.584 en borrador.
- Se abreviaron las 16 etiquetas de capítulo a «Cap.» para evitar el hueco observado al guardar y cargar. También se ajustó el avance de «í» en la fuente.

### Gráficos
- Cambiaron 167 recursos respecto a v1.0.0. Se ampliaron las traducciones de pantallas de escritorio y foros, noticias, chats, vídeos y sus controles, notas, carteles, señales, tablones y páginas de escenas.
- Se tradujo el lema de la pantalla de título en ambas variantes de `title_bg.dds`, conservando el logotipo.
- El paquete final contiene 183 recursos modificados respecto a CoZ, 56 intactos y uno añadido. El catálogo incluye 2.081 entradas en 184 recursos.

### Instalación y comprobaciones
- Se mantienen los subtítulos españoles de 75 eventos en ocho archivos y la instalación diferencial sobre CoZ 2.2.0. Los archivos de subtítulos no cambiaron respecto a v1.0.0.
- Se ampliaron las pruebas del instalador para detectar bibliotecas Steam secundarias. Pasaron 17 pruebas de pytest, 27 unitarias y las pruebas de instalación, actualización, recuperación, restauración y compatibilidad.
- Se verificaron la reconstrucción diferencial, el CRC del ZIP y los 14 archivos y respaldos de una instalación Steam. La QA visual completa dentro del juego sigue pendiente.

### Inventario de cambios respecto a v1.0.0

<details><summary>Scripts con líneas modificadas</summary>

- `_system.scx` — 18
- `_tips.scx` — 3
- `cc_01_01.scx` — 15
- `cc_01_02.scx` — 22
- `cc_01_03.scx` — 81
- `cc_01_04.scx` — 7
- `cc_01_08.scx` — 2
- `cc_01_09.scx` — 1
- `cc_01_10.scx` — 4
- `cc_01_14.scx` — 3
- `cc_02_02.scx` — 3
- `cc_02_06.scx` — 1
- `cc_02_08.scx` — 6
- `cc_02_10.scx` — 1
- `cc_02_12.scx` — 1
- `cc_03_02b.scx` — 3
- `cc_03_08.scx` — 1
- `cc_07_06.scx` — 2
- `cc_07_10.scx` — 1
- `cc_08_06.scx` — 2
- `cc_09_02.scx` — 1
- `cc_09_05.scx` — 1
- `cc_09_08.scx` — 1
- `cc_10_01.scx` — 12
- `cc_10_02.scx` — 1
- `cc_11_05.scx` — 1
- `cc_11_11.scx` — 6
- `cc_ah_01.scx` — 6
- `cc_ah_03.scx` — 5
- `cc_ah_05.scx` — 1
- `cc_ah_06.scx` — 1
- `cc_ah_07.scx` — 1
- `cc_ah_08.scx` — 8
- `cc_ah_24.scx` — 2
- `cc_kh_04.scx` — 1
- `cc_kh_08.scx` — 1
- `cc_kn_07.scx` — 2
- `cc_kn_08.scx` — 18
- `cc_kn_12.scx` — 2
- `cc_kn_13.scx` — 1
- `cc_kn_14.scx` — 2
- `cc_kn_15.scx` — 3
- `cc_kn_18.scx` — 1
- `cc_kn_19.scx` — 1
- `cc_tr_01.scx` — 1
- `cc_tr_03.scx` — 1
- `cc_tr_08.scx` — 2
- `cc_tr_10.scx` — 3
- `cc_tr_12.scx` — 5
- `cc_uk_02.scx` — 1
- `cc_uk_04.scx` — 2
- `cc_uk_05.scx` — 7
- `cc_uk_06.scx` — 20
- `cc_uk_07.scx` — 20
- `cc_uk_08.scx` — 10
- `cc_uk_09.scx` — 5
- `cc_uk_10.scx` — 1
- `clrflg.scx` — 1

</details>

<details><summary>Recursos gráficos modificados</summary>

- `CC_HANA_001.png`
- `CC_HANA_002.png`
- `CC_HANA_003.png`
- `CC_HANA_004.png`
- `CC_HANA_005.png`
- `CC_HANA_006.png`
- `CC_HANA_007.png`
- `CC_HANA_008_A.png`
- `CC_HANA_008_B.png`
- `CC_HANA_009_A.png`
- `CC_HANA_009_B.png`
- `bg0201aa2.png`
- `bg0202aa.png`
- `bg0202aa2.png`
- `bg0202aa3.png`
- `bg0202na.png`
- `bg0205aa2.png`
- `bg0209aa.png`
- `bg0209ac.png`
- `bg0209ea.png`
- `bg0209na1.png`
- `bg0502aa.png`
- `bg0502na.png`
- `bg0504na.png`
- `bg0504na1.png`
- `bg0504na2.png`
- `bg0509na.png`
- `bg0509na1.png`
- `bg0601aa.png`
- `bg0601ar.png`
- `bg0601ea.png`
- `bg0601na.png`
- `bg0604aa.png`
- `bg0604ea.png`
- `bg0604na.png`
- `cc_eff019a.png`
- `cc_eff019b.png`
- `cc_eff019c.png`
- `cc_ibg042a.png`
- `cc_ibg047a.png`
- `cc_ibg048b.png`
- `cc_ibg054a.png`
- `cc_ibg055a.png`
- `cc_ibg058a_a.png`
- `cc_ibg058a_b.png`
- `cc_ibg058a_c.png`
- `cc_ibg058a_d.png`
- `cc_ibg058a_e.png`
- `cc_ibg060a.png`
- `cc_ibg079a.png`
- `cc_ibg081a.png`
- `cc_ibg082a.png`
- `cc_ibg087a.png`
- `cc_ibg092a.png`
- `cc_ibg100a.png`
- `cc_ibg123a.png`
- `cc_ibg130a.png`
- `cc_ibg130b.png`
- `cc_ibg130c.png`
- `cc_ibg130d.png`
- `cc_ibg130e.png`
- `cc_ibg130f.png`
- `cc_ibg139a.png`
- `cc_ibg139b.png`
- `cc_ibg206b.png`
- `cc_ibgupmovie_001_a.png`
- `cc_ibgupmovie_001_b.png`
- `cc_ibgupmovie_001_c.png`
- `cc_ibgupmovie_001_d.png`
- `cc_ibgupmovie_001_e.png`
- `cc_ibgupmovie_001_f.png`
- `cc_ibgupmovie_002_a.png`
- `cc_ibgupmovie_002_b.png`
- `cc_ibgupmovie_003_a.png`
- `cc_ibgupmovie_003_b.png`
- `cc_ibgupmovie_003_c.png`
- `cc_ibgupmovie_003_d.png`
- `cc_ibgupmovie_003_e.png`
- `cc_ibgupmovie_004_a.png`
- `cc_ibgupmovie_004_b.png`
- `cc_ibgupmovie_005_a.png`
- `cc_ibgupmovie_005_b.png`
- `cc_ibgupmovie_005_c.png`
- `cc_ibgupmovie_005_d.png`
- `cc_ibgupmovie_006_a.png`
- `cc_ibgupmovie_007_a.png`
- `cc_ibgupmovie_008_a.png`
- `cc_ibgupmovie_009_a.png`
- `cc_ibgupmovie_009_b.png`
- `cc_ibgupmovie_009_c.png`
- `cc_ibgupmovie_009_d.png`
- `cc_ibgupmovie_009_e.png`
- `cc_ibgupmovie_009_f.png`
- `cc_ibgupmovie_010_a.png`
- `cc_ibgupmovie_011_a.png`
- `cc_ibgupmovie_011_b.png`
- `cc_ibgupmovie_011_c.png`
- `cc_ibgupmovie_011_d.png`
- `cc_ibgupmovie_012_a.png`
- `cc_ibgupmovie_013_a.png`
- `cc_ibgupmovie_013_b.png`
- `cc_ibgupmovie_013_c.png`
- `cc_ibgupmovie_013_d.png`
- `cc_ibgupmovie_013_e.png`
- `cc_pbg001a.png`
- `cc_pbg001b.png`
- `cc_pbg001c.png`
- `cc_pbg001d.png`
- `cc_pbg002a.png`
- `cc_pbg002b.png`
- `cc_pbg003a.png`
- `cc_pbg003b.png`
- `cc_pbg005aa.png`
- `cc_pbg005ab.png`
- `cc_pbg005ba.png`
- `cc_pbg005bb.png`
- `cc_pbg005ca.png`
- `cc_pbg005cb.png`
- `cc_pbg005da.png`
- `cc_pbg005db.png`
- `cc_pbg005ea.png`
- `cc_pbg005eb.png`
- `cc_pbg005fa.png`
- `cc_pbg005fb.png`
- `cc_pbg006a.png`
- `cc_pbg007a.png`
- `cc_pbg008ab.png`
- `cc_pbg014ab.png`
- `cc_pbg016a.png`
- `cc_pbg020a.png`
- `cc_pbg020b.png`
- `cc_pbg020c.png`
- `cc_pbg020d.png`
- `cc_pbg020e.png`
- `cc_pbg029a.png`
- `cc_pbg030a.png`
- `cc_pbg030b.png`
- `cc_pbg030c.png`
- `cc_pbg031a.png`
- `cc_pbg031b.png`
- `cc_pbg032a.png`
- `cc_pbg032b.png`
- `cc_pbg032c.png`
- `cc_pbg037a.png`
- `cc_pbg037ab.png`
- `cc_pbg038a.png`
- `cc_pbg039a.png`
- `cc_pbg039b.png`
- `cc_pbg039c.png`
- `cc_pbg039d.png`
- `cc_pbg042a.png`
- `cc_pbg043a.png`
- `cc_pbg043b.png`
- `cc_pbg045a.png`
- `cc_pbg046a.png`
- `cc_pbg046b.png`
- `cc_pbg047a.png`
- `cc_pbg048a.png`
- `cc_pbg049a.png`
- `cc_pbg050aa.png`
- `cc_pbg050ab.png`
- `config.dds`
- `ev_zzz007b.png`
- `ev_zzz012d.png`
- `help01.dds`
- `menuchip.dds`
- `title_bg.dds`

</details>

## Instalación

1. Instala [Committee of Zero 2.2.0](https://sonome.dareno.me/projects/chaoschild-steam.html) y cierra el juego.
2. Descarga y extrae `CHAOS-CHILD-ES-v1.0.1-Windows.zip`.
3. Abre `Instalar.cmd`, confirma la carpeta de Steam y pulsa **Instalar**.
4. Para actualizar o desinstalar, usa los lanzadores del ZIP con el mismo usuario de Windows. Se conservan las partidas.

SHA-256 `e269330b2f5493e43ca155ee29440cd365e37dff222ddaf1cffc6b26020d1837`

Consulta [derechos y créditos](https://github.com/rubocopter/chaos-child-steam-es/blob/main/DERECHOS_Y_REUTILIZACION.md).
