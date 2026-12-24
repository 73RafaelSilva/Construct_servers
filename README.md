# Construct_servers

Nossa meta aquié gerar uma aplicação simples que sobe dockers pré configuradas padrão, já com um sistema de confiança e gerenciamento instaurado e posteriormente migrar os serviços e configs das dockers para ISOs bootaveis.

## Roadmap de entregáveis

1. **MVP 1 (atual):** Perfil `debian-trixie` funcional com SSH via chave, PKI local (`segredo/ca`) e provisionamento automatizado com rollback (`scripts/gera-docker-debian.sh`).
2. **MVP 2:** Perfil experimental `samba-ad-dc` em laboratório.
3. **MVP 3:** Empacotamento de configurações/rootfs e testes de boot em hardware alvo (ex.: Vostro x86_64; emulação `arm64` via `binfmt_misc`/QEMU no lab).

## Aplicações meta (futuro)

- Gestão de vulnerabilidades
- Backup
- Gestão de ativos / diretório (Samba AD DC em lab)
- SIEM
- File server

## Arquitetura atual

```text
construct_servers/
├── README.md
├── docs/
│   ├── cmd_subir_docker.md
│   └── sistema_confianca.md
├── profiles/
│   └── debian-trixie/
│       ├── Dockerfile
│       └── configs/
│           ├── entrypoint.sh
│           └── sshd_config
├── scripts/
│   ├── emitir-cert.sh
│   └── gera-docker-debian.sh
└── segredo/                  # Ignorado no Git (exceto .gitkeep)
    ├── ca/
    └── nodes/
	    ├── ca/
	    └── nodes/
```

## Documentação

- [Comandos e automação Docker](docs/cmd_subir_docker.md)
- [Sistema de confiança e PKI](docs/sistema_confianca.md)
