FROM eclipse-temurin:8-jre-jammy
RUN set -eu; \
    packages='libc6 libc-bin locales'; \
    check_glibc() { \
        for pkg in $packages; do \
            [ "$(dpkg-query -W -f='${db:Status-Status}' "$pkg")" = installed ] || return 1; \
            version=$(dpkg-query -W -f='${Version}' "$pkg") || return 1; \
            dpkg --compare-versions "$version" ge 2.35-0ubuntu3.20 || return 1; \
        done; \
    }; \
    if ! check_glibc; then \
        apt-get update; \
        DEBIAN_FRONTEND=noninteractive apt-get install -y --only-upgrade --no-install-recommends $packages; \
        rm -rf /var/lib/apt/lists/*; \
        check_glibc; \
    fi
ENV TZ=Asia/Taipei
WORKDIR /data
COPY awtrix.jar /opt/awtrix/awtrix.jar
COPY --chmod=755 entrypoint.sh /entrypoint.sh
EXPOSE 7000 7001 5568/udp
CMD ["/entrypoint.sh"]
