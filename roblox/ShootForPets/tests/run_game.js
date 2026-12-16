const {lua, lauxlib, lualib, to_luastring, to_jsstring} = require('fengari');
const fs = require('fs'), path = require('path');
const SRC = process.argv[2], TEST = process.argv[3];
const L = lauxlib.luaL_newstate(); lualib.luaL_openlibs(L);
lua.lua_pushjsfunction(L, (L) => { const p = to_jsstring(lauxlib.luaL_checkstring(L, 1)); lua.lua_pushstring(L, to_luastring(fs.readFileSync(p, 'utf8'))); return 1; });
lua.lua_setglobal(L, to_luastring('READ_FILE'));
function walk(d){ return fs.readdirSync(d,{withFileTypes:true}).flatMap(e=> e.isDirectory()? walk(path.join(d,e.name)) : (e.name.endsWith('.lua')?[path.join(d,e.name)]:[])); }
const files = walk(SRC).sort();
let listing = 'LISTING = {' + files.map(f => `{path=${JSON.stringify(f)}, rel=${JSON.stringify(path.relative(SRC,f))}}`).join(',') + '}\n';
const code = `SRC_PATH = ${JSON.stringify(SRC)}\n` + listing + fs.readFileSync(__dirname + '/roblox_mock.lua','utf8') + '\n' + fs.readFileSync(TEST,'utf8');
if (lauxlib.luaL_loadbuffer(L, to_luastring(code), null, to_luastring('harness')) !== 0 || lua.lua_pcall(L, 0, 0, 0) !== 0) {
  console.log('HARNESS ERROR:', lua.lua_tojsstring(L, -1)); process.exit(1);
}
