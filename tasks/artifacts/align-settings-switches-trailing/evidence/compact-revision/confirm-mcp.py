import json,subprocess
from pathlib import Path
p=Path(__file__).parent
w=next(w for w in json.loads(subprocess.check_output(['cua-driver','call','list_windows','{"app":"Native Settings Probe"}'],text=True))['windows'] if w['title']=='Native Settings Probe')
pid=w['pid'];wid=w['window_id']
s=json.loads(subprocess.check_output(['cua-driver','call','get_window_state',json.dumps({'pid':pid,'window_id':wid,'max_elements':240,'tree_format':'elements','include_screenshot':False})],text=True))
def click(label):
 global s
 e=next(e for e in s['elements'] if e.get('role')=='AXButton' and e.get('label')==label)
 a={'steps':[{'tool':'click','args':{'target':{'kind':'window','pid':pid,'window_id':wid},'element_token':e['element_token']}}],'observe':{'pid':pid,'window_id':wid,'since':None,'max_elements':240,'tree_format':'elements','include_screenshot':False}}
 r=json.loads(subprocess.check_output(['cua-driver','call','run_steps',json.dumps(a)],text=True));s=r['observation']['state'];return r
click('AI');click('MCP busy');r=click('State')
model=json.loads((p/'probe-state.json').read_text())
row=next(e for e in s['elements'] if e.get('role')=='AXCheckBox' and 'MCP' in (e.get('label') or ''))
(p/'mcp-small-confirmed.json').write_text(json.dumps({'model':model,'row':row,'observation':r},ensure_ascii=False,indent=2)+'\n')
assert model['mcpStatus']=='Restarting' and row.get('enabled') is False
interaction=json.loads((p/'interaction-results.json').read_text());interaction['mcpRestartingDisablesSwitch']=True
(p/'interaction-results.json').write_text(json.dumps(interaction,ensure_ascii=False,indent=2)+'\n')
click('MCP busy')
a={'pid':pid,'window_id':wid,'max_elements':240,'tree_format':'elements','include_screenshot':False,'screenshot_out_file':str(p/'ai-small-aligned.png')}
raw=subprocess.check_output(['cua-driver','call','get_window_state',json.dumps(a)],text=True);(p/'ai-small-aligned.json').write_text(raw)
print({'mcpStatus':model['mcpStatus'],'enabled':row.get('enabled'),'nativeSize':row.get('frame')})
