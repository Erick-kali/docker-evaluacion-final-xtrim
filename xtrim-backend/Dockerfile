FROM python:3.11-slim

WORKDIR /app

# Instalar dependencias del sistema
RUN apt-get update && apt-get install -y \
    default-libmysqlclient-dev \
    default-mysql-client \
    build-essential \
    pkg-config \
    && rm -rf /var/lib/apt/lists/*

# Copiar requirements e instalar dependencias Python
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copiar código
COPY . .

# Dar permisos al script
RUN chmod +x wait-for-db.sh

# Convertir terminaciones de línea de Windows a Unix
RUN sed -i 's/\r$//' wait-for-db.sh

EXPOSE 5000

CMD ["./wait-for-db.sh"]