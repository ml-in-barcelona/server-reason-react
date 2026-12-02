import fs from 'node:fs';

const NOISE_THRESHOLD = 5;

const [currentPath, baselinePath, baselineCommit] = process.argv.slice(2);

const current = JSON.parse(fs.readFileSync(currentPath, 'utf8'));

const baseline =
  baselinePath && fs.existsSync(baselinePath)
    ? new Map(JSON.parse(fs.readFileSync(baselinePath, 'utf8')).map((b) => [b.name, b]))
    : null;

const formatValue = (value) =>
  value >= 1000
    ? Math.round(value).toLocaleString('en-US')
    : value.toLocaleString('en-US', { maximumFractionDigits: 2 });

const lines = [];
let summary;

if (!baseline) {
  summary = `${current.length} benchmarks, no baseline from \`main\` yet`;
  lines.push('No baseline from `main` available yet, showing absolute values only.', '');
  lines.push('| Benchmark | ops/sec |');
  lines.push('| --- | ---: |');
  for (const bench of current) {
    lines.push(`| ${bench.name} | ${formatValue(bench.value)} |`);
  }
} else {
  let faster = 0;
  let slower = 0;
  lines.push(`Comparison against \`main\` (${baselineCommit ?? 'unknown'}), run in the same job. Higher is better.`, '');
  lines.push('| Benchmark | main (ops/sec) | PR (ops/sec) | Change |');
  lines.push('| --- | ---: | ---: | ---: |');
  for (const bench of current) {
    const base = baseline.get(bench.name);
    if (!base) {
      lines.push(`| ${bench.name} | – | ${formatValue(bench.value)} | new |`);
      continue;
    }
    const change = ((bench.value - base.value) / base.value) * 100;
    const marker =
      change >= NOISE_THRESHOLD ? '🟢' : change <= -NOISE_THRESHOLD ? '🔴' : '';
    if (change >= NOISE_THRESHOLD) faster++;
    if (change <= -NOISE_THRESHOLD) slower++;
    const sign = change >= 0 ? '+' : '';
    lines.push(
      `| ${bench.name} | ${formatValue(base.value)} | ${formatValue(bench.value)} | ${sign}${change.toFixed(1)}% ${marker} |`,
    );
  }
  lines.push('');
  lines.push(
    `<sub>Changes within ±${NOISE_THRESHOLD}% are likely noise.</sub>`,
  );
  summary = `${current.length} benchmarks: ${faster} 🟢 faster, ${slower} 🔴 slower`;
}

const output = [
  '## Benchmarks',
  '',
  '<details>',
  `<summary>${summary}</summary>`,
  '',
  ...lines,
  '',
  '</details>',
];
process.stdout.write(output.join('\n') + '\n');
