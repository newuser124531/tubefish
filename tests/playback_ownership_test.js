"use strict";
// Exercise the shipped page's handlers against a shared player owned by another video.
var fs=require("fs"),vm=require("vm"),assert=require("assert");
var source=fs.readFileSync(__dirname+"/../qml/pages/VideoPage.qml","utf8");
var logic={};
vm.runInNewContext(fs.readFileSync(__dirname+"/../qml/logic.js","utf8").replace(/^\.pragma library.*$/m,""),logic);
assert.strictEqual(logic.playbackDockAllowed("library",false,false),true);
assert.strictEqual(logic.playbackDockAllowed("",true,false),true,"B's dock must be visible on the older A page");
assert.strictEqual(logic.playbackDockAllowed("",false,false),false,"Owning B already has a full player");
assert.strictEqual(logic.playbackDockAllowed("library",true,true),false,"Respect pages which deliberately hide the dock");
function handler(name,context) {
    var start=source.indexOf("function "+name+"(");
    assert(start>=0,name);
    var first=source.indexOf("{",start),depth=1,end=first+1;
    for (;depth && end<source.length;end++) {
        if(source[end]==="{")depth++;
        else if(source[end]==="}")depth--;
    }
    return vm.runInNewContext("("+source.slice(start,end)+")",context);
}
var calls=[],player={
    position:40000,duration:120000,playing:true,audioUrl:"child-audio",videoUrl:"child-video",
    seek:function(ms){calls.push(["seek",ms]);},
    stop:function(){calls.push(["stop"]);},play:function(){calls.push(["play"]);}
};
var page={holdsPlayer:false,useGst:true,infoOnly:false,_played:true,videoDuration:90};
var context={page:page,gplayer:player,mediaPlayer:{seekable:true,seek:player.seek},
    app:{backend:{}},Theme:{},Math:Math};
[
    ["seekTo",[1000]], ["applySeekStep",["right"]],
    ["switchQuality",[{video_url:"parent-video"}]],
    ["switchAudio",[{audio_url:"parent-audio"}]],
    ["setSpeed",[1.5]], ["selectCaption",[null,true]]
].forEach(function(test) {
    handler(test[0],context).apply(null,test[1]);
    assert.deepStrictEqual(calls,[],"Inactive parent acted on child: "+test[0]);
});
page.useGst=false;
handler("seekTo",context)(2000);
assert.deepStrictEqual(calls,[],"Inactive parent sought the child's HLS player");
page.holdsPlayer=true;
handler("seekTo",context)(3000);
assert.deepStrictEqual(calls,[["seek",3000]],"Current HLS owner cannot seek");
page.useGst=true;
handler("seekTo",context)(4000);
assert.deepStrictEqual(calls,[["seek",3000],["seek",4000]],"Current GStreamer owner cannot seek");
var detached=source.match(/readonly property bool detachedPlayback:([^\n]+)/)[1];
page.holdsPlayer=false;
assert.strictEqual(vm.runInNewContext(detached,context),true,"Parent A needs its replay placeholder after opening B");
page.holdsPlayer=true;
assert.strictEqual(vm.runInNewContext(detached,context),false,"Reclaimed A must show its player");
page.infoOnly=true;page.holdsPlayer=false;
assert.strictEqual(vm.runInNewContext(detached,context),false,"Details-only view must remain distinct");
["videoFreezeTimer","resumeRepaintTimer"].forEach(function(id){
    var body=source.slice(source.indexOf("id: "+id));
    var statement=body.match(/onTriggered: ([^\n]+)/)[1];
    page.useGst=true;page.holdsPlayer=false;
    var ctx={page:page,gplayer:{setVideoActive:function(){throw Error("Stale freeze");},requestRepaint:function(){throw Error("Stale repaint");}},Qt:{application:{active:false}}};
    vm.runInNewContext(statement,ctx);
});
console.log("Playback ownership: stale parent controls, HLS/GStreamer seeking, replay state and delayed timers PASS");

// Visual cover handoff must not transfer ownership or make Pause reclaim the page.
var pageSurface={},coverSurface={};
var ownerExpression=source.match(/readonly property bool holdsPlayer:([^\n]+)/)[1];
context.app.videoOwner=pageSurface;context.videoSurface=pageSurface;player.parent=coverSurface;
page.holdsPlayer=vm.runInNewContext(ownerExpression,context);page.infoOnly=false;page.useGst=true;
assert.strictEqual(page.holdsPlayer,true);
player.pause=function(){calls.push(["pause"])};calls=[];
handler("togglePlay",context)();
assert.deepStrictEqual(calls,[["pause"]],"Cover pause must act on the current owner without reclaiming");
context.app.videoOwner={};
assert.strictEqual(vm.runInNewContext(ownerExpression,context),false,"A displaced page must still lose ownership");
console.log("Cover ownership: live presentation preserves owner and Pause dispatch PASS");
