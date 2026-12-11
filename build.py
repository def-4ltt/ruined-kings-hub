import sys
url,key=(sys.argv[1:3]+['SUPABASE_URL','SUPABASE_ANON_KEY'])[:2]
s=open('hub.html',encoding='utf-8').read();shim=open('shim.html',encoding='utf-8').read().replace("'SUPABASE_URL'",repr(url)).replace("'SUPABASE_ANON_KEY'",repr(key))
i=s.rfind('<script>\n{');assert i>0
import os;os.makedirs('site',exist_ok=True)
open('site/index.html','w',encoding='utf-8').write(s[:i]+shim+'\n'+s[i:])
print('built',url)
