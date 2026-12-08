#!/usr/bin/env bash
# Comprobaciones de red no destructivas en el cliente virtual.
set -u
printf '%s\n' '=== Ruta al destino de prueba ==='
ruta=$(ip -4 route get 8.8.8.8) || exit 1
printf '%s\n' "$ruta"
if [[ " $ruta " != *" via 172.16.0.1 "* || " $ruta " != *" dev enp0s3 "* ]]; then
    printf '%s\n' 'Aviso: el destino no usa la ruta prevista por el servidor del laboratorio.'
    printf '%s\n' 'No interpretes las pruebas generales como validación del NAT.'
    exit 2
fi
printf '\n%s\n' '=== ICMP (4 paquetes, tiempo acotado) ==='
ping -4 -c 4 -W 2 -w 10 8.8.8.8
ip_result=$?
printf '\n%s\n' '=== DNS e ICMP (IPv4) ==='
ping -4 -c 4 -W 2 -w 15 google.com
dns_result=$?
printf '\n%s\n' 'Revisa las rutas de ambos destinos y oculta los datos privados antes de compartir.'
if (( ip_result != 0 || dns_result != 0 )); then exit 1; fi
