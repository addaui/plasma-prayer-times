// Loads .pragma library QML JavaScript modules in Node for unit tests.
// Supports the subset of QML JS used by this project:
//   .pragma library
//   .import "File.js" as Alias
// A dependency comes from `deps` by its alias, else from the imported file.
import { readFileSync } from "node:fs";
import { dirname, resolve } from "node:path";
import vm from "node:vm";

export function loadQmlJs(file, given = {}) {
    const deps = { ...given };
    let src = readFileSync(file, "utf8");
    src = src.replace(/^\.pragma library\s*$/gm, "");
    src = src.replace(/^\.?import\s+"([^"]+)"\s+as\s+(\w+)\s*$/gm, (_, path, alias) => {
        deps[alias] ??= loadQmlJs(resolve(dirname(file), path));
        return `var ${alias} = __deps[${JSON.stringify(alias)}];`;
    });
    const context = vm.createContext({ __deps: deps, console });
    vm.runInContext(src, context, { filename: file });
    return context;
}
