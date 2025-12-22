#!/bin/bash
# Установка BookStack на Ubuntu/Debian в локальную сеть через Docker

echo "=== Установка BookStack через Docker ==="

# 1. Установка Docker и Docker Compose
echo "Устанавливаем Docker..."
sudo apt update
sudo apt install -y apt-transport-https ca-certificates curl software-properties-common
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo apt-key add -
sudo add-apt-repository "deb [arch=amd64] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable"
sudo apt update
sudo apt install -y docker-ce docker-compose-plugin

# 2. Создаем директорию для BookStack
echo "Создаем директорию для BookStack..."
mkdir -p ~/bookstack-docker
cd ~/bookstack-docker

# 3. Создаем docker-compose.yml
echo "Создаем конфигурационный файл..."
cat > docker-compose.yml << 'EOF'
version: '3'
services:
  bookstack_db:
    image: lscr.io/linuxserver/mariadb:latest
    container_name: bookstack_db
    environment:
      - MYSQL_ROOT_PASSWORD=bookstack_root_pass
      - MYSQL_DATABASE=bookstack
      - MYSQL_USER=bookstack
      - MYSQL_PASSWORD=bookstack_pass
    volumes:
      - ./database:/config
    restart: unless-stopped

  bookstack_app:
    image: lscr.io/linuxserver/bookstack:latest
    container_name: bookstack_app
    depends_on:
      - bookstack_db
    environment:
      - DB_HOST=bookstack_db
      - DB_DATABASE=bookstack
      - DB_USERNAME=bookstack
      - DB_PASSWORD=bookstack_pass
      - APP_URL=http://ваш_локальный_ip:8080  # ИЗМЕНИТЕ ЭТО
    ports:
      - "8080:80"
    volumes:
      - ./bookstack_app_data:/config
    restart: unless-stopped
EOF

# 4. Запускаем BookStack
echo "Запускаем BookStack..."
sudo docker compose up -d

# 5. Проверяем статус
echo "Проверяем запущенные контейнеры..."
sudo docker ps

# 6. Получаем IP-адрес машины
echo "=== ИНСТРУКЦИЯ ПО ДОСТУПУ ==="
echo "Ваш локальный IP-адрес:"
hostname -I | awk '{print $1}'
echo ""
echo "1. Откройте файл docker-compose.yml:"
echo "   nano ~/bookstack-docker/docker-compose.yml"
echo ""
echo "2. Найдите строку: APP_URL=http://ваш_локальный_ip:8080"
echo "3. Замените 'ваш_локальный_ip' на IP выше"
echo "4. Перезапустите: docker compose down && docker compose up -d"
echo ""
echo "5. Откройте браузер на ЛЮБОМ устройстве в вашей сети:"
echo "   http://ВАШ_IP:8080"
echo ""
echo "6. Данные для первого входа:"
echo "   Email: admin@admin.com"
echo "   Password: password"
echo ""
echo "BookStack запущен! Доступен только в вашей локальной сети."
