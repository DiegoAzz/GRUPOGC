FROM ghcr.io/cirruslabs/flutter:stable AS frontend

WORKDIR /src

COPY pubspec.* ./
RUN flutter pub get

COPY . .
RUN flutter build web --release --base-href=/

FROM php:8.3-apache

RUN docker-php-ext-install pdo pdo_mysql mysqli

RUN a2enmod rewrite headers \
    && sed -i '/<Directory \/var\/www\/>/,/<\/Directory>/ s/AllowOverride None/AllowOverride All/' /etc/apache2/apache2.conf \
    && echo "CGIPassAuth On" >> /etc/apache2/apache2.conf \
    && printf "display_errors = Off\nlog_errors = On\nerror_reporting = E_ALL\n" > /usr/local/etc/php/conf.d/docker-errors.ini

COPY --from=frontend /src/build/web/ /var/www/html/
COPY backend/ /var/www/html/backend/
COPY grupocg-config.php /var/www/grupocg-config.php

RUN chown -R www-data:www-data /var/www/html /var/www/grupocg-config.php \
    && find /var/www/html -type d -exec chmod 755 {} \; \
    && find /var/www/html -type f -exec chmod 644 {} \; \
    && chmod 644 /var/www/grupocg-config.php

EXPOSE 80
