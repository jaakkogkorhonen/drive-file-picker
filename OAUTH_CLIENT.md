# OAuth client and consent screen

Google offers no Terraform resource or API for the Google Auth Platform consent screen and standard OAuth clients, so you make them by hand in the Cloud console. Use the same project that `terraform/` set up. The Picker page and the Claude connector must share this client, or at least this project.

## Steps

Open Google Auth Platform in the Google Cloud console at https://console.cloud.google.com/auth/overview?project=PROJECT_ID, replacing `PROJECT_ID` with the `project_id` from `terraform/terraform.tfvars`.

1. Under Branding and Audience, configure the consent screen. An External app in Testing mode needs your account as a test user.
2. Under Data Access, choose Add or Remove Scopes. Paste `https://www.googleapis.com/auth/drive.file` under Manually add scopes and save. Add no other Drive scope.
3. Under Clients, create a Web application client.
   - Authorized JavaScript origins is `http://localhost:8794`.
   - Authorized redirect URIs holds one URI for each app that connects.
     - Claude: `https://claude.ai/api/mcp/auth_callback`, per Anthropic's [connector authentication guide](https://claude.com/docs/connectors/building/authentication).
     - Perplexity: `https://www.perplexity.ai/rest/connections/oauth_callback`, or `https://enterprise.perplexity.ai/rest/connections/oauth_callback` on the Enterprise subdomain, per [Adding Custom Remote Connectors](https://www.perplexity.ai/help-center/en/articles/13915507-adding-custom-remote-connectors).
     - Codex: `http://127.0.0.1:4321/callback`, matching `callback_url` in the README's Codex section.
4. Copy the client id and secret.

## Where the values go

- The client id goes into `CLIENT_ID` in `config.js`.
- The client id and secret go into each connector, as the README describes for Claude, Perplexity and Codex.

## Removing it

Delete the client under Clients when the test is over.
