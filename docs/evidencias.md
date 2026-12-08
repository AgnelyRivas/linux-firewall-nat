# Evidencias del laboratorio

Todas las imágenes son capturas reales de la práctica. Las franjas opacas cubren información privada en los píxeles finales; los recortes excluyen zonas no necesarias. Las capturas de DNS muestran los fragmentos de comando y resumen separados por una franja. No se han recreado salidas de terminal.

| Evidencia | Qué demuestra |
| --- | --- |
| [01 · Estado UFW](../capturas/01-ufw-estado.png) | Cortafuegos activo; permisos para SSH y HTTPS. |
| [02 · Políticas](../capturas/02-iptables-politicas.png) | INPUT y FORWARD DROP, OUTPUT ACCEPT. |
| [03 · Puertos](../capturas/03-iptables-puertos.png) | Reglas de aceptación de los puertos estándar. |
| [04 · Adaptador exterior](../capturas/04-adaptador-exterior.png) | Adaptador puente; se excluye el dispositivo físico. |
| [05 · Adaptador cliente](../capturas/05-adaptador-cliente.png) | Red interna intnet. |
| [05b · Adaptador interno servidor](../capturas/05b-adaptador-interno-servidor.png) | Servidor en la misma red interna. |
| [06 · Red del servidor](../capturas/06-red-servidor.png) | Interfaz interna y rutas, con IP externas ocultas. |
| [07 · Red del cliente](../capturas/07-red-cliente.png) | IP, DNS, gateway y rutas; muestra que hay alternativas. |
| [08 · Reenvío IPv4](../capturas/08-reenvio-ipv4.png) | Cambio de 0 a 1. |
| [09 · NAT y UFW](../capturas/09-nat-y-ufw.png) | MASQUERADE, permiso de reenvío y primeros contadores. |
| [10 · Ping IP](../capturas/10-ping-ip.png) | Conectividad general del cliente, no prueba exclusiva del NAT. |
| [11 · Ping DNS](../capturas/11-ping-dns.png) | Resolución de nombre y 9 respuestas. |
| [12 · Navegador](../capturas/12-navegador.png) | Página pública abierta en el cliente. No prueba la ruta. |
| [13 · Contadores NAT](../capturas/13-contadores-nat.png) | 315 paquetes coincidentes. |
| [14 · Contadores FORWARD](../capturas/14-contadores-forward.png) | Aumento en los saltos a las cadenas UFW. |
| [15 · Persistencia IPv4](../capturas/15-persistencia-ipv4.png) | Valor guardado en configuración local de sysctl. |
| [16 · Persistencia NAT](../capturas/16-persistencia-nat.png) | Fragmento en before.rules. |
| [17 · Validación](../capturas/17-validacion-sintaxis.png) | Comando de comprobación de sintaxis, sin error visible. |
| [18 · Recarga](../capturas/18-recarga-ufw.png) | UFW recargado. |
| [19 · Duplicado](../capturas/19-nat-duplicada.png) | Dos reglas NAT equivalentes. |
| [20 · Eliminación](../capturas/20-eliminar-duplicada.png) | Comando histórico; no reutilizar ese índice sin verificar. |
| [21 · NAT única](../capturas/21-nat-unica.png) | Una regla después de la retirada. |
| [22 · IPv4 antes del reinicio](../capturas/22-ipv4-antes-reinicio.png) | Valor 1 antes de reiniciar. |
| [23 · Reinicio](../capturas/23-reinicio.png) | Reinicio del servidor y desconexión SSH esperada. |
| [24 · Persistencia](../capturas/24-persistencia-confirmada.png) | Reenvío activo y regla NAT después del reinicio. |
| [25 · Ruta alternativa](../capturas/25-ruta-alternativa-cliente.png) | El destino de prueba utiliza un adaptador NAT VirtualBox adicional. |
| [26 · Ruta de prueba](../capturas/26-ruta-prueba.png) | Ruta explícita por el servidor. |
| [27 · Ping fallido](../capturas/27-ping-fallido.png) | Pérdida del 100 % al utilizar la ruta explícita. |
| [28 · Salida exterior fallida](../capturas/28-salida-exterior-fallida.png) | Ping ligado a la interfaz exterior prevista sin respuestas. |
| [29 · Conectividad restaurada](../capturas/29-conectividad-restaurada.png) | Cuatro respuestas de DNS/ICMP tras restaurar la ruta anterior. |
| [30 · Permisos](../capturas/30-permisos-validacion.png) | Fallo de permisos en la redirección y solución. |
| [31 · NetworkManager](../capturas/31-configuracion-networkmanager.png) | Modificación de IP, gateway y DNS; activación del perfil. |
| [32 · Ubuntu Server](../capturas/32-identificacion-ubuntu-server.png) | Paquete ubuntu-server instalado; ubuntu-desktop no encontrado. |
| [33 · Salida alternativa servidor](../capturas/33-salida-alternativa-servidor.png) | La otra interfaz del servidor sí obtenía respuestas. |
| [34 · Puerta de enlace exterior](../capturas/34-puerta-enlace-exterior.png) | Cuatro respuestas de la puerta de enlace local, sin mostrar su IP. |

**Procedencia:** evidencias 01–24 del PDF de entrega (24 imágenes); 05b y 25–34 de las capturas adicionales de la conversación. Se omiten duplicados, imágenes de configuración preliminar que no añaden resultados, pantallas de administración SSH con identificadores de acceso y pantallas del equipo físico o de recuperación de la VM.
