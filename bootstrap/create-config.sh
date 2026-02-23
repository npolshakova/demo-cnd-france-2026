#!/bin/bash

kubectl_config() {
  local USERNAME=$1
  local PASSWORD=$2
  local ISSUER=https://keycloak.kind.cluster:8443/realms/master
  local ENDPOINT=$ISSUER/protocol/openid-connect/token

  # Fetch both tokens in a single request
  local RESPONSE=$(curl -s -k -X POST $ENDPOINT \
    -d grant_type=password \
    -d client_id=kube \
    -d client_secret=kube-client-secret \
    -d username=$USERNAME \
    -d password=$PASSWORD \
    -d scope=openid \
    -d response_type=id_token)

  local ID_TOKEN=$(echo "$RESPONSE" | jq -r '.id_token')
  local REFRESH_TOKEN=$(echo "$RESPONSE" | jq -r '.refresh_token')

  # Encode CA for macOS/Linux
  local CA_DATA=""
  if [[ "$(uname)" == "Darwin" ]]; then
    CA_DATA=$(base64 < .ssl/cert.pem | tr -d '\n')
  else
    CA_DATA=$(base64 -w0 .ssl/cert.pem)
  fi
  CA_DATA=$(echo "$CA_DATA" | tr -d '\n')

  # Configure kubectl credentials and context
  kubectl config set-credentials $USERNAME \
    --auth-provider=oidc \
    --auth-provider-arg=client-id=kube \
    --auth-provider-arg=client-secret=kube-client-secret \
    --auth-provider-arg=idp-issuer-url=$ISSUER \
    --auth-provider-arg=id-token=$ID_TOKEN \
    --auth-provider-arg=refresh-token=$REFRESH_TOKEN \
    --auth-provider-arg=idp-certificate-authority-data=$CA_DATA

  kubectl config set-context $USERNAME --cluster=kind-kind --user=$USERNAME
}

# Create contexts for users
kubectl_config user-admin user-admin
kubectl_config user-dev user-dev