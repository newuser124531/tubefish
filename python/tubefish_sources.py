"""Account-free content-source adapters. No implicit requests, cookies or credentials.

Public search adapters and a separate, anonymous single-stream resolver. Public API requests require explicit source
selection by the caller. No network call is made at import time.
"""
from dataclasses import dataclass, asdict
import json
import re
import urllib.parse as url
import urllib.request as request
import ipaddress
import subprocess

MAX_RESPONSE = 2 * 1024 * 1024
TIMEOUT = 15
PEER_SEARCH_INDEX = "https://sepiasearch.org"

@dataclass(frozen=True)
class Video:
    provider: str
    key: str
    title: str
    url: str
    channel: str = ''
    thumbnail: str = ''
    duration: int = 0
    creator_key: str = ""
    instance: str = ""

CATALOG = {
    'youtube': {'label': 'YouTube', 'state': 'integrated'},
    'peertube': {'label': 'PeerTube', 'state': 'experimental', 'search': True},
    'dailymotion': {'label': 'Dailymotion', 'state': 'experimental', 'search': True},
    'archive': {'label': 'Internet Archive', 'state': 'experimental', 'search': True},
    'vimeo': {'label': 'Vimeo', 'state': 'url-only'},
    'generic': {'label': 'Generic media URLs', 'state': 'url-only'},
}


def _https(value):
    """Reject non-HTTPS, credentials, obvious nonpublic hosts and malformed URLs.

    Not a full DNS-rebinding/SSRF defence. PeerTube origins are user-selected,
    not fetched from untrusted third-party result metadata by this module.
    """
    if not isinstance(value, str) or any(ord(c) < 33 for c in value):
        raise ValueError('Invalid URL')
    p = url.urlsplit(value)
    if p.scheme != 'https' or not p.hostname or p.username is not None or p.password is not None:
        raise ValueError('An HTTPS URL without credentials is required')
    if p.port not in (None, 443):
        raise ValueError('Nonstandard HTTPS port')
    host = p.hostname.rstrip('.').lower()
    if '.' not in host or host.endswith(('.local', '.localhost', '.internal', '.onion')):
        raise ValueError('Use a public HTTPS hostname')
    try:
        addr = ipaddress.ip_address(host)
    except ValueError:
        pass
    else:
        if not addr.is_global:
            raise ValueError('Use a public HTTPS hostname')
    return p.geturl()


class _NoRedirect(request.HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        # Do not automatically leak a query to a redirect target.
        return None


def _get_json(endpoint):
    req = request.Request(_https(endpoint), headers={'Accept': 'application/json', 'User-Agent': 'TubeFish/0.4'})
    # No cookie processor, authentication handler or automatic redirects.
    with request.build_opener(_NoRedirect()).open(req, timeout=TIMEOUT) as r:
        raw = r.read(MAX_RESPONSE + 1)
    if len(raw) > MAX_RESPONSE:
        raise ValueError('Provider response too large')
    return json.loads(raw.decode('utf-8'))


def _text(value):
    if isinstance(value, list):
        value = ', '.join(str(x) for x in value[:8])
    return str(value or '')[:512]


def _seconds(value):
    try:
        return max(0, int(value))
    except (TypeError, ValueError, OverflowError):
        return 0


def _thumbnail(value):
    try:
        return _https(value)
    except (ValueError, TypeError):
        return ''


def _peer_origin(instance):
    p = url.urlsplit(_https(instance))
    if p.path not in ('', '/') or p.query or p.fragment:
        raise ValueError('Specify only the PeerTube server origin')
    return 'https://' + p.netloc


def _peertube(query, limit, instance, start=0, creator=False):
    global_search = not instance and not creator
    origin = PEER_SEARCH_INDEX if global_search else _peer_origin(instance)
    params = {'search': query, 'count': limit, 'start': start, 'nsfw': 'false'}
    if not global_search:
        params['searchTarget'] = 'local'
    endpoint = origin + '/api/v1/search/videos?' + url.urlencode(params)
    if creator:
        if not re.fullmatch(r'[A-Za-z0-9_.-]{1,128}(?:@[A-Za-z0-9.-]{1,253})?', query):
            raise ValueError('Invalid channel handle')
        endpoint = origin + '/api/v1/video-channels/' + url.quote(query, safe='') + '/videos?' + url.urlencode({'count':limit,'start':start,'sort':'-publishedAt'})
    data = _get_json(endpoint)
    out = []
    for item in data.get('data', [])[:limit]:
        if not isinstance(item, dict):
            continue
        ident = str(item.get('uuid', ''))
        if not re.fullmatch(r'[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}', ident):
            continue
        chan = item.get('channel') or {}
        if not isinstance(chan, dict):
            chan = {}
        video_origin = origin
        if global_search:
            # The index is discovery-only. A result belongs to its actual host.
            try:
                canonical = url.urlsplit(_https(item.get('url') or 'https://' + str(chan.get('host') or '') + '/videos/watch/' + ident))
                video_origin = _peer_origin('https://' + canonical.netloc)
                if video_origin == PEER_SEARCH_INDEX or canonical.query or canonical.fragment:
                    continue
                if not re.fullmatch(r'/(?:videos/watch|w)/[A-Za-z0-9_-]{1,64}/?', canonical.path):
                    continue
            except (TypeError, ValueError):
                continue
        # Avoid unrequested third-party image requests from global search results.
        image = item.get('thumbnailUrl') or item.get('thumbnailPath') or ''
        allowed_thumb = origin if global_search else video_origin
        thumb = _thumbnail(url.urljoin(allowed_thumb + '/', image)) if isinstance(image, str) and image else ''
        if thumb and url.urlsplit(thumb).netloc != url.urlsplit(allowed_thumb).netloc:
            thumb = ''
        rec = peer_channel(chan, video_origin)
        out.append(Video('peertube', video_origin + '/' + ident, _text(item.get('name')), video_origin + '/videos/watch/' + ident,
                         _text(chan.get('displayName')), thumb, _seconds(item.get('duration')), rec['creator'] if rec else '', video_origin))
    return out


def _dailymotion(query, limit, unused, start=0, creator=False):
    params = {'limit': limit, 'page': start // limit + 1, 'fields': 'id,title,thumbnail_240_url,duration,owner.id,owner.screenname'}
    if creator:
        if not re.fullmatch(r'[A-Za-z0-9_-]{1,64}', query): raise ValueError('Invalid creator')
        endpoint = 'https://api.dailymotion.com/user/' + url.quote(query, safe='') + '/videos?'
        params['sort'] = 'recent'
    else:
        endpoint = 'https://api.dailymotion.com/videos?'
        params['search'] = query
    endpoint += url.urlencode(params)
    out = []
    for item in _get_json(endpoint).get('list', [])[:limit]:
        if not isinstance(item, dict):
            continue
        ident = str(item.get('id', ''))
        if not re.fullmatch(r'[A-Za-z0-9]{1,32}', ident):
            continue
        out.append(Video('dailymotion', ident, _text(item.get('title')), 'https://www.dailymotion.com/video/' + ident,
                         _text(item.get('owner.screenname')), _thumbnail(item.get('thumbnail_240_url')), _seconds(item.get('duration')), _text(item.get('owner.id'))))
    return out


def _archive(query, limit, unused, start=0, creator=False):
    # Quote user search rather than silently interpreting arbitrary Solr syntax.
    phrase = query.replace('\\', '\\\\').replace('"', '\\"')
    params = [('q', 'mediatype:movies AND (title:"' + phrase + '" OR description:"' + phrase + '")'),
              ('output', 'json'), ('rows', limit), ('page', start // limit + 1)] + [('fl[]', f) for f in ('identifier','title','creator')]
    if creator:
        params[0] = ('q', 'mediatype:movies AND creator:"' + phrase + '"')
        params.append(('sort[]','publicdate desc'))
    out = []
    for item in _get_json('https://archive.org/advancedsearch.php?' + url.urlencode(params)).get('response', {}).get('docs', [])[:limit]:
        if not isinstance(item, dict):
            continue
        ident = str(item.get('identifier', ''))
        if not re.fullmatch(r'[A-Za-z0-9_.-]{1,150}', ident) or ident in ('.', '..'):
            continue
        quoted = url.quote(ident, safe='')
        out.append(Video('archive', ident, _text(item.get('title')), 'https://archive.org/details/' + quoted,
                         _text(item.get('creator')), 'https://archive.org/services/img/' + quoted, 0, _text(item.get('creator')) if isinstance(item.get('creator'), str) else ''))
    return out


_ADAPTERS = {'peertube': _peertube, 'dailymotion': _dailymotion, 'archive': _archive}


def search(source, query, instance='', limit=20, start=0, creator=False):
    """Return plain JSON-compatible records for exactly one explicitly chosen source."""
    if source not in _ADAPTERS:
        raise ValueError('No search adapter for this source')
    query = str(query).strip()
    if not query or len(query) > 200:
        raise ValueError('Enter a search query of 1–200 characters')
    if not isinstance(limit, int) or not 1 <= limit <= 50:
        raise ValueError('Limit must be between 1 and 50')
    if not isinstance(start, int) or not 0 <= start <= 1000 or start % limit:
        raise ValueError('Invalid page offset')
    return [asdict(v) for v in _ADAPTERS[source](query, limit, instance, start, creator)]


def search_results(source, query, instance='', start=1, limit=15, creator=False):
    """Adapt one provider's records to the existing QML search model."""
    try:
        rows = search(source, query, instance, limit, start-1, creator)
        return {'ok': True, 'has_more': len(rows) == limit and start + limit <= 1000, 'items': [
            {'id': v['url'], 'url': v['url'], 'type': 'video', 'title': v['title'],
             'uploader': v['channel'], 'thumbnail': v['thumbnail'], 'duration': v['duration'],
             'provider': v['provider'], 'instance': v.get('instance', ''), 'views': 0, 'subscribers': 0, 'live': False,
             'upload_date': '', 'published': '', 'posted': '', 'channel_id': v.get('creator_key', '')} for v in rows]}
    except Exception:
        return {'ok': False, 'error': 'Search failed. Try again.'}


def resolve_public(address, executable, quality='720'):
    """Resolve a public URL without YouTube cookies, PO tokens or user yt-dlp config.

    Prefer a combined MP4 or HLS stream. Providers requiring custom per-request
    headers, DRM or separate audio/video are not yet supported by this path.
    """
    try:
        address = _https(address)
        if not executable:
            return {'ok': False, 'error': 'Set up yt-dlp in Settings first.'}
        try:
            cap = int(quality)
        except (TypeError, ValueError):
            cap = 720
        selector = 'best[vcodec!=none][acodec!=none]'
        if cap > 0:
            selector += '[height<=%d]' % min(cap, 2160)
        selector = selector + '[ext=mp4]/' + selector + '/best[ext=mp4][vcodec!=none][acodec!=none]'
        result = subprocess.run([executable, '--ignore-config', '--no-cache-dir', '--no-playlist', '--no-warnings',
                                 '--skip-download', '--socket-timeout', '15', '--retries', '1',
                                 '-f', selector, '--dump-single-json', '--', address],
                                stdout=subprocess.PIPE, stderr=subprocess.DEVNULL,
                                timeout=75, check=True, text=True)
        if len(result.stdout) > 16 * 1024 * 1024:
            raise ValueError('Provider response too large')
        data = json.loads(result.stdout)
        if data.get('_type') in ('playlist', 'multi_video') or data.get('requested_formats'):
            raise ValueError('Combined stream required')
        stream = _https(data.get('url', ''))
        proto = str(data.get('protocol') or '')
        if proto not in ('https', 'http', 'm3u8', 'm3u8_native'):
            raise ValueError('Unsupported stream protocol')
        if data.get('has_drm') or data.get('vcodec') == 'none' or data.get('acodec') == 'none':
            raise ValueError('No public combined stream')
        headers = data.get('http_headers') or {}
        if any(k.lower() in ('cookie', 'authorization', 'referer', 'origin') and v for k,v in headers.items()):
            raise ValueError('Stream requires unsupported headers')
        return {'ok': True, 'info': {'title': _text(data.get('title')), 'uploader': _text(data.get('uploader') or data.get('channel')),
                'description': str(data.get('description') or '')[:12000], 'duration': _seconds(data.get('duration')),
                'is_live': bool(data.get('is_live')), **public_creator(address,data), 'muxed_url': stream,
                'muxed_proto': proto, 'http_ua': str(headers.get('User-Agent') or ''),
                'video_url': '', 'audio_url': '', 'qualities': [], 'tracks': [], 'audio_tracks': [], 'chapters': []}}
    except Exception:
        # Do not expose signed CDN URLs, command stderr or access tokens in UI/logs.
        return {'ok': False, 'error': 'No compatible public stream found. This source may require login, special headers or a different format.'}


def durable_url(value):
    """Public URL eligible for local library, history and download storage.

    Query and fragment may hold access tokens; never persist them. Restrict to
    known provider page shapes (arbitrary direct links remain playback-only).
    """
    try:
        value = _https(value)
        p = url.urlsplit(value)
        host = p.hostname.lower().rstrip('.')
        path = p.path
        if p.query or p.fragment or '%' in path or len(value) > 2048:
            return False
        if host in ('dailymotion.com', 'www.dailymotion.com'):
            return bool(re.fullmatch(r'/video/[A-Za-z0-9]{1,32}/?', path))
        if host == 'dai.ly':
            return bool(re.fullmatch(r'/[A-Za-z0-9]{1,32}/?', path))
        if host in ('archive.org', 'www.archive.org'):
            return bool(re.fullmatch(r'/details/[A-Za-z0-9_.-]{1,150}/?', path)) and path.rstrip('/').split('/')[-1] not in ('.', '..')
        if host in ('vimeo.com', 'www.vimeo.com', 'player.vimeo.com'):
            return bool(re.fullmatch(r'/(?:video/)?[0-9]{1,20}/?', path))
        # PeerTube instance URLs are user-selected public hosts. Only canonical
        # UUID video paths, not arbitrary web pages, are eligible for storage.
        return bool(re.fullmatch(r'/(?:videos/watch|w)/[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/?', path))
    except (TypeError, ValueError, AttributeError):
        return False


def source_download_args(address, kind, quality='720'):
    """Public download plan. Never mix Google cookie/PO-token options with this path."""
    if not durable_url(address):
        raise ValueError('This link cannot be saved safely')
    if kind == 'audio':
        return ('bestaudio/best', 'm4a', ['-x', '--audio-format', 'm4a'])
    try:
        height = max(0, min(int(quality), 2160))
    except (TypeError, ValueError):
        height = 720
    cap = '[height<=%d]' % height if height else ''
    return ('bestvideo%s[vcodec!*=av01]+bestaudio/best%s' % (cap, cap), 'mkv', ['--merge-output-format','mkv','--remux-video','mkv'])


def peer_channel(channel, origin):
    """Convert a PeerTube actor into an instance-scoped public subscription record."""
    if not isinstance(channel, dict):
        return None
    name, host = str(channel.get('name') or ''), str(channel.get('host') or '')
    if not re.fullmatch(r'[A-Za-z0-9_.-]{1,128}', name):
        return None
    if host and host.lower() != url.urlsplit(origin).hostname:
        if not re.fullmatch(r'[A-Za-z0-9.-]{1,253}', host):
            return None
        name += '@' + host.lower()
    if len(name) > 200:
        return None
    return {'source':'peertube', 'creator':name, 'title':_text(channel.get('displayName') or name)[:200], 'instance':origin}


def search_channels(source, query, instance='', start=1, limit=15):
    """Public channel search. Dailymotion derives creators from matching videos."""
    try:
        if not isinstance(start, int) or not isinstance(limit, int) or not 1 <= limit <= 50 or not 1 <= start <= 1001 or (start-1)%limit:
            raise ValueError('Invalid page')
        query = str(query).strip()
        if not 1 <= len(query) <= 200:
            raise ValueError('Invalid query')
        if source == 'peertube':
            origin = _peer_origin(instance) if instance else PEER_SEARCH_INDEX
            params = {'search':query,'start':start-1,'count':limit,'nsfw':'false'}
            if instance:
                params['searchTarget'] = 'local'
            response = _get_json(origin+'/api/v1/search/video-channels?'+url.urlencode(params))
            raw = response.get('data', [])[:limit]
            records = []
            for row in raw:
                if not isinstance(row, dict):
                    continue
                channel_origin = origin
                if not instance:
                    try:
                        channel_origin = _peer_origin('https://' + str(row.get('host') or url.urlsplit(row.get('url') or '').hostname or ''))
                        if channel_origin == PEER_SEARCH_INDEX:
                            continue
                    except (TypeError, ValueError):
                        continue
                records.append(peer_channel(row, channel_origin))
            more = len(raw) == limit
        elif source == 'dailymotion':
            raw = search(source,query,limit=limit,start=start-1)
            records = [{'source':source,'creator':v['creator_key'],'title':v['channel'],'instance':''} for v in raw if re.fullmatch(r'[A-Za-z0-9_-]{1,64}',v.get('creator_key') or '') and v['channel']]
            more = len(raw) == limit
        else:
            raise ValueError('Unsupported source')
        items, seen = [], set()
        for rec in records:
            if not rec:
                continue
            key = (rec['instance'], rec['creator'])
            if key in seen:
                continue
            seen.add(key)
            ident = rec['creator'] + '@' + url.urlsplit(rec['instance']).hostname if source == 'peertube' and not instance else rec['creator']
            items.append({'id':ident,'type':'channel','title':rec['title'],'uploader':rec['title'],'channel_id':rec['creator'],'instance':rec['instance'],'provider':source,'thumbnail':'','duration':0,'views':0,'subscribers':0,'url':'','live':False,'posted':''})
        return {'ok':True,'items':items,'has_more':more and start+limit <=1000}
    except Exception:
        return {'ok':False,'error':'Channel search failed. Try again.'}


def public_creator(address, info):
    """Infer a creator only from recognised provider metadata and public canonical paths."""
    try:
        p = url.urlsplit(_https(address))
        host = p.hostname.lower().rstrip('.')
        if host in ('dailymotion.com','www.dailymotion.com','dai.ly'):
            ident = str(info.get('uploader_id') or info.get('channel_id') or '')
            if re.fullmatch(r'[A-Za-z0-9_-]{1,64}',ident):
                return {'provider':'dailymotion','creator_key':ident,'instance':''}
        if host in ('archive.org','www.archive.org'):
            creator = info.get('creator')
            if isinstance(creator,str) and 1 <= len(creator) <= 200:
                return {'provider':'archive','creator_key':creator,'instance':''}
        if durable_url(address) and re.match(r'^/(?:videos/watch|w)/',p.path) and 'peertube' in str(info.get('extractor_key') or info.get('extractor') or '').lower():
            channel = str(info.get('channel_id') or '')
            if re.fullmatch(r'[A-Za-z0-9_.-]{1,128}(?:@[A-Za-z0-9.-]{1,63})?',channel):
                return {'provider':'peertube','creator_key':channel,'instance':_peer_origin('https://'+p.netloc)}
    except (ValueError,TypeError,AttributeError):
        pass
    return {}
