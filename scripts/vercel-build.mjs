import { existsSync } from "node:fs";
import { homedir } from "node:os";
import { join } from "node:path";
import { spawnSync } from "node:child_process";

function run(command, args, extraEnv = {}) {
  const result = spawnSync(command, args, {
    stdio: "inherit",
    env: { ...process.env, ...extraEnv },
  });
  if (result.error || result.status !== 0) {
    process.exit(result.status ?? 1);
  }
}

function flutterAvailable(pathValue) {
  const result = spawnSync("flutter", ["--version"], {
    encoding: "utf8",
    env: { ...process.env, PATH: pathValue },
  });
  return result.status === 0;
}

const flutterHome = process.env.FLUTTER_ROOT || join(homedir(), "flutter");
let pathValue = process.env.PATH || "";

if (!flutterAvailable(pathValue)) {
  if (!existsSync(join(flutterHome, "bin", "flutter"))) {
    run("git", [
      "clone",
      "https://github.com/flutter/flutter.git",
      "--depth",
      "1",
      "--branch",
      "3.50.4",
      flutterHome,
    ]);
  }
  pathValue = `${join(flutterHome, "bin")}:${pathValue}`;
}

run("flutter", ["config", "--no-analytics"], { PATH: pathValue });
run("node", ["scripts/build-web.mjs"], { PATH: pathValue });
