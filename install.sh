#!/usr/bin/env bash
# ==============================================================================
# mac-dotfiles: Script de instalación y vinculación (Symlinks / Copy)
# ==============================================================================

set -e

export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$PATH"

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
BACKUP_DIR="$HOME/.dotfiles_backup_$(date '+%Y%m%d_%H%M%S')"

MODE="symlink"     # 'symlink' o 'copy'
DRY_RUN=false

# Mapeos: origen (relativo a este repo) -> destino absoluto
CONFIG_ITEMS=(
    "kitty:$CONFIG_DIR/kitty"
    "mpv:$CONFIG_DIR/mpv"
    "nvim:$CONFIG_DIR/nvim"
    "sioyek:$CONFIG_DIR/sioyek"
    "tmux:$CONFIG_DIR/tmux"
    "wallpapers:$CONFIG_DIR/wallpapers"
    "yazi:$CONFIG_DIR/yazi"
    "zathura:$CONFIG_DIR/zathura"
    ".zshrc:$HOME/.zshrc"
)

# Colores
BOLD="\033[1m"
GREEN="\033[0;32m"
YELLOW="\033[0;33m"
BLUE="\033[0;34m"
RED="\033[0;31m"
RESET="\033[0m"

usage() {
    echo -e "${BOLD}Uso:${RESET} ./install.sh [opciones]"
    echo ""
    echo "Opciones:"
    echo "  -s, --symlink    Crea enlaces simbólicos (recomendado, cambios reflejados al instante)"
    echo "  -c, --copy       Copia los archivos a sus destinos correspondientes"
    echo "  -n, --dry-run    Muestra las acciones que se realizarían sin modificar nada"
    echo "  --check          Verifica el estado de las herramientas recomendadas"
    echo "  -h, --help       Muestra esta ayuda"
    exit 0
}

check_dependencies() {
    echo -e "${BOLD}${BLUE}==> Comprobando herramientas instaladas...${RESET}"
    local tools=("brew" "nvim" "tmux" "yazi" "fzf" "zoxide" "bat" "delta" "kitty" "sioyek" "zathura")
    local missing=()

    for tool in "${tools[@]}"; do
        if command -v "$tool" &>/dev/null || [ -d "/Applications/${tool^}.app" ] || [ -d "/Applications/${tool}.app" ]; then
            echo -e "  [${GREEN}✓${RESET}] $tool"
        else
            echo -e "  [${RED}✗${RESET}] $tool (no encontrado)"
            missing+=("$tool")
        fi
    done

    if [ ${#missing[@]} -gt 0 ]; then
        echo -e "\n${YELLOW}Sugerencia de instalación vía Homebrew:${RESET}"
        echo "  brew install neovim tmux yazi fzf zoxide bat git-delta zathura"
        echo "  brew install --cask kitty sioyek font-jetbrains-mono-nerd-font"
    else
        echo -e "\n${GREEN}✓ ¡Todas las herramientas principales están instaladas!${RESET}"
    fi
}

backup_target() {
    local target="$1"
    if [ -e "$target" ] && [ ! -L "$target" ]; then
        if [ "$DRY_RUN" = true ]; then
            echo -e "  ${YELLOW}[DRY-RUN] Se crearía backup de $target en $BACKUP_DIR${RESET}"
        else
            mkdir -p "$BACKUP_DIR"
            echo -e "  ${YELLOW}Respaldando archivo existente: $target -> $BACKUP_DIR/${RESET}"
            mv "$target" "$BACKUP_DIR/"
        fi
    elif [ -L "$target" ]; then
        if [ "$DRY_RUN" = true ]; then
            echo -e "  ${BLUE}[DRY-RUN] Se reemplazaría symlink existente en $target${RESET}"
        else
            rm "$target"
        fi
    fi
}

install_items() {
    echo -e "${BOLD}${BLUE}==> Instalando dotfiles en modo: ${MODE}${RESET}"
    [ "$DRY_RUN" = true ] && echo -e "${YELLOW}(Modo DRY-RUN activo: no se realizarán cambios en disco)${RESET}\n"

    mkdir -p "$CONFIG_DIR"

    for entry in "${CONFIG_ITEMS[@]}"; do
        local src_rel="${entry%%:*}"
        local target="${entry##*:}"
        local src="$DOTFILES_DIR/$src_rel"

        if [ ! -e "$src" ]; then
            echo -e "  ${RED}✗ Origen no encontrado:${RESET} $src"
            continue
        fi

        backup_target "$target"

        if [ "$MODE" = "symlink" ]; then
            if [ "$DRY_RUN" = true ]; then
                echo -e "  ${GREEN}[DRY-RUN] ln -s $src -> $target${RESET}"
            else
                ln -sfn "$src" "$target"
                echo -e "  [${GREEN}✓${RESET}] Enlazado: $target -> $src"
            fi
        else
            if [ "$DRY_RUN" = true ]; then
                echo -e "  ${GREEN}[DRY-RUN] cp -R $src -> $target${RESET}"
            else
                if [ -d "$src" ]; then
                    mkdir -p "$target"
                    rsync -a --delete \
                        --exclude 'watch_later/' \
                        --exclude 'bookmarker.json' \
                        --exclude '.DS_Store' \
                        "$src/" "$target/"
                else
                    cp "$src" "$target"
                fi
                echo -e "  [${GREEN}✓${RESET}] Copiado: $src -> $target"
            fi
        fi
    done

    if [ -d "$BACKUP_DIR" ]; then
        echo -e "\n${BOLD}${GREEN}✓ Backups guardados en:${RESET} $BACKUP_DIR"
    fi

    echo -e "\n${BOLD}${GREEN}✓ ¡Instalación completada exitosamente!${RESET}"
}

# Parsear argumentos
while [[ $# -gt 0 ]]; do
    case "$1" in
        -s|--symlink)
            MODE="symlink"
            shift
            ;;
        -c|--copy)
            MODE="copy"
            shift
            ;;
        -n|--dry-run)
            DRY_RUN=true
            shift
            ;;
        --check)
            check_dependencies
            exit 0
            ;;
        -h|--help)
            usage
            ;;
        *)
            echo -e "${RED}Opción desconocida: $1${RESET}"
            usage
            ;;
    esac
done

install_items
