# Deliones API konteineris Render.com hostingui:
# PHP 8.3 + Apache + PostgreSQL tvarkykle (pdo_pgsql).
FROM php:8.3-apache

RUN apt-get update \
    && apt-get install -y --no-install-recommends libpq-dev \
    && docker-php-ext-install pdo_pgsql \
    && rm -rf /var/lib/apt/lists/*

COPY index.php config.php /var/www/html/

# Render nurodo prievada per PORT aplinkos kintamaji (numatyta 10000) -
# paleidziant Apache perjungiamas i ta prievada.
CMD sed -i "s/80/${PORT:-10000}/g" /etc/apache2/ports.conf /etc/apache2/sites-available/000-default.conf \
    && apache2-foreground
