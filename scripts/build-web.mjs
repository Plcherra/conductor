import { cpSync, existsSync, rmSync } from "node:fs";
import { spawnSync } from "node:child_process";

function run(command, args) {
  const result = spawnSync(command, args, { stdio: "inherit" });
  if (result.error || result.status !== 0) {
    process.exit(result.status ?? 1);
  }
}

const flutter = spawnSync("flutter", ["--version"], { encoding: "utf8" });
if (flutter.status === 0) {
  run("flutter", ["pub", "get"]);
  run("flutter", ["build", "web", "--release", "--base-href", "/"]);
  rmSync("public", { recursive: true, force: true });
  cpSync("build/web", "public", { recursive: true });
} else if (!existsSync("public/index.html")) {
  console.error("Flutter is not available, and public/index.html is missing.");
  process.exit(1);
}
