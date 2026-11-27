# mac-dotfiles

Mis archivos de configuración personal (dotfiles) para macOS. Diseñado para un flujo de trabajo ágil en la terminal, centrado en Neovim, Tmux, Kitty, Zsh y utilidades modernas de CLI.

---

## 📂 Estructura del Repositorio

```text
mac-dotfiles/
├── .zshrc               # Configuración de Zsh (compinit optimizado, fzf, zoxide, aliases)
├── .gitignore           # Ignora cachés, estados de runtime (mpv, zcompdump) y .DS_Store
├── install.sh           # Script de instalación y vinculación automática (Symlinks / Copy)
├── kitty/               # Terminal Kitty (Kanagawa Dragon / E-Ink, pestañas, fuentes)
├── mpv/                 # Reproductor multimedia MPV (subtítulos estilizados, scripts)
├── nvim/                # Neovim (gestión con vim.pack, LSP, Treesitter, Kanagawa, Oil, etc.)
│   ├── init.lua
│   ├── lua/
│   │   ├── keybinds.lua
│   │   ├── plugins.lua
│   │   ├── plugins/     # Configuraciones modulares de cada plugin
│   │   └── lualine/
│   └── snippets.md      # Notas y keymaps de referencia
├── sioyek/              # Visor de PDFs para lectura y estudio (atajos estilo Vim, dark mode)
├── tmux/                # Multiplexor de terminal (prefix: backtick `, barra superior, vi-mode)
├── wallpapers/          # Colección de fondos de pantalla en alta resolución
├── yazi/                # Explorador de archivos en terminal
└── zathura/             # Visor de documentos minimalista
```

---

## ⚡ Instalación y Vinculación

El repositorio incluye un script interactivo y seguro `install.sh`:

### 1. Comprobar herramientas
```bash
./install.sh --check
```

### 2. Probar antes de aplicar (Dry Run)
```bash
./install.sh --dry-run
```

### 3. Crear Enlaces Simbólicos (Recomendado)
Crea enlaces simbólicos en `~/.config/` y `~/.zshrc`. Si ya existen archivos reales, se genera un backup automático en `~/.dotfiles_backup_<fecha>`:
```bash
./install.sh --symlink
```
> **Ventaja de los symlinks:** Cualquier modificación que hagas en Neovim, Kitty o Zsh se reflejará directamente en el repositorio Git, sin necesidad de copiar archivos manualmente.

### 4. Modo Copia (Alternativa)
Si prefieres no usar symlinks y mantener copias independientes:
```bash
./install.sh --copy
```

---

## 🛠️ Herramientas y Dependencias Recomendadas

Para instalar las herramientas y fuentes necesarias vía [Homebrew](https://brew.sh):

```bash
# Terminal y aplicaciones (Casks)
brew install --cask kitty sioyek font-jetbrains-mono-nerd-font

# CLI Tools y editores
brew install neovim tmux yazi fzf zoxide bat git-delta zathura mpv

# Plugins para Zsh
brew install zsh-syntax-highlighting zsh-autosuggestions zsh-history-substring-search
```

---

## 🔄 Flujo de Trabajo y Comandos Útiles

En `.zshrc` se incluyen varias funciones útiles para el día a día:

| Comando | Descripción |
| :--- | :--- |
| `n <archivo>` | Alias rápido para abrir Neovim (`nvim`). |
| `y` | Abre `yazi` y al cerrarlo cambia el directorio de la terminal al seleccionado. |
| `dots` | Si usas el modo copia, sincroniza limpiamente `~/.config/*` y `~/.zshrc` al repo usando `rsync` (excluyendo automáticamente cachés y `.DS_Store`). |
| `sync` | Agrega todos los cambios, hace commit con la fecha/hora actual y ejecuta `git push`. |
| `gacp "mensaje"` | Hace `git add .`, commit con mensaje personalizado y `git push`. |
| `compare <f1> <f2>` | Compara dos archivos usando `diff` coloreado con `bat`. |
| `fdiff <f1> <f2>` | Compara archivos visualmente utilizando `git diff` y `delta`. |

---

## 🎨 Temas y Estética
- **Paleta principal:** [Kanagawa](https://github.com/rebelot/kanagawa.nvim) (Dragon) / Miasma / E-Ink.
- **Tipografía:** JetBrains Mono Nerd Font (tamaño 18 en Kitty con `modify_font cell_height +8px`).
- **Tmux:** Barra minimalista superior, bordes redondeados y atajos estilo Vim (`h`, `j`, `k`, `l`).
