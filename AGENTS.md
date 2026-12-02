<!-- LOVABLE:BEGIN -->
> [!IMPORTANT]
> This project is connected to [Lovable](https://lovable.dev). Avoid rewriting
> published git history — force pushing, or rebasing/amending/squashing commits
> that are already pushed — as it rewrites history on Lovable's side and the
> user will likely lose their project history.
>
> Commits you push to the connected branch sync back to Lovable and show up in
> the editor, so keep the branch in a working state.

## What Lovable manages

Rules outside this block are the project's own. Change the pieces below in
Lovable, not by hand. With the [Lovable MCP](https://mcp.lovable.dev)
connected, `send_message` asks Lovable to do it; otherwise ask the user to
use the editor.

- **Database.** Do not add or edit `supabase/migrations/` or `drizzle/`.
  Ask Lovable to change the schema.
- **Generated files.** Do not edit a file whose header says it is automatically
  generated.
- **AI gateway.** Keep model calls on Lovable's gateway, and keep
  `LOVABLE_API_KEY` out of browser code.
- **Connectors.** Lovable provides native connectors. `list_connectors` shows
  which are enabled; `add_connector` only returns the dashboard link. When a
  connector is enabled, calls go through the connector gateway and need
  `LOVABLE_API_KEY`. When Lovable does not provide one, users can bring their
  own key and store it in Secrets.
- **Secrets.** Lovable manages them. Do not put secret values in the repo.
<!-- LOVABLE:END -->

## Application architecture
- Protect finance pages with the pathless authenticated layout and enforce membership with database policies; UI guards alone cannot secure data.
- Store shared finance documents with revision-checked updates, and import legacy browser data explicitly as master; this preserves existing entries without overwriting concurrent edits.
- Store each company in a separate finance document selected by ID; master-only soft deletion preserves history while active lists filter archived documents.
- Share period and bank-balance helpers across screens and exports; all-month balances use the latest closing balance, and explicit manual bank overrides persist until users restore automatic mode.
- Keep investment movements separate from operational entries and export through the same calculation helpers; investment balances must not affect cash flow.
- Grant master through a confirmed-email lifecycle trigger and keep all access roles in user_roles; editable profiles cannot grant privileges.
- Generate report PDFs directly with jsPDF and AutoTable; browser-generated print headers cannot be reliably controlled by a web page.
- Render the report preview from the generated PDF with browser-only PDF.js and download that same document; shared layout definitions and CSS-derived palette tokens prevent screen/print divergence.
- Company visibility is owner, explicit company_access grant, or master (can_access_company); self-signed users need a master-assigned role before creating companies, so access stays approval-gated.
- Show the signed-in user's name as read-only text in the header; only the master sets it (invite form / profile), so users cannot rename themselves.
- The production domain serves a Vercel deployment of this code, not this Lovable project (no custom domain connected here); after changes here, the code must be redeployed to Vercel, and the Vercel copy keeps pointing to this project's database so data stays shared.
