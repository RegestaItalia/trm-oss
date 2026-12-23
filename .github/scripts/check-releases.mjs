// Updates the "Unpublished releases" column of the README: for each folder in
// redistribute/, the upstream tags newer than the baseline in releases.json
// that don't exist on trmregistry.com.
import { execFileSync } from "node:child_process";
import { existsSync, readdirSync, readFileSync, writeFileSync } from "node:fs";

const REGISTRY = "https://trmregistry.com/registry/package";
const ALL_PUBLISHED = "✅ All releases published";

const readJson = (path) => JSON.parse(readFileSync(path, "utf8"));

// v21 -> 21.0.0, 1.17 -> 1.17.0. Tags with a suffix (1.153.0-cloud, 1.0.0-rc.1) are ignored.
function toVersion(tag) {
    const match = /^v?(\d+)(?:\.(\d+))?(?:\.(\d+))?$/i.exec(tag);
    return match && match.slice(1).map((part) => Number(part ?? 0)).join(".");
}

function compare(a, b) {
    const [x, y] = [a, b].map((version) => version.split(".").map(Number));
    return x[0] - y[0] || x[1] - y[1] || x[2] - y[2];
}

// Oldest first
function getUpstreamReleases(git) {
    const output = execFileSync("git", ["ls-remote", "--tags", "--refs", "--", git], {
        encoding: "utf8",
        env: { ...process.env, GIT_TERMINAL_PROMPT: "0" },
    });
    const releases = new Map();
    for (const line of output.trim().split("\n")) {
        const tag = line.split("refs/tags/")[1];
        const version = tag && toVersion(tag);
        if (version) releases.set(version, tag);
    }
    if (!releases.size) throw new Error(`no release tags found in ${git}`);
    return [...releases]
        .map(([version, tag]) => ({ version, tag }))
        .sort((a, b) => compare(a.version, b.version));
}

async function getPublishedVersions(name) {
    const response = await fetch(`${REGISTRY}/${name}`, { signal: AbortSignal.timeout(30_000) });
    if (response.status === 404) return new Set(); // nothing published yet
    if (!response.ok) throw new Error(`registry answered ${response.status}`);
    const { versions, yanked_versions = [] } = await response.json();
    if (!Array.isArray(versions)) throw new Error("unexpected registry response");
    return new Set([...versions, ...yanked_versions]);
}

function setLastCell(readme, name, content) {
    const lines = readme.split("\n");
    const index = lines.findIndex((line) => line.startsWith("|") && line.includes(`](redistribute/${name})`));
    if (index < 0) throw new Error("no row in the README table");
    const cells = lines[index].split(" | ");
    cells[cells.length - 1] = `${content} |`;
    lines[index] = cells.join(" | ");
    return lines.join("\n");
}

const baselines = readJson("releases.json");
let readme = readFileSync("README.md", "utf8");

const names = readdirSync("redistribute").filter((name) => existsSync(`redistribute/${name}/manifest.json`));
for (const name of names) {
    try {
        const git = readJson(`redistribute/${name}/manifest.json`).git.replace(/\/$/, "");
        const releases = getUpstreamReleases(git);
        // A new project starts from its current release
        const baseline = baselines[name]?.baseline ?? releases.at(-1).version;
        const published = await getPublishedVersions(name);
        const unpublished = releases.filter(
            ({ version }) => compare(version, baseline) > 0 && !published.has(version)
        );
        const links = unpublished.map(({ version, tag }) => `[${version}](${git}/tree/${tag})`);
        readme = setLastCell(readme, name, links.join(", ") || ALL_PUBLISHED);
        baselines[name] = { baseline };
        console.log(`${name}: ${unpublished.map(({ version }) => version).join(", ") || "all releases published"}`);
    } catch (error) {
        // Keep the row as it is, check the others and fail the run at the end
        console.error(`::error::${name}: ${error.message}`);
        process.exitCode = 1;
    }
}

writeFileSync("README.md", readme);
const entries = Object.entries(baselines).map(
    ([name, { baseline }]) => `    ${JSON.stringify(name)}: { "baseline": ${JSON.stringify(baseline)} }`
);
writeFileSync("releases.json", `{\n${entries.join(",\n")}\n}\n`);
