# FROM ghcr.io/actions/actions-runner:latest
FROM ghcr.io/actions/actions-runner:2.337.0

ENV TZ="Europe/Riga"

ARG ORAS_VERSION=1.3.3
ARG RULES_RELEASE_ID=01a21d14-ee5d-7642-9e10-2cfd47fc8cd0

ENV PATH="/home/runner/.bun/bin:/home/runner/.cache/@7n/rules/bin:${PATH}"

# SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# # webpack 4 - doesn't support node 18.
# # ENV NODE_OPTIONS=--openssl-legacy-provider

RUN sudo apt update && sudo apt install -y apt-transport-https ca-certificates curl gnupg

# Node 26
RUN curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key | sudo gpg --dearmor -o /etc/apt/keyrings/nodesource.gpg
RUN echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_26.x nodistro main" | sudo tee /etc/apt/sources.list.d/nodesource.list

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
    google-cloud-cli \
    google-cloud-cli-gke-gcloud-auth-plugin \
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

# rules CLI and the pinned tools used by rules lint on self-hosted runners.
USER root
RUN rules_arch="$(dpkg --print-architecture)" && \
    case "${rules_arch}" in \
      amd64) rules_target=x86_64-unknown-linux-gnu; rules_sha=00f842c3cd82d16d9b04d60011c01a29f13175c8aa0ae7262460f0ffd650821e ;; \
      arm64) rules_target=aarch64-unknown-linux-gnu; rules_sha=7c18978f20e54e20bc1523981b6049b9789880c55b93eda2b785aaf2712a2bcf ;; \
      *) echo "Unsupported rules architecture: ${rules_arch}" >&2; exit 1 ;; \
    esac && \
    curl -fsSL "https://7n.ai/artifacts/rules-cli-release/${RULES_RELEASE_ID}/rules-cli-${rules_target}.tar.gz" -o /tmp/rules-cli.tar.gz && \
    echo "${rules_sha}  /tmp/rules-cli.tar.gz" > /tmp/rules-cli.sha256 && \
    sha256sum -c /tmp/rules-cli.sha256 && \
    tar -xzf /tmp/rules-cli.tar.gz -C /tmp rules-cli && \
    install -m 0755 /tmp/rules-cli /usr/local/bin/rules && \
    rm /tmp/rules-cli /tmp/rules-cli.tar.gz /tmp/rules-cli.sha256
USER 1001
RUN rules tools ensure actionlint rumdl oxfmt v8r && \
    rules --version && actionlint -version && rumdl --version && oxfmt --version && v8r --version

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
