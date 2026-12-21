# Dotfiles

Configuraciones personales gestionadas con **GNU Stow** para mantener todo centralizado y fácil de replicar en cualquier máquina Linux.

## Contenido

| Paquete   | Ruta destino        | Descripción                                                                                                                                           |
| :-------- | :------------------ | :---------------------------------------------------------------------------------------------------------------------------------------------------- |
| `nvim`    | `~/.config/nvim`    | Configuración de Neovim 0.12+ (`vim.pack`, `ui2`, LSP nativo, `blink.cmp`, `snacks.nvim`, `oil.nvim`, `flash.nvim`, `which-key.nvim`, `conform.nvim`) |
| `tmux`    | `~/.tmux.conf`      | Configuración de tmux                                                                                                                                 |
| `lazygit` | `~/.config/lazygit` | Lazygit con `delta` como paginador y apertura remota en la ventana activa de Neovim (`$NVIM`)                                                         |

---

## Prerequisitos

En Arch / CachyOS:

```bash
sudo pacman -S stow git neovim ripgrep fd lazygit git-delta nodejs npm gcc curl tar
npm install -g --allow-scripts=tree-sitter-cli tree-sitter-cli
```

- **Fuente:** una [Nerd Font](https://www.nerdfonts.com/) configurada en tu terminal (para iconos de `mini.icons`, `lualine`, `oil` y `which-key`).

---

## Instalación en una máquina nueva

1. Clona este repositorio en tu carpeta personal:

```bash
git clone <URL_DE_TU_REPO> ~/dotfiles
cd ~/dotfiles
```

2. (Opcional) Verifica qué enlaces va a crear `stow` sin aplicar cambios:

```bash
stow -nvt ~ nvim tmux lazygit
```

3. Crea los enlaces simbólicos:

```bash
stow -t ~ nvim tmux lazygit
```

> Si ya existen archivos de configuración previos en `~/.config/nvim`, `~/.tmux.conf` o `~/.config/lazygit`, muévelos o elimínalos antes de ejecutar `stow`.

4. Abre Neovim para que `vim.pack` instale los plugins y `mason-tool-installer` descargue los LSP y formateadores:

```bash
nvim
```

---

## Uso diario con Stow

- **Agregar una nueva configuración** (por ejemplo `zsh` con `~/.zshrc`):
  ```bash
  mkdir -p ~/dotfiles/zsh
  mv ~/.zshrc ~/dotfiles/zsh/.zshrc
  cd ~/dotfiles && stow -t ~ zsh
  ```
- **Re-enlazar** tras añadir archivos nuevos dentro de un paquete existente:
  ```bash
  cd ~/dotfiles && stow -R -t ~ nvim
  ```
- **Quitar enlaces** de un paquete:
  ```bash
  cd ~/dotfiles && stow -D -t ~ tmux
  ```

---

## Windows

`stow` no existe en Windows. Usa una junction para enlazar la config de nvim (no requiere admin):

```powershell
Move-Item $env:LOCALAPPDATA\nvim $env:LOCALAPPDATA\nvim.bak
New-Item -ItemType Junction -Path $env:LOCALAPPDATA\nvim -Target $env:USERPROFILE\dotfiles\nvim\.config\nvim
```

- `lua/diegocch/machine.lua` (ignorado por git) define los lenguajes activos por máquina, p. ej. `return { langs = { "ts", "lua" } }`. Sin ese archivo se activan todos.
- `treesitter.lua` solo compila parsers si hay `tree-sitter` CLI y un compilador C; si no, usa los parsers incluidos en Neovim.
- Dentro de VS Code (`vim.g.vscode`) se carga solo `lua/diegocch/vscode.lua`.
