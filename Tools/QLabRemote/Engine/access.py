"""Workspace sessions and revocable, single-page invitations."""
PAGES=('show','notes','time','projection','volume','ab')
import secrets,time
from collections import deque

class Access:
    def __init__(self,prefs):
        self.codes={}
        self.sessions={}
        self.failures={}
        for role in ('control','monitor'):
            mode=prefs.get(role+'Mode','auto')
            code={'auto':secrets.token_hex(10),'fixed':prefs.get(role,''),'off':''}[mode]
            if mode!='off' and not code.strip():raise ValueError('Configure a password for '+role)
            self.codes[role]=code
        if self.codes['control'] and self.codes['control']==self.codes['monitor']:
            raise ValueError('Use different passwords for Control and Monitor.')

    def login(self,data,ip,grants):
        now=time.monotonic()
        attempts=self.failures.setdefault(ip,deque())
        while attempts and attempts[0]<now-60:attempts.popleft()
        if len(attempts)>=6:return dict(error='Wait a minute before trying again.')
        page=data.get('page','show')
        if page not in PAGES:return dict(error='Invalid page.')
        grant=grants.get(page)
        role=data.get('role','auto')
        link=data.get('link')
        resume=data.get('resume')
        if isinstance(resume,str) and role in ('control','monitor','guest'):
            previous=self.sessions.get(resume)
            scope=(page,link,role) if link else (None,None,role)
            if previous==scope or (not link and previous and previous[0]==page and previous[2]==role and data.get('scoped')):

                pages=self.pages(previous,grants)
                if pages:
                    return dict(token=resume,role=role,pages=pages,page=page if page in pages else pages[0])
        if data.get('scoped') and not link:
            return dict(error='Invitation expired. Request a new link.')
        if role=='guest':
            if (page not in ('show','projection','volume') or not grant or grant['mode']!='edit' or not link
                    or not secrets.compare_digest(str(link).encode(),grant.get('guest','').encode())):
                return dict(error='Invalid or revoked invitation.')
            record=(page,grant['token'],'guest')
        else:
            if link and (not grant or not isinstance(link,str) or
                         not secrets.compare_digest(link.encode(),grant['token'].encode())):
                return dict(error='Invalid link. Request a new one.')
            if link and role=='monitor':
                # The validated link grants read access to this page only.
                record=(page,grant['token'],'monitor')
            elif not link and role in self.codes:
                code=self.codes[role]
                if code and 'password' not in data:return dict(required=True)
                if code and not secrets.compare_digest(code.encode(),str(data.get('password','')).encode()):
                    attempts.append(now)
                    return dict(error='Incorrect password.')
                record=(None,None,role)
            elif role=='auto':
                if 'password' not in data:
                    return dict(required=any(self.codes.values()),openRoles=[k for k,v in self.codes.items() if not v])
                password=str(data['password']).encode()
                role=next((k for k,v in self.codes.items() if v and secrets.compare_digest(v.encode(),password)),None)
                if not role:
                    attempts.append(now)
                    return dict(error='Incorrect password.')
                record=(None,None,role)
            else:
                # Explicit links stay page-scoped.
                if not grant or role not in self.codes or (role=='control' and grant['mode']!='edit'):
                    return dict(error='Access blocked in the app.')
                if page!='show' and not link:return dict(error='Request a link.')
                code=self.codes[role]
                if code and 'password' not in data:return dict(required=True)
                if code and not secrets.compare_digest(code.encode(),str(data.get('password','')).encode()):
                    attempts.append(now)
                    return dict(error='Incorrect password.')
                record=(page,grant['token'],role)
        pages=self.pages(record,grants)
        if not pages:return dict(error='No tabs enabled in the app.')
        token=secrets.token_urlsafe(32)
        if len(self.sessions)>=512:self.sessions.pop(next(iter(self.sessions)))
        self.sessions[token]=record
        return dict(token=token,role=role,pages=pages,page=page if page in pages else pages[0])

    @staticmethod
    def pages(record,grants):
        page,stamp,role=record
        if page:return [page] if grants.get(page,{}).get('token')==stamp else []
        return [p for p in PAGES if role=='control' or p in grants]

    def resolve(self,token,page,grants):
        record=self.sessions.get(token)
        if not record:raise PermissionError()
        pages=self.pages(record,grants)
        if page not in pages:raise PermissionError()
        role=record[2]
        full=role=='control' and record[0] is None
        return dict(mode='view' if role=='monitor' else 'edit',
                    full=full,role=role,pages=pages)
