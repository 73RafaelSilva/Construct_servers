# Sistema de confiança entre servidores

Neste arquivo consta documentado o sistema de confiança pré configurando entre servidores, de maneira a reduzir retrabalho, automatizando as configurações associadas a login, chaves ssh, cadeia de certificados e autorização vpn.

## Arquitetura 
 -- Root CA (offline / guardada com cuidado na sua máquina): autoassinada, validade longa (ex.: 5–10 anos). Idealmente fica fora do repo Git e protegida.
 -- Intermediate CA (opcional, boa prática): assinada pela Root CA, usada para emitir certificados diários (evita expor a chave raiz).
 -- Certificados de servidor (SANs com IP e/ou FQDN): assinados pela CA, instalados nos serviços (ex.: Nginx/Caddy/Traefik).

## Execuções

criando nosso certificado alto assinado que servirá como pilar de confiança para todo o ambiente.

```
cd segredo/ca
openssl genpkey -algorithm ED25519 -out ca.key
openssl req -x509 -new -key ca.key -sha256 -days 3650 \
  -subj "/CN=Lab Root CA" -out ca.crt
```

 -- O que é: genpkey gera chave privada; req -x509 cria um certificado autoassinado (X.509).
 -- O que faz: cria ca.key (chave privada da CA) e ca.crt (certificado público raiz válido por 10 anos).





