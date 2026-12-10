# Test with one file

Run this after the setup in the [README](README.md) and [OAuth client and consent screen](OAUTH_CLIENT.md) are done.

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
