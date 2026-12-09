# WordPress + MySQL + Nginx (SSL) у Docker Compose

Розрахунково-графічна робота з дисципліни «Операційні системи».
Виконав: Біланчук Вадим, група ПП-24, НУ «Львівська політехніка».

Багатоконтейнерна інсталяція WordPress:

| Сервіс | Образ | Призначення |
|---|---|---|
| `db-bilanchuk` | `mysql:8.0` | база даних WordPress (том `dbdata`) |
| `wordpress-bilanchuk` | `wordpress:5.1.1-fpm-alpine` | PHP-FPM із файлами WordPress (том `wordpress`) |
| `webserver-bilanchuk` | `nginx:1.15.12-alpine` | вебсервер, HTTP → HTTPS, порти 80/443 |

Усі сервіси під'єднані до спільної мережі `app-network` (bridge).

## Структура

```
wordpress-bilanchuk/
├── docker-compose.yml
├── .env.example          # шаблон змінних середовища (.env у git не потрапляє)
├── .gitignore
├── .dockerignore
└── nginx-conf/
    └── nginx.conf        # сертифікат і ключ генеруються локально і в репозиторій не додаються
```

## Запуск

1. Додати до `hosts` рядок `127.0.0.1 vadym-bilanchuk.local`.
2. Створити `.env` за зразком `.env.example`.
3. Згенерувати самопідписний сертифікат у каталозі `nginx-conf`:
   ```
   openssl genrsa -out vadym-bilanchuk.key 2048
   openssl req -new -x509 -key vadym-bilanchuk.key -out vadym-bilanchuk.crt -days 365
   ```
4. Запустити контейнери: `docker compose up -d`, перевірити: `docker compose ps`.
5. Відкрити `https://vadym-bilanchuk.local` і завершити встановлення WordPress.

Зупинка: `docker compose down` (з прапорцем `-v` видаляються також томи з базою).

Робота виконана на двох машинах: Windows 10 (Docker Desktop) та Ubuntu Server 24.04 (віртуальна машина VirtualBox, Docker Engine + плагін Compose), з'єднаних мережею host-only 192.168.56.0/24.
