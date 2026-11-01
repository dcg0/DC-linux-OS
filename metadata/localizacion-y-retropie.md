# Fuentes consultadas: español y RetroPie

## Firefox

La política empresarial `RequestedLocales` permite indicar locales solicitados en orden de preferencia; la documentación dice que activa el paquete de idioma correspondiente. Se configurará `es-MX` y luego `es-ES` como alternativa, sin afirmar que exista el paquete de idioma para el binario Firefox personalizado de esta imagen.

Fuente oficial: [Mozilla Firefox Policy Templates — RequestedLocales](https://mozilla.github.io/policy-templates/).

## RetroPie

El instalador oficial `RetroPie-Setup` se distribuye desde el repositorio `RetroPie/RetroPie-Setup` en GitHub. La guía oficial de Debian/Ubuntu describe una instalación desde código fuente en Ubuntu x86 y distribuciones basadas en Debian, con `git`, `dialog`, `unzip` y `xmlstarlet`; el repositorio actual describe PC con Ubuntu como plataforma. Las fuentes no certifican específicamente MX Linux 25/Debian 13 x86_64. Por ello el complemento descarga el repositorio oficial y ofrece abrir su configurador interactivo, con aviso de compatibilidad y sin prometer una instalación exitosa. No incluye ROMs ni BIOS.

Fuentes oficiales:
- [RetroPie Docs — Debian/Ubuntu](https://retropie.org.uk/docs/Debian/)
- [RetroPie-Setup en GitHub](https://github.com/RetroPie/RetroPie-Setup)
