# drive-file-picker

A Google Picker page and a Terraform bootstrap for one question. Can Claude reach Google Drive through Google's Drive MCP server with only the `drive.file` scope?

## Why

Claude's built-in Google Drive connector reads your whole Drive. It can change only the files it created. You cannot narrow it to `drive.file`.

With `drive.file` the app sees only files it created and files the user picked for it. Knowing a file's URL or id grants nothing, and the API answers 404. A user grants access in one of two ways. One is Google Picker. The other is the Drive "Open with" menu, which needs a Workspace Marketplace Drive UI integration.

Claude has no Picker of its own. This repository adds one. You paste a Drive URL into a local page, confirm the file in Picker, and the file is granted to your Cloud project. A custom Claude connector that uses an OAuth client from the same project should then see the file.

The grant belongs to the project. `setAppId` with the project number ties the picked file to it. Without it the connector does not see the file.

## Untested assumptions

- Google documents `drive.file` and `setAppId` in general. No source confirms that `drivemcp.googleapis.com` honours per-project file grants the same way. The test below answers that.
- Google publishes no mapping from Drive MCP tools to scopes. With `drive.file` alone, search and read tools probably fail on files that were not created or picked.
- Picking a folder may not grant access to its contents. Pick files one at a time.

## What is in the repository

- `index.html` is the Picker page. It takes a Drive URL or file id from the input field or from `?id=` or `?url=` in the address. It asks for a `drive.file` token and opens Picker with that file preselected.
- `config.example.js` is the template for `config.js`, which holds the client id, API key and project number. `config.js` is not committed.
- `terraform/main.tf` enables the Drive API, Drive MCP API, Picker API and API Keys API. It creates an API key limited to the Picker API and to `http://localhost:8794/*`.
- `OAUTH_CLIENT.md` tells how to make the OAuth client and consent screen by hand.
- `TEST.md` is the one-file test and how to read its result.
- `LICENSE.md` is the MIT license. `CONTRIBUTING.md` is the contribution guide. `NOTICE.md` lists third-party components.

## Setup

### 1. Terraform

You need `terraform` and `gcloud` application default credentials for a project you can change.

```bash
cd terraform
```

```bash
echo 'project_id = "<your-project-id>"' > terraform.tfvars
```

```bash
terraform init && terraform apply
```

A second `terraform plan` should report no changes.

### 2. OAuth client and consent screen by hand

Follow [OAuth client and consent screen](OAUTH_CLIENT.md). Terraform cannot make them.

### 3. config.js

```bash
cp config.example.js config.js
```

Fill in the three values.

```bash
terraform -chdir=terraform output -raw api_key
```

```bash
terraform -chdir=terraform output -raw project_number
```

`CLIENT_ID` is the client id from step 2.

### 4. Custom connector in Claude

1. In Claude, open Settings, then Connectors, then Add custom connector.
2. The name is `Drive drive.file` and the URL is `https://drivemcp.googleapis.com/mcp/v1`.
3. Under Advanced settings, enter the client id and secret from step 2.
4. Connect and approve the consent. The consent screen should ask only for files you use with the app.

Keep Claude's built-in Google Drive connector off during the test so Claude cannot answer through it.

### 5. Custom connector in Perplexity

Source: [Adding Custom Remote Connectors](https://www.perplexity.ai/help-center/en/articles/13915507-adding-custom-remote-connectors) in the Perplexity Help Center.

1. For your own account, open Plugins in the sidebar, choose Add custom, then Add MCP connector, then Remote. In an organization, an admin adds it under Organization settings, Connectors, Custom connector, or turns on Allow members to add custom connectors.
2. The name is `Drive drive.file` and the MCP server URL is `https://drivemcp.googleapis.com/mcp/v1`.
3. Under Advanced, set Authentication to OAuth and Transport to Streamable HTTP. Enter the client id and secret from step 2.
4. Tick the acknowledgement, choose Add, then select the connector card to sign in.

Perplexity's form has no scope field. The consent screen's Data Access list limits the token to `drive.file`.

### 6. Custom connector in Codex

Source: [Model Context Protocol](https://developers.openai.com/codex/mcp) and the [sample configuration](https://developers.openai.com/codex/config-sample) in the Codex documentation.

Codex receives the OAuth redirect on a local listener. Fix its port so the redirect URI registered in step 2 stays the same. Add this to `~/.codex/config.toml`.

```toml
[mcp_servers.drive_file]
url = "https://drivemcp.googleapis.com/mcp/v1"
scopes = ["https://www.googleapis.com/auth/drive.file"]

[mcp_servers.drive_file.oauth]
client_id = "<client id from step 2>"
callback_url = "http://127.0.0.1:4321/callback"
callback_port = 4321
```

Give the secret on the command line, so Codex stores it in `config.toml` as `oauth.client_secret`.

```bash
codex mcp add drive_file --url https://drivemcp.googleapis.com/mcp/v1 --oauth-client-id "<client id>" --oauth-client-secret "$DRIVE_CLIENT_SECRET"
```

Then sign in.

```bash
codex mcp login drive_file
```

When the authorization server does not advertise issuer support, Codex may append a server-specific id to the callback path. If Google answers with `redirect_uri_mismatch`, register the exact redirect URI shown in the error.

### 7. Serve the page

```bash
python3 -m http.server 8794 --bind localhost
```

Open `http://localhost:8794`. The page says Valmis when it has loaded the Google libraries.

## Test with one file

Follow [Test with one file](TEST.md).

## MPL-licensed component

The Terraform configuration uses the hashicorp/google provider, licensed under MPL-2.0. The repository keeps its source available as MPL-2.0 requires in these ways.

- The repository does not distribute the provider. Neither its source nor its binary is copied here. `terraform/.terraform.lock.hcl` only names the version and checksums, and `terraform init` downloads the provider from the Terraform Registry, which HashiCorp publishes. Sections 3.1 and 3.2 of MPL-2.0 bind only whoever distributes the files, so they put no duty on this repository.
- The provider is used unmodified. There are no changes whose source would have to be published.
- `NOTICE.md` names the provider, its version and license, and links its source code at <https://github.com/hashicorp/terraform-provider-google>.
- If the provider binary is ever copied into this repository or shipped with it, its source must be made available under MPL-2.0 and its license text added to a `LICENSES` directory.

## Publishing approval

Publishing this repository under the MIT license was approved under section 6.1.4 of the Gapps IPR Policy.

- Approved by Jaakko Korhonen on 2026-12-10.
- Approval in the approver's words: "Hyväksytty näillä puheilla."

## Removing it

Remove the custom connector in Claude. Delete the OAuth client in the console.

```bash
terraform -chdir=terraform destroy
```

The APIs stay enabled, because `disable_on_destroy` is false.
