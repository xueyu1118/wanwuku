const fs = require("node:fs");
const path = require("node:path");

const vendorDirectory = process.argv[2];
if (!vendorDirectory) {
  throw new Error("Usage: node export-mobile.cjs <Three.js vendor directory>");
}

const read = (file) => fs.readFileSync(file, "utf8");
const source = read(path.join(__dirname, "index.html"));
const assets = read(path.join(__dirname, "demo-assets.js"));
const coreSource = read(path.join(vendorDirectory, "three.core.js"));
const rendererSource = read(path.join(vendorDirectory, "three.module.js"));

function replaceRequired(contents, pattern, replacement) {
  if (!pattern.test(contents)) {
    throw new Error(`Unexpected source layout: ${pattern}`);
  }
  return contents.replace(pattern, replacement);
}

function inlineExports(contents) {
  return replaceRequired(contents, /^export\s*\{([^{}]+)\};\s*$/m, (_, bindings) => {
    const props = bindings.split(",").map((binding) => binding.trim()).filter(Boolean).map((binding) => {
      const [local, exported] = binding.split(/\s+as\s+/);
      return exported ? `${exported}: ${local}` : local;
    });
    return `return { ${props.join(", ")} };`;
  });
}

const core = inlineExports(coreSource);
const rendererWithCore = replaceRequired(rendererSource, /^import\s*\{([^{}]+)\}\s*from\s*[^;]+;$/m,
  (_, bindings) => `const { ${bindings.replace(/\s+as\s+/g, ": ")} } = core;`);
const renderer = inlineExports(replaceRequired(rendererWithCore, /^export\s*\{[^{}]+\}\s*from\s*[^;]+;\r?\n/m, ""));
const engine = `
window.THREE = (() => {
  "use strict";
  const core = (() => {
${core}
  })();
  const renderer = (() => {
${renderer}
  })();
  return { ...core, ...renderer };
})();
`;

const license = `
Third-party notices: Three.js (MIT)
Copyright 2010-2026 Three.js Authors

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in
all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
THE SOFTWARE.
`;

function inlineScript(contents) {
  return `<script>\n${contents.replace(/<\/script/gi, "<\\/script")}\n</script>`;
}

const originalScripts = /<script src="\.\/demo-assets\.js"><\/script>\s*<script type="importmap">[\s\S]*?<\/script>\s*<script type="module">([\s\S]*?)<\/script>/;

function renderPage(scripts) {
  return replaceRequired(source, originalScripts, (_, moduleCode) => {
    const game = replaceRequired(moduleCode, /^\s*import \* as THREE from "three";/m, "");
    return [
      `<script type="text/plain" id="third-party-notices">${license}</script>`,
      ...scripts,
      inlineScript(`(() => {\n"use strict";\n${game}\n})();`)
    ].join("\n");
  });
}

const output = renderPage([inlineScript(engine), inlineScript(assets)]);
fs.writeFileSync(path.join(__dirname, "万物归类-手机版.html"), output, "utf8");

const deployDirectory = path.join(__dirname, "万物归类-网页发布");
fs.mkdirSync(deployDirectory, { recursive: true });
const deployFiles = [];

function writeDeployFile(name, contents) {
  fs.writeFileSync(path.join(deployDirectory, name), contents, "utf8");
  deployFiles.push(`<script src="./${name}"></script>`);
}

writeDeployFile("engine.js", engine);
const entries = JSON.parse(replaceRequired(assets, /^window\.wanwuDemoAssets\s*=\s*|;\s*$/g, ""));
const chunkSize = 15;
for (let offset = 0; offset < entries.length; offset += chunkSize) {
  const batch = JSON.stringify(entries.slice(offset, offset + chunkSize));
  const script = offset === 0 ? `window.wanwuDemoAssets = ${batch};` : `window.wanwuDemoAssets.push(...${batch});`;
  writeDeployFile(`assets-${offset / chunkSize + 1}.js`, script);
}
fs.writeFileSync(path.join(deployDirectory, "index.html"), renderPage(deployFiles), "utf8");
