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
├── Dockerfile                 # Único (modelo reutilizável)
├── scripts/
│   └── emitir-cert.sh         # Gera CSR + assina com a CA usando o hostname/FQDN
├── configs/
│   ├── sshd_config
│   └── entrypoint.sh
└── segredo/                   # No .gitignore (NUNCA commitar)
    ├── ca/
    │   ├── ca.key             # Chave privada da CA (fica só na sua máquina)
    │   └── ca.crt             # Certificado público da CA (pode ir na imagem/ISO)
    └── nodes/
        ├── srv01/
        │   ├── srv01.key
        │   ├── srv01.crt
        │   └── srv01.ext
        └── srv02/
            ├── srv02.key
            ├── srv02.crt
            └── srv03.ext


