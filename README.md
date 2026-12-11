# hermes-arm32-wheels

Ruedas (wheels) **provisionales** de Python 3.14 para **Termux de 32 bits** (`android_24_armeabi_v7a`),
necesarias para correr [Hermes Agent](https://github.com/NousResearch/hermes-agent) en celulares y
Android TV con userland arm32. El paquete oficial de Hermes para Termux es solo aarch64.

Compiladas con GitHub Actions (cross-compilación con NDK + maturin) contra el Python de Termux 3.14.10.
Sin pruebas completas todavía: se irán mejorando.

| Paquete | Versión |
|---|---|
| pydantic-core | 2.50.1 |
| jiter | 0.19.0 |
| rpds-py | 2026.9.1 |
| watchfiles | 1.3.0 |
| resvg-py | 0.5.0 |
| firecrawl-anydoc | 0.2.4 |

Instalar en Termux:

```
pip install --find-links https://github.com/lucapo-code/hermes-arm32-wheels/releases/expanded_assets/wheels-py314-android24-armv7 pydantic-core jiter rpds-py watchfiles resvg-py firecrawl-anydoc
```

Para compilarlas: Actions → build-wheels → Run workflow.

## Instalar Hermes Agent completo en Termux 32 bits

```
curl -fsSL https://raw.githubusercontent.com/lucapo-code/hermes-arm32-wheels/main/install-termux-arm32.sh | bash
```

Probado en un celular con Termux armv8l (userland 32 bits), Python 3.14.10: las seis ruedas importan
bien y `hermes -z "..."` responde usando un endpoint compatible con OpenAI (FreeLLMAPI).
Incluye `pillow-heif`, `httptools` y `browser-harness`. Hermes usa un parche mínimo (`hermes-termux-arm32.patch`) porque su gestor interno no reconoce arm de 32 bits. Probado: `hermes doctor`, respuesta del modelo y uso de herramientas (terminal). Sin probar: TUI (`--tui`), navegador y gateway.
