# Open Notebook on Render

Deploy [Open Notebook](https://github.com/lfnovo/open-notebook) to Render with one click. Open Notebook is an open-source alternative to Google's NotebookLM. You add sources such as web pages, PDFs, and pasted text to notebooks, then search them and chat with an AI model that answers from your sources and cites them. It works with OpenAI, Anthropic, Google, Ollama, and about 20 other AI providers.

[![Deploy to Render](https://render.com/images/deploy-to-render-button.svg)](https://render.com/deploy?repo=https://github.com/render-examples/open-notebook-render)

## What gets deployed

| Resource | Type | Plan | Purpose |
| --- | --- | --- | --- |
| `open-notebook` | Web service (Docker) | Standard | Web UI, API, and background worker, with a 10 GB disk for uploaded files |
| `surrealdb` | Private service (Docker) | Starter | SurrealDB database, with a 5 GB disk. No public URL. |

`open-notebook` runs the official `lfnovo/open_notebook` image, with a short start script ([`render-start.sh`](render-start.sh)) that fills in Render-specific settings. `surrealdb` runs the official `surrealdb/surrealdb` image with a generated root password. It runs as root so it can write to its Render disk.

Open Notebook uses about 530 MB of memory at its peak, which is more than the Starter plan's 512 MB, so it runs on Standard (2 GB).

## Deploy

1. Click **Deploy to Render**, then **Deploy Blueprint**. No values are needed up front. The first deploy takes a few minutes.
2. When both services are live, open the **Environment** tab of `open-notebook` and copy the generated `OPEN_NOTEBOOK_PASSWORD`.
3. Open the `open-notebook` URL and sign in with that password.
4. Connect an AI provider under **Manage → Models**: add a credential with your API key, then register the models you want. Pick a chat model and an embedding model as defaults. Without an embedding model, sources can't be searched by meaning.

Provider keys are stored in SurrealDB, encrypted with the generated `OPEN_NOTEBOOK_ENCRYPTION_KEY`. Don't change that key after saving provider keys, or they can't be decrypted.

> [!NOTE]
> You can also set a provider key such as `OPENAI_API_KEY` on `open-notebook`. Open Notebook still reads these as a fallback, but upstream has deprecated them. If any are set, **Manage → Models** shows a **Migrate to Database** button that copies them into stored credentials.

## Use the API

The API is under `/api` on the same URL. Send the password as a bearer token:

```sh
export ON_URL=https://<your-service>.onrender.com
export ON_PASSWORD=<OPEN_NOTEBOOK_PASSWORD>

curl -H "Authorization: Bearer $ON_PASSWORD" "$ON_URL/api/notebooks"
```

## Security defaults

This template changes some upstream defaults, because a Render service has a public URL:

- **Password required.** Upstream runs with no password unless you set one. The Blueprint generates `OPEN_NOTEBOOK_PASSWORD`, and the start script refuses to start without it. Everyone who signs in shares this one password, and Open Notebook has no user accounts, so give it only to people you'd trust with your provider keys.
- **Encryption key required.** The start script also refuses to start without `OPEN_NOTEBOOK_ENCRYPTION_KEY`, so provider keys are never saved unencrypted.
- **CORS limited to this service.** With a password set, upstream lets any website call the API from a browser. The start script sets `CORS_ORIGINS` to the service's own `onrender.com` URL.
- **Private database.** SurrealDB is a private service with a generated password. Only services in the same workspace and region can reach it.

Things to know:

- **URL sources can reach private addresses.** When you add a web page as a source, Open Notebook blocks cloud metadata and other link-local addresses, but allows private addresses such as other services on your Render private network. Upstream allows them on purpose, so you can use self-hosted model servers. Only people with the password can add sources.
- **Health check.** Render checks `/api/auth/status`, which needs no password and reports only whether a password is required.

## Custom domain

The start script sets `API_URL` and `CORS_ORIGINS` to the `onrender.com` URL. If you add a custom domain, set both on `open-notebook` to your domain, for example `https://notebook.example.com`, then redeploy.

## Data and backups

- Notebooks, sources, notes, chat sessions, embeddings, and stored provider keys are in SurrealDB, on the `surrealdb-data` disk.
- Uploaded files, generated podcasts, and chat message history (a SQLite file) are on the `open-notebook-data` disk.

Render takes daily snapshots of both disks. A service with a disk runs as a single instance and can't scale horizontally.

## Upgrade

Change the image tag in [`Dockerfile`](Dockerfile) and push. Open Notebook runs its database migrations at startup. Read the [release notes](https://github.com/lfnovo/open-notebook/releases) first, and check that the new version supports the SurrealDB version in [`surrealdb/Dockerfile`](surrealdb/Dockerfile).

## License

This template is MIT licensed. Open Notebook is also [MIT licensed](https://github.com/lfnovo/open-notebook/blob/main/LICENSE). SurrealDB is licensed under the [Business Source License 1.1](https://github.com/surrealdb/surrealdb/blob/main/LICENSE), which allows using it as the database behind your own application but not offering it to others as a commercial database service. Each SurrealDB release becomes Apache-2.0 four years after it's published.
