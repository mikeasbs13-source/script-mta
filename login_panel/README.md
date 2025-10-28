# Painel de Login Moderno para MTA:SA

Este recurso adiciona um painel de login moderno construído em **Lua** para o MTA:SA. Ele oculta HUD, radar e chat até que o jogador esteja autenticado, reproduz música de fundo opcional e bloqueia comandos antes do login.

## Instalação
1. Copie a pasta `login_panel` para o diretório de recursos do seu servidor MTA (`mods/deathmatch/resources`).
2. Substitua os arquivos em `login_panel/assets/` pelos seus próprios:
   - `background.png`: imagem de fundo do painel (recomendado 1920×1080).
   - `logo.png`: logotipo exibido sobre o formulário (opcional, deixe o arquivo vazio ou remova a referência no `config.lua`).
   - `music.mp3`: música de fundo (defina `music = false` no `config.lua` para desativar).
   - `Roboto-Bold.ttf` e `Roboto-Regular.ttf`: fontes usadas na interface. Substitua por outras se preferir.
3. Adicione o recurso ao `mtaserver.conf`:
   ```xml
   <resource src="login_panel" startup="1" protected="0" />
   ```
4. Inicie o recurso com `start login_panel` dentro do console do servidor.

## Configuração
Todas as opções estão centralizadas no arquivo [`config.lua`](config.lua). Edite os caminhos dos arquivos, textos e comportamento do painel sem alterar o código principal.

## Funcionalidades
- Painel com design moderno baseado em DirectX.
- Música e arte de fundo configuráveis.
- Oculta HUD, radar, chat e cursor até a autenticação.
- Bloqueio de comandos e mensagens de chat antes do login.
- Feedback visual durante o processo de autenticação.

## Segurança
Os dados do login são enviados ao servidor através do evento `loginPanel:attemptLogin`, onde as credenciais são validadas via contas padrão do MTA (`getAccount`/`logIn`). Os comandos e o chat permanecem bloqueados até que `logIn` retorne sucesso.

## Créditos
Criado por IA (ChatGPT) a pedido do usuário.

