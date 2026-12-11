<h1 align="center">🌿 i3-rice</h1>
<p align="center"><i>Um rice para i3 inspirado na Maomao, de <b>Kusuriya no Hitorigoto</b> (Diários de uma Apotecária)</i></p>

<p align="center">
  <img src="assets/preview.png" alt="preview" width="800">
</p>

Paleta de verde-jade escuro, creme e dourado, com cantos arredondados, barra flutuante, dock minimalista e uma tela de bloqueio própria.

## ✨ O que tem

| Componente | App | Função |
|---|---|---|
| Gerenciador de janelas | [i3](https://i3wm.org) | tiling, gaps e bordas douradas no foco |
| Barra | [Polybar](https://github.com/polybar/polybar) | 5 áreas fixas (a ativa fica em branco), data com calendário, volume com slider, CPU, RAM e bandeja |
| Launcher | [Rofi](https://github.com/davatorium/rofi) | menu de apps com borda dourada |
| Terminal | [Kitty](https://sw.kovidgoyal.net/kitty/) | tema Maomao, levemente transparente |
| Compositor | [Picom](https://github.com/yshui/picom) | cantos arredondados e sombras |
| Dock | [Plank](https://launchpad.net/plank) | dock leve, esconde quando uma janela chega perto |
| Wallpaper | [feh](https://feh.finalrewind.org) | aplica o fundo |
| Prints | [Flameshot](https://flameshot.org) | `PrtSc` para capturar |
| Tela de bloqueio | `lock.py` (Python + Tk + PAM) | print desfocado, foto em círculo e senha em bolinhas |
| Utilitários | yad, jq, pavucontrol, playerctl, brightnessctl | calendário, slider de volume, etc. |
| Fonte | [JetBrains Mono](https://www.jetbrains.com/lp/mono/) | em tudo |

## 🚀 Instalação

Feito e testado no **MX Linux**. Deve funcionar em Debian e Ubuntu (usa `apt`).

```bash
git clone https://github.com/Guibe41/i3-rice.git
cd i3-rice
./install.sh
```

O instalador pergunta o caminho do seu wallpaper, a foto da tela de bloqueio (opcional) e o layout do teclado. Suas configs atuais **não são apagadas**: ficam em `~/.config/<pasta>.bak-<data>`.

Depois, faça logout e escolha **i3** na tela de login.

> O wallpaper do preview não está no repositório por ser arte de terceiros. Use o seu favorito; no [Wallhaven](https://wallhaven.cc) tem muita arte da Maomao.

## ⌨️ Atalhos

`Super` = tecla Windows.

| Atalho | Ação |
|---|---|
| `Super+Enter` | abre o terminal (Kitty) |
| `Super+W` | abre o Rofi |
| `Super+Q` / `Alt+F4` | fecha a janela em foco |
| `Super+E` | gerenciador de arquivos (Dolphin ou Thunar) |
| `Super+B` | navegador |
| `Super+I` | configurações do KDE |
| `Super+L` | bloqueia a tela |
| `Super+D` | esconde todas as janelas / traz de volta |
| `Super+1…5` | vai para a área de trabalho |
| `Super+Shift+1…5` | manda a janela para a área |
| `Super+Tab` | volta para a última área |
| `Super+Ctrl+←/→` | área anterior / próxima |
| `Super+Setas` | move a janela (troca de lugar com a vizinha) |
| `Super+Alt+Setas` | muda o foco |
| `Super+Shift+Setas` | redimensiona a janela |
| `Ctrl` + botão direito | redimensiona com o mouse |
| `Super+H` / `Super+V` | divide lado a lado / em cima e embaixo |
| `Super+F` | tela cheia |
| `Super+Space` | alterna flutuante |
| `Super+9` | alterna entre 1024x768 (modo jogo) e a resolução normal |
| `PrtSc` / `Shift+PrtSc` | print de área / da tela toda |
| `Super+Shift+R` | reinicia o i3 |
| `Super+Shift+E` | sai do i3 |

## 🎨 Paleta

| Cor | Hex |
|---|---|
| Fundo (jade escuro) | `#1b2a26` |
| Painel | `#24382f` |
| Jade | `#6f8f82` |
| Dourado | `#c9a24b` |
| Creme | `#f4efe3` |
| Vermelho queimado | `#a8473d` |

Para trocar o tema, mude essas cores em `config/i3/config`, `config/polybar/config.ini`, `config/rofi/config.rasi` e `config/kitty/kitty.conf`.

## 📁 Estrutura

```
i3-rice/
├── install.sh          instalador
├── config/
│   ├── i3/             config, lock.py, peek.sh, res.sh
│   ├── polybar/        config.ini e scripts (áreas, volume)
│   ├── rofi/
│   ├── kitty/
│   └── picom/
└── assets/             prints do rice
```

## ⚠️ Avisos

- A tela de bloqueio (`lock.py`) é um script próprio e simples, ótimo para uso pessoal, mas não é tão blindada quanto o `i3lock`. Se ficar preso nela, use `Ctrl+Alt+F2`, entre no terminal e rode `pkill -f lock.py`.
- O modo `Super+9` usa `xrandr` e espera que o monitor tenha o modo 1024x768.

## 📝 Licença

[MIT](LICENSE). Sinta-se livre para modificar e compartilhar.
