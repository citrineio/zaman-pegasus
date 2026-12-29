const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const assert = require('node:assert/strict');
const root = path.resolve(__dirname, '..');
const source = fs.readFileSync(path.join(root, 'components/Shell.qml'), 'utf8');
function method(name) {
  const start = source.indexOf('    function ' + name + '(');
  assert.ok(start >= 0, name);
  const end = ['\n    function ', '\n    Keys.', '\n    Component.']
    .map(token => source.indexOf(token, start + 1)).filter(i => i >= 0);
  return source.slice(start, Math.min(...end));
}
const calls = [];
const state = {
  layoutMode: 'console', page: 0, zone: 'shelf', modal: '',
  homeGames: [{title: 'One'}, {title: 'Two'}], homeIndex: 0, heroAction: 0,
  gameIndex: 0, toolbarIndex: 2, settingIndex: 0, shortcutIndex: 0,
  get consoleLayout() { return this.layoutMode === 'console'; },
  get shelfLayout() { return this.layoutMode === 'shelf'; },
  get modernLayout() { return this.layoutMode !== 'classic'; },
  get currentGame() { return this.page === 0 ? this.homeGames[this.homeIndex] : null; },
  shelfHome: {position(i) {calls.push(['position', i]);}},
  consoleHome: {position() {}}, shelf: {positionViewAtIndex() {}},
  ListView: {Contain: 0},
  save() {calls.push(['save', this.layoutMode]);}, filterGames() {},
  launch(game) {calls.push(['launch', game.title]);},
  openSearch() {state.modal = 'search'; calls.push(['search']);},
  showDetails(game) {calls.push(['details', game.title]);}
};
const c = vm.createContext(state);
for (const name of ['setLayout', 'changeSetting', 'enterContent', 'switchPage',
  'activateShortcut', 'accept', 'move', 'cancel']) vm.runInContext(method(name), c);

// Preferences cycles through all three layouts without dropping media settings.
c.homeMediaStyle = 'cover'; c.libraryMediaStyle = 'marquee';
for (const mode of ['shelf', 'classic', 'console']) {
  c.changeSetting(0); assert.equal(c.layoutMode, mode);
  assert.equal(c.homeMediaStyle, 'cover'); assert.equal(c.libraryMediaStyle, 'marquee');
}
c.setLayout('shelf'); c.homeIndex = 1;
c.move(0, -1); assert.equal(c.zone, 'nav');
c.move(0, 1); assert.equal(c.zone, 'shelf'); assert.equal(c.homeIndex, 1);
c.move(0, 1); assert.equal(c.zone, 'shortcuts');
c.move(1, 0); assert.equal(c.shortcutIndex, 1); assert.equal(c.homeIndex, 1);
c.move(0, -1); assert.equal(c.zone, 'shelf'); assert.equal(c.homeIndex, 1);
c.accept(); assert.deepEqual(calls.at(-1), ['launch', 'Two']);
c.move(0, 1); c.cancel(); assert.equal(c.zone, 'shelf');
c.cancel(); assert.equal(c.zone, 'nav');

// Every shortcut uses the existing navigation/search actions, including when
// All games is selected and there is no current game to launch.
for (let shortcut = 0; shortcut < 4; shortcut++) {
  c.page = 0; c.zone = 'shortcuts'; c.shortcutIndex = shortcut;
  c.homeIndex = c.homeGames.length; c.modal = '';
  c.accept();
  if (shortcut === 2) {assert.equal(c.modal, 'search'); assert.equal(c.page, 0);}
  else {
    assert.equal(c.page, shortcut === 0 ? 1 : shortcut === 1 ? 2 : 3);
    assert.equal(c.zone, shortcut === 3 ? 'settings' : 'filters');
    if (shortcut !== 3) assert.equal(c.toolbarIndex, 0);
  }
}
c.modal = ''; c.page = 0; c.zone = 'shelf'; c.homeIndex = 1;
c.move(1, 0); assert.equal(c.homeIndex, 2);
c.move(1, 0); assert.equal(c.homeIndex, 2);
c.accept(); assert.equal(c.page, 1); assert.equal(c.zone, 'filters');
c.page = 0; c.zone = 'shelf'; c.homeGames = []; c.homeIndex = 0;
c.move(-1, 0); assert.equal(c.homeIndex, 0);
c.accept(); assert.equal(c.page, 1); assert.equal(c.zone, 'filters');
c.homeGames = [{title:'One'}, {title:'Two'}]; c.homeIndex = 2;
c.setLayout('classic'); assert.equal(c.homeIndex, 1);

const hints = vm.createContext({});
vm.runInContext(fs.readFileSync(path.join(root, 'lib/Hints.js'), 'utf8')
  .replace(/^\.pragma library\s*/, ''), hints);
c.backend = {keys: {accept: [{key:0x100000}], cancel:[{key:0x100001}]}};
c.controllerHints = true; c.layoutMode = 'shelf'; c.page = 0; c.zone = 'shortcuts';
let entries = hints.forState(c, '');
assert.equal(entries.find(x => x.face === 'south').label, 'Open');
c.zone = 'shelf'; c.homeIndex = 0; entries = hints.forState(c, '');
assert.equal(entries.find(x => x.face === 'south').label, 'Play');
console.log('Shelf layout cycle, focus path, shortcuts, empty library, bounds and hints passed.');
