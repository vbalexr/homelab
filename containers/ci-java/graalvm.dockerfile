# Build image for native compile jobs: GraalVM plus what a CI job needs before it can check out and build.
# CI passes the newest versions as build args (.github/workflows/build-ci-java-images.yml); the defaults are for local builds.
ARG GRAALVM_TAG=25.0.2-ol9
# The -ol9 tag runs on CPUs without x86-64-v3; the default Oracle Linux 10 one does not.
FROM ghcr.io/graalvm/native-image-community:${GRAALVM_TAG}

ARG NODE_VERSION=24.23.0
ARG MAVEN_VERSION=3.9.16

RUN microdnf install -y git tar gzip findutils \
    && microdnf clean all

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
