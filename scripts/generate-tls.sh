#!/usr/bin/env bash

set -euo pipefail

umask 077

BASE_DIR="${HOME}/.local/share/homelab-openbao"
CA_DIR="${BASE_DIR}/ca"
TLS_DIR="${BASE_DIR}/tls"

mkdir -p "${CA_DIR}" "${TLS_DIR}"

if [[ ! -f "${CA_DIR}/ca.key" ]]; then
    openssl genrsa \
        -out "${CA_DIR}/ca.key" 4096

    openssl req -x509 -new -sha256 \
        -key "${CA_DIR}/ca.key" \
        -days 3650 \
        -subj "/CN=Homelab OpenBao Root CA" \
        -addext "basicConstraints=critical,CA:TRUE" \
        -addext "keyUsage=critical,keyCertSign,cRLSign" \
        -out "${CA_DIR}/ca.crt"
fi

openssl genrsa \
    -out "${TLS_DIR}/tls.key" 2048

openssl req -new \
    -key "${TLS_DIR}/tls.key" \
    -subj "/CN=host.k3d.internal" \
    -out "${TLS_DIR}/tls.csr"

openssl x509 -req \
    -in "${TLS_DIR}/tls.csr" \
    -CA "${CA_DIR}/ca.crt" \
    -CAkey "${CA_DIR}/ca.key" \
    -CAcreateserial \
    -out "${TLS_DIR}/tls.crt" \
    -days 365 \
    -sha256 \
    -extfile <(cat <<EOF
basicConstraints=critical,CA:FALSE
keyUsage=critical,digitalSignature,keyEncipherment
extendedKeyUsage=serverAuth
subjectAltName=DNS:localhost,DNS:openbao,DNS:host.k3d.internal,IP:127.0.0.1
EOF
)

cp "${CA_DIR}/ca.crt" "${TLS_DIR}/ca.crt"

rm "${TLS_DIR}/tls.csr"

chmod 644 "${TLS_DIR}/ca.crt"
chmod 644 "${TLS_DIR}/tls.crt"
chmod 600 "${TLS_DIR}/tls.key"

echo "TLS certificates generated in ${TLS_DIR}"
