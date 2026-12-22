# Comandos

Listagem de comandos utilizados para subir a docker e alteração das configurações.

Antes de tudo, os seguintes comanos foram executados para

Não precisar rodar docker com sudo:
```
sudo usermod -aG docker "$USER"
newgrp docker
```

## 1. Baixar a imagem Debian enxuta

```
docker pull debian:trixie-slim
```

 -- O que é: docker pull é o comando do cliente Docker para baixar imagens de um registry (por padrão, o Docker Hub).
 -- O que faz: busca a tag trixie-slim (Debian 13 stable enxuto) compatível com a arquitetura da sua máquina e grava as camadas no cache local.
 -- Por que usar: evita baixar pacotes desnecessários de desktop/documentação durante a montagem do serviço e mantém o ciclo de teste rápido.

## 2. Subir um container interativo para configurar/testar

```
docker run --rm -it --name lab-debian debian:trixie-slim bash
```

 -- O que é: docker run cria e inicia um container a partir de uma imagem; bash é o shell que será executado lá dentro.
 -- O que faz: --rm remove o container automaticamente ao sair (não deixa lixo parado); -it conecta seu terminal (STDIN + TTY) para digitar comandos; --name lab-debian dá um nome legível em vez de hash aleatório.
 -- Por que usar: é o jeito mais direto de validar dependências, usuários e permissões antes de escrever um Dockerfile definitivo.

 
## 3. Verificar o que você tem baixado e o que está rodando

```
docker images
docker ps -a
```

-- O que é: comandos de consulta do daemon Docker.
 -- O que faz: docker images lista as imagens locais (tag, ID, tamanho); docker ps -a lista containers ativos e encerrados.
 -- Por que usar: confirma se o pull concluiu e se não sobrou container travado com o mesmo --name.

## 4. Variante para testar arquitetura diferente (ex.: arm64 de TV box/placa)

```
docker run --rm -it --platform linux/arm64 debian:trixie-slim uname -m
```

-- O que é: --platform força a seleção do manifesto multi-arquitetura da imagem.
 -- O que faz: pede ao Docker/BuildKit para rodar o ambiente emulado como arm64 (se o host tiver suporte a emulação via binfmt_misc/QEMU) e imprime uname -m.
 -- Por que usar: evita descobrir tarde demais que um binário ou dependência não bate com o alvo ARM.
 
 Em caso de erro, esses são os pacores para instalação 
 
 Fedora 
```
sudo dnf install qemu-user-static-aarch64
sudo systemctl restart systemd-binfmt
```

 Arch
``` 
sudo pacman -Syu --needed qemu-user-static qemu-user-static-binfmt
sudo systemctl restart systemd-binfmt
```


 
