# Test image: JDK, Maven and the tools the test stack needs (psql, openssl, crane).
# CI passes the newest versions as build args (.github/workflows/build-ci-java-images.yml); the defaults are for local builds.
ARG JDK_TAG=25-jdk
FROM docker.io/library/eclipse-temurin:${JDK_TAG}

ARG NODE_VERSION=24.22.3
ARG MAVEN_VERSION=3.9.16
ARG CRANE_VERSION=v0.22.1
ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get upgrade -y \
    && apt-get install -y --no-install-recommends git curl ca-certificates postgresql-client openssl \
    && rm -rf /var/lib/apt/lists/*

# actions/checkout and the other actions need node.
RUN cd /tmp \
    && file="node-v${NODE_VERSION}-linux-x64.tar.gz" \
    && curl -fsSLO "https://nodejs.org/dist/v${NODE_VERSION}/${file}" \
    && curl -fsSL "https://nodejs.org/dist/v${NODE_VERSION}/SHASUMS256.txt" | grep " ${file}\$" | sha256sum -c - \
    && tar -xzf "${file}" -C /usr/local --strip-components=1 \
    && rm "${file}"

RUN cd /tmp \
    && file="apache-maven-${MAVEN_VERSION}-bin.tar.gz" \
    && url="https://repo.maven.apache.org/maven2/org/apache/maven/apache-maven/${MAVEN_VERSION}/${file}" \
    && curl -fsSLO "${url}" \
    && echo "$(curl -fsSL "${url}.sha512")  ${file}" | sha512sum -c - \
    && tar -xzf "${file}" -C /opt \
    && ln -s "/opt/apache-maven-${MAVEN_VERSION}/bin/mvn" /usr/local/bin/mvn \
    && rm "${file}"

RUN cd /tmp \
    && file="go-containerregistry_Linux_x86_64.tar.gz" \
    && base="https://github.com/google/go-containerregistry/releases/download/${CRANE_VERSION}" \
    && curl -fsSLO "${base}/${file}" \
    && curl -fsSL "${base}/checksums.txt" | grep " ${file}\$" | sha256sum -c - \
    && tar -xzf "${file}" -C /usr/local/bin crane \
    && rm "${file}"
