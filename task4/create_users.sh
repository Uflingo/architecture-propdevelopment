#!/bin/bash
set -e

CERTS_DIR="./user-certs"
mkdir -p $CERTS_DIR

create_user() {
    local username=$1
    local groups=$2

    openssl genrsa -out $CERTS_DIR/$username.key 2048 2>/dev/null

    openssl req -new -key $CERTS_DIR/$username.key \
        -out $CERTS_DIR/$username.csr \
        -subj "/CN=$username/O=$groups" 2>/dev/null

    sudo openssl x509 -req -in $CERTS_DIR/$username.csr \
        -CA /var/lib/minikube/certs/ca.crt \
        -CAkey /var/lib/minikube/certs/ca.key \
        -CAcreateserial \
        -out $CERTS_DIR/$username.crt \
        -days 365 2>/dev/null

    kubectl config set-credentials $username \
        --client-certificate=$CERTS_DIR/$username.crt \
        --client-key=$CERTS_DIR/$username.key

    kubectl config set-context $username-context \
        --cluster=minikube \
        --user=$username
}

create_user "user1" "devops_group"
create_user "user2" "developers_group"
create_user "user3" "sre_group"
create_user "user4" "security_manager_group"
