FROM debian:bookworm

ARG topgrade_VERSION
ARG BUILD_VERSION
ARG FULL_VERSION
ARG ARCH
ARG TOPGRADE_RELEASE

RUN mkdir -p /output/DEBIAN

# Upstream's .deb, extracted by build_debian.sh. The binary (built without the
# self-update feature), the man page and the completions are kept as shipped;
# upstream's doc directory is replaced by ours below.
COPY ${TOPGRADE_RELEASE}/usr/bin/topgrade /output/usr/bin/topgrade
COPY ${TOPGRADE_RELEASE}/usr/share/man/man1/topgrade.1.gz /output/usr/share/man/man1/topgrade.1.gz
COPY ${TOPGRADE_RELEASE}/usr/share/bash-completion/completions/topgrade /output/usr/share/bash-completion/completions/topgrade
COPY ${TOPGRADE_RELEASE}/usr/share/zsh/vendor-completions/_topgrade /output/usr/share/zsh/vendor-completions/_topgrade
COPY ${TOPGRADE_RELEASE}/usr/share/fish/vendor_completions.d/topgrade.fish /output/usr/share/fish/vendor_completions.d/topgrade.fish
RUN mkdir -p /output/usr/share/doc/topgrade

COPY output/DEBIAN/control /output/DEBIAN/
COPY output/DEBIAN/postinst /output/DEBIAN/postinst
COPY output/copyright /output/usr/share/doc/topgrade/
COPY output/changelog.Debian /output/usr/share/doc/topgrade/
COPY output/README.md /output/usr/share/doc/topgrade/

RUN sed -i "s/FULL_VERSION/$FULL_VERSION/" /output/usr/share/doc/topgrade/changelog.Debian
RUN sed -i "s/topgrade_VERSION/$topgrade_VERSION/" /output/DEBIAN/control
RUN sed -i "s/BUILD_VERSION/$BUILD_VERSION/" /output/DEBIAN/control
RUN sed -i "s/SUPPORTED_ARCHITECTURES/$ARCH/" /output/DEBIAN/control

# Normalise modes: COPY keeps the build host's (a 002 umask makes files group-writable)
RUN chmod -R u=rwX,go=rX /output && chmod 755 /output/usr/bin/topgrade /output/DEBIAN/postinst

RUN dpkg-deb -Zxz --build /output /topgrade_${FULL_VERSION}.deb
