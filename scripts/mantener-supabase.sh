#!/usr/bin/env bash
# Lectura mínima de la base de datos (una marca del ranking) para que Supabase no pause el proyecto por falta de uso.
# Usa la clave pública de .env.production; no escribe nada. Falla si no responde tras 3 intentos.
# Uso: bash scripts/mantener-supabase.sh  (cada día lo lanza .github/workflows/mantener-supabase.yml)
set -u
env_file="${1:-.env.production}"
val() { grep "^$1=" "$env_file" | cut -d= -f2- | tr -d '\r'; }
url=$(val VITE_SUPABASE_URL); key=$(val VITE_SUPABASE_ANON_KEY)
if [ -z "$url" ] || [ -z "$key" ]; then echo "Faltan los datos de Supabase en $env_file"; exit 1; fi
for i in 1 2 3; do
  code=$(curl -s -m 15 -o /dev/null -w '%{http_code}' "$url/rest/v1/scores?select=id&limit=1" -H "apikey: $key")
  echo "Intento $i: $code"
  [ "$code" = 200 ] && { echo 'Supabase responde'; exit 0; }
  [ "$i" -lt 3 ] && sleep "${ESPERA:-20}"
done
echo 'Supabase no responde: puede estar pausado. Entra en supabase.com/dashboard y pulsa "Resume project".'
exit 1
