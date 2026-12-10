# OAuth client and consent screen

Google offers no Terraform resource or API for the Google Auth Platform consent screen and standard OAuth clients, so you make them by hand in the Cloud console. Use the same project that `terraform/` set up. The Picker page and the Claude connector must share this client, or at least this project.

## Steps

Open Google Auth Platform in the Google Cloud console at https://console.cloud.google.com/auth/overview?project=PROJECT_ID, replacing `PROJECT_ID` with the `project_id` from `terraform/terraform.tfvars`.

1. Under Branding and Audience, configure the consent screen. An External app in Testing mode needs your account as a test user.
2. Under Data Access, choose Add or Remove Scopes. Paste `https://www.googleapis.com/auth/drive.file` under Manually add scopes and save. Add no other Drive scope.
3. Under Clients, create a Web application client.
   - Authorized JavaScript origins is `http://localhost:8794`.
   - Authorized redirect URIs is `https://claude.ai/api/mcp/auth_callback`, the callback of Claude custom connectors. If Claude shows another callback URL when you add the connector, use that one.
4. Copy the client id and secret.

## Where the values go

- The client id goes into `CLIENT_ID` in `config.js`.
- The client id and secret go into Advanced settings of the custom connector in Claude, as the README describes.

## Removing it

Delete the client under Clients when the test is over.
