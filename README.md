# GsThumbMaker

Editor de thumbnails no estilo Minecraft que roda direto no navegador: monte uma cena 3D com jogadores, blocos e itens, ponha texto e efeitos de luz e exporte em PNG ou JPG.

## Como abrir

Abra o `index.html` no navegador (Edge ou Chrome). Não precisa de servidor nem de instalação; só de internet, para carregar o Three.js e as fontes.

## O que dá para fazer

- **Jogadores** com skin pelo nick do Minecraft ou por arquivo, poses prontas e **edição de pose**: clique em "Editar pose" (ou duplo clique no jogador) e depois no braço, na perna ou na cabeça para girar cada parte.
- **Item na mão** em cada braço: espadas, ferramentas, poções e outros.
- **Blocos** que se encaixam uns nos outros ao arrastar, e um modo para construir estruturas bloco a bloco.
- **Gizmo** com setas para mover (W) e anéis para girar (E).
- **Efeitos de luz**: brilho, raios, holofote, reflexo de lente, luz lateral, brilhinhos e vinheta, e climas para a cena 3D (dia, pôr do sol, noite, Nether…).
- **Texto** com estilos de thumb, imagens, contorno, brilho e sombra em qualquer camada.
- Painéis laterais recolhíveis e tela cheia (F).

## Texturas reais do Minecraft (opcional)

Sem configuração nenhuma, o editor usa texturas desenhadas por código. Para usar as texturas reais do jogo, gere o arquivo `js/mc-textures.js` a partir do jar do Minecraft 1.20.1 instalado no seu PC:

```powershell
.\tools\gerar_texturas.ps1 -Jar "caminho\para\1.20.1.jar" -Skin "caminho\para\sua-skin.png"
```

Esse arquivo contém texturas da Mojang e fica fora do repositório: é só para uso pessoal.

## Atalhos

| Tecla | Ação |
| --- | --- |
| W / E | mover / girar |
| P | editar pose do jogador |
| A / L | painel de ajustes / camadas |
| F | tela cheia |
| Ctrl+Z / Ctrl+Y | desfazer / refazer |
| Ctrl+D | duplicar |
| Del | apagar |
| Esc | voltar um passo / tirar a seleção |

Projeto independente, sem ligação com a Mojang ou a Microsoft.
