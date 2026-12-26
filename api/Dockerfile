FROM composer:2 AS composer
FROM php:8.4-cli
RUN apt-get update && apt-get install -y libpq-dev libonig-dev libxml2-dev unzip git && docker-php-ext-install pdo_pgsql mbstring dom xml && rm -rf /var/lib/apt/lists/*
COPY --from=composer /usr/bin/composer /usr/bin/composer
WORKDIR /app
COPY . .
RUN composer install --no-dev --prefer-dist --no-interaction --optimize-autoloader
CMD ["sh","-c","php -d post_max_size=12M -S 0.0.0.0:${PORT:-8000} -t public public/index.php"]
