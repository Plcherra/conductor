import { spawnSync } from "node:child_process";

function run(command, args) {
  const result = spawnSync(command, args, { stdio: "inherit" });
  if (result.error || result.status !== 0) {
    process.exit(result.status ?? 1);
  }
}

const flutter = spawnSync("flutter", ["--version"], { encoding: "utf8" });
if (flutter.status !== 0) {
  console.error(
    "Flutter is required to build the Elpis web app. Install Flutter 3.50.4, then run npm run build.",
  );
  process.exit(1);
}

run("flutter", ["pub", "get"]);
run("flutter", [
  "build",
  "web",
  "--release",
  "--base-href",
  "/app/",
  "--output",
  "public/app",
]);
run("node", ["site/build.mjs", "--out", "public"]);
