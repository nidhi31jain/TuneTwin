// Sets the address feedback emails go to:  npm run set-support -- you@example.com
const fs = require('fs'), path = require('path');
const addr = (process.argv[2] || '').trim();
if (!/^[^@\s'"]+@[^@\s'"]+\.[^@\s'"]+$/.test(addr)) { console.error('Usage: npm run set-support -- you@example.com'); process.exit(1); }
const file = path.join(__dirname, '..', 'www', 'index.html');
const src = fs.readFileSync(file, 'utf8'), out = src.replace(/const SUPPORT_EMAIL = '[^']*';/, `const SUPPORT_EMAIL = '${addr}';`);
if (out === src && !src.includes(`const SUPPORT_EMAIL = '${addr}';`)) { console.error('SUPPORT_EMAIL line not found in www/index.html'); process.exit(1); }
fs.writeFileSync(file, out); console.log('Support email set. Run npm run sync to update the app.');
