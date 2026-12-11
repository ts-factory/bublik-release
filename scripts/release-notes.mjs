#!/usr/bin/env node
// Prints the notes of a GitHub release: the summary of the blog post written
// for that version, with a link to the whole post.
//
//   node scripts/release-notes.mjs v2.20.3
//
// The post is found by its slug, `release-<version>`: a patch release updates
// the post of its minor release, so the directory name tells nothing. Prints
// nothing when no post has the slug.
import { readdirSync, readFileSync, existsSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const SITE_URL = 'https://ts-factory.github.io/bublik-release';
const blogDir = join(dirname(fileURLToPath(import.meta.url)), '..', 'blog');

const version = process.argv[2];
if (!version) {
  console.error('usage: release-notes.mjs <version>');
  process.exit(2);
}

const slug = `release-${version}`;

for (const entry of readdirSync(blogDir)) {
  const file = ['index.mdx', 'index.md']
    .map((name) => join(blogDir, entry, name))
    .find((path) => existsSync(path));
  if (!file) continue;

  const match = readFileSync(file, 'utf8').match(
    /^---\n([\s\S]*?)\n---\n([\s\S]*)$/,
  );
  if (!match) continue;

  const [, frontMatter, body] = match;
  if (!new RegExp(`^slug:\\s*${slug}\\s*$`, 'm').test(frontMatter)) continue;

  const summary = body.split(/<!--\s*truncate\s*-->/)[0].trim();

  console.log(`${summary}\n\n[Full release notes](${SITE_URL}/blog/${slug})`);
  break;
}
