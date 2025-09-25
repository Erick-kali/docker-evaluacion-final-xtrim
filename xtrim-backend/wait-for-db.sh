#!/bin/bash
echo "Esperando a que MySQL esté listo..."

# Esperar hasta que MySQL responda
until mysqladmin ping -h"db" -u"root" -p"root" --silent; do
    echo "MySQL no está listo - esperando..."
    sleep 2
done

echo "✅ MySQL listo, iniciando Flask..."
exec python3 app.py