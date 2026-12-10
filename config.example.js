// Kopioi tiedostoksi config.js. Kaikki arvot samasta Cloud-projektista kuin Drive MCP -connectorin OAuth-client.
window.PICKER_CONFIG = {
  CLIENT_ID: '<oauth-client-id>.apps.googleusercontent.com', // Web-client, JS origin http://localhost:8794
  API_KEY: '<api-key>',          // rajattu Google Picker APIin
  APP_ID: '<projektinumero>'     // Cloud-projektin numero, ei projektin id
};
