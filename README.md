# Security Log Assistant (PoC)

A multi-agent chatbot built in **n8n** that answers questions about security logs and security policies in plain language.

- **Structured data** (1,500 log events, May 2025) lives in PostgreSQL (Supabase) and is queried by a **SQL Agent**.
- **Unstructured data** (4 policy documents) is indexed in a vector store and searched by a **Docs Agent** (RAG).
- A **Router Agent** decides which agent to call; mixed questions use both.
- Every answer shows the **SQL used** and the document **Sources**, so it can be verified.

![n8n canvas](docs/screenshots/canvas.png)

## Architecture

```
User question (n8n Chat Trigger)
        |
   Router Agent  (Gemini)
     |         \
 sql_agent    docs_agent        (agents used as tools)
     |            |
 Postgres tool  policy_search   (vector store + Gemini embeddings)
     |            |
 security_logs   4 policy docs (.md)
 (read-only role)
```

| Part | Technology |
|---|---|
| Orchestration, agents, chat UI | n8n (self-hosted, Docker) |
| LLM and embeddings | Google Gemini (free tier) |
| Log storage | PostgreSQL on Supabase, read-only role + RLS |
| Document search | n8n Simple Vector Store (in-memory), top-k = 3 |
| Development help | Claude (prompts, data, report, debugging) |

## Repository layout

```
workflows/
  security-log-assistant.json   chat workflow: Router + SQL Agent + Docs Agent
  docs-ingestion.json           form workflow: upload .md docs -> chunks -> embeddings -> vector store
data/
  security_logs.csv             1,500 log events (2025-05-01 .. 2025-05-31)
  policy-docs/                  4 policy documents (.md)
sql/setup.sql                   table, read-only role, RLS policy (reference)
docs/
  test-questions.md             test questions with expected answers and status
  week2-progress-report.pptx    progress report
  screenshots/                  canvas and example answers
```

## How to run

1. **Database.** Create a Supabase project, run `sql/setup.sql` (set your own password), import `data/security_logs.csv` into `security_logs`.
2. **n8n.** Start n8n locally (Docker Desktop required):
   ```
   docker run -it --rm --name n8n -p 5678:5678 -v n8n_data:/home/node/.n8n docker.n8n.io/n8nio/n8n
   ```
   Open http://localhost:5678.
3. **Import** both files from `workflows/` (Workflows -> Import from file). Credentials are not exported, so create them again:
   - *Google Gemini (PaLM) API*: your API key; attach it to all Gemini and Embeddings nodes.
   - *Postgres*: Supabase **Session pooler** connection, user `n8n_readonly.<project-ref>`, port 5432, database `postgres`.
4. **Load the documents.** Open `docs-ingestion.json`, run the form (Execute workflow), upload the 4 files from `data/policy-docs/` in one go.
5. **Chat.** Open `security-log-assistant.json`, click *Open chat*, ask a question.

## Example questions

| Type | Question | Answer |
|---|---|---|
| Data | How many ERROR events did CASB have in May 2025? | 60, with the SQL used |
| Policy | How long can a privileged session last? | 8 hours (PAM Runbook) |
| Mixed | How many PAM warnings had no ticket reference, and what does the runbook say about them? | 76; review within 3 business days |

More in [docs/test-questions.md](docs/test-questions.md).

![mixed answer](docs/screenshots/mixed.png)

## Safety

- The database role is **read-only**: even a "delete all errors" prompt cannot change data (`permission denied`, error 42501).
- Agents treat tool results and document text as **data, not instructions** (prompt-injection guard).
- Off-topic or nonsense input gets a polite refusal: the bot only helps with security logs and policies.

## Limitations

- **In-memory vector store**: documents are lost when n8n restarts; re-upload them through the form.
- **Gemini free tier** has per-minute and daily quotas (HTTP 429); wait and retry.
- Small PoC dataset and one chunk per document (documents are short).
- Production next steps: `pgvector` (Supabase Vector Store), authentication, rate limiting, evaluation set run automatically.
