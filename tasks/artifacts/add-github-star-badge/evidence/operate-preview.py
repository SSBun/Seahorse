import json,subprocess,time
from pathlib import Path
p=Path(__file__).parent
w=next(w for w in json.loads(subprocess.check_output(['cua-driver','call','list_windows','{"app":"GitHub Star Badge Preview"}'],text=True))['windows'] if w['title']=='GitHub Star Badge Preview')
pid=w['pid'];wid=w['window_id']
def observe(name=None,picture=False):
 a={'pid':pid,'window_id':wid,'max_elements':120,'tree_format':'elements','include_screenshot':False}
 if picture:a['screenshot_out_file']=str(p/(name+'.png'))
 raw=subprocess.check_output(['cua-driver','call','get_window_state',json.dumps(a)],text=True)
 if name:(p/(name+'.json')).write_text(raw)
 return json.loads(raw)
def press(e):
 a={'steps':[{'tool':'click','args':{'target':{'kind':'window','pid':pid,'window_id':wid},'element_token':e['element_token']}}],'observe':{'pid':pid,'window_id':wid,'since':None,'max_elements':120,'tree_format':'elements','include_screenshot':False}}
 r=json.loads(subprocess.check_output(['cua-driver','call','run_steps',json.dumps(a)],text=True));return r['observation']['state']
s=observe();catalog=json.loads((p.parents[3]/'Seahorse/Localizable.xcstrings').read_text())['strings'];results=[]
for lang in ['en','zh-Hans','zh-Hant','ja','ko']:
 e=next(e for e in s['elements'] if e.get('role')=='AXButton' and e.get('label')==lang);s=press(e)
 expected=catalog['Star Seahorse on GitHub']['localizations'][lang]['stringUnit']['value']
 for attempt in range(15):
  s=observe();matches=[e for e in s['elements'] if e.get('label')==expected]
  if matches:break
  time.sleep(.1)
 assert len(matches)==1,(lang,[(e.get('role'),e.get('label')) for e in s['elements']])
 row=matches[0];assert row.get('enabled') is True
 s=observe('badge-c-'+lang,picture=lang=='zh-Hans')
 results.append({'language':lang,'label':expected,'role':row['role'],'frame':row['frame'],'enabled':row['enabled']})
# 原生Link仍执行openURL，夹具截获目标，不打开真实浏览器。
marker=p/'opened-url.txt';marker.unlink(missing_ok=True)
s=press(next(e for e in s['elements'] if e.get('label')==results[-1]['label']))
for attempt in range(20):
 if marker.exists():break
 time.sleep(.1)
assert marker.read_text()=='https://github.com/SSBun/Seahorse'
s=press(next(e for e in s['elements'] if e.get('role')=='AXButton' and e.get('label')=='zh-Hans'))
s=press(next(e for e in s['elements'] if e.get('role')=='AXButton' and e.get('label') in ['Dark','深色']))
s=observe('badge-c-dark',picture=True)
(p/'badge-verification.json').write_text(json.dumps({'cases':results,'nativeOpenURL':'https://github.com/SSBun/Seahorse','externalBrowserOpened':False,'updateService':'in-memory fixture','pid':pid,'window_id':wid},ensure_ascii=False,indent=2)+'\n')
print(json.dumps({'languages':len(results),'linkRole':results[0]['role'],'frame':results[0]['frame'],'nativeOpenURLCaptured':True},ensure_ascii=False))
