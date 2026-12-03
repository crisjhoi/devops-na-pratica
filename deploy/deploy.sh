#!/bin/bash
# baixa a imagem publicada no GHCR e sobe o container
set -e

IMAGEM="ghcr.io/crisjhoi/fase1-devops-na-pratica:latest"

docker pull "$IMAGEM"

# derruba a versão antiga, se estiver rodando
docker rm -f api-tarefas 2>/dev/null || true

# sobe a nova
docker run -d --name api-tarefas -p 3000:3000 --restart unless-stopped "$IMAGEM"

echo "API no ar em http://localhost:3000"
