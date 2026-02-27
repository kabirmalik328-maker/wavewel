const fs = require('fs').promises;
const path = require('path');

async function walk(dir) {
  const entries = await fs.readdir(dir, { withFileTypes: true });
  for (const entry of entries) {
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) {
      await walk(full);
    } else if (entry.isFile() && full.endsWith('.dart')) {
      await processFile(full);
    }
  }
}

async function processFile(filePath) {
  try {
    let txt = await fs.readFile(filePath, 'utf8');

    // Remove block comments /* ... */
    txt = txt.replace(/\/\*[\s\S]*?\*\//g, '');

    // Remove full-line single-line comments (lines that start with optional whitespace then //)
    txt = txt.replace(/^\s*\/\/.*$/gm, '');

    // Trim trailing whitespace on lines
    txt = txt.split('\n').map(l => l.replace(/\s+$/g, '')).join('\n');

    await fs.writeFile(filePath, txt, 'utf8');
    console.log('Stripped comments in', filePath);
  } catch (e) {
    console.error('Failed to process', filePath, e.message || e);
  }
}

(async () => {
  const root = path.resolve(__dirname, '..', 'lib', 'features');
  console.log('Scanning', root);
  await walk(root);
  console.log('Done.');
})();
