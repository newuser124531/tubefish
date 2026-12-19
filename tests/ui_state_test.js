// Execute the pages' own handlers with a controllable asynchronous backend.
"use strict";
var assert = require("assert"), fs = require("fs"), path = require("path"), vm = require("vm");
var root = path.join(__dirname, "..");
var source = fs.readFileSync(path.join(root, "qml/pages/SearchPage.qml"), "utf8");
var count = 0;
function fixture() {
    var requests = [], rows = [], routed = [];
    var context = {
        qsTr: function(s) { return s; },
        Qt: {inputMethod: {hide: function() {}}},
        searchField: {focus: true},
        suggestTimer: {stop: function() {}},
        bulkSelection: {clear: function() {}},
        resultsModel: {clear: function() { rows.length = 0; }, append: function(r) { rows.push(r); }},
        app: {routeUrl: function(url) { routed.push(url); }, backend: {
            searchPage: function(q, kind, start, filters, callback) { requests.push({query:q,kind:kind,start:start,callback:callback}); },
            searchCreators: function() { throw new Error("Unexpected provider request"); },
            searchSource: function() { throw new Error("Unexpected provider request"); }
        }},
        page: {sourceKey:"youtube",searchKind:"video",lastQuery:"",requestSerial:0,pageSize:15,nextStart:1,loading:false,loadingMore:false,moreFailed:false,statusError:false,seenIds:{},suggestions:[],hasMore:false}
    };
    vm.createContext(context);
    vm.runInContext(fs.readFileSync(path.join(root,"qml/logic.js"),"utf8").replace(/^\.pragma library.*$/m,""),context);
    context.Logic = {dedupPage:context.dedupPage,searchHasMore:context.searchHasMore};
    ["filterObj","chooseSource","chooseKind","runSearch","loadResults"].forEach(function(name) {
        var match = source.match(new RegExp("^    function " + name + "\\([^\\n]*\\) \\{(?:[^\\n]*\\}|[\\s\\S]*?^    \\})", "m"));
        assert(match, "Missing page handler: " + name);
        vm.runInContext("page." + name + " = (" + match[0].trim() + ");", context);
    });
    return {page:context.page,requests:requests,rows:rows,routed:routed};
}
function test(name, fn) {
    fn(); count++; console.log("PASS: " + name);
}
test("search opened from Home requests the keyboard once when active", function() {
    var appSource = fs.readFileSync(path.join(root, "qml/harbour-tubefish.qml"), "utf8");
    var navigate = appSource.match(/^    function navigateTo\([^\n]*\) \{[\s\S]*?^    \}/m);
    var timer = source.match(/^    Timer \{\n        interval: 0\n        running: ([^\n]+)\n        onTriggered: \{([\s\S]*?)^        \}/m);
    assert(navigate && timer, "Missing search navigation or activation timer");
    var events = [], pushed, popped, existing;
    var context = vm.createContext({
        app: {activeSection: "home"},
        pageStack: {
            find: function(predicate) { return existing && predicate(existing) ? existing : null; },
            push: function(url, properties) { pushed = properties; },
            pop: function(page) { popped = page; }
        },
        page: {status: "activating"},
        PageStatus: {Active: "active"},
        searchField: {forceActiveFocus: function() { events.push("focus"); }},
        Qt: {resolvedUrl: function(url) { return url; }, inputMethod: {show: function() { events.push("keyboard"); }}}
    });
    vm.runInContext(navigate[0] + '\nnavigateTo("search");', context);
    context.page.focusSearchOnActivation = pushed.focusSearchOnActivation;
    assert.strictEqual(vm.runInContext(timer[1], context), false);
    context.page.status = "active";
    assert.strictEqual(vm.runInContext(timer[1], context), true);
    vm.runInContext(timer[2], context);
    assert.deepStrictEqual(events, ["focus", "keyboard"]);
    assert.strictEqual(vm.runInContext(timer[1], context), false);

    existing = {tubeRoot: true, tubeSection: "search"};
    vm.runInContext('navigateTo("search");', context);
    assert.strictEqual(popped, existing);
    assert.strictEqual(existing.focusSearchOnActivation, true);

    existing = null;
    context.app.activeSection = "subscriptions";
    vm.runInContext('navigateTo("search", "channel");', context);
    assert.strictEqual(pushed.requestedKind, "channel");
    assert.strictEqual(pushed.focusSearchOnActivation, false);
});
test("an older reply cannot replace a newer search", function() {
    var f = fixture();
    f.page.runSearch("first"); f.page.runSearch("second");
    f.requests[1].callback({ok:true,items:[{id:"second"}],has_more:false});
    f.requests[0].callback({ok:true,items:[{id:"first"}],has_more:true});
    assert.strictEqual(f.rows.length,1); assert.strictEqual(f.rows[0].id,"second");
    assert.strictEqual(f.page.loading,false);
});
test("failed pagination preserves results and retries the same cursor", function() {
    var f = fixture();
    f.page.runSearch("lecture");
    f.requests[0].callback({ok:true,items:[{id:"a"}],has_more:true});
    f.page.loadResults(16); f.requests[1].callback({ok:false});
    assert.strictEqual(f.rows[0].id,"a"); assert.strictEqual(f.page.nextStart,16);
    assert.strictEqual(f.page.moreFailed,true); assert.strictEqual(f.page.loadingMore,false);
    f.page.loadResults(f.page.nextStart);
    assert.strictEqual(f.requests[2].start,16); assert.strictEqual(f.page.moreFailed,false);
    f.requests[2].callback({ok:true,items:[{id:"a"},{id:"b"}],has_more:false});
    assert.strictEqual(f.rows.length,2); assert.strictEqual(f.rows[1].id,"b");
    assert.strictEqual(f.page.nextStart,31);
});
test("first-page errors recover without leaving stale error state", function() {
    var f = fixture(); f.page.runSearch("lecture");
    f.requests[0].callback(null);
    assert.strictEqual(f.page.statusError,true); assert.strictEqual(f.page.loading,false);
    f.page.loadResults(1); assert.strictEqual(f.page.statusError,false);
    f.requests[1].callback({ok:true,items:[{id:"ok"}],has_more:false});
    assert.strictEqual(f.rows[0].id,"ok"); assert.strictEqual(f.page.statusError,false);
});
test("changing result type dismisses suggestions and rejects the old reply", function() {
    var f = fixture(); f.page.runSearch("lecture"); f.page.suggestions=["old suggestion"];
    f.page.chooseKind("channel");
    assert.strictEqual(f.page.suggestions.length,0); assert.strictEqual(f.page.suggestBlocked,true);
    assert.strictEqual(f.requests[1].kind,"channel");
    f.requests[0].callback({ok:true,items:[{id:"old"}],has_more:false});
    assert.strictEqual(f.rows.length,0);
    f.requests[1].callback({ok:true,items:[{id:"channel"}],has_more:false});
    assert.strictEqual(f.rows[0].id,"channel");
});
test("changing provider never forwards the previous query", function() {
    var f = fixture(); f.page.runSearch("private query"); f.page.chooseSource("peertube");
    assert.strictEqual(f.requests.length,1); assert.strictEqual(f.page.lastQuery,"");
    f.requests[0].callback({ok:true,items:[{id:"old"}],has_more:false});
    assert.strictEqual(f.rows.length,0); assert.strictEqual(f.page.loading,false);
});
test("Find channels uses a provider with channel discovery", function() {
    var f = fixture(); f.page.sourceKey="archive"; f.page.chooseKind("channel");
    assert.strictEqual(f.page.sourceKey,"youtube"); assert.strictEqual(f.page.searchKind,"channel");
    assert.strictEqual(f.requests.length,0);
});
test("pasted links go through URL handling without a search request", function() {
    var f = fixture(); f.page.runSearch("  https://www.youtube.com/watch?v=abcdefghijk  ");
    assert.strictEqual(f.requests.length,0); assert.strictEqual(f.routed.length,1);
    assert.strictEqual(f.routed[0],"https://www.youtube.com/watch?v=abcdefghijk");
});
function homeFixture() {
    var rows=[{id:"cached"}], requests=[], toasts=[];
    var context={
        qsTr:function(s){return s;},
        app:{backend:{subscriptions:[{id:"UCexample"}],subscriptionFeed:function(force,all,callback){requests.push(callback);}},showToast:function(s){toasts.push(s);}},
        feedModel:{get count(){return rows.length;},clear:function(){rows.length=0;},append:function(row){rows.push(row);}},
        page:{loading:false,refreshing:false,feedFailed:false,feedRequestSerial:0,fillDurations:function(){},refreshFeedInBackground:function(){}}
    };
    var home=fs.readFileSync(path.join(root,"qml/pages/HomePage.qml"),"utf8");
    var match=home.match(/^    function loadFeed\([^\n]*\) \{[\s\S]*?^    \}/m);
    assert(match,"Missing Home handler");vm.createContext(context);
    vm.runInContext("page.loadFeed=("+match[0].trim()+");",context);
    return {page:context.page,rows:rows,requests:requests,toasts:toasts};
}
test("a failed refresh keeps the last good feed visible", function() {
    var f=homeFixture();f.page.loadFeed(true);
    assert.strictEqual(f.page.refreshing,true);
    f.requests[0]({ok:false});
    assert.strictEqual(f.rows[0].id,"cached");assert.strictEqual(f.page.refreshing,false);
    assert.strictEqual(f.page.feedFailed,true);assert.strictEqual(f.toasts.length,1);
    f.page.loadFeed(true);f.requests[1]({ok:true,items:[{id:"new"}]});
    assert.strictEqual(f.page.feedFailed,false);assert.strictEqual(f.rows[0].id,"new");
});
test("a missing feed response can be retried", function() {
    var f=homeFixture();f.rows.length=0;f.page.loadFeed(false);
    assert.strictEqual(f.page.loading,true);f.requests[0]({});
    assert.strictEqual(f.page.loading,false);assert.strictEqual(f.page.feedFailed,true);
    f.page.loadFeed(true);f.requests[1]({ok:true,items:[]});
    assert.strictEqual(f.page.feedFailed,false);assert.strictEqual(f.rows.length,0);
});
test("an obsolete feed response cannot replace a newer refresh", function() {
    var f=homeFixture();f.page.loadFeed(false);f.page.loadFeed(true);
    f.requests[1]({ok:true,items:[{id:"latest"}]});
    f.requests[0]({ok:true,items:[{id:"old"}]});
    assert.strictEqual(f.rows[0].id,"latest");assert.strictEqual(f.page.refreshing,false);
});
console.log(count + "/" + count + " UI state tests passed");
