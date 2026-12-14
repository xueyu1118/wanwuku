const fs = require("node:fs");
const path = require("node:path");

const root = path.join(__dirname, "2");

function collectAssets(directory) {
  return fs.readdirSync(directory, { withFileTypes: true }).flatMap((entry) => {
    const source = path.join(directory, entry.name);
    if (entry.isDirectory()) {
      return collectAssets(source);
    }
    if (!entry.isFile() || !/\.png$/i.test(entry.name) || /_\d+x\d+\.png$/i.test(entry.name)) {
      return [];
    }
    const relativePath = path.relative(__dirname, source).split(path.sep).join("/");
    return [[relativePath, fs.readFileSync(source).toString("base64")]];
  });
}

const assets = collectAssets(root);
fs.writeFileSync(
  path.join(__dirname, "demo-assets.js"),
  `window.wanwuDemoAssets = [\n${assets.map((asset) => JSON.stringify(asset)).join(",\n")}\n];\n`
);
