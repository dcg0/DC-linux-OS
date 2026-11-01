# Complemento de aplicaciones de DC-Linux

Este complemento es para **después de instalar DC-Linux en el equipo**. No funciona en la sesión Live. Al abrirlo, primero muestra la lista; no instala nada sin confirmación explícita. APT utiliza los repositorios firmados que ya tiene configurados la distribución y `sudo` solicita la autorización habitual.

## Aplicaciones disponibles

- **LibreOffice**: Writer, Calc, Impress y Draw; traducción y ayuda en español.
- **Thunderbird**: cliente de correo con el paquete de idioma español de México.
- **Java JDK**: versión predeterminada disponible en MX/Debian.
- **VLC**: reproductor multimedia y paquete de traducciones.
- **RetroPie-Setup**: se descarga desde el repositorio oficial solo después de una confirmación aparte; su configurador es interactivo.

Las cuatro primeras aplicaciones se instalan desde APT. El complemento verifica que cada paquete tenga una versión candidata antes de iniciar la instalación y no intenta instalar un subconjunto incompleto. Para esas aplicaciones se recomienda disponer de al menos 4 GB libres y conexión a Internet.

## RetroPie: fuente y límites

El complemento puede clonar `https://github.com/RetroPie/RetroPie-Setup.git` y abrir el configurador oficial con autorización administrativa. La guía oficial describe Ubuntu y distribuciones basadas en Debian, pero **no certifica específicamente MX Linux 25/Debian 13**; la instalación puede fallar o requerir una compilación prolongada. No se incluyen ROMs ni BIOS.

Fuentes: [RetroPie Debian/Ubuntu](https://retropie.org.uk/docs/Debian/) y [repositorio oficial](https://github.com/RetroPie/RetroPie-Setup).

## Uso

Después de instalar, el aviso de primer inicio ofrece el botón «Descargar e instalar». Si lo cierras, abre «Complemento de aplicaciones» desde el menú o ejecuta en una terminal:

```bash
/usr/local/bin/dc-linux-completar-sistema
```

Si descargaste `dc-linux-complemento-es.tar.gz` fuera de la ISO, extrae el archivo y ejecuta `bash completar-sistema-es.sh` desde esa carpeta.

No lo ejecutes como `root` ni desde una sesión Live.
