FROM php:8.4-fpm-bookworm
WORKDIR "/opt/app"


RUN set -eux \
    && apt-get update \
    && apt-get -y --no-install-recommends install \
        git \
        unzip\
        libc-client-dev \
        libkrb5-dev \
        libssl-dev \
        $PHPIZE_DEPS \
    && docker-php-ext-install -j"$(nproc)" bcmath pdo_mysql \
    && pecl install imap-1.0.3 \
    && docker-php-ext-enable imap \
    && apt-get purge -y --auto-remove $PHPIZE_DEPS \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/* /usr/share/doc/* \
    && useradd -u 501 -g 20 -m -s /bin/bash suitecrm \
    && chown -R suitecrm:20 /opt/app 

USER suitecrm