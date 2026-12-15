# GsThumbMaker

Editor de thumbnails no estilo Minecraft que roda direto no navegador: monte uma cena 3D com jogadores, mobs, blocos e itens, ponha texto e efeitos de luz e exporte em PNG ou JPG.

**Usar online:** https://gswolf101.github.io/GsThumbMaker/

## Como abrir

Use o link acima, no computador ou no celular. Para usar sem internet, abra o `index.html` no navegador (Edge ou Chrome). Não precisa de servidor nem de instalação; só de internet na primeira vez, para carregar o Three.js e as fontes.

## O que dá para fazer

- **Formato YouTube (16:9) ou Shorts (9:16)**, com troca por um clique no topo.
- **Jogadores** com skin pelo nick do Minecraft ou por arquivo, poses prontas e **edição de pose**: clique em "Editar pose" (ou duplo clique no jogador), pegue o braço, a perna ou a cabeça e arraste: a parte gira na junta seguindo o mouse ou o dedo. Os anéis e os controles deslizantes servem para o ajuste fino.
- **Mobs**: zumbi, esqueleto, creeper, enderman, aranha, porco, vaca, ovelha, galinha, lobo, aldeão, golem de ferro, slime, blaze, piglin e outros, com pose editável.
- **Itens em 3D** na cena ou **em 2D** como figurinha, incluindo lança, maça e escudo.
- **Item na mão** em cada braço: espadas, ferramentas, escudo, poções e outros.
- **Blocos** que se encaixam uns nos outros ao arrastar, e um modo para construir estruturas bloco a bloco.
- **Natureza pronta**: árvores (carvalho, bétula, pinheiro, cerejeira) e planícies de 10×10, 15×15 e 20×20.
- **Céus prontos**: céu, pôr do sol, amanhecer, noite, nublado, tempestade com raio, neve, aurora, embaixo d’água, Nether e End. Dá para escolher a posição e o tamanho do sol, a quantidade de nuvens, a chuva ou a neve, o brilho no horizonte e as próprias cores.
- **Gizmo** com setas para mover (G) e anéis para girar (R). A câmera anda com WASD, Espaço e Shift, como no Minecraft.
- **Efeitos de luz**: brilho, raios, holofote, reflexo de lente, luz lateral, brilhinhos e vinheta, e climas para a cena 3D (dia, pôr do sol, noite, Nether…).
- **Texto** com estilos de thumb, imagens, contorno, brilho e sombra em qualquer camada.
- Painéis laterais recolhíveis e tela cheia (F).
- **Celular**: palco em cima, painel em gaveta e barra de ícones embaixo; um dedo move ou gira, dois dedos dão zoom.

## Texturas do Minecraft

O site baixa sozinho as texturas do jogo na primeira visita, direto do navegador de quem usa, a partir de um espelho público dos arquivos do Minecraft ([InventivetalentDev/minecraft-assets](https://github.com/InventivetalentDev/minecraft-assets)). Elas ficam guardadas no navegador para as próximas visitas. Nenhuma textura da Mojang fica neste repositório. Sem internet, o editor usa texturas desenhadas por código.

Também dá para usar as texturas do seu próprio jogo:

1. **No próprio site:** na aba Blocos, Mobs ou Itens, clique em "Abrir .jar do Minecraft…" e escolha o `.jar` da versão instalada (por exemplo `%APPDATA%\.minecraft\versions\1.21.4\1.21.4.jar`). As texturas são lidas no seu navegador, não são enviadas para lugar nenhum, e ficam guardadas para a próxima visita.
2. **Gerando um arquivo:** rode o script abaixo para criar `js/mc-textures.js`. Ele usa o jar mais novo e, se você tiver, o da 1.20.1 para os mobs que mudaram de formato depois.

```powershell
.\tools\gerar_texturas.ps1 -Jar "caminho\para\versao.jar" -JarAntigo "caminho\para\1.20.1.jar" -Skin "caminho\para\sua-skin.png"
```

Esse arquivo contém texturas da Mojang e fica fora do repositório: é só para uso pessoal.

## Atalhos

| Tecla | Ação |
| --- | --- |
| W A S D | andar com a câmera (como no Minecraft) |
| Espaço / Shift | subir / descer a câmera |
| Q / E | girar a câmera |
| G / R | mover / girar o selecionado |
| P | editar pose do jogador ou mob |
| B | construir (estruturas) |
| I / L | painel de ajustes / camadas |
| F | tela cheia |
| Ctrl+Z / Ctrl+Y | desfazer / refazer |
| Ctrl+D | duplicar |
| Del | apagar |
| Esc | voltar um passo / tirar a seleção |

Projeto independente, sem ligação com a Mojang ou a Microsoft.
