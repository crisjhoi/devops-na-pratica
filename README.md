# DevOps na Prática — API de Tarefas

Projeto da disciplina **DevOps na Prática**. A base é a automação do ciclo de vida
de uma aplicação: **testes**, **Integração Contínua (CI)**, **Entrega Contínua (CD)**,
**containers (Docker)** e **Infraestrutura como Código (Terraform)**.

A aplicação é uma **API de Tarefas** simples em Node.js — não é o foco da disciplina,
serve de base pra todo o processo de DevOps em volta dela.

- **Fase 1:** testes automatizados, pipeline de CI e IaC.
- **Fase 2:** containerização com Docker, Entrega Contínua (build + publicação da imagem) e scripts de deploy.

---

## O que tem nesse repositório

```
fase1-devops-na-pratica/
├── .github/workflows/ci.yml   -> pipeline de CI/CD (GitHub Actions)
├── src/
│   ├── app.js                 -> as rotas da API
│   └── server.js              -> sobe a API numa porta
├── tests/
│   └── tarefas.test.js        -> os testes automatizados
├── infra/
│   ├── main.tf                -> a infra na AWS (máquina EC2 + firewall)
│   ├── variables.tf           -> as configurações
│   ├── outputs.tf             -> o que o Terraform devolve no final
│   └── scripts/user-data.sh   -> instala e sobe a API quando a máquina liga
├── deploy/
│   └── deploy.sh              -> baixa a imagem e sobe o container
├── Dockerfile                 -> empacota a API num container
├── docker-compose.yml         -> sobe a API em container com um comando
├── docs/
│   └── documentacao-planejamento.md
└── package.json
```

---

## A API de Tarefas

É uma API REST pra gerenciar uma lista de tarefas. As rotas são:

| Método | Rota            | O que faz                        |
|--------|-----------------|----------------------------------|
| GET    | `/health`       | Diz se a API está no ar          |
| GET    | `/tarefas`      | Lista todas as tarefas           |
| GET    | `/tarefas/:id`  | Pega uma tarefa específica       |
| POST   | `/tarefas`      | Cria uma tarefa nova             |
| DELETE | `/tarefas/:id`  | Apaga uma tarefa                 |

Pra criar uma tarefa, manda um JSON assim:

```json
{ "titulo": "Estudar" }
```

---

## Como rodar na máquina

Precisa ter o [Node.js](https://nodejs.org) instalado (versão 18 ou mais nova).

```bash
npm install
npm start
```

A API fica em `http://localhost:3000`. Pra checar: `http://localhost:3000/health`.

---

## Como rodar com Docker

Precisa ter o [Docker](https://www.docker.com) instalado.

```bash
# constrói a imagem e sobe o container
docker compose up --build
```

A API fica em `http://localhost:3000`, igual. Pra parar: `docker compose down`.

---

## Como rodar os testes

```bash
npm test
```

Os testes usam **Jest** + **Supertest** e cobrem todas as rotas da API
(criar, listar, buscar, apagar e os casos de erro).

---

## Integração e Entrega Contínua (CI/CD)

A cada `push` ou Pull Request na `main`, o **GitHub Actions** roda o pipeline
([`.github/workflows/ci.yml`](.github/workflows/ci.yml)) com três jobs:

1. **Testes da aplicação** — instala o Node (18 e 20) e roda `npm test`.
2. **Validar Terraform** — confere a formatação e valida os scripts de infra.
3. **Entrega Contínua** — só roda depois que os dois passam, e só num push na `main`:
   constrói a imagem Docker e publica no **GitHub Container Registry (GHCR)**.

Se algo falhar, o pipeline fica vermelho e barra a entrega — nenhuma imagem é
publicada a partir de um código quebrado.

---

## Deploy com containers

A imagem publicada no GHCR fica em `ghcr.io/crisjhoi/fase1-devops-na-pratica:latest`.
O script [`deploy/deploy.sh`](deploy/deploy.sh) baixa essa imagem e sobe o container:

```bash
bash deploy/deploy.sh
```

A ideia é que qualquer máquina com Docker (inclusive a EC2 da infra) rode a aplicação
sem precisar instalar Node nem clonar o código — só baixa a imagem pronta e sobe.

---

## Infraestrutura como Código (Terraform)

Os scripts da pasta `infra/` provisionam a infra na **AWS** (pensado pro AWS Academy).
Em resumo, sobem uma máquina EC2 com um grupo de segurança (firewall) e, quando a
máquina liga, ela mesma instala o Node e sobe a API.

```bash
cd infra
cp terraform.tfvars.example terraform.tfvars

terraform init      # prepara o terraform
terraform plan      # mostra o que vai ser criado
terraform apply     # cria a infra de verdade
```

No final, o Terraform mostra a URL da API já pronta pra abrir no navegador.
