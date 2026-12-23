# Construct_servers

Repositório gerado com a finalidade de guardar as configs e anotações ao longo dessa intensiva de gerar conteiners dockers, configurar as aplicações desejadas, converter para ISOs bootaveis e enfim criação do homelab com um ambiente de multiplos servidores reciclados.

## Aplicações meta

-- Gestão de vulnerabilidade
-- Backup 
-- Gestão de ativos (AD)
-- SIEM
-- File Server

## Sistemas operacionais

-- debian:bookworm-slim

Escolha como primeira opção teste para o projeto. testes realizados na sequeincia serão documentados.

## Arquitetura proposta

construct_servers/
├── README.md
├── docs/
│   ├── cmd_subir_docker.md
│   └── sistema_confianca.md
├── scripts/
│   └── emitir-cert.sh
├── profiles/
│   ├── debian-trixie/
│   │   ├── Dockerfile
│   │   └── configs/              # Sem o 'configs/configs' duplicado
│   │       ├── entrypoint.sh
│   │       └── sshd_config
│   └── samba-ad-dc/              # Perfil experimental de AD no Linux
│       ├── Dockerfile
│       └── configs/
└── segredo/                      # No .gitignore

