// Updates the "Unpublished releases" column of the README: for each folder in
// redistribute/, the upstream tags newer than the baseline in releases.json
// that don't exist on trmregistry.com. Projects with "source": "releases" in
// releases.json use their GitHub releases instead of all the tags.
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

function getTags(git) {
    const output = execFileSync("git", ["ls-remote", "--tags", "--refs", "--", git], {
        encoding: "utf8",
        env: { ...process.env, GIT_TERMINAL_PROMPT: "0" },
    });
    return output.trim().split("\n").map((line) => line.split("refs/tags/")[1]).filter(Boolean);
}

// Tags of the published GitHub releases, without drafts and pre-releases
async function getGithubReleaseTags(git) {
    const repository = /^https:\/\/github\.com\/([^/]+\/[^/]+?)(?:\.git)?$/.exec(git)?.[1];
    if (!repository) throw new Error(`${git} is not a GitHub repository`);
    const headers = { accept: "application/vnd.github+json" };
    if (process.env.GITHUB_TOKEN) headers.authorization = `Bearer ${process.env.GITHUB_TOKEN}`;
    const tags = [];
    for (let page = 1; ; page++) {
        const response = await fetch(
            `https://api.github.com/repos/${repository}/releases?per_page=100&page=${page}`,
            { headers, signal: AbortSignal.timeout(30_000) }
        );
        if (!response.ok) throw new Error(`GitHub answered ${response.status}`);
        const releases = await response.json();
        tags.push(...releases.filter((o) => !o.draft && !o.prerelease).map((o) => o.tag_name));
        if (releases.length < 100) return tags;
    }
}

// Oldest first
async function getUpstreamReleases(git, source = "tags") {
    if (!["tags", "releases"].includes(source)) throw new Error(`unknown source "${source}"`);
    const tags = source === "releases" ? await getGithubReleaseTags(git) : getTags(git);
    const releases = new Map();
    for (const tag of tags) {
        const version = toVersion(tag);
        if (version) releases.set(version, tag);
    }
    if (!releases.size) throw new Error(`no ${source} found in ${git}`);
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
        const releases = await getUpstreamReleases(git, baselines[name]?.source);
        // A new project starts from its current release
        const baseline = baselines[name]?.baseline ?? releases.at(-1).version;
        const published = await getPublishedVersions(name);
        const unpublished = releases.filter(
            ({ version }) => compare(version, baseline) > 0 && !published.has(version)
        );
        const links = unpublished.map(({ version, tag }) => `[${version}](${git}/tree/${tag})`);
        readme = setLastCell(readme, name, links.join(", ") || ALL_PUBLISHED);
        baselines[name] = { ...baselines[name], baseline };
        console.log(`${name}: ${unpublished.map(({ version }) => version).join(", ") || "all releases published"}`);
    } catch (error) {
        // Keep the row as it is, check the others and fail the run at the end
        console.error(`::error::${name}: ${error.message}`);
        process.exitCode = 1;
    }
}

writeFileSync("README.md", readme);
const entries = Object.entries(baselines).map(
    ([name, settings]) =>
        `    ${JSON.stringify(name)}: { ${Object.entries(settings)
            .map(([key, value]) => `${JSON.stringify(key)}: ${JSON.stringify(value)}`)
            .join(", ")} }`
);
writeFileSync("releases.json", `{\n${entries.join(",\n")}\n}\n`);
