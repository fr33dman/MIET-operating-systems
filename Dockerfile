FROM --platform=linux/amd64 registry.astralinux.ru/library/astra/ubi17:1.7.5 AS base

ENV LANG=C.UTF-8 TZ=Europe/Moscow USER=root TERM=xterm

RUN apt-get update &&  \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    systemd  \
    vsftpd  \
    iproute2  \
    iputils-ping  \
    network-manager  \
    isc-dhcp-server  \
    bind9  \
    nginx  \
    ufw  \
    vim \
    bash  \
    ca-certificates  \
    curl  \
    python3  \
    lsb-release  \
    man-db  \
    coreutils  \
    bc  \
    tree  \
    htop \
    mesa-utils  \
    libgl1-mesa-dri  \
    xvfb  \
    xauth  \
    libreoffice-calc  \
    libreoffice-writer  \
    fonts-dejavu-core \
    e2fsprogs  \
    dosfstools  \
    mtools  \
    tar  \
    gzip  \
    diffutils  \
    findutils  \
    grep  \
    sed  \
    gawk  \
    util-linux \
    procps  \
    psmisc  \
    strace  \
    cron  \
    adduser  \
    passwd  \
    sudo  \
    acl  \
    libpam-pwquality  \
    auditd  \
    gnupg \
    && touch /var/log/auth.log /var/log/syslog

WORKDIR /opt/labs

ENTRYPOINT ["bash", "/opt/labs/run.sh"]

FROM base AS storage

COPY lab2/storage.py .

RUN python3 storage.py

FROM base AS labs

RUN DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends cracklib-runtime wamerican && update-cracklib

RUN cd /tmp &&  \
    apt-get download coreutils &&  \
    dpkg-deb -x coreutils*.deb /tmp/core &&  \
    install -D -m644 /tmp/core/usr/share/man/man1/date.1.gz /usr/share/man/man1/date.1.gz &&  \
    rm -rf /tmp/core coreutils*.deb

COPY . .

# strace должен соответствовать архитектуре ядра Docker даже при эмуляции amd64.
FROM --platform=$BUILDPLATFORM alpine:3.22 AS tracer

RUN apk add --no-cache strace && mkdir /native &&  \
    cp -L /lib/ld-musl-* /usr/lib/*.so.[0-9] /usr/bin/strace /native/

FROM labs AS processes

COPY --from=tracer /native /opt/native

RUN printf '%s\n' '#!/bin/sh' 'exec /opt/native/ld-musl-* --library-path /opt/native /opt/native/strace "$@"' > /usr/local/bin/strace &&  \
    chmod +x /usr/local/bin/strace

FROM labs AS with-storage

COPY --from=storage /opt/labs/Storage lab2/my_collection
