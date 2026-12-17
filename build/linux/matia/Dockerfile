# Entorno para empaquetar Matia Code en Linux. Lo usa scripts/empaquetar-linux.sh.
# La versión de Node.js debe coincidir con .nvmrc y la de pnpm con package.json.
ARG NODE_VERSION
FROM node:${NODE_VERSION}-bookworm
ARG PNPM_VERSION
RUN apt-get update \
	&& apt-get install -y --no-install-recommends \
		dpkg-dev fakeroot file git libkrb5-dev libx11-dev libxkbfile-dev \
		pkg-config python-is-python3 python3 rpm xz-utils \
	&& rm -rf /var/lib/apt/lists/* \
	&& npm install -g "pnpm@${PNPM_VERSION}"
