FROM php:8.4-apache

ARG HOST_UID=${HOST_UID}
ARG HOST_GID=${HOST_GID}
ARG BACKEND_URL=${BACKEND_URL}

COPY ./etc/rotom-dex.conf /etc/apache2/sites-available/rotom-dex.conf

RUN update-ca-certificates; \
    useradd --create-home --user-group --uid=${HOST_UID} apache; \
    groupmod --gid=${HOST_GID} apache; \
    apt-get update; \
    apt-get install -y \
        curl \
        libapache2-mod-security2 \
        wget \
        git \
        libonig-dev \
        zlib1g-dev \
        libzip-dev \
        libpng-dev \
        libjpeg-dev \
        libfreetype6-dev \
        libjpeg62-turbo-dev \
        mariadb-client \
        zip \
        unzip; \
    rm -rf /var/lib/apt/lists/*; \
    docker-php-ext-configure gd --enable-gd --with-freetype --with-jpeg && docker-php-ext-install gd; \
    docker-php-ext-configure pcntl --enable-pcntl; \
    docker-php-ext-install pcntl; \
    docker-php-ext-install pdo; \
    docker-php-ext-install pdo_mysql; \
    docker-php-ext-install mbstring; \
    docker-php-ext-install json; \
    docker-php-ext-install zip; \
    docker-php-ext-install bcmath; \
    a2enmod rewrite; \
    sed -i 's/^User.*/User apache/' /etc/apache2/apache2.conf; \
    sed -i 's/^Group.*/Group apache/' /etc/apache2/apache2.conf; \
    sed -i "s/((ServerName))/${BACKEND_URL}/" /etc/apache2/sites-available/bim-backend.conf; \
    a2ensite rotom-dex;