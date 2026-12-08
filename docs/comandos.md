# Comandos y guía de reproducción

Esta guía recoge los comandos del ejercicio que pueden compartirse. Los bloques de comprobación adicionales se identifican como tales. Trabaja únicamente en máquinas virtuales de prueba: no ejecutes las instrucciones de configuración en tu equipo físico ni abras puertos del router.

## Preparación

Configura las interfaces conforme al esquema del README. El servidor deberá tener una salida exterior funcional y el cliente deberá utilizar la puerta de enlace del laboratorio. Antes de alterar una ruta o el cortafuegos, utiliza la consola local de VirtualBox y una instantánea de la VM. Los nombres de interfaces deben coincidir con los de tu VM.

Consulta localmente:

```bash
ip -br addr
ip route
nmcli device show enp0s3
sudo ufw status verbose
sudo iptables -L -n -v
```

Estas salidas pueden contener IP, MAC, nombres privados y reglas de administración. No las subas sin revisar.

## Perfil de red del cliente

En la práctica localicé el perfil con `nmcli connection show`, lo consulté y después lo modifiqué usando su UUID. Para no publicar el identificador real, esta es la equivalente usando el nombre del perfil del laboratorio (verifica el nombre primero):

```bash
nmcli connection show
sudo nmcli connection modify "red-laboratorio" ipv4.method manual ipv4.addresses 172.16.0.10/24 ipv4.gateway 172.16.0.1 ipv4.dns 1.1.1.1
sudo nmcli connection up "red-laboratorio"
```

El cambio se realizó de una IP inicial distinta a la dirección pedida. Se observó que las rutas alternativas seguían presentes. La comprobación de backend (`iptables --version` y revisión de las reglas UFW en el mismo backend) es una recomendación para reproducir, no una prueba conservada del ejercicio.

## Configuración realizada

1. Verificar los permisos SSH y HTTPS ya existentes con `sudo ufw status verbose`. En otro entorno limita los orígenes antes de autorizar servicios. No desactives UFW.
2. Activar temporalmente `sudo sysctl -w net.ipv4.ip_forward=1`.
3. Aplicar temporalmente la regla NAT: `sudo iptables -t nat -A POSTROUTING -o enp0s3 -s 172.16.0.0/24 -j MASQUERADE`. Antes, comprueba si ya existe; no la repitas ni la combines sin revisión con la regla persistente.
4. Permitir reenvío: `sudo ufw route allow in on enp0s8 out on enp0s3 from 172.16.0.0/24`.
5. Revisar NAT y FORWARD con los comandos del README.

## Pruebas de conectividad y rutas

Los comandos utilizados y resultados están expuestos en el README. Para una reproducción, verifica primero la ruta real con `ip route get 8.8.8.8`. Si no atraviesa el servidor, las pruebas de Internet no son evidencias de NAT. El script de cliente incluido detecta esa situación antes de realizar las pruebas.

La ruta de host de la actividad fue temporal y únicamente hacia 8.8.8.8; no se debe añadir si ya existe una ruta de ese destino. Retírala solo si fue creada para la prueba. No se distribuye ninguna regla SSH de administración privada, archivo de red completo ni configuración del router.

## Configuración persistente

- Edita con `sudo nano /etc/sysctl.d/99-ip-forward.conf`; integra el fragmento incluido.
- Realiza primero una copia local de seguridad de `/etc/ufw/before.rules` (no guardes esa copia en este repositorio).
- Edita con `sudo nano /etc/ufw/before.rules`. Integra el bloque NAT antes de `*filter`, conservando las reglas existentes. Si ya hay una tabla NAT, integra su regla sin duplicar la tabla ni la cadena.
- Valida con `sudo sh -c 'iptables-restore --test < /etc/ufw/before.rules'`. La redirección debe ejecutarse con permisos de root; `sudo` delante de iptables-restore no eleva por sí solo el operador de redirección del shell. La validación no prueba conectividad.
- Recarga con `sudo ufw reload` y revisa las reglas. En el ejercicio se encontró una duplicada. Se ejecutó `sudo iptables -t nat -D POSTROUTING 1` para retirar la primera en ese momento; **no copies este índice a ciegas**, podría borrar una regla distinta. Como precaución adicional, consulta `sudo iptables -t nat -L POSTROUTING -n -v --line-numbers`, identifica exactamente la duplicada y usa el número que corresponda.
- Tras comprobar la persistencia, se ejecutó `sudo reboot`. Hazlo solo en la VM y desde una situación en que puedas recuperar la consola.
- Vuelve a verificar con `sysctl net.ipv4.ip_forward` y `sudo iptables -t nat -L POSTROUTING -n -v`. Como mejora futura, comprueba también UFW y FORWARD y repite las pruebas desde el cliente.

## Scripts de comprobación nuevos

Dentro del servidor virtual: `bash scripts/verificar-servidor.sh`.

Dentro del cliente virtual: `bash scripts/verificar-cliente.sh`.

Son ayudas de solo lectura creadas para acompañar este repositorio. No instalan reglas, no cambian rutas ni reinician el sistema. El script de cliente genera tráfico ICMP y consultas DNS hacia destinos públicos; devuelve código 2 si el camino IPv4 al destino de prueba no es el previsto. Sus salidas pueden contener información privada; no se deben subir automáticamente.
