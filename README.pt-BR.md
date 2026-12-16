# Lume

[English](README.md) · **Português**

Um temporizador minimalista para Linux. Escolha um dos seis tempos fixos, salve seus próprios intervalos ou use a tela cheia para acompanhar a contagem de longe.

## Instalar no Linux

Em um computador Linux x86-64 com Snap, instale com um comando.

```bash
sudo snap install lume-timer
```

Abra **Lume** no menu ou digite `lume-timer` no terminal. [Ver na Snap Store](https://snapcraft.io/lume-timer)

### Outras formas de instalar

**[Baixar para Lux, Ubuntu, Mint ou Debian](https://github.com/Felandim/lume/releases/latest/download/lume.deb)** · [Flatpak](https://github.com/Felandim/lume/releases/latest/download/Lume-x86_64.flatpak) · [AppImage](https://github.com/Felandim/lume/releases/latest/download/Lume-x86_64.AppImage)

Para computadores Intel ou AMD de 64 bits. Abra o arquivo `.deb`, clique em **Instalar** e procure **Lume** no menu.

Se preferir o terminal, no Lux, Ubuntu, Mint ou Debian, use

```bash
curl -fLO https://github.com/Felandim/lume/releases/latest/download/lume.deb && sudo apt install ./lume.deb
```

<details>
<summary>Como abrir o Flatpak ou o AppImage</summary>

- **Flatpak** — abra o arquivo na loja de aplicativos e confirme a instalação do ambiente Freedesktop, se solicitado.
- **AppImage** — em **Propriedades → Permissões**, permita a execução e dê dois cliques. Sem FUSE, execute `./Lume-x86_64.AppImage --appimage-extract-and-run` na pasta do arquivo.

</details>

<p align="center">
  <img src="docs/window.png" width="36%" alt="Ajuste do tempo no Lume">
  <img src="docs/lume.gif" width="36%" alt="Demonstração de cinco segundos">
</p>

## Controles

Clique nos dígitos para escrever horas, minutos ou segundos. Também é possível usar as setas ou a roda do mouse. O botão circular restaura a duração inicial. Arraste o fundo para mover a janela.

Ajuste os números e clique em **+ Salvar tempo atual**. Os tempos personalizados aparecem acima dos seis fixos. Use **+** para salvar outro, **×** para remover e as setas laterais para navegar. Os valores ficam em `~/.config/Lume/Timer.ini` por padrão.

Clique no quadrado no topo ou dê dois cliques no fundo para maximizar e restaurar.

| Tecla | Ação |
|---|---|
| F11 | Alternar tela cheia |
| Esc | Sair da tela cheia ou restaurar a janela |
| Espaço | Iniciar, pausar ou retomar |
| Ctrl+R | Restaurar o tempo configurado |
| Ctrl+T | Alternar janela sempre visível |
| Ctrl+Q | Sair e cancelar a contagem |

Minimizar mantém o alarme ativo. O relógio CLOCK_BOOTTIME inclui a suspensão do computador. O alarme vencido durante a suspensão é entregue ao voltar, sem acordar o computador. A fixação de janelas depende do gerenciador de janelas, especialmente em Wayland.

![Lume maximizado](docs/maximized.png)

<details>
<summary>Para desenvolvedores · Compilar o código-fonte</summary>

Testado no Lux 2 x86-64 com GNOME, X11 e Wayland. A interface está em português. Para compilar com o Qt instalado no sistema, use C++17, CMake 3.21+, Ninja e Qt 6.8+ com Quick, Controls, Shapes, Effects, DBus e Test.

```bash
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build -j4
ctest --test-dir build --output-on-failure
./build/lume
```

### Alternativa com SDK local no Lux 2 x86-64

Com G++, Python 3, curl e APT disponíveis, execute na raiz do projeto. A primeira linha prepara o SDK local quando as ferramentas ainda não estão instaladas. O ícone já está incluído. Sua regeneração opcional requer python3-cairo.

```bash
python3 bootstrap.py
source env.sh
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build -j4
ctest --test-dir build --output-on-failure
bash install.sh
~/.local/bin/lume
```

O instalador usa o SDK em .sdk e grava a aplicação em ~/.local/lib/lume. A interface usa Quicksand e Cantarell, o som usa pw-play, paplay ou o serviço de notificações e a notificação usa o D-Bus da sessão.

O teste opcional abaixo mede os quadros e dispara o alarme real. O segundo executa os testes gráficos em um compositor GNOME temporário.

```bash
LUME_LIVE_TEST=1 QT_QPA_PLATFORM=xcb build/check_timer interface
dbus-run-session -- bash tests/wayland.sh
```

</details>

## Licença

[MIT](LICENSE). As dependências mantêm suas próprias licenças.
