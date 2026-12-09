#!/bin/sh
# Налаштування сайту після встановлення WordPress (виконується у контейнері wordpress:cli).
# Тексти з кирилицею читаються з файлів, щоб уникнути проблем з кодуванням аргументів командного рядка.
set -e

# Українська локалізація: файли перекладу копіюються з /src/languages (архів uk.zip з downloads.wordpress.org).
if [ -d /src/languages ]; then
    mkdir -p /var/www/html/wp-content/languages
    cp -r /src/languages/. /var/www/html/wp-content/languages/
    wp site switch-language uk
fi

wp option update blogname "$(cat /src/title-site.txt)"
wp option update blogdescription "$(cat /src/tagline.txt)"
wp rewrite structure '/%postname%/'

# Власна сторінка «Про мене»: створюється один раз, повторний запуск лише оновлює її вміст.
page_id=$(wp post list --post_type=page --name=pro-mene --field=ID)
if [ -z "$page_id" ]; then
    page_id=$(wp post create /src/about-page.html --post_type=page --post_status=publish \
        --post_title="$(cat /src/title-about.txt)" --post_name=pro-mene --porcelain)
else
    wp post update "$page_id" /src/about-page.html
fi

# Сторінка «Про мене» стає головною сторінкою сайту.
wp option update show_on_front page
wp option update page_on_front "$page_id"

wp post list --post_type=page --fields=ID,post_title,post_name,post_status
