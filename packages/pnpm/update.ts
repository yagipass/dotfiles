import { $ } from "bun";
import { readFile, writeFile } from "node:fs/promises";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const latestReleaseUrl =
  "https://api.github.com/repos/pnpm/pnpm/releases/latest";

function die(message: string): never {
  throw new Error(`update.ts: ${message}`);
}

function readField(text: string, name: string): string {
  const matches = [
    ...text.matchAll(new RegExp(`^\\s*${name} = "([^"]*)";$`, "gm")),
  ];
  if (matches.length !== 1) {
    die(
      `expected exactly one '${name}' field in package.nix, found ${matches.length}`,
    );
  }
  return matches[0][1];
}

function setField(text: string, name: string, value: string): string {
  let count = 0;
  const out = text.replace(
    new RegExp(`^(\\s*${name} = ")[^"]*(";)$`, "gm"),
    (_match, prefix, suffix) => {
      count += 1;
      return prefix + value + suffix;
    },
  );
  if (count !== 1) {
    die(`expected exactly one '${name}' field in package.nix, found ${count}`);
  }
  return out;
}

function readAssets(text: string): string[] {
  const block = text.match(/^ {2}hashes = \{\n([\s\S]*?)^ {2}\};$/m)?.[1];
  if (block === undefined) die("no 'hashes' block found in package.nix");
  const assets = [...block.matchAll(/^ {4}([a-z0-9-]+) = "[^"]*";$/gm)].map(
    (m) => m[1],
  );
  if (assets.length === 0) die("the 'hashes' block in package.nix is empty");
  return assets;
}

type Release = { version: string; urls: Map<string, string> };

async function latestRelease(): Promise<Release> {
  const headers: Record<string, string> = {
    accept: "application/vnd.github+json",
  };
  if (process.env.GITHUB_TOKEN) {
    headers.authorization = `Bearer ${process.env.GITHUB_TOKEN}`;
  }
  const res = await fetch(latestReleaseUrl, { headers });
  if (!res.ok) die(`GET ${latestReleaseUrl} -> HTTP ${res.status}`);
  const release = await res.json();
  const version = /^v(\d+\.\d+\.\d+)$/.exec(release.tag_name)?.[1];
  if (version === undefined) {
    die(`unexpected tag of the latest release: ${release.tag_name}`);
  }
  const urls = new Map<string, string>();
  for (const asset of release.assets) {
    urls.set(asset.name, asset.browser_download_url);
  }
  return { version, urls };
}

async function main(): Promise<void> {
  $.throws(true);

  let force = false;
  for (const arg of process.argv.slice(2)) {
    if (arg === "--force") force = true;
    else die(`unknown argument: ${arg}`);
  }

  const scriptDir = dirname(fileURLToPath(import.meta.url));
  const packageNix = join(scriptDir, "package.nix");
  const text = await readFile(packageNix, "utf8");
  const current = readField(text, "version");
  const assets = readAssets(text);
  console.log(`Current: ${current}`);

  const release = await latestRelease();
  console.log(`Latest:  ${release.version}`);

  if (!force) {
    if (release.version === current) {
      console.log("Already up to date; skipping (use --force to re-fetch).");
      return;
    }
    if (Bun.semver.order(release.version, current) < 0) {
      console.log(
        `Latest (${release.version}) is not newer than current (${current}); skipping (use --force to override).`,
      );
      return;
    }
  }

  let updated = setField(text, "version", release.version);
  for (const asset of assets) {
    const name = `pnpm-${asset}.tar.gz`;
    const url = release.urls.get(name);
    if (url === undefined) die(`release ${release.version} has no ${name}`);
    console.log(`\nPrefetching ${url}`);
    const prefetch = await $`nix store prefetch-file --json ${url}`.json();
    if (typeof prefetch.hash !== "string" || prefetch.hash.length === 0) {
      die("nix store prefetch-file did not return a hash");
    }
    console.log(`  hash: ${prefetch.hash}`);
    updated = setField(updated, asset, prefetch.hash);
  }

  if (updated === text) {
    console.log("\nNo changes to write.");
    return;
  }
  await writeFile(packageNix, updated);
  console.log(`\nUpdated package.nix to ${release.version}.`);
}

main().catch((error) => {
  console.error(error instanceof Error ? error.message : String(error));
  if (error && typeof error === "object" && "stderr" in error && error.stderr) {
    process.stderr.write(String(error.stderr));
  }
  process.exit(1);
});
