# OpenConnect-GUI com reconexão automática

Cliente de VPN para Windows, compatível com o **Fortinet SSL VPN** (o mesmo tipo de VPN do
FortiClient), que **reconecta sozinho** quando a conexão cai. É o
[OpenConnect-GUI](https://gitlab.com/openconnect/openconnect-gui) 1.6.2, de código aberto, com
uma alteração: depois de uma queda que você não pediu, ele espera a rede voltar e faz o login
de novo com a senha salva no perfil.

## Baixar e instalar

1. Baixe o arquivo `OpenConnect-GUI-…-win64.zip` na página de
   [releases](../../releases/latest).
2. Siga o **[tutorial de instalação (PDF)](docs/Tutorial-instalacao.pdf)**, passo a passo e
   com as telas do programa.

Resumo para quem tem pressa: extraia o zip numa pasta, abra `openconnect-gui.exe`, crie o
perfil com o endereço **completo** do gateway (com a porta, por exemplo
`vpn.exemplo.edu.br:10443`) e o protocolo **Fortinet SSL VPN**, marque **Batch mode** no perfil
e conecte uma vez digitando usuário e senha.

## Como a reconexão funciona

- Só age quando a conexão cai sem você ter clicado em **Disconnect**: rede fora, fim da
  sessão no servidor, computador voltando da suspensão.
- Tenta de novo em 5 s, 15 s, 30 s e depois a cada 60 s. Antes de cada tentativa, testa se o
  gateway responde; enquanto a rede estiver fora, só espera.
- Com o gateway respondendo, faz um login normal com o usuário e a senha salvos. Depois de
  3 logins seguidos recusados, para e avisa, para não bloquear a sua conta se a senha mudou.
- Nunca abre a janela de senha sozinha.
- Pode ser desligada no menu **Settings > Reconnect automatically**.

A senha fica salva no registro do Windows, criptografada para a sua conta de usuário (DPAPI).
Qualquer pessoa que use a sua sessão do Windows consegue conectar a VPN com ela.

## Antes de usar

Confira com a equipe de TI da sua instituição se ela permite usar um cliente que não é o
oficial e guardar a senha no programa. Este projeto não tem ligação com a Fortinet nem com a
equipe que mantém o OpenConnect.

## Compilar

Veja [docs/COMPILAR.md](docs/COMPILAR.md). As mudanças em relação ao original estão no
[CHANGELOG](CHANGELOG.md); o README original do projeto está em
[README.upstream.md](README.upstream.md).

## Licença

GPL versão 2 ou posterior, como o original ([LICENSE.txt](LICENSE.txt)). O zip da release
inclui `THIRD-PARTY-NOTICES.txt` e a pasta `licenses/` com as licenças das bibliotecas que
acompanham o programa.
