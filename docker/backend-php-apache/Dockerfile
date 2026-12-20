FROM php:8.4-apache

ARG HOST_UID
ARG HOST_GID

COPY ./etc/rotom-dex.conf /etc/apache2/sites-available/rotom-dex.conf

RUN apt-get update \
    && apt-get install -y --no-install-recommends libonig-dev \
    && useradd --create-home --user-group --uid="${HOST_UID}" apache \
    && groupmod --gid="${HOST_GID}" apache \
    && docker-php-ext-install -j"$(nproc)" mbstring pdo_mysql \
    && apt-mark manual libonig5 \
    && apt-get purge -y --auto-remove libonig-dev \
    && rm -rf /var/lib/apt/lists/* \
    && a2enmod rewrite \
    && sed -i 's/^User.*/User apache/' /etc/apache2/apache2.conf \
    && sed -i 's/^Group.*/Group apache/' /etc/apache2/apache2.conf \
    && a2ensite rotom-dex