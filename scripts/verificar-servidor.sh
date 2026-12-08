#!/usr/bin/env bash
# Comprobación de solo lectura. Ejecutar dentro de la VM cortafuegos.
set -euo pipefail
printf '%s\n' '=== Reenvío IPv4 ==='
sysctl net.ipv4.ip_forward
printf '\n%s\n' '=== NAT POSTROUTING ==='
sudo iptables -t nat -L POSTROUTING -n -v --line-numbers
printf '\n%s\n' '=== FORWARD ==='
sudo iptables -L FORWARD -n -v --line-numbers
printf '\n%s\n' '=== Estado UFW ==='
sudo ufw status verbose
printf '\n%s\n' 'Revisa la salida y oculta reglas privadas antes de compartirla.'
