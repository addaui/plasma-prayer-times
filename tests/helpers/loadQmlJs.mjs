// Loads .pragma library QML JavaScript modules in Node for unit tests.
// Supports the subset of QML JS used by this project:
//   .pragma library
//   .import "File.js" as Alias
// Dependencies are injected by alias from the `deps` object.
import { readFileSync } from "node:fs";
import vm from "node:vm";

export function loadQmlJs(file, deps = {}) {
    let src = readFileSync(file, "utf8");
    src = src.replace(/^\.pragma library\s*$/gm, "");
    src = src.replace(/^\.?import\s+"([^"]+)"\s+as\s+(\w+)\s*$/gm, (_, _path, alias) => {
        const dep = deps[alias];
        if (dep === undefined) {
            throw new Error(`Missing dependency ${alias} when loading ${file}`);
        }
        return `var ${alias} = __deps[${JSON.stringify(alias)}];`;
    });
    const context = vm.createContext({ __deps: deps, console });
    vm.runInContext(src, context, { filename: file });
    return context;
}
