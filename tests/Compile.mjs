import { readFileSync, readdirSync } from 'node:fs';
import { join } from 'node:path';
delete WebAssembly.Suspending;
const { LuauState } = await import('../.tools/wasm/package/src/index.js');
const state = await LuauState.createAsync({});
let count = 0;
for (const folder of ['shared', 'server', 'client']) {
  for (const name of readdirSync(join('src', folder)).filter(x => x.endsWith('.luau'))) {
    const path = join('src', folder, name);
    state.loadstring(readFileSync(path, 'utf8'), path, true);
    count++;
  }
}
state.destroy();
console.log(`Compiled ${count} Luau sources with luau-web (no Roblox engine execution).`);
