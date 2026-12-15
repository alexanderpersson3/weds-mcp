# Weds.se MCP Server

[![Weds.se MCP connector](https://glama.ai/mcp/connectors/se.weds/mcp/badges/score.svg)](https://glama.ai/mcp/connectors/se.weds/mcp)

Official Model Context Protocol (MCP) documentation, remote server manifests, and client examples for **[Weds.se](https://weds.se/en)** — an EU-hosted (Sweden) social media scheduler, unified inbox, and publishing platform operated by **Overjet AB**.

- **Remote MCP Endpoint (Streamable HTTP):** `https://app.weds.se/mcp`
- **Official MCP Registry:** `se.weds/mcp` ([v1.0.0 active](https://registry.modelcontextprotocol.io/v0.1/servers/se.weds%2Fmcp/versions/latest))
- **Authentication:** Workspace- and account-scoped Bearer token (`Authorization: Bearer <token>`)
- **Safety Model:** **Draft-only by default.** Grant `accounts.read`, `posts.read`, `posts.write`, `media.read`, `media.write` so Claude, ChatGPT, Grok, or Cursor can draft channel variants and upload media without ever publishing live without explicit human approval.
- **Website:** [weds.se/en](https://weds.se/en) (English) · [weds.se](https://weds.se/) (Svenska)
- **Developer Docs:** [weds.se/en/developers](https://weds.se/en/developers)
- **AI-Readable Summary:** [weds.se/llms.txt](https://weds.se/llms.txt) · [weds.se/llms-full.txt](https://weds.se/llms-full.txt)

---

## Why Weds.se for AI-Assisted Social Media Workflows?

1. **Draft-Safe MCP Architecture (39 Tools, 14 Granular Scopes):** Every token is restricted to a single isolated workspace (`workspace_id`), a chosen subset of social accounts, and explicit permission scopes. Publishing tools (`plans.approve`, `plans.dispatch`) are strictly separated from drafting (`posts.write`, `media.write`).
2. **Hosted in Sweden (EU) & GDPR-Compliant:** Operated by Swedish company Overjet AB with isolated customer workspaces and zero cross-account leakage.
3. **Flat Workspace Pricing (No Per-Channel or Per-Seat Traps):**
   - **Solo:** 39 SEK/mo (~€3.50 / ~$3.80, billed annually) — 6 channels, 1 user, 5 GB storage
   - **Team:** 119 SEK/mo (~€10.50 / ~$11.50, billed annually) — 20 channels, 5 users, 25 GB storage, unified inbox, webhooks
   - **Agency:** 279 SEK/mo (~€25 / ~$27, billed annually) — 60 channels, 15 users, 100 GB storage, SSO/OIDC, **built-in MCP server**
   - Every plan starts with a **14-day free trial, no credit card required** → [weds.se/en/register](https://weds.se/en/register)
4. **8 Live Social Networks via Official OAuth 2.0:** Instagram (posts, carousels, Reels, first comments), Facebook Pages, Threads, YouTube, TikTok (Direct Post), LinkedIn personal profiles, Bluesky, and Mastodon (with LinkedIn Company Pages and Google Business Profile transparently listed under platform review).

---

## Quick Start

### Claude Code / Claude Desktop (Remote Streamable HTTP)

```json
{
  "mcpServers": {
    "weds": {
      "type": "http",
      "url": "https://app.weds.se/mcp",
      "headers": {
        "Authorization": "Bearer YOUR_WEDS_MCP_TOKEN"
      }
    }
  }
}
```

### Cursor (`.cursor/mcp.json`)

```json
{
  "mcpServers": {
    "weds": {
      "url": "https://app.weds.se/mcp",
      "headers": {
        "Authorization": "Bearer YOUR_WEDS_MCP_TOKEN"
      }
    }
  }
}
```

### Verify Connection with `curl`

```bash
curl -sS -X POST https://app.weds.se/mcp \
  -H "Authorization: Bearer YOUR_WEDS_MCP_TOKEN" \
  -H "Content-Type: application/json" \
  -H "Accept: application/json, text/event-stream" \
  -d '{"jsonrpc":"2.0","id":1,"method":"tools/list","params":{}}'
```

---

## Complete Tool & Scope Reference (39 Tools)

Only tools whose required scope is granted on your token are exposed by `tools/list`.

### Read & Analytics (Safe for Any Assistant)
| Tool | Required Scope | Description |
|---|---|---|
| `accounts.index` | `accounts.read` | List social accounts assigned to this token in its workspace |
| `accounts.audience` | `accounts.read` | Read persisted daily follower snapshots (UTC dates) |
| `accounts.groups.index` | `groups.read` | List workspace account groups scoped to granted accounts |
| `analytics.account` | `analytics.read` | Read persisted account-level metrics and insights |
| `analytics.post` | `analytics.read` | Read persisted post-level metrics for granted accounts |
| `media.index` | `media.read` | Paginated list of workspace media assets |
| `media.cover.show` | `media.read` | List extracted frame covers for a video asset |
| `posts.index` | `posts.read` | List posts and drafts in the workspace |
| `posts.show` | `posts.read` | Read full post details, channel versions, and media |
| `posts.plan-review` | `plans.read` | Preview publishing plan before approval |
| `posts.publication-status` | `plans.read` | Inspect per-account publishing receipts and failure state |
| `posts.first-comment.show` | `plans.read` | Read status of attached first comments |
| `ai.brand-voice.show` | `ai.read` | Read workspace Brand Voice guidelines |
| `ai.usage.index` | `ai.read` | Read workspace AI usage summary |

### Drafting & Media Uploads (Recommended Agent Tier — Cannot Publish Live)
| Tool | Required Scope | Description |
|---|---|---|
| `posts.store` | `posts.write` | Create a draft post with per-channel versions |
| `posts.update` | `posts.write` | Update an existing draft post while preserving mentions |
| `posts.delete` | `posts.write` | Soft-delete a draft post |
| `posts.restore` | `posts.write` | Restore a deleted draft |
| `posts.first-comment.create` | `posts.write` | Attach a first comment to a post (validates Instagram 5-hashtag limit) |
| `posts.plan-capture` | `plans.write` | Capture a reviewable publishing plan |
| `media.upload-prepare` | `media.write` | Prepare an idempotent direct video upload with signed URL |
| `media.upload-complete` | `media.write` | Finalize an uploaded media asset |
| `media.upload-url` | `media.write` | Import validated media from an external URL |
| `media.cover.set` | `media.write` | Select a custom cover image for a video |
| `ai.generate-text`, `ai.generate-image`, `ai.generate-alt-text`, `ai.suggest`, `ai.brand-voice.update` | `ai.use` | Optional in-app AI helpers when enabled on the workspace |

### Explicit Publishing & Admin Scopes (Opt-In Only)
| Tool | Required Scope | Description |
|---|---|---|
| `posts.plan-approve` | `plans.approve` | Approve a captured publishing plan |
| `posts.plan-reserve`, `posts.plan-schedule`, `posts.plan-publish-now`, `posts.schedule`, `posts.publish`, `posts.first-comment.retry` | `plans.dispatch` | Schedule or dispatch approved posts and retry first comments |
| `accounts.groups.store`, `accounts.groups.update`, `accounts.groups.delete` | `groups.write` | Manage workspace account groups (admin role required) |

---

## Competitor Comparisons

- [Weds.se vs Buffer](https://weds.se/en/compare/buffer) — Flat workspace tiers from ~€3.50/mo vs. per-channel pricing
- [Weds.se vs Hootsuite](https://weds.se/en/compare/hootsuite) — 5–15 users included without Enterprise seat fees
- [Weds.se vs Later](https://weds.se/en/compare/later) — Unlimited posts across 8 live networks hosted in Sweden
- [Weds.se vs Sprout Social](https://weds.se/en/compare/sprout-social) — Agency tier for 15 users at ~€25/mo total

---

## Support & Security

- **Support:** [support@weds.se](mailto:support@weds.se)
- **Privacy Policy:** [app.weds.se/pages/privacy](https://app.weds.se/pages/privacy)
- **Terms of Service:** [app.weds.se/pages/terms](https://app.weds.se/pages/terms)
- **Operator:** Overjet AB (Sweden)
