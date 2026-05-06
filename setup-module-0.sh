#!/bin/bash
# setup-module-0.sh
# Módulo 0 — Setup inicial automatizado
# Ejecutar después de:
# 1. Crear GitHub Org `almaz-games` (web)
# 2. Crear repos `tracerace` y `website` (web)
# 3. Clonar este repo localmente
# 4. cd al repo tracerace
# 5. Copiar este script + el ZIP de setup al directorio
#
# Uso: bash setup-module-0.sh

set -e  # Exit on error

echo "🏎️  TraceRace Module 0 Setup"
echo "================================"
echo ""

# 1. Verificar herramientas
echo "📋 Verificando herramientas..."

command -v node >/dev/null 2>&1 || { echo "❌ Node.js no instalado. https://nodejs.org/"; exit 1; }
command -v pnpm >/dev/null 2>&1 || { echo "❌ pnpm no instalado. npm install -g pnpm"; exit 1; }
command -v rustc >/dev/null 2>&1 || { echo "❌ Rust no instalado. https://rustup.rs/"; exit 1; }
command -v solana >/dev/null 2>&1 || { echo "❌ Solana CLI no instalada. sh -c \"\$(curl -sSfL https://release.solana.com/stable/install)\""; exit 1; }
command -v anchor >/dev/null 2>&1 || { echo "❌ Anchor no instalado. cargo install --git https://github.com/coral-xyz/anchor avm --force && avm install 0.30.1 && avm use 0.30.1"; exit 1; }

NODE_VERSION=$(node -v | cut -d'v' -f2 | cut -d'.' -f1)
if [ "$NODE_VERSION" -lt "20" ]; then
    echo "❌ Node.js 20+ requerido. Versión actual: $(node -v)"
    exit 1
fi

echo "✅ Todas las herramientas presentes"
echo ""

# 2. Verificar que estamos en un repo git
if [ ! -d ".git" ]; then
    echo "❌ No estás en un repo git. Cloná primero almaz-games/tracerace"
    exit 1
fi

echo "✅ Repo git detectado"
echo ""

# 3. Anchor init dentro del repo actual
echo "📦 Inicializando Anchor..."
if [ ! -f "Anchor.toml" ]; then
    # anchor init crea una carpeta nueva, hay que workaroundearlo
    anchor init temp-anchor-init --javascript --no-git
    
    # Mover archivos al root
    mv temp-anchor-init/Anchor.toml .
    mv temp-anchor-init/Cargo.toml .
    mv temp-anchor-init/programs ./programs
    mv temp-anchor-init/tests ./tests
    mv temp-anchor-init/migrations ./migrations 2>/dev/null || true
    
    # Renombrar el program de "temp_anchor_init" a "trace_race"
    mv programs/temp-anchor-init programs/trace_race
    
    # Update Cargo.toml de programs
    sed -i.bak 's/temp-anchor-init/trace-race/g' programs/trace_race/Cargo.toml
    sed -i.bak 's/temp_anchor_init/trace_race/g' programs/trace_race/src/lib.rs
    rm programs/trace_race/Cargo.toml.bak programs/trace_race/src/lib.rs.bak 2>/dev/null || true
    
    # Update Anchor.toml
    sed -i.bak 's/temp-anchor-init/trace-race/g' Anchor.toml
    sed -i.bak 's/temp_anchor_init/trace_race/g' Anchor.toml
    rm Anchor.toml.bak 2>/dev/null || true
    
    # Cleanup
    rm -rf temp-anchor-init
    
    echo "✅ Anchor inicializado"
else
    echo "⚠️  Anchor.toml ya existe, skip"
fi
echo ""

# 4. Crear app/ con Next.js
echo "📦 Creando Next.js app..."
if [ ! -d "app" ]; then
    pnpm create next-app@latest app \
        --typescript \
        --tailwind \
        --app \
        --src-dir \
        --import-alias "@/*" \
        --no-eslint \
        --use-pnpm
    echo "✅ Next.js scaffold creado en app/"
else
    echo "⚠️  app/ ya existe, skip"
fi
echo ""

# 5. Setup directorios necesarios
echo "📁 Creando estructura de directorios..."
mkdir -p .claude/agents .claude/commands .claude/skills
mkdir -p docs
mkdir -p scripts
mkdir -p .github/workflows

# Crear app subdirs
mkdir -p app/src/components/{game,leaderboard,wallet,ui}
mkdir -p app/src/lib/{anchor,game,solana}
mkdir -p app/src/stores
mkdir -p app/src/types
mkdir -p app/public/{sounds,images}

echo "✅ Directorios creados"
echo ""

# 6. Crear .gitignore comprehensivo
echo "📝 Creando .gitignore..."
cat > .gitignore << 'EOF'
# Anchor / Solana
target/
.anchor/
test-ledger/
*.log

# Node / pnpm
node_modules/
pnpm-debug.log*
.pnpm-store/

# Next.js
app/.next/
app/out/
app/build/

# Env files
.env
.env.local
.env*.local
!.env.example

# IDE
.vscode/*
!.vscode/extensions.json
!.vscode/settings.json
.idea/
*.swp
*.swo

# OS
.DS_Store
Thumbs.db

# Wallets
*-keypair.json
!target/deploy/trace_race-keypair.json
keypair.json

# Build artifacts
dist/
build/

# Logs
logs/
*.log
EOF

echo "✅ .gitignore creado"
echo ""

# 7. Crear .env.example
echo "📝 Creando .env.example..."
cat > .env.example << 'EOF'
# Solana
NEXT_PUBLIC_PROGRAM_ID=
NEXT_PUBLIC_RPC_URL=https://api.devnet.solana.com
NEXT_PUBLIC_NETWORK=devnet

# Helius (recomendado, mejor que RPC público)
# Obtener en: https://www.helius.dev/
# NEXT_PUBLIC_RPC_URL=https://devnet.helius-rpc.com/?api-key=YOUR_KEY
EOF

cp .env.example app/.env.example

echo "✅ .env.example creado"
echo ""

# 8. Generar Devnet wallet si no existe
echo "💼 Verificando Devnet wallet..."
if [ ! -f "$HOME/.config/solana/id.json" ]; then
    solana-keygen new --no-bip39-passphrase
    echo "✅ Wallet creado"
else
    echo "✅ Wallet existente: $(solana address)"
fi

# Set Devnet
solana config set --url devnet >/dev/null 2>&1
echo "✅ Configurado para Devnet"

# Airdrop si balance bajo
BALANCE=$(solana balance 2>/dev/null | awk '{print $1}')
if (( $(echo "$BALANCE < 2" | bc -l 2>/dev/null || echo "0") )); then
    echo "🪂 Airdrop de 2 SOL en Devnet..."
    solana airdrop 2 || echo "⚠️  Airdrop falló, intentar manualmente: solana airdrop 2 --url devnet"
fi
echo ""

# 9. Setup branches
echo "🌿 Configurando branches..."
git branch --show-current

# Crear dev branch si no existe
if ! git rev-parse --verify dev >/dev/null 2>&1; then
    git checkout -b dev
    echo "✅ Branch dev creada"
fi

# Volver a main si era el branch original
git checkout main 2>/dev/null || true

echo "✅ Branches configuradas"
echo ""

# 10. Final
echo "✨ Módulo 0 completado parcialmente!"
echo ""
echo "📋 Qué falta hacer manualmente:"
echo ""
echo "1. Copiar archivos del paquete tracerace-setup.zip:"
echo "   - CLAUDE.md → root del repo"
echo "   - .claude/ → root del repo (sub-agents, skills, commands)"
echo "   - docs/ → root del repo (excepto si ya existen)"
echo "   - .github/ → root del repo"
echo "   - README.md → root del repo (sobreescribir el que generó Next.js)"
echo "   - BITACORA.md → root del repo"
echo "   - IDEAS_PARA_DESPUES.md → root del repo"
echo ""
echo "2. Setup Vercel:"
echo "   - Conectar repo en vercel.com"
echo "   - Root Directory: app"
echo "   - Production Branch: main"
echo "   - Preview Branch: dev"
echo "   - Custom domain: tracerace.almazgames.vercel.app (default)"
echo ""
echo "3. GitHub Branch Protection:"
echo "   - Settings → Branches → Add rule"
echo "   - main: require PR, require CI to pass"
echo "   - dev: require PR (más laxo)"
echo ""
echo "4. Primer commit:"
echo "   git add ."
echo "   git commit -m 'chore: initial scaffold + claude code config'"
echo "   git push origin main"
echo "   git checkout dev && git push origin dev"
echo ""
echo "5. Verificar:"
echo "   - cd app && pnpm dev → ver Next.js corriendo"
echo "   - anchor build → compila program template"
echo "   - Vercel deploya el preview"
echo ""
echo "🎯 Cuando completes los 5 pasos manuales, marca Módulo 0 como ✅ en MODULES.md"
echo "    y avisame para arrancar Módulo 1 (Smart Contract MVP)"
