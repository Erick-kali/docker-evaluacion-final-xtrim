# TelcoX - Sistema de Gestión Telecom

## Descripción
Sistema de gestión para empresa de telecomunicaciones con dashboard en tiempo real, gestión de clientes, consumos y facturación.

## Arquitectura
- **Frontend**: Next.js (React) - Puerto 3000
- **Backend**: Flask (Python) - Puerto 5000
- **Base de Datos**: MySQL 8.0 - Puerto 3306

## Requisitos Previos
- Docker Desktop instalado
- Terminal/PowerShell/Command Prompt

## Estructura de Archivos Requerida

```
evaluacion-final/
├── docker-compose.yml
├── xtrim-frontend/
│   ├── Dockerfile
│   ├── package.json
│   └── [archivos de Next.js]
└── xtrim-backend/
    ├── Dockerfile
    ├── app.py
    ├── requirements.txt
    ├── wait-for-db.sh
    └── [archivos de Flask]
```

## Configuración de Archivos

### 1. docker-compose.yml
```yaml
services:
  db:
    image: mysql:8.0.33
    container_name: mysql_db
    restart: always
    environment:
      MYSQL_ROOT_PASSWORD: root
      MYSQL_DATABASE: telcox
    ports:
      - "3306:3306"
    volumes:
      - mysql_data:/var/lib/mysql
    command: --default-authentication-plugin=mysql_native_password
    healthcheck:
      test: ["CMD", "mysqladmin", "ping", "-h", "localhost", "-uroot", "-proot"]
      interval: 10s
      retries: 10
      timeout: 5s
      start_period: 30s

  backend:
    build: ./xtrim-backend
    container_name: flask_backend
    ports:
      - "5000:5000"
    depends_on:
      db:
        condition: service_healthy
    environment:
      FLASK_APP: app.py
      FLASK_ENV: development
      DATABASE_URL: mysql+pymysql://root:root@db:3306/telcox
    command: ["python3", "app.py"]
    restart: unless-stopped

  frontend:
    build: ./xtrim-frontend
    container_name: react_frontend
    ports:
      - "3000:3000"
    depends_on:
      - backend
    restart: unless-stopped

volumes:
  mysql_data:
```

### 2. xtrim-frontend/Dockerfile
```dockerfile
FROM node:20

WORKDIR /app

COPY package*.json ./
RUN npm install

COPY . .

EXPOSE 3000

# Para desarrollo - hot reload
CMD ["npm", "run", "dev"]
```

### 3. xtrim-backend/Dockerfile
```dockerfile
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
```

## INSTALACIÓN PASO A PASO DESDE CERO

### Paso 1: Preparar el Entorno
1. Abrir terminal/PowerShell
2. Navegar al directorio del proyecto:
   ```bash
   cd evaluacion-final
   ```

### Paso 2: Verificar Docker
```bash
docker --version
docker-compose --version
```

### Paso 3: Levantar los Contenedores
```bash
# Construir y ejecutar todos los servicios
docker-compose up --build
```

**IMPORTANTE**: Este proceso puede tomar 5-10 minutos la primera vez. insertar registros manual mente por consola para poder usar el sistema
#### 1. Abrir una NUEVA terminal y insertar los registros para poder usar completo el sistema t despues refrescar el navegador..
```bash
# Conectar a MySQL
docker exec -it mysql_db mysql -uroot -proot telcox

-- Cliente de prueba
INSERT IGNORE INTO customers VALUES
('CUST001', 'Juan Pérez García', 'juan.perez@email.com', '+34 612 345 678', 'Plan Premium', 'active'),
('CUST002', 'María González', 'maria.gonzalez@email.com', '+34 623 456 789', 'Plan Básico', 'active'),
('CUST003', 'Carlos López', 'carlos.lopez@email.com', '+34 634 567 890', 'Plan Premium', 'inactive');

-- Datos de consumo
INSERT IGNORE INTO consumption (customer_id,type,used,total,unit,percentage,reset_date) VALUES
('CUST001','data',8.5,20,'GB',42.5,'2025-02-15'),
('CUST001','minutes',245,500,'min',49,'2025-02-15'),
('CUST001','sms',28,100,'SMS',28,'2025-02-15'),
('CUST002','data',15.2,20,'GB',76,'2025-02-15'),
('CUST002','minutes',389,500,'min',77.8,'2025-02-15'),
('CUST002','sms',67,100,'SMS',67,'2025-02-15'),
('CUST003','data',5.1,10,'GB',51,'2025-02-15'),
('CUST003','minutes',123,300,'min',41,'2025-02-15'),
('CUST003','sms',15,50,'SMS',30,'2025-02-15');

-- Datos de facturación
INSERT IGNORE INTO billing (customer_id,current_balance,currency,next_bill_date,monthly_fee) VALUES
('CUST001',45.5,'EUR','2025-02-15',39.99),
('CUST002',23.75,'EUR','2025-02-20',25.99),
('CUST003',78.90,'EUR','2025-02-10',39.99);

-- Pagos de prueba
INSERT IGNORE INTO billing_payments (billing_id,amount,payment_date,method) VALUES
(1,39.99,'2025-01-15','Tarjeta de Crédito'),
(1,10.00,'2025-01-20','Transferencia'),
(2,25.99,'2025-01-18','PayPal'),
(3,39.99,'2025-01-12','Tarjeta de Débito');

-- Servicios disponibles
INSERT IGNORE INTO services VALUES
('1','Datos Móviles','20GB de datos de alta velocidad','active'),
('2','Llamadas Nacionales','500 minutos incluidos','active'),
('3','SMS','100 SMS incluidos','active'),
('4','Roaming Internacional','Servicio de roaming internacional','active'),
('5','Datos Extra','5GB adicionales','active'),
('6','Llamadas Internacionales','200 minutos internacionales','inactive');

-- Relaciones cliente-servicio
INSERT IGNORE INTO customer_services VALUES
('CUST001','1'),
('CUST001','2'),
('CUST001','3'),
('CUST001','4'),
('CUST002','1'),
('CUST002','2'),
('CUST002','3'),
('CUST003','1'),
('CUST003','2');

### Paso 4: Verificar que Todo Está Funcionando
Busca estos mensajes en la consola:

#### MySQL (debe aparecer):
```
mysql_db | ready for connections. Version: '8.0.33'
```

#### Flask Backend (debe aparecer):
```
flask_backend | ✅ Conexión a MySQL exitosa!
flask_backend | 📊 Tablas creadas exitosamente
flask_backend | Running on http://127.0.0.1:5000
```

#### React Frontend (debe aparecer):
```
react_frontend | Ready in 2.5s
react_frontend | ✓ Compiled / in 7.7s
```

### Paso 5: Verificar Accesos
- Frontend: http://localhost:3000
- Backend: http://localhost:5000
- MySQL: localhost:3306

## CREAR DATOS INICIALES (SI NO EXISTEN)

Si al acceder a http://localhost:3000 ves errores 404 o datos vacíos, necesitas crear los datos iniciales.

### Opción A: Desde Nueva Terminal (Recomendado)

#### 1. Abrir una NUEVA terminal
```bash
# Conectar a MySQL
docker exec -it mysql_db mysql -uroot -proot telcox
```

#### 2. Ejecutar Script Completo
Copiar y pegar TODO este bloque en la consola de MySQL:

```sql
-- =====================================================
-- SCRIPT DE INICIALIZACIÓN TELCOX
-- =====================================================

-- Tabla de clientes
CREATE TABLE IF NOT EXISTS customers (
    id VARCHAR(20) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100),
    phone VARCHAR(20),
    plan VARCHAR(50),
    status ENUM('active','inactive') DEFAULT 'active'
);

-- Cliente de prueba
INSERT IGNORE INTO customers VALUES
('CUST001', 'Juan Pérez García', 'juan.perez@email.com', '+34 612 345 678', 'Plan Premium', 'active'),
('CUST002', 'María González', 'maria.gonzalez@email.com', '+34 623 456 789', 'Plan Básico', 'active'),
('CUST003', 'Carlos López', 'carlos.lopez@email.com', '+34 634 567 890', 'Plan Premium', 'inactive');

-- Tabla de consumos
CREATE TABLE IF NOT EXISTS consumption (
    id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id VARCHAR(20),
    type ENUM('data','minutes','sms') NOT NULL,
    used DECIMAL(10,2) NOT NULL,
    total DECIMAL(10,2) NOT NULL,
    unit VARCHAR(10) NOT NULL,
    percentage DECIMAL(5,2),
    reset_date DATE,
    FOREIGN KEY (customer_id) REFERENCES customers(id)
);

-- Datos de consumo
INSERT IGNORE INTO consumption (customer_id,type,used,total,unit,percentage,reset_date) VALUES
('CUST001','data',8.5,20,'GB',42.5,'2025-02-15'),
('CUST001','minutes',245,500,'min',49,'2025-02-15'),
('CUST001','sms',28,100,'SMS',28,'2025-02-15'),
('CUST002','data',15.2,20,'GB',76,'2025-02-15'),
('CUST002','minutes',389,500,'min',77.8,'2025-02-15'),
('CUST002','sms',67,100,'SMS',67,'2025-02-15'),
('CUST003','data',5.1,10,'GB',51,'2025-02-15'),
('CUST003','minutes',123,300,'min',41,'2025-02-15'),
('CUST003','sms',15,50,'SMS',30,'2025-02-15');

-- Tabla de facturación
CREATE TABLE IF NOT EXISTS billing (
    id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id VARCHAR(20),
    current_balance DECIMAL(10,2),
    currency VARCHAR(10),
    next_bill_date DATE,
    monthly_fee DECIMAL(10,2),
    FOREIGN KEY (customer_id) REFERENCES customers(id)
);

-- Datos de facturación
INSERT IGNORE INTO billing (customer_id,current_balance,currency,next_bill_date,monthly_fee) VALUES
('CUST001',45.5,'EUR','2025-02-15',39.99),
('CUST002',23.75,'EUR','2025-02-20',25.99),
('CUST003',78.90,'EUR','2025-02-10',39.99);

-- Tabla de pagos
CREATE TABLE IF NOT EXISTS billing_payments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    billing_id INT,
    amount DECIMAL(10,2),
    payment_date DATE,
    method VARCHAR(50),
    FOREIGN KEY (billing_id) REFERENCES billing(id)
);

-- Pagos de prueba
INSERT IGNORE INTO billing_payments (billing_id,amount,payment_date,method) VALUES
(1,39.99,'2025-01-15','Tarjeta de Crédito'),
(1,10.00,'2025-01-20','Transferencia'),
(2,25.99,'2025-01-18','PayPal'),
(3,39.99,'2025-01-12','Tarjeta de Débito');

-- Tabla de servicios
CREATE TABLE IF NOT EXISTS services (
    id VARCHAR(20) PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    description VARCHAR(255),
    status ENUM('active','inactive') DEFAULT 'active'
);

-- Servicios disponibles
INSERT IGNORE INTO services VALUES
('1','Datos Móviles','20GB de datos de alta velocidad','active'),
('2','Llamadas Nacionales','500 minutos incluidos','active'),
('3','SMS','100 SMS incluidos','active'),
('4','Roaming Internacional','Servicio de roaming internacional','active'),
('5','Datos Extra','5GB adicionales','active'),
('6','Llamadas Internacionales','200 minutos internacionales','inactive');

-- Tabla de relación cliente-servicio
CREATE TABLE IF NOT EXISTS customer_services (
    customer_id VARCHAR(20),
    service_id VARCHAR(20),
    PRIMARY KEY (customer_id, service_id),
    FOREIGN KEY (customer_id) REFERENCES customers(id),
    FOREIGN KEY (service_id) REFERENCES services(id)
);

-- Relaciones cliente-servicio
INSERT IGNORE INTO customer_services VALUES
('CUST001','1'),
('CUST001','2'),
('CUST001','3'),
('CUST001','4'),
('CUST002','1'),
('CUST002','2'),
('CUST002','3'),
('CUST003','1'),
('CUST003','2');

-- Verificar datos insertados
SELECT 'CLIENTES' as tabla, COUNT(*) as registros FROM customers
UNION ALL
SELECT 'CONSUMOS', COUNT(*) FROM consumption
UNION ALL
SELECT 'FACTURACIÓN', COUNT(*) FROM billing
UNION ALL
SELECT 'SERVICIOS', COUNT(*) FROM services
UNION ALL
SELECT 'CLIENTE-SERVICIOS', COUNT(*) FROM customer_services;
```

#### 3. Salir de MySQL
```sql
exit
```

### Opción B: Verificación Individual de Tablas

Si quieres verificar tabla por tabla:

```bash
# Conectar a MySQL
docker exec -it mysql_db mysql -uroot -proot telcox
```

```sql
-- Ver todas las tablas
SHOW TABLES;

-- Ver estructura de cada tabla
DESCRIBE customers;
DESCRIBE consumption;
DESCRIBE billing;
DESCRIBE services;
DESCRIBE customer_services;

-- Ver datos existentes
SELECT * FROM customers;
SELECT * FROM consumption WHERE customer_id = 'CUST001';
SELECT * FROM billing WHERE customer_id = 'CUST001';
SELECT * FROM services;
SELECT * FROM customer_services WHERE customer_id = 'CUST001';
```

## VERIFICAR QUE TODO FUNCIONA

### 1. Verificar Frontend
- Ir a http://localhost:3000
- Deberías ver el dashboard de TelcoX
- Verificar que aparezcan datos de consumo
- Probar la funcionalidad de recarga

### 2. Verificar Backend
- Ir a http://localhost:5000/api/health
- Debería devolver status de la API

### 3. Verificar Datos Específicos
```bash
# Probar endpoint específico
curl http://localhost:5000/customers/CUST001
```

## COMANDOS ÚTILES

### Detener Todo
```bash
docker-compose down
```

### Ver Logs en Tiempo Real
```bash
# Todos los servicios
docker-compose logs -f

# Solo un servicio
docker-compose logs -f backend
docker-compose logs -f frontend
docker-compose logs -f db
```

### Reiniciar un Servicio
```bash
docker-compose restart backend
docker-compose restart frontend
```

### Reconstruir desde Cero
```bash
docker-compose down -v
docker-compose up --build
```

### Acceder a Contenedores
```bash
# Backend
docker exec -it flask_backend bash

# Frontend  
docker exec -it react_frontend bash

# MySQL
docker exec -it mysql_db mysql -uroot -proot telcox
```

## SOLUCIÓN DE PROBLEMAS COMUNES

### Problema: Frontend muestra página en blanco
**Solución:**
```bash
docker-compose logs -f frontend
# Si hay errores de compilación, revisar el código Next.js
```

### Problema: Error 404 en endpoints
**Solución:**
```bash
# Verificar que existen datos
docker exec -it mysql_db mysql -uroot -proot telcox -e "SELECT COUNT(*) FROM customers;"
# Si devuelve 0, ejecutar el script de inicialización
```

### Problema: No se puede conectar a MySQL
**Solución:**
```bash
# Esperar más tiempo o reiniciar
docker-compose restart db
docker-compose logs -f db
```

### Problema: Puertos ocupados
**Solución:**
```bash
# Cambiar puertos en docker-compose.yml
# Por ejemplo: "3001:3000" en lugar de "3000:3000"
```

## DATOS DE PRUEBA DISPONIBLES

### Cliente Principal: CUST001
- **Nombre:** Juan Pérez García
- **Email:** juan.perez@email.com
- **Teléfono:** +34 612 345 678
- **Plan:** Plan Premium
- **Balance:** 45.5 EUR

### Consumos:
- **Datos:** 8.5GB de 20GB (42.5% usado)
- **Minutos:** 245 de 500 min (49% usado)
- **SMS:** 28 de 100 SMS (28% usado)

### Servicios Contratados:
1. Datos Móviles (20GB)
2. Llamadas Nacionales (500 min)
3. SMS (100 unidades)
4. Roaming Internacional

## MANTENIMIENTO

### Backup de Base de Datos
```bash
docker exec mysql_db mysqldump -uroot -proot telcox > backup_$(date +%Y%m%d).sql
```

### Limpiar Sistema Completo
```bash
docker-compose down -v
docker system prune -a
docker volume prune
```

---

**Nota**: Si tienes problemas, siempre puedes reiniciar todo con `docker-compose down -v` seguido de `docker-compose up --build` y luego ejecutar el script de base de datos nuevamente.
