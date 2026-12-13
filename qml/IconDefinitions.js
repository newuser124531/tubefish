.pragma library

// One definition per meaning. Both styles share actions and state semantics.
var aliases = {
    save:"watch-later", audio:"download-audio", playlist:"add-playlist",
    addqueue:"add-queue", next:"play-next", queue:"playback-queue",
    channels:"channel", subscriptions:"following", subscribe:"follow",
    info:"details", link:"links", check:"selection", chevron:"disclosure",
    grip:"drag", palette:"appearance", shield:"web-protection"
}
var sailfish = {
    "watch-later":{native:"icon-m-favorite", selectedNative:"icon-m-favorite-selected"},
    download:{native:"icon-m-cloud-download"},
    "download-audio":{native:"icon-m-file-audio"},
    "add-playlist":{native:"icon-m-media-playlists"},
    "add-queue":{native:"icon-m-add"},
    "play-next":{native:"icon-m-next"},
    "playback-queue":{native:"icon-m-media-playlists"},
    "download-queue":{native:"icon-m-transfer"},
    following:{native:"icon-m-users"},
    follow:{native:"icon-m-browser-notifications", foreground:true},
    unfollow:{artwork:"follow-filled", foreground:true},
    channel:{native:"icon-m-users"},
    share:{native:"icon-m-share"}, copy:{native:"icon-m-clipboard"},
    external:{native:"icon-m-link"}, details:{native:"icon-m-about"},
    watched:{native:"icon-m-accept"}, remove:{native:"icon-m-remove"},
    delete:{native:"icon-m-delete"}, home:{native:"icon-m-home"},
    search:{native:"icon-m-search"}, library:{native:"icon-m-media"},
    playlists:{native:"icon-m-media-playlists"}, history:{native:"icon-m-history"},
    sources:{native:"icon-m-website"}, account:{native:"icon-m-person"},
    links:{native:"icon-m-link"}, play:{native:"icon-m-play"},
    pause:{native:"icon-m-pause"}, stop:{native:"icon-m-stop"},
    fullscreen:{artwork:"fullscreen"}, minimise:{artwork:"minimise"},
    captions:{text:"CC"}, "audio-track":{native:"icon-m-file-audio"},
    shuffle:{native:"icon-m-shuffle"}, retry:{native:"icon-m-refresh"},
    resume:{native:"icon-m-play"}, more:{artwork:"more"}, drag:{bars:true},
    back:{native:"icon-m-left"}, close:{native:"icon-m-close"},
    disclosure:{native:"icon-m-right"}, add:{native:"icon-m-add"},
    plus:{native:"icon-m-add"}, selection:{native:"icon-m-accept"},
    "select-all":{native:"icon-s-accept",scale:0.92}, filter:{artwork:"filter-silica"},
    refresh:{native:"icon-m-reload"}, settings:{native:"icon-m-setting"},
    appearance:{native:"icon-m-ambience"}, privacy:{native:"icon-m-incognito"},
    "web-protection":{native:"icon-m-remote-security"},
    "secure-session":{native:"icon-m-keys"}, import:{native:"icon-m-downloads"},
    quality:{hidden:true}, gestures:{native:"icon-m-gesture"},
    sponsorblock:{artwork:"shield"},
    youtube:{artwork:"youtube", brand:true}, peertube:{artwork:"peertube", brand:true},
    source:{artwork:"play"}
}
var original = {
    "watch-later":"save", download:"download", "download-audio":"audio",
    "add-playlist":"playlist", "add-queue":"addqueue", "play-next":"next",
    "playback-queue":"queue", "download-queue":"download", following:"channels",
    follow:"subscribe", unfollow:"subscribe", channel:"channels", share:"share",
    copy:"copy", external:"external", details:"info", watched:"check",
    remove:"delete", delete:"delete", home:"home", search:"search", library:"library",
    playlists:"playlist", history:"history", sources:"link", account:"account",
    links:"link", play:"play", pause:"pause", stop:"close", fullscreen:"fullscreen",
    minimise:"minimise", captions:"captions", "audio-track":"audio", retry:"refresh",
    resume:"play", more:"more", back:"back", close:"close", disclosure:"chevron",
    add:"plus", plus:"plus", selection:"check", "select-all":"check", filter:"filter",
    refresh:"refresh", settings:"settings", appearance:"palette", privacy:"shield",
    "web-protection":"shield", "secure-session":"shield", import:"plus",
    quality:"settings", gestures:"play", sponsorblock:"shield"
}
function meaning(kind) { return aliases[kind] || kind }
function definition(kind, style, active) {
    var key=meaning(kind), base=sailfish[key], result={}, name
    if (!base) return {artwork:"more", unknown:true}
    if (style === "original" && original[key]) return {artwork:original[key]}
    for (name in base) result[name]=base[name]
    if (active && result.selectedNative) result.native=result.selectedNative
    return result
}
function coverDefinition(kind, style) {
    return style === "original" ? {artwork:kind === "stop" ? "close" : kind} : {native:kind === "stop" ? "icon-m-stop" : "icon-cover-"+kind}
}
