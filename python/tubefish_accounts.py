"""Explicit PeerTube account access. Tokens are process-memory only and origin-bound.

No implicit requests, cookies, browser access, password storage, or logging of
credentials. Imported follows are local records; playback stays anonymous.
"""
import json
import re
import time
import urllib.parse as url
import urllib.request as request
import tubefish_sources as sources

_session = None


def _call(origin, path, form=None, token=None):
    origin = sources._peer_origin(origin)
    if not path.startswith('/api/v1/') or path.startswith('//'):
        raise ValueError('Invalid API endpoint')
    headers = {'Accept':'application/json', 'User-Agent':'TubeFish/0.4'}
    if token is not None:
        if not re.fullmatch(r'[A-Za-z0-9._~+/=\-]{1,4096}', token):
            raise ValueError('Invalid token')
        headers['Authorization']='Bearer '+token
    data = None if form is None else url.urlencode(form).encode('utf-8')
    if data is not None:
        headers['Content-Type']='application/x-www-form-urlencoded'
    req = request.Request(origin+path, data=data, headers=headers)
    with request.build_opener(sources._NoRedirect(),request.ProxyHandler({})).open(req,timeout=15) as response:
        raw=response.read(sources.MAX_RESPONSE+1)
    if len(raw)>sources.MAX_RESPONSE:
        raise ValueError('Response too large')
    return json.loads(raw.decode('utf-8')) if raw else {}


def login(instance, username, password):
    global _session
    _session=None
    try:
        origin=sources._peer_origin(instance)
        if not isinstance(username,str) or not 1<=len(username.strip())<=200 or not isinstance(password,str) or not 1<=len(password)<=1024:
            raise ValueError('Invalid credentials')
        client=_call(origin,'/api/v1/oauth-clients/local')
        cid, secret=client['client_id'],client['client_secret']
        if not all(isinstance(x,str) and 1<=len(x)<=512 for x in (cid,secret)):
            raise ValueError('Invalid OAuth client')
        token=_call(origin,'/api/v1/users/token',{'client_id':cid,'client_secret':secret,'grant_type':'password','username':username.strip(),'password':password})
        access=token['access_token']
        if not isinstance(access,str) or not re.fullmatch(r'[A-Za-z0-9._~+/=\-]{1,4096}',access):
            raise ValueError('Invalid access token')
        lifetime=max(0,min(86400,int(token.get('expires_in',3600))))
        if not lifetime:
            raise ValueError('Expired token')
        _session={'origin':origin,'token':access,'expires':time.monotonic()+lifetime}
        return {'ok':True,'instance':origin}
    except Exception:
        _session=None
        return {'ok':False,'error':'Sign-in failed. Check the server and credentials. External login and two-factor accounts are not supported yet.'}


def logout():
    global _session
    _session=None
    return {'ok':True}


def subscriptions():
    session=_session
    if not session or session['expires']<=time.monotonic():
        logout()
        return {'ok':False,'expired':True,'error':'Session expired. Sign in again.'}
    try:
        rows,seen=[],set()
        for start in range(0,500,50):
            result=_call(session['origin'],'/api/v1/users/me/subscriptions?'+url.urlencode({'start':start,'count':50}),token=session['token'])
            raw=result.get('data',[])
            if not isinstance(raw,list):
                raise ValueError('Invalid subscriptions')
            for channel in raw[:50]:
                row=sources.peer_channel(channel,session['origin'])
                if row and row['creator'] not in seen:
                    rows.append(row);seen.add(row['creator'])
            if len(raw)<50 or (isinstance(result.get('total'),int) and start+50>=result['total']):
                break
        return {'ok':True,'items':rows}
    except Exception:
        return {'ok':False,'error':'Could not import subscriptions. Sign in again if your session expired.'}
