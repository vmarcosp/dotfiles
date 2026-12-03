// Create the one project plan from html-artifact content supplied on stdin.
const { readFileSync, existsSync, mkdtempSync, writeFileSync, linkSync, rmSync } = require('node:fs');
const { resolve, join } = require('node:path');

function main() {
  const [, , skillDirectory] = process.argv;
  if (!skillDirectory) throw new Error('Supply the installed html-artifact skill directory.');
  const { generateHtml, lintContent } = require(resolve(skillDirectory, 'scripts/generate.cjs'));
  const run = resolve('.koi/run');
  if (existsSync(join(run, 'PLAN.md')) || existsSync(join(run, 'PLAN.html'))) {
    throw new Error('A project plan already exists. Edit that plan in place.');
  }
  const content = JSON.parse(readFileSync(0, 'utf8'));
  const warnings = lintContent(content);
  if (warnings.length) throw new Error(warnings.join('\n'));
  const html = generateHtml(content);
  const temporary = mkdtempSync(join(run, '.plan-'));
  try {
    const source = join(temporary, 'plan.html');
    writeFileSync(source, html);
    linkSync(source, join(run, 'PLAN.html'));
  } finally {
    rmSync(temporary, { recursive: true, force: true });
  }
}
try {
  main();
} catch (error) {
  console.error(error.message);
  process.exitCode = 1;
}
