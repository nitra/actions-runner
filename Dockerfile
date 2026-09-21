# FROM ghcr.io/actions/actions-runner:latest
FROM ghcr.io/actions/actions-runner:2.337.0

ENV TZ="Europe/Riga"

ARG ORAS_VERSION=1.3.3

# SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# # webpack 4 - doesn't support node 18.
# # ENV NODE_OPTIONS=--openssl-legacy-provider

RUN sudo apt update && sudo apt install -y apt-transport-https ca-certificates curl gnupg

# Node 24
RUN curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key | sudo gpg --dearmor -o /etc/apt/keyrings/nodesource.gpg
RUN echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_24.x nodistro main" | sudo tee /etc/apt/sources.list.d/nodesource.list

# # Install:
# # yarn, google-cloud-sdk
# # libodbc1 для mssql npm пакета
# # hadolint ignore=DL3004
# # xvfb для кипра
RUN echo "deb [signed-by=/usr/share/keyrings/cloud.google.gpg] http://packages.cloud.google.com/apt cloud-sdk main" | sudo tee -a /etc/apt/sources.list.d/google-cloud-sdk.list \
    && curl https://packages.cloud.google.com/apt/doc/apt-key.gpg | sudo apt-key --keyring /usr/share/keyrings/cloud.google.gpg  add -&& curl https://packages.cloud.google.com/apt/doc/apt-key.gpg | sudo apt-key --keyring /usr/share/keyrings/cloud.google.gpg  add -

RUN sudo apt update && \
    sudo apt-get install -y \
    nodejs \
    zip \
    # npm \
    tzdata \
    #     build-essential \
    google-cloud-sdk \
    google-cloud-sdk-gke-gcloud-auth-plugin \
    kubectl \
    --no-install-recommends
#     libgtk2.0-0 libgtk-3-0 libgbm-dev libnotify-dev libgconf-2-4 libnss3 libxss1 libasound2 libxtst6 xauth xvfb \
#     libodbc1 \
#     git-lfs \
#     # https://cloud.google.com/blog/products/containers-kubernetes/kubectl-auth-changes-in-gke

RUN cd /tmp && \
    oras_arch="$(dpkg --print-architecture)" && \
    oras_archive="oras_${ORAS_VERSION}_linux_${oras_arch}.tar.gz" && \
    curl -fsSLO "https://github.com/oras-project/oras/releases/download/v${ORAS_VERSION}/${oras_archive}" && \
    curl -fsSLO "https://github.com/oras-project/oras/releases/download/v${ORAS_VERSION}/oras_${ORAS_VERSION}_checksums.txt" && \
    grep " ${oras_archive}$" "oras_${ORAS_VERSION}_checksums.txt" > oras.checksum && \
    sha256sum -c oras.checksum && \
    tar -zxf "${oras_archive}" -C /tmp oras && \
    sudo install -m 0755 /tmp/oras /usr/local/bin/oras && \
    rm -f "${oras_archive}" "oras_${ORAS_VERSION}_checksums.txt" oras.checksum oras

#     qemu \


# && \
RUN sudo npm install -g corepack
RUN curl -fsSL https://bun.com/install | bash

# RUN node --version && npm --version
# додаємо depcheck щоб швидше запускався
RUN npx -y depcheck --version && \
    npx -y oxlint --version && \
    npx -y eslint --version && \
    npx -y hasura-cli@2.36.2 version

# RUN curl -sL firebase.tools | bash

RUN sudo rm -rf /var/lib/apt/lists/*

# RUN gcloud auth configure-docker europe-west4-docker.pkg.dev,europe-north1-docker.pkg.dev
COPY prepare-gcloud.sh ./
