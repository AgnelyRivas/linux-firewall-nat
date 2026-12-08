# Linux Firewall & NAT
**Laboratorio de seguridad y administración de redes en Ubuntu · ASIR**

Proyecto práctico de configuración de un cortafuegos Linux con UFW e iptables, reenvío IPv4, traducción de direcciones NAT y control de acceso a servicios. El trabajo se realizó con dos máquinas virtuales en VirtualBox como parte del módulo de Seguridad y Alta Disponibilidad (SAD).

Mi objetivo fue entender cómo un servidor Linux puede actuar como puerta de enlace de una red interna, controlar el tráfico y mantener sus reglas tras un reinicio. Esta versión de portafolio conserva las evidencias reales, anonimizadas, y distingue lo que comprobé de lo que quedó pendiente.

## Tecnologías

- Ubuntu (servidor cortafuegos y cliente de escritorio).
- Oracle VirtualBox: red interna y adaptador puente.
- Netfilter/iptables y UFW: filtrado y NAT.
- NetworkManager, `ip`, `sysctl`, ICMP y DNS.
- SSH para administración del laboratorio y Firefox para las pruebas web.

## Arquitectura

```mermaid
flowchart LR
    C["Cliente Ubuntu<br/>172.16.0.10/24 · enp0s3"]
    I["Red interna intnet<br/>172.16.0.0/24"]
    F["Ubuntu cortafuegos<br/>enp0s8: 172.16.0.1/24<br/>UFW + iptables + NAT"]
    E["Red exterior<br/>enp0s3 · puente"]
    W["Internet"]
    C --- I --- F --- E --- W
```

[Identificación de Ubuntu Server mediante dpkg](capturas/32-identificacion-ubuntu-server.png).

El esquema representa el **camino previsto** del tráfico, no una confirmación de conectividad de extremo a extremo. Se omiten del esquema las interfaces auxiliares y las direcciones privadas de administración. Durante las pruebas existieron adaptadores adicionales en el cliente que proporcionaban rutas alternativas.

| Elemento | Configuración del laboratorio |
| --- | --- |
| Red interna | `intnet`, `172.16.0.0/24` |
| Servidor, interfaz interna | `enp0s8`, `172.16.0.1/24` |
| Servidor, interfaz exterior | `enp0s3`, adaptador puente |
| Cliente, interfaz interna | `enp0s3`, `172.16.0.10/24` |
| Puerta de enlace de la red interna | `172.16.0.1` |
| DNS configurado en el cliente | `1.1.1.1` |

Las direcciones de la tabla pertenecen al laboratorio virtual; no se publican las de la red doméstica. Los nombres de interfaces pueden variar en otra instalación.

[Configuración del adaptador exterior](capturas/04-adaptador-exterior.png) · [Red interna del servidor](capturas/05b-adaptador-interno-servidor.png) · [Red interna del cliente](capturas/05-adaptador-cliente.png)

![Configuración IP del cliente, datos privados ocultos](capturas/07-red-cliente.png)

*La captura conserva la dirección, puerta de enlace y DNS del laboratorio; las rutas alternativas se analizan más abajo.*

Para configurar el cliente utilicé NetworkManager. Modifiqué el perfil de la interfaz interna y lo activé, tras identificarlo correctamente. [Evidencia de la modificación y activación](capturas/31-configuracion-networkmanager.png).

## 1. Cortafuegos y control de servicios

Comprobé primero las reglas existentes del servidor:

```bash
sudo ufw status verbose
sudo iptables -L -n -v
```

| Cadena | Política observada | Función |
| --- | --- | --- |
| INPUT | DROP | Tráfico dirigido al propio servidor. |
| FORWARD | DROP | Tráfico que atraviesa el servidor. |
| OUTPUT | ACCEPT | Tráfico originado por el servidor. |

Una política DROP descarta los paquetes que no coinciden con ninguna regla de aceptación. UFW administra cadenas de filtrado visibles a través de iptables. La política no significa que todo el tráfico se bloquee: se aplican las excepciones configuradas.

![Estado de UFW con identificadores de administración ocultos](capturas/01-ufw-estado.png)

*UFW activo; se observan reglas para 22/TCP (SSH) y 443/TCP (HTTPS). El puerto adicional de administración se ha censurado intencionadamente.*

Las reglas de los puertos estándar SSH y HTTPS ya estaban presentes en la configuración inicial; no se documenta una nueva apertura de esos puertos. La autorización del tráfico HTTPS es un paso del control de publicación de servicios: **abrir un puerto no instala un servicio, no configura TLS ni demuestra que sea accesible desde Internet**. No realicé una publicación hacia Internet mediante DNAT ni una validación de un servidor HTTPS. Sí utilicé SSH para administrar la VM; los detalles de esa conexión no se publican.

Las reglas de entrada observadas permitían origen Anywhere (IPv4 e IPv6). En un entorno real restringiría SSH a redes de gestión autorizadas y verificaría la disponibilidad, autenticación y cifrado de cada servicio. Estas son recomendaciones posteriores, no cambios realizados.

[Políticas de iptables](capturas/02-iptables-politicas.png) · [Reglas de puertos](capturas/03-iptables-puertos.png)

## 2. Reenvío y NAT

El reenvío IPv4 estaba desactivado; lo habilité temporalmente y comprobé el valor:

```bash
sysctl net.ipv4.ip_forward
sudo sysctl -w net.ipv4.ip_forward=1
sysctl net.ipv4.ip_forward
```

![Activación de reenvío IPv4](capturas/08-reenvio-ipv4.png)

A continuación añadí la regla NAT y la excepción de tráfico reenviado a través de UFW:

```bash
sudo iptables -t nat -A POSTROUTING -o enp0s3 -s 172.16.0.0/24 -j MASQUERADE
sudo ufw route allow in on enp0s8 out on enp0s3 from 172.16.0.0/24
```

| Opción | Significado |
| --- | --- |
| `-t nat` | Selecciona la tabla NAT. |
| `-A POSTROUTING` | Añade una regla a la cadena de salida, tras decidir el encaminamiento. |
| `-o enp0s3` | Aplica la regla únicamente por la interfaz exterior indicada. |
| `-s 172.16.0.0/24` | Limita el origen a la red virtual del laboratorio. |
| `-j MASQUERADE` | Traduce la dirección de origen a la de la interfaz de salida. |
| `ufw route allow ...` | Permite tráfico reenviado de la red interna a la interfaz exterior. |

No se conserva una comprobación explícita de la selección de backend de iptables; conviene realizarla antes de reproducir el laboratorio. NAT no sustituye al cortafuegos. El reenvío, las rutas y el filtrado deben funcionar conjuntamente.

![Configuración NAT y permiso FORWARD](capturas/09-nat-y-ufw.png)

*La política de reenvío sigue siendo restrictiva, con una excepción para el tráfico del laboratorio.*

## 3. Pruebas y análisis

| Prueba | Resultado observado |
| --- | --- |
| `ping 8.8.8.8` desde el cliente | 47 de 48 paquetes recibidos (2,08 % de pérdida). |
| `ping google.com` | 9 de 9 recibidos; resolución DNS correcta. |
| Navegación web | Se abrió Google en Firefox. |
| Ruta real hacia 8.8.8.8 | Salía por un adaptador NAT adicional del cliente, no por el cortafuegos. |
| Prueba con ruta explícita por el servidor | 0 de 4 recibidos; Destination Host Unreachable. |
| Salida del servidor por `enp0s3` | 0 de 4 recibidos en la comprobación específica. |
| Tras restaurar la ruta anterior | `ping -c 4 google.com`: 4 de 4 recibidos. |

[Ping IP](capturas/10-ping-ip.png) · [Ping DNS](capturas/11-ping-dns.png) · [Navegación](capturas/12-navegador.png)

### Contadores de tráfico

Consulté los contadores en dos momentos, ambos posteriores a la configuración NAT:

```bash
sudo iptables -t nat -L -n -v
sudo iptables -L FORWARD -n -v
```

| Contador | Primera consulta | Segunda consulta |
| --- | ---: | ---: |
| MASQUERADE | 6 paquetes / 450 bytes | 315 paquetes / 22 906 bytes |
| Salto a ufw-before-forward | 106 paquetes / 8 586 bytes | 1 083 paquetes / 99 367 bytes |
| Política DROP de FORWARD | 65 paquetes / 4 335 bytes | 65 paquetes / 4 335 bytes |

![Contador NAT](capturas/13-contadores-nat.png)
![Contador FORWARD](capturas/14-contadores-forward.png)

*El incremento muestra que las reglas reciben tráfico. La tabla NAT se consulta para los primeros paquetes de conexiones; los contadores no equivalen al total de paquetes transportados. No demuestran por sí solos que el cliente haya navegado a través del servidor.*

## 4. Problemas encontrados y diagnóstico

La conectividad del cliente inicialmente parecía confirmar el funcionamiento de NAT. Al estudiar las rutas, descubrí que el cliente disponía de otra salida a Internet y que esta tenía preferencia frente a la puerta de enlace del laboratorio.

```bash
ip route
ip route get 8.8.8.8
```

![Ruta alternativa real](capturas/25-ruta-alternativa-cliente.png)

Para comprobar específicamente el servidor, añadí temporalmente una ruta al destino de prueba:

```bash
sudo ip route add 8.8.8.8/32 via 172.16.0.1 dev enp0s3
ip route get 8.8.8.8
ping -c 4 8.8.8.8
```

![Ruta explícita de prueba](capturas/26-ruta-prueba.png)

![Fallo de conectividad por la ruta explícita](capturas/27-ping-fallido.png)

El servidor también fallaba al probar su interfaz exterior específica:

```bash
ping -c 4 -I enp0s3 8.8.8.8
```

[Salida exterior fallida](capturas/28-salida-exterior-fallida.png)

La puerta de enlace exterior respondía por la interfaz prevista, pero el acceso al destino público funcionaba por otra interfaz del servidor. [Prueba de puerta de enlace anonimizada](capturas/34-puerta-enlace-exterior.png) · [Prueba de la salida alternativa](capturas/33-salida-alternativa-servidor.png). La causa raíz no quedó confirmada. Se restauró la ruta anterior del cliente, sin modificar la regla NAT original:

```bash
sudo ip route del 8.8.8.8/32 via 172.16.0.1 dev enp0s3
```

La conectividad DNS del cliente volvió a funcionar. [Comprobación tras restaurar](capturas/29-conectividad-restaurada.png). **Quedó pendiente demostrar la navegación exclusivamente a través del servidor NAT.** Para continuar el diagnóstico en otro laboratorio, aislaría las rutas alternativas, verificaría la conectividad WAN del servidor y repetiría las pruebas observando las reglas y el tráfico de ambas interfaces.

## 5. Persistencia tras reiniciar

Para mantener el reenvío, edité `/etc/sysctl.d/99-ip-forward.conf` con:

```ini
net.ipv4.ip_forward=1
```

La configuración NAT se añadió a `/etc/ufw/before.rules`, antes de la tabla de filtrado existente:

```text
*nat
:POSTROUTING ACCEPT [0:0]
-A POSTROUTING -s 172.16.0.0/24 -o enp0s3 -j MASQUERADE
COMMIT
```

Validé la sintaxis y recargué UFW. El primer intento dio un error de permisos por la redirección del shell; lo resolví ejecutándola dentro de un shell con sudo. [Evidencia del error y corrección](capturas/30-permisos-validacion.png):

```bash
sudo sh -c 'iptables-restore --test < /etc/ufw/before.rules'
sudo ufw reload
```

Aparecieron dos reglas MASQUERADE equivalentes (la manual y la persistente). Después de revisar los contadores retiré una de ellas y confirmé que quedaba una sola regla. Finalmente reinicié y comprobé nuevamente:

```bash
sysctl net.ipv4.ip_forward
sudo iptables -t nat -L POSTROUTING -n -v
```

![Verificación después del reinicio](capturas/24-persistencia-confirmada.png)

*El reenvío permaneció en 1 y existía una regla MASQUERADE con 9 paquetes / 761 bytes. No se volvió a verificar explícitamente la excepción FORWARD ni el acceso de extremo a extremo tras reiniciar.*

## 6. Reproducción y archivos

Este repositorio es documentación de un laboratorio, no un instalador para un equipo de producción. Las configuraciones compartidas son fragmentos reales del laboratorio sin datos domésticos. Los scripts de comprobación se prepararon para este portafolio; no son scripts ejecutados durante la actividad original.

- [Comandos, precauciones y guía de reproducción](docs/comandos.md).
- [Índice de evidencias comentadas](docs/evidencias.md): todas las capturas incluidas.
- [Auditoría de privacidad y limitaciones](docs/auditoria.md).
- [Configuración sysctl](config/99-ip-forward.conf).
- [Fragmento NAT para UFW](config/nat-before.rules.fragment).
- [Verificación de servidor](scripts/verificar-servidor.sh).
- [Verificación de cliente](scripts/verificar-cliente.sh).

## Competencias adquiridas

- Configuración de redes virtuales, direccionamiento y puertas de enlace.
- Interpretación de reglas y políticas de iptables y UFW.
- Reenvío IPv4, enmascaramiento NAT y lectura de contadores.
- Diagnóstico de rutas alternativas, conectividad y DNS.
- Persistencia, validación de sintaxis y control de duplicados.
- Documentación de evidencias, resultados y límites de una implementación.
- Anonimización de información sensible antes de compartir documentación técnica.

## Referencias

- [Ubuntu Server: firewalls](https://documentation.ubuntu.com/server/how-to/security/firewalls/).
- [Manual de iptables](https://manpages.ubuntu.com/manpages/stonking/es/man8/iptables.8.html).

Proyecto de aprendizaje de ASIR. Las capturas son reales y se han recortado o censurado por privacidad; no se han generado resultados ni se han sustituido valores reales por otros en las imágenes.
