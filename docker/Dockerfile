ARG BASE_IMAGE=debian:12
FROM ${BASE_IMAGE}
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential git mercurial curl wget ca-certificates patch bison flex \
    texinfo libgmp-dev libmpfr-dev libmpc-dev zlib1g-dev python3 xxd file \
    vim unzip xz-utils gawk bzip2 byacc perl \
    && rm -rf /var/lib/apt/lists/*
ENV PATH="/opt/6809/bin:${PATH}"
ARG JOBS=4
COPY build-toolchain.sh /usr/local/bin/build-toolchain.sh
RUN bash /usr/local/bin/build-toolchain.sh "$JOBS"
WORKDIR /work
CMD ["/bin/bash"]
