FROM ubuntu:22.04
ENV DEBIAN_FRONTEND=noninteractive
WORKDIR /workspace

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential ca-certificates cmake git ninja-build pkg-config python3 \
    libeigen3-dev libgsl-dev libsqlite3-dev libxml2-dev \
    libsctp-dev autoconf automake libtool bison flex \
    && rm -rf /var/lib/apt/lists/*

RUN git clone -b develop https://github.com/wineslab/o-ran-e2sim /opt/e2sim \
    && cd /opt/e2sim/e2sim \
    && mkdir -p build && cd build \
    && cmake .. -DDEV_PKG=1 -DLOG_LEVEL=2 \
    && make -j2 package \
    && dpkg --install ./e2sim-dev_1.0.0_amd64.deb \
    && ldconfig

# Verify e2sim before building ns-3.
RUN ls /usr/local/include/e2sim/e2sim.hpp \
    && ls /usr/local/include/e2sim/E2SM-KPM-RANfunction-Description.h \
    && ls /usr/local/lib | grep e2sim

COPY . /workspace

ARG BUILD_JOBS=2
RUN ./ns3 configure --disable-python-bindings --enable-examples --disable-gtk \
    && ./ns3 build -j ${BUILD_JOBS}

CMD ["/bin/bash"]
