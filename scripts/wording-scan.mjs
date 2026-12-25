#!/usr/bin/env node
import { readdirSync, readFileSync, statSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import path from 'node:path';

// Public wording contract for Rewuu Feedback Forms.
const BANNED = [
  { label: 'interview', pattern: /\binterviews?\b/i },
  { label: 'AI survey generator', pattern: /\bAI survey generator\b/i },
  { label: 'CSAT', pattern: /\bCSAT\b/i },
  { label: 'NPS', pattern: /\bNPS\b/i },
  { label: 'ratings', pattern: /\bratings?\b/i },
  { label: 'feedback analytics', pattern: /\bfeedback analytics\b/i },
  {
    label: 'competitor name',
    pattern:
      /\b(?:Typeform|SurveyMonkey|Jotform|Qualtrics|Delighted|AskNicely|Trustpilot|Alchemer|SurveySparrow|Google Forms|Microsoft Forms)\b/i,
  },
  { label: 'internal model detail', pattern: /\b(?:LLM|GPT|Claude|Gemini)\b/ },
  { label: 'backlink', pattern: /\bbacklinks?\b/i },
  { label: 'dofollow', pattern: /\bdofollow\b/i },
  { label: 'nofollow', pattern: /\bnofollow\b/i },
  { label: 'SEO', pattern: /\bSEO\b/i },
  { label: 'rankings', pattern: /\brankings?\b/i },
  { label: 'traffic', pattern: /\btraffic\b/i },
];

export function scanPublicCopy(text) {
  const source = String(text ?? '');
  const hits = [];
  for (const { label, pattern } of BANNED) {
    if (pattern.test(source)) hits.push(label);
  }
  return hits;
}

export function publicFiles(root) {
  const files = ['README.md', 'DESCRIPTION', 'LICENSE', 'cran-comments.md', 'package.json'];
  for (const dir of ['R', 'man', 'tests']) {
    const full = path.join(root, dir);
    for (const entry of readdirSync(full).sort()) {
      const file = path.join(full, entry);
      if (statSync(file).isFile()) {
        files.push(path.relative(root, file));
      }
    }
  }
  return files;
}

export function scanFiles(root, files) {
  const results = [];
  for (const file of files) {
    const hits = scanPublicCopy(readFileSync(path.join(root, file), 'utf8'));
    if (hits.length) results.push({ file, hits });
  }
  return results;
}

if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
  const files = publicFiles(root);
  const findings = scanFiles(root, files);
  if (findings.length) {
    console.error(JSON.stringify(findings, null, 2));
    process.exit(1);
  }
  console.log(`Wording scan passed: ${files.length} public files, no banned terms found.`);
}
