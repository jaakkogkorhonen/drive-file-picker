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

Google offers no Terraform resource or API for the Google Auth Platform consent screen and standard OAuth clients. Make them in the Cloud console under Google Auth Platform in the same project.

1. Under Branding and Audience, configure the consent screen. An External app in Testing mode needs your account as a test user.
2. Under Data Access, choose Add or Remove Scopes. Paste `https://www.googleapis.com/auth/drive.file` under Manually add scopes and save. Add no other Drive scope.
3. Under Clients, create a Web application client.
   - Authorized JavaScript origins is `http://localhost:8794`.
   - Authorized redirect URIs is `https://claude.ai/api/mcp/auth_callback`, the callback of Claude custom connectors.
4. Copy the client id and secret.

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

### 5. Serve the page

```bash
python3 -m http.server 8794 --bind localhost
```

Open `http://localhost:8794`. The page says Valmis when it has loaded the Google libraries.

## Test with one file

Pick a Google Doc that the connector has never touched. Copy its URL.

1. **Before picking.** Ask Claude to read the file with the custom connector, giving it the file id. Expect a not found or permission error. If the read succeeds, the token has a wider scope than `drive.file`, and the test is void.
2. **Pick.** Paste the URL into the page and press Valitse tiedosto. Sign in with the same Google account that the connector uses. Confirm the file in Picker. The page prints the file name, id and URL.
3. **After picking.** Ask Claude again to read the same file id. If the read now succeeds, a Picker grant reaches the Drive MCP server.
4. **Control.** Ask Claude to read a second file that you did not pick. It should still fail.
5. **Search.** Ask Claude to search Drive for the picked file by name. Record whether search finds picked files or fails with `drive.file` alone.

Write down the tool name and the exact error text of every failed call.

## Reading the result

- Steps 1 and 4 fail and step 3 succeeds. The Picker route works, and Claude reads only the files you hand it.
- Step 3 still fails. The Drive MCP server does not honour Picker grants, or the connector's client is in another project than the page's client. Check the project number in `config.js` first.
- Step 1 already succeeds. The consent screen or the connector requested a wider scope. Check Data Access and the scopes on the consent page.

## Removing it

Remove the custom connector in Claude. Delete the OAuth client in the console.

```bash
terraform -chdir=terraform destroy
```

The APIs stay enabled, because `disable_on_destroy` is false.
