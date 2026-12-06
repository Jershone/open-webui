# Omnexa split deployment

Omnexa uses a static Svelte frontend on GitHub Pages and the existing Open WebUI Python backend on the user's Windows laptop. The backend is not removed: it owns authentication, chat storage, tools, model routing, and API endpoints. Ollama stays on the laptop too.

## 1. GitHub Pages frontend

The Pages workflow builds the Svelte frontend from the `omnexa/performance-lite` branch. In GitHub repository Settings → Secrets and variables → Actions → Variables, create:

- `PUBLIC_WEBUI_BACKEND_URL`: the HTTPS URL of the protected tunnel that forwards to the laptop's local backend (no trailing slash).

Then enable GitHub Pages with **GitHub Actions** as the source. The workflow publishes the frontend at:

`https://jershone.github.io/open-webui/`

Do not put API keys, passwords, or backend secrets in GitHub variables. The backend URL is public client configuration, not a credential.

## 2. Windows laptop backend

Install Python dependencies from the repository's backend folder in a virtual environment:

```powershell
py -3.11 -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install -r backend\requirements.txt
```

Copy `backend\.env.example` to `backend\.env` if present, or create `backend\.env` with a persistent, randomly generated `WEBUI_SECRET_KEY` and your desired database/storage settings. Keep this file private and never commit it.

Run from the repository root:

```powershell
.\omnexa-backend.ps1
```

The script binds the backend to localhost only (127.0.0.1:8080). Configure Ollama in Open WebUI to use `http://127.0.0.1:11434`.

## 3. Secure remote access

Create a private HTTPS tunnel from the laptop to `http://127.0.0.1:8080`. Set the resulting HTTPS URL as `PUBLIC_WEBUI_BACKEND_URL`. Configure the backend CORS allow-list to include exactly:

- `https://jershone.github.io`

Use an access policy / authentication at the tunnel, and keep Open WebUI authentication enabled. Never expose Ollama port 11434 directly to the internet, and never forward an unauthenticated backend publicly. A public GitHub Pages frontend cannot safely keep a shared backend secret.

## Important limitations

- The laptop must be powered on, connected to the internet, and running the backend and Ollama for chat to work.
- GitHub Pages serves only static frontend files. It does not host Python, databases, chat history, or model inference.
- Persistent chat history remains on the laptop backend/database. Back up the backend data directory and database.
- This is a split-deployment foundation. Test login, chat streaming, uploads, websockets, OAuth callbacks, and all API routes before relying on it; some browser features may need additional cross-origin adjustments.
