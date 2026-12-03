# imagem base enxuta do Node
FROM node:20-alpine

WORKDIR /app

# instala só as dependências de produção
COPY package*.json ./
RUN npm ci --omit=dev

# copia o código da aplicação
COPY src ./src

# a API escuta na 3000
EXPOSE 3000

CMD ["node", "src/server.js"]
