Asunto: Laboratorio: qué descargar antes de la sesión

Buenos días, Pablo:

Te dejamos el aviso para la clase, para que se lo descarguen antes de la sesión. Nos hemos dado cuenta de que en el correo anterior decíamos que los archivos se descargaban desde la sala de espera, y no es así: el enlace de la sala solo sirve para entrar. Los archivos están en el repositorio:

https://github.com/Mar-Torres-Searle/gds-neo4j-pulso

Antes de la sesión, con internet (una sola vez), hace falta Docker y estos pasos dentro de la carpeta `laboratorio`:

- Windows: `powershell -ExecutionPolicy Bypass -File preparar.ps1`
- macOS o Linux: `sh preparar.sh`

Eso descarga solo dos cosas: la imagen de Docker `neo4j:5.26.34-community` y el plugin de Graph Data Science 2.13.15 (63 MB). Después, el laboratorio funciona sin conexión con `docker compose up -d`.

El repositorio incluye también las diapositivas y la comparación de alternativas escrita como ADR.

Muchas gracias. Un saludo,
Gabriel
