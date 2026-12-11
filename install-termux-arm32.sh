#!/data/data/com.termux/files/usr/bin/bash
# Instala Hermes Agent en Termux de 32 bits (arm / armv8l) usando las ruedas provisionales de este repo.
# Probado: Termux Python 3.14.10, Android API 24 armeabi-v7a.
set -e
REL="https://github.com/lucapo-code/hermes-arm32-wheels/releases/expanded_assets/wheels-py314-android24-armv7"

pkg install -y git python python-cryptography python-psutil python-pillow python-numpy libffi openssl
python3 -m venv --system-site-packages "$HOME/hermes-venv"
. "$HOME/hermes-venv/bin/activate"

pip install --find-links "$REL" pydantic-core jiter rpds-py watchfiles resvg-py firecrawl-anydoc

[ -d "$HOME/hermes-agent" ] || git clone --depth 1 https://github.com/NousResearch/hermes-agent.git "$HOME/hermes-agent"
cd "$HOME/hermes-agent"

# Dependencias puras de Python (sin las nativas, que ya están instaladas arriba)
pip install --prefer-binary --find-links "$REL" \
  "Markdown==3.11.2" "PyJWT==2.15.1" "agent-client-protocol==0.9.0" "certifi" "croniter==6.2.4" \
  "defusedxml==0.7.1" "fastapi>=0.104.0,<1" "fire==0.7.1" "httpx[socks]==0.28.1" "jinja2==3.1.6" \
  "mcp==2.3.0" "openai==2.54.0" "packaging" "pathspec==1.1.1" "prompt_toolkit==3.0.53" \
  "pydantic==2.14.1" "python-dotenv==1.2.4" "python-multipart>=0.0.9,<1" \
  "python-telegram-bot[webhooks]==22.8" "qrcode==7.4.2" "requests==2.34.2" "rich" \
  "ruamel.yaml==0.18.16" "snowballstemmer==3.1.1" "starlette==1.9.0" "tomli-w==1.2.0" \
  "truststore==0.10.5" "urllib3>=2.8.0,<3" "uvicorn>=0.31.0,<1" "websockets==15.0.1" "ptyprocess>=0.7.0,<1"

pip install --no-deps -e .

mkdir -p "$HOME/bin"
printf '#!/data/data/com.termux/files/usr/bin/bash\nexec "$HOME/hermes-venv/bin/hermes" "$@"\n' > "$HOME/bin/hermes"
chmod +x "$HOME/bin/hermes"
echo "Listo. Configurá tu proveedor con: hermes setup   (o 'hermes model')"
