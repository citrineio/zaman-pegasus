const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const root = path.resolve(__dirname, '..');
const library = vm.createContext({});
vm.runInContext(fs.readFileSync(path.join(root, 'lib/Library.js'), 'utf8').replace(/^\.pragma library\s*/, ''), library);
const array = value => Array.from(value);
assert.deepEqual(array(library.mediaStyles()), ['auto','marquee','cover','screenshot','banner','background']);
for (const style of library.mediaStyles()) {
  assert.equal(library.normalizeMediaStyle(style,'cover'), style);
  assert.ok(library.mediaLabel(style).length);
  const roles = array(library.mediaRoles(style, 'home'));
  if (style !== 'auto') assert.equal(roles[0], style === 'cover' ? 'boxFront' : style);
  assert.ok(roles.includes('boxFront'));
  assert.ok(roles.includes('logo'));
}
let style = 'marquee';
for (let i = 0; i < 6; i++) style = library.nextMediaStyle(style);
assert.equal(style, 'marquee');
assert.equal(library.normalizeMediaStyle('unknown','marquee'), 'marquee');
assert.equal(library.normalizeMediaStyle(null,'cover'), 'cover');
assert.equal(library.artwork({assets:{marquee:'wide.png'}}, ['marquee'])[0].fit, true);
assert.equal(library.artwork({assets:{boxFront:'cover.png'}}, library.mediaRoles('marquee','home'))[0].url, 'cover.png');
assert.equal(library.mediaRoles('auto','home')[0], 'marquee');
assert.equal(library.mediaRoles('auto','library')[0], 'tile');

// Run the actual Shell memory methods with a small in-memory backend.
const shell = fs.readFileSync(path.join(root, 'components/Shell.qml'), 'utf8');
const methods = shell.slice(shell.indexOf('    function save()'), shell.indexOf('    Component.onCompleted:'));
let stored;
const context = vm.createContext({
  Library: library,
  backend: {memory: {set(key,value) {assert.equal(key,'zaman.v1'); stored=value;}, get() {return stored;}}},
  page: 0, collectionName: '', query: '', sortMode: 0, currentGame: null, homeIndex: 0, gameIndex: 0,
  reducedMotion: true, compact: false, artworkEnabled: true, layoutMode: 'console',
  homeMediaStyle: 'screenshot', libraryMediaStyle: 'marquee', homeGames: [],
  rebuild() {}, filterGames() {}
});
vm.runInContext(methods, context);
context.save();
context.homeMediaStyle='cover';context.libraryMediaStyle='background';
context.restore();
assert.equal(context.homeMediaStyle, 'screenshot');
assert.equal(context.libraryMediaStyle, 'marquee');
context.homeMediaStyle='banner';context.save();context.restore();
assert.equal(context.homeMediaStyle,'banner');assert.equal(context.libraryMediaStyle,'marquee');
for (const layout of ['classic','console','shelf']) {
  context.layoutMode=layout;context.save();context.layoutMode='console';context.restore();
  assert.equal(context.layoutMode,layout);
}
stored={layout:'classic'};context.restore();
assert.equal(context.layoutMode,'classic');assert.equal(context.homeMediaStyle,'marquee');assert.equal(context.libraryMediaStyle,'cover');
stored={homeMedia:'deleted-option',libraryMedia:'deleted-option'};context.restore();
assert.equal(context.homeMediaStyle,'marquee');assert.equal(context.libraryMediaStyle,'cover');
assert.ok(shell.includes('displayPreferenceCount: 6'));
assert.ok(shell.includes('mediaStyle: shell.homeMediaStyle; mediaContext: "home"'));
assert.ok(shell.includes('mediaStyle: shell.libraryMediaStyle; mediaContext: "library"'));
const consoleHome = fs.readFileSync(path.join(root, 'components/ConsoleHome.qml'),'utf8');
assert.equal((consoleHome.match(/Library\.mediaRoles\(home\.controller\.homeMediaStyle, "home"\)/g)||[]).length, 2);
assert.ok(shell.includes('roles: Library.mediaRoles(shell.homeMediaStyle, "home")'));
assert.ok(176 + 5 * (88 + 12) + 88 < 1080 - 260);
console.log('Media choice, fallback, persistence, migration and layout binding checks passed.');
