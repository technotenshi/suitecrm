FROM php:8.4-fpm-bookworm
ARG UID=1000
ARG GID=1000
WORKDIR "/opt/app"


RUN set -eux \
    && apt-get update \
    && apt-get -y --no-install-recommends install \
        git \
        unzip\
        libc-client-dev \
        libkrb5-dev \
        libssl-dev \
        libzip-dev \
        libicu-dev \
        # gd build deps
        libpng-dev \
        libjpeg62-turbo-dev \
        libfreetype6-dev \
        \
        $PHPIZE_DEPS \
    && docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j"$(nproc)" bcmath pdo_mysql intl mysqli zip gd \
    && pecl install imap-1.0.3 \
    && docker-php-ext-enable imap \
    && apt-get purge -y --auto-remove $PHPIZE_DEPS \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/* /usr/share/doc/* \
    && if ! getent group "$GID" >/dev/null; then groupadd -g "$GID" suitecrm; fi \
    && useradd -u "$UID" -g "$GID" -m -s /bin/bash suitecrm \
    && chown -R suitecrm:"$GID" /opt/app 

USER suitecrm
