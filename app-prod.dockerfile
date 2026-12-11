FROM php:8.4-fpm

RUN apt-get update && apt-get install -y wget libmcrypt-dev mariadb-client \
    xvfb libfontconfig libxslt1-dev libgtk2.0-0 libnotify-dev libnss3 libxss1 libasound2 gnupg\
    openssl zip unzip git nano wget libaio-dev iputils-ping

RUN docker-php-ext-configure pcntl --enable-pcntl && docker-php-ext-install pcntl

RUN docker-php-ext-install pdo_mysql opcache

RUN pecl install redis
RUN docker-php-ext-enable redis

# supervisor is used only by the queue worker container (see docker-compose.prod.yml)
RUN apt-get install -y supervisor
COPY supervisord.conf /etc/supervisor/conf.d/supervisord.conf

RUN curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer

COPY docker/php/custom.d/prod-php-fpm.conf /usr/local/etc/php-fpm.d/zz-prod-php-fpm.conf
COPY docker/php/custom.d /usr/local/etc/php/conf.d

COPY --chown=www-data:www-data ./ /var/www
RUN chown www-data:www-data /var/www

WORKDIR /var/www

USER www-data

# Default: php-fpm serving the web container.
# The worker container overrides this command with supervisord.
CMD ["php-fpm", "-F"]
