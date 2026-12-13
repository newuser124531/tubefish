"use strict";
var fs=require("fs"),path=require("path"),vm=require("vm"),assert=require("assert");
var root=path.join(__dirname,".."),context={};
var source=fs.readFileSync(path.join(root,"qml/IconDefinitions.js"),"utf8");
vm.createContext(context);vm.runInContext(source.replace(/^\.pragma library.*$/m,""),context);
var expected={
 "watch-later":"icon-m-favorite",download:"icon-m-cloud-download","download-audio":"icon-m-file-audio",
 "add-playlist":"icon-m-media-playlists","add-queue":"icon-m-add","play-next":"icon-m-next",
 "playback-queue":"icon-m-media-playlists","download-queue":"icon-m-transfer",following:"icon-m-users",
 follow:"icon-m-browser-notifications",channel:"icon-m-users",share:"icon-m-share",copy:"icon-m-clipboard",
 external:"icon-m-link",details:"icon-m-about",watched:"icon-m-accept",remove:"icon-m-remove",delete:"icon-m-delete",
 home:"icon-m-home",search:"icon-m-search",library:"icon-m-media",playlists:"icon-m-media-playlists",
 history:"icon-m-history",sources:"icon-m-website",account:"icon-m-person",links:"icon-m-link",
 play:"icon-m-play",pause:"icon-m-pause",stop:"icon-m-stop","audio-track":"icon-m-file-audio",shuffle:"icon-m-shuffle",
 retry:"icon-m-refresh",resume:"icon-m-play",back:"icon-m-left",close:"icon-m-close",disclosure:"icon-m-right",
 add:"icon-m-add",selection:"icon-m-accept","select-all":"icon-s-accept",refresh:"icon-m-reload",settings:"icon-m-setting",
 appearance:"icon-m-ambience",privacy:"icon-m-incognito","web-protection":"icon-m-remote-security",
 "secure-session":"icon-m-keys",import:"icon-m-downloads",gestures:"icon-m-gesture"
};
Object.keys(expected).forEach(function(kind){assert.strictEqual(context.definition(kind,"sailfish",false).native,expected[kind],kind);});
var custom={unfollow:"follow-filled",filter:"filter-silica",more:"more",fullscreen:"fullscreen",minimise:"minimise",sponsorblock:"shield",source:"play"};
Object.keys(custom).forEach(function(kind){assert.strictEqual(context.definition(kind,"sailfish",false).artwork,custom[kind],kind);});
assert.strictEqual(context.definition("watch-later","sailfish",true).native,"icon-m-favorite-selected");
assert.strictEqual(context.definition("download","sailfish",true).native,"icon-m-cloud-download");
assert.strictEqual(context.definition("captions","sailfish",false).text,"CC");
assert.strictEqual(context.definition("quality","sailfish",false).hidden,true);
assert.strictEqual(context.definition("drag","sailfish",false).bars,true);
assert.strictEqual(context.definition("unfollow","sailfish",true).foreground,true);
assert.strictEqual(context.definition("follow","sailfish",false).foreground,true);
assert.strictEqual(context.definition("watch-later","original",true).artwork,"save");
assert.strictEqual(context.definition("captions","original",true).artwork,"captions");
assert.strictEqual(context.coverDefinition("play","sailfish").native,"icon-cover-play");
assert.strictEqual(context.coverDefinition("pause","original").artwork,"pause");
Object.keys(context.sailfish).forEach(function(kind){
 ["sailfish","original"].forEach(function(style){
  var icon=context.definition(kind,style,false);
  assert.ok(!icon.unknown,kind+":"+style);
  if(icon.artwork)["light","dark"].forEach(function(tone){
   assert.ok(fs.existsSync(path.join(root,"qml/pages/tube-icons",icon.artwork+"-"+tone+".png")),kind+":"+style+":"+tone);
  });
 });
});
["youtube","peertube"].forEach(function(kind){["sailfish","original"].forEach(function(style){assert.strictEqual(context.definition(kind,style,false).brand,true);});});
function inspect(dir){fs.readdirSync(dir).forEach(function(name){var file=path.join(dir,name);if(fs.statSync(file).isDirectory())inspect(file);else if(/\.qml$/.test(file)){
 var qml=fs.readFileSync(file,"utf8"),match,expression=/\bglyph\s*:\s*["']([a-z][a-z0-9-]*)["']/g;
 assert.ok(qml.indexOf("originalArtwork")<0,"Local icon override: "+file);
 while((match=expression.exec(qml)))assert.ok(!context.definition(match[1],"sailfish",false).unknown,file+":"+match[1]);
}});}
inspect(path.join(root,"qml"));
console.log("Icon choices: selected sources, state variants, both complete asset sets, cover variants and shared mappings PASS");
