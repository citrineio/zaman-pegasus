const fs=require('node:fs');
const path=require('node:path');
const vm=require('node:vm');
const assert=require('node:assert/strict');
const root=path.resolve(__dirname,'..');
const source=fs.readFileSync(path.join(root,'components/Shell.qml'),'utf8');
function method(name) {
  const start=source.indexOf('    function '+name+'(');
  assert.ok(start>=0,'Missing '+name);
  const end=source.indexOf('\n    function ',start+1);
  const event=source.indexOf('\n    Keys.',start+1);
  const component=source.indexOf('\n    Component.',start+1);
  const candidates=[end,event,component].filter(x=>x>=0);
  return source.slice(start,Math.min(...candidates));
}
const calls=[];
const context=vm.createContext({
  page:1, zone:'nav', toolbarIndex:2, consoleLayout:true, currentGame:{},
  modal:'', detailOptionsOpen:false, detailOptionIndex:0,detailAction:0,
  detailActionMax:2,detailOptions:[{kind:'move'},{kind:'manage'}],
  detailGame:{title:'game'},gameIndex:0,columns:4,filteredGames:[1,2,3,4],
  gameDetailsPage:{scrollDescription(dy){calls.push(['scroll',dy]);}},
  grid:{positionViewAtIndex(){}}, GridView:{Contain:0},
  moveDetailGame(){calls.push('move');},manageDetailGame(){calls.push('manage');},
  launch(game){calls.push(['launch',game]);},favorite(game){calls.push(['favorite',game]);},
  applySearch(){},switchPage(){}
});
for(const name of ['enterContent','move','activateDetailAction','cancel']) vm.runInContext(method(name),context);
for(const consoleLayout of [true,false]) for(const page of [1,2]) {
  context.consoleLayout=consoleLayout;context.page=page;context.zone='nav';context.toolbarIndex=2;context.modal='';
  context.move(0,1);assert.equal(context.zone,'filters');assert.equal(context.toolbarIndex,0);
  context.move(0,1);assert.equal(context.zone,'grid');
  context.gameIndex=0;context.move(0,-1);assert.equal(context.zone,'filters');
  context.move(0,-1);assert.equal(context.zone,'nav');
}
context.modal='details';context.detailAction=0;context.activateDetailAction();assert.equal(calls.at(-1)[0],'launch');
context.detailAction=1;context.activateDetailAction();assert.equal(calls.at(-1)[0],'favorite');
context.detailAction=2;context.activateDetailAction();assert.equal(context.detailOptionsOpen,true);
assert.equal(context.detailOptionIndex,0);context.activateDetailAction();assert.equal(calls.at(-1),'move');
context.move(0,1);context.activateDetailAction();assert.equal(calls.at(-1),'manage');
context.cancel();assert.equal(context.detailOptionsOpen,false);assert.equal(context.modal,'details');
context.cancel();assert.equal(context.modal,'');
context.modal='details';context.detailOptionsOpen=false;context.move(0,1);assert.equal(calls.at(-1)[0],'scroll');
context.detailActionMax=1;context.detailAction=1;context.move(1,0);assert.equal(context.detailAction,1);

const inventoryHandler=source.match(/onDetailOptionsChanged: \{([\s\S]*?)\n    \}/)[1];
context.detailOptionsOpen=true;context.detailOptionIndex=1;context.detailAction=2;context.detailActionMax=1;
vm.runInContext(inventoryHandler,context);
assert.equal(context.detailOptionsOpen,false);assert.equal(context.detailOptionIndex,0);assert.equal(context.detailAction,1);
const library=vm.createContext({});
vm.runInContext(fs.readFileSync(path.join(root,'lib/Library.js'),'utf8').replace(/^\.pragma library\s*/,''),library);
const game={title:'Kirby : Nightmare in Dream Land (USA)'};
assert.equal(library.displayTitle(game),'Kirby: Nightmare in Dream Land');
assert.equal(game.title,'Kirby : Nightmare in Dream Land (USA)');
assert.equal(library.displayTitle({title:'Example (USA)(En,Es)'}),'Example');
assert.equal(library.displayTitle({title:'A Game (Special Edition)'}),'A Game (Special Edition)');

const hints=vm.createContext({});
vm.runInContext(fs.readFileSync(path.join(root,'lib/Hints.js'),'utf8').replace(/^\.pragma library\s*/,''),hints);
context.backend={keys:{accept:[{key:0x100000}],cancel:[{key:0x100001}]}};context.controllerHints=true;
context.detailAction=2;context.detailOptionsOpen=false;
let entries=hints.forState(context,'details');
assert.equal(entries.filter(x=>x.label==='Back').length,1);
assert.equal(entries.find(x=>x.face==='south').label,'Options');
context.detailOptionsOpen=true;entries=hints.forState(context,'details');
assert.equal(entries.filter(x=>x.label==='Back').length,1);
assert.equal(entries.find(x=>x.face==='south').label,'Select');
console.log('Tab/filter/grid navigation, details actions, nested Back, title presentation and single Back hint passed.');
