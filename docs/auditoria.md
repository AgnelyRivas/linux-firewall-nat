# Auditoría de publicación

## Alcance

Se contrastaron el enunciado, el PDF de entrega, la versión pública anterior y las capturas recuperadas de la conversación. Se revisaron las 24 imágenes incrustadas en la entrega y 78 capturas distintas de la conversación (algunas son las fuentes de las imágenes del PDF o muestran pasos repetidos). Se conservaron 35 evidencias: las 24 del PDF y 11 adicionales. Se descartaron del repositorio los originales, capturas duplicadas, pantallas de administración SSH y recuperación de la VM que no aportaban evidencias necesarias.

## Privacidad

| Elemento | Tratamiento |
| --- | --- |
| Nombre, curso, datos personales y cuenta de GitHub | Omitidos de la versión técnica. |
| Direcciones domésticas y de administración, router, IPv6 y MAC | Recortadas o cubiertas con píxeles opacos; las direcciones virtuales imprescindibles se conservan. |
| Nombres de usuario/equipo, UUID, huellas SSH y puerto privado de administración | Omitidos o eliminados en las capturas y texto. |
| Dispositivo Wi-Fi del equipo físico, rutas locales, escritorio y fechas | Excluidos de las evidencias. |
| Contraseñas, claves, tokens y credenciales | No se incluyen. |
| Metadatos de imágenes | PNG RGB exportados de nuevo; sin EXIF, XMP, perfiles de texto ni bloques auxiliares. |
| Documentación original | No se incluye ningún PDF original ni captura sin tratar. |
| Scripts | Solo diagnóstico de VM; no contienen conexiones SSH, credenciales, reglas de administración ni operaciones de router. |

Las direcciones de la red interna 172.16.0.0/24 y los nombres de interfaz son reales de la práctica virtual. Las direcciones 10.0.3.2 y 10.0.3.15 que figuran en las capturas corresponden al NAT virtual alternativo de VirtualBox, no a la red doméstica. Se mantienen los destinos públicos de prueba y los puertos estándar necesarios para comprender el ejercicio.

## Verificación técnica y editorial

- Revisión individual de las capturas exportadas y búsqueda auxiliar de datos sensibles por OCR. La revisión visual es fundamental: el OCR no garantiza detectar todos los textos.
- Inspección binaria de los PNG: exclusivamente bloques IHDR, IDAT e IEND. Las zonas eliminadas no están almacenadas como capas, anotaciones ni imágenes subyacentes.
- Búsqueda de patrones sensibles en textos y salidas OCR: direcciones domésticas, MAC, UUID, cuentas, rutas de Windows, identificadores y credenciales conocidos.
- Revisión de vínculos locales y sintaxis Bash de los scripts con `bash -n`. No se ejecutaron los scripts en las máquinas del estudiante ni se alteró su configuración.
- Se corrigió la atribución de las pruebas de conectividad al servidor NAT, se distinguió la autorización de puertos de una publicación real de servicios y se delimitó la comprobación de persistencia a los resultados observados.
- El archivo distribuido no contiene originales, máquinas virtuales, copias de seguridad, historial Git, claves ni configuraciones completas privadas. Sus rutas son relativas y sus fechas de archivo se han normalizado.

## Riesgo residual y recomendaciones

Esta auditoría reduce la exposición de datos, pero no es una certificación de seguridad del entorno doméstico ni garantiza anonimato absoluto. Las pruebas no permiten confirmar que los servicios estén realmente publicados en Internet ni que el NAT funcione de extremo a extremo. El repositorio no pretende hacerlo.

Antes de publicar nuevas evidencias, repite la anonimización y evita subir archivos originales, salidas completas de consola, archivos de configuración de red, claves o discos de VM. Revisa también que tu perfil y correo de commits de GitHub compartan únicamente los datos que deseas hacer públicos. Si alguna información privada ya se publicó en otro repositorio, reemplazar un archivo no elimina sus versiones anteriores del historial; revisa ese repositorio por separado.
