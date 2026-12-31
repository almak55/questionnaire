// Remplit config.js à partir des variables d'environnement, si elles existent.
const fs = require("fs");
const url = process.env.SUPABASE_URL, key = process.env.SUPABASE_PUBLISHABLE_KEY;
if (!url || !key) { console.log("Variables absentes : config.js conservé."); process.exit(0); }
let role = "";
try { role = JSON.parse(Buffer.from(key.split(".")[1], "base64url")).role; } catch {}
if (key.startsWith("sb_secret_") || role === "service_role") { console.error("Clé secrète refusée : utilisez la clé publishable ou anon."); process.exit(1); }
fs.writeFileSync("config.js", "window.CONFIG = " + JSON.stringify({ url, key }) + ";\n");
console.log("config.js généré.");
