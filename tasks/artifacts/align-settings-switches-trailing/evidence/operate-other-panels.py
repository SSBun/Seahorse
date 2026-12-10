import json,subprocess,sys
from pathlib import Path

folder=Path(__file__).parent
windows=json.loads(subprocess.check_output(['cua-driver','call','list_windows','{"app":"Native Settings Probe"}'],text=True))['windows']
window=next(w for w in windows if w['title']=='Native Settings Probe');pid=window['pid'];wid=window['window_id']
state=json.loads(subprocess.check_output(['cua-driver','call','get_window_state',json.dumps({'pid':pid,'window_id':wid,'max_elements':260,'tree_format':'elements','include_screenshot':False})],text=True))
def press(element,name):
 global state
 request={'steps':[{'tool':'click','args':{'target':{'kind':'window','pid':pid,'window_id':wid},'element_token':element['element_token']}}],'observe':{'pid':pid,'window_id':wid,'since':None,'max_elements':260,'tree_format':'elements','include_screenshot':False}}
 result=subprocess.run(['cua-driver','call','run_steps',json.dumps(request)],capture_output=True,text=True)
 raw=result.stdout
 (folder/(name+'.json')).write_text(raw)
 state=json.loads(raw)['observation']['state']
results=[]
for page,caption in [('Bookmark','书签'),('Image','图片'),('Text','文本'),('Detail','Detail')]:
 button=next(x for x in state['elements'] if x.get('role')=='AXButton' and x.get('label')==caption)
 press(button,'other-'+page.lower())
 if page!='Detail' and '--geometry-only' not in sys.argv:
  bottom=next(x for x in state['elements'] if x.get('role')=='AXButton' and x.get('label')=='Bottom')
  press(bottom,'other-'+page.lower()+'-bottom')
 rows=[x for x in state['elements'] if x.get('role')=='AXCheckBox']
 assert len(rows)==1,(page,len(rows))
 row=rows[0];frame=row['frame']
 bounds=next(w for w in json.loads(subprocess.check_output(['cua-driver','call','list_windows',json.dumps({'pid':pid})],text=True))['windows'] if w['window_id']==wid)['bounds']
 edge=frame['x']+frame['w'];expected=bounds['x']+bounds['width']-(16 if page=='Detail' else 24)
 before=row.get('value')
 if '--geometry-only' in sys.argv:
  after=before
 else:
  press(row,'other-'+page.lower()+'-toggled')
  after=next(x for x in state['elements'] if x.get('role')=='AXCheckBox').get('value')
 results.append({'page':page,'nativeSize':frame['w']==54 and frame['h']==24,'rightEdge':edge,'expectedRight':expected,'rightAligned':abs(edge-expected)<=1,'bindingChanged':after!=before,'windowWidth':bounds['width']})
(folder/('other-panels-before.json' if '--geometry-only' in sys.argv else 'other-panels-results.json')).write_text(json.dumps(results,ensure_ascii=False,indent=2)+'\n')
print(json.dumps(results,ensure_ascii=False))
