#!/bin/bash

# =============================================================================
# Setup AI Local - Ollama + Continue.dev para Fedora
# Substitui o GitHub Copilot com modelos locais
# =============================================================================

set -e

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

print_step() {
    echo -e "\n${BLUE}==>${NC} ${GREEN}$1${NC}"
}

print_warning() {
    echo -e "${YELLOW}[!]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[OK]${NC} $1"
}

# -----------------------------------------------------------------------------
# Verificações iniciais
# -----------------------------------------------------------------------------

print_step "Verificando sistema..."

if [[ ! -f /etc/fedora-release ]]; then
    print_warning "Este script foi feito para Fedora, mas pode funcionar em outras distros."
fi

# Verificar se está rodando como root
if [[ $EUID -eq 0 ]]; then
    print_error "Não execute como root. O script pedirá sudo quando necessário."
    exit 1
fi

# -----------------------------------------------------------------------------
# Instalar Ollama
# -----------------------------------------------------------------------------

print_step "Instalando Ollama..."

if command -v ollama &> /dev/null; then
    print_success "Ollama já está instalado"
    ollama --version
else
    curl -fsSL https://ollama.com/install.sh | sh
    print_success "Ollama instalado"
fi

# -----------------------------------------------------------------------------
# Configurar e iniciar serviço Ollama
# -----------------------------------------------------------------------------

print_step "Configurando serviço Ollama..."

sudo systemctl enable ollama 2>/dev/null || true
sudo systemctl start ollama 2>/dev/null || true

# Aguardar o serviço iniciar
sleep 3

if systemctl is-active --quiet ollama; then
    print_success "Serviço Ollama rodando"
else
    print_warning "Iniciando Ollama manualmente..."
    ollama serve &
    sleep 5
fi

# -----------------------------------------------------------------------------
# Baixar modelos
# -----------------------------------------------------------------------------

print_step "Baixando modelos (isso pode demorar)..."

echo ""
echo "Modelos disponíveis:"
echo "  1) qwen2.5-coder:3b  (~2GB)  - Rápido, bom para autocomplete"
echo "  2) qwen2.5-coder:7b  (~4.5GB) - Equilibrado"
echo "  3) qwen2.5-coder:14b (~9GB)  - Mais capaz, precisa mais VRAM"
echo "  4) deepseek-coder:6.7b (~4GB) - Alternativa"
echo ""

read -p "Quais modelos instalar? (ex: 1,2 ou 'todos' ou 'minimo'): " MODEL_CHOICE

install_model() {
    local model=$1
    print_step "Baixando $model..."
    if ollama pull "$model"; then
        print_success "$model instalado"
    else
        print_error "Falha ao baixar $model"
    fi
}

case $MODEL_CHOICE in
    "minimo"|"1")
        install_model "qwen2.5-coder:3b"
        CHAT_MODEL="qwen2.5-coder:3b"
        AUTOCOMPLETE_MODEL="qwen2.5-coder:3b"
        ;;
    "2")
        install_model "qwen2.5-coder:7b"
        CHAT_MODEL="qwen2.5-coder:7b"
        AUTOCOMPLETE_MODEL="qwen2.5-coder:7b"
        ;;
    "1,2"|"todos")
        install_model "qwen2.5-coder:3b"
        install_model "qwen2.5-coder:7b"
        CHAT_MODEL="qwen2.5-coder:7b"
        AUTOCOMPLETE_MODEL="qwen2.5-coder:3b"
        ;;
    "3")
        install_model "qwen2.5-coder:14b"
        CHAT_MODEL="qwen2.5-coder:14b"
        AUTOCOMPLETE_MODEL="qwen2.5-coder:14b"
        ;;
    "4")
        install_model "deepseek-coder:6.7b"
        CHAT_MODEL="deepseek-coder:6.7b"
        AUTOCOMPLETE_MODEL="deepseek-coder:6.7b"
        ;;
    *)
        install_model "qwen2.5-coder:3b"
        install_model "qwen2.5-coder:7b"
        CHAT_MODEL="qwen2.5-coder:7b"
        AUTOCOMPLETE_MODEL="qwen2.5-coder:3b"
        ;;
esac

# -----------------------------------------------------------------------------
# Instalar extensão Continue no VS Code
# -----------------------------------------------------------------------------

print_step "Instalando extensão Continue.dev..."

if command -v code &> /dev/null; then
    code --install-extension continue.continue --force
    print_success "Extensão Continue instalada no VS Code"
elif command -v codium &> /dev/null; then
    codium --install-extension continue.continue --force
    print_success "Extensão Continue instalada no VSCodium"
else
    print_warning "VS Code não encontrado. Instale a extensão manualmente:"
    echo "  - Abra o VS Code"
    echo "  - Vá em Extensions (Ctrl+Shift+X)"
    echo "  - Busque por 'Continue'"
    echo "  - Instale a extensão da Continue.dev"
fi

# -----------------------------------------------------------------------------
# Configurar Continue.dev
# -----------------------------------------------------------------------------

print_step "Configurando Continue.dev..."

CONTINUE_CONFIG_DIR="$HOME/.continue"
CONTINUE_CONFIG_FILE="$CONTINUE_CONFIG_DIR/config.json"

mkdir -p "$CONTINUE_CONFIG_DIR"

cat > "$CONTINUE_CONFIG_FILE" << EOF
{
  "models": [
    {
      "title": "Qwen Coder (Chat)",
      "provider": "ollama",
      "model": "${CHAT_MODEL}"
    }
  ],
  "tabAutocompleteModel": {
    "title": "Qwen Coder (Autocomplete)",
    "provider": "ollama",
    "model": "${AUTOCOMPLETE_MODEL}"
  },
  "tabAutocompleteOptions": {
    "debounceDelay": 300,
    "maxPromptTokens": 2048,
    "multilineCompletions": "auto"
  },
  "contextProviders": [
    {
      "name": "code",
      "params": {}
    },
    {
      "name": "docs",
      "params": {}
    },
    {
      "name": "diff",
      "params": {}
    },
    {
      "name": "terminal",
      "params": {}
    },
    {
      "name": "problems",
      "params": {}
    },
    {
      "name": "codebase",
      "params": {}
    }
  ],
  "slashCommands": [
    {
      "name": "edit",
      "description": "Edit selected code"
    },
    {
      "name": "comment",
      "description": "Add comments to code"
    },
    {
      "name": "share",
      "description": "Export this session as markdown"
    }
  ]
}
EOF

print_success "Configuração salva em $CONTINUE_CONFIG_FILE"

# -----------------------------------------------------------------------------
# Verificação final
# -----------------------------------------------------------------------------

print_step "Verificando instalação..."

echo ""
echo "Modelos instalados:"
ollama list

echo ""
if curl -s http://localhost:11434/api/tags > /dev/null 2>&1; then
    print_success "API Ollama respondendo em http://localhost:11434"
else
    print_warning "API Ollama não está respondendo. Tente: systemctl restart ollama"
fi

# -----------------------------------------------------------------------------
# Instruções finais
# -----------------------------------------------------------------------------

echo ""
echo "============================================================================="
echo -e "${GREEN}Instalação concluída!${NC}"
echo "============================================================================="
echo ""
echo "Como usar:"
echo "  1. Abra o VS Code"
echo "  2. O autocomplete vai aparecer automaticamente ao digitar"
echo "  3. Use Ctrl+L para abrir o chat do Continue"
echo "  4. Selecione código + Ctrl+L para perguntar sobre ele"
echo ""
echo "Atalhos:"
echo "  Tab          - Aceitar sugestão de autocomplete"
echo "  Ctrl+L       - Abrir chat"
echo "  Ctrl+I       - Quick edit inline"
echo "  Ctrl+Shift+R - Refatorar código selecionado"
echo ""
echo "Comandos úteis:"
echo "  ollama list          - Ver modelos instalados"
echo "  ollama run <modelo>  - Testar modelo no terminal"
echo "  ollama rm <modelo>   - Remover modelo"
echo "  systemctl status ollama - Status do serviço"
echo ""
echo "Configuração do Continue: $CONTINUE_CONFIG_FILE"
echo "============================================================================="
