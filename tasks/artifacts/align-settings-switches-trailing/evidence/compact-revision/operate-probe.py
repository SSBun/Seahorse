import json,re,subprocess
from pathlib import Path

folder=Path(__file__).parent
window=next(w for w in json.loads(subprocess.check_output(['cua-driver','call','list_windows','{"app":"Native Settings Probe"}'],text=True))['windows'] if w['title']=='Native Settings Probe')
pid=window['pid'];wid=window['window_id']
state=json.loads(subprocess.check_output(['cua-driver','call','get_window_state',json.dumps({'pid':pid,'window_id':wid,'max_elements':240,'tree_format':'elements','include_screenshot':False})],text=True))
catalog=json.loads((folder.parents[4]/'Seahorse/Localizable.xcstrings').read_text())['strings']
def label(key,lang='zh-Hans'):return catalog[key]['localizations'][lang]['stringUnit']['value']
def controls():return [x for x in state.get('elements',[]) if x.get('role')=='AXCheckBox']
def action(name,role='AXButton',save=None,picture=False):
 global state
 aliases={'Basic':['Basic','基础','基本','기본'],'Advanced':['Advanced','高级','進階','詳細設定','고급'],'Light':['Light','浅色','淺色','ライト','라이트'],'Dark':['Dark','深色','ダーク','다크']}
 names=aliases.get(name,[name]) if role=='AXButton' else [name]
 candidates=[x for x in state.get('elements',[]) if x.get('role')==role and (x.get('label') or '') in names]
 if len(candidates)!=1:raise RuntimeError((name,[(x.get('role'),x.get('label')) for x in state.get('elements',[])]))
 observe={'pid':pid,'window_id':wid,'since':None,'max_elements':240,'tree_format':'elements','include_screenshot':False}
 if picture:observe['screenshot_out_file']=str(folder/(save+'.png'))
 request={'steps':[{'tool':'click','args':{'target':{'kind':'window','pid':pid,'window_id':wid},'element_token':candidates[0]['element_token']}}],'observe':observe}
 result=subprocess.run(['cua-driver','call','run_steps',json.dumps(request)],capture_output=True,text=True)
 data=json.loads(result.stdout)
 if not data.get('observation',{}).get('state'):raise RuntimeError(data)
 state=data['observation']['state']
 if save:
  raw=json.dumps(data,ensure_ascii=False,indent=2)
  raw=re.sub(r'[A-Za-z0-9+/]{40,}={0,2}','[预览令牌已移除]',raw)
  (folder/(save+'.json')).write_text(raw)
 return data.get('ok')
results=[]
for lang,button in [('en','English'),('zh-Hans','简体中文'),('zh-Hant','繁體中文'),('ja','日本語'),('ko','한국어')]:
 action(button)
 for page,count in [('Basic',2),('AI',3),('Advanced',4)]:
  name=page.lower()+'-'+lang
  action(page,save=name,picture=(lang in ['zh-Hans','ja','ko'] and page=='Advanced') or (lang=='zh-Hans' and page=='Basic'))
  rows=controls();rights=[x['frame']['x']+x['frame']['w'] for x in rows]
  expected=window['bounds']['x']+window['bounds']['width']-46
  results.append({'language':lang,'page':page,'nativeRole':'AXCheckBox','count':len(rows),'expectedCount':count,'rightEdges':rights,'expectedRight':expected,
    'rightAligned':len(rows)==count and all(abs(x-expected)<=1 for x in rights),'nativeSizes':all(x['frame']['w']<54 and x['frame']['h']<24 for x in rows),'treeTruncated':state.get('truncated',False)})
(folder/'layout-language-matrix.json').write_text(json.dumps(results,ensure_ascii=False,indent=2)+'\n')
# 只操作不会启动真实服务或申请权限的绑定；高级页复制服务为纯内存夹具。
action('简体中文');action('Advanced')
action(label('Enable Copy Detection'),role='AXCheckBox');action('State',save='copy-off')
copy_off=json.loads((folder/'probe-state.json').read_text())
assert not copy_off['copyEnabled'] and len(controls())==3
action(label('Enable Copy Detection'),role='AXCheckBox');action('Permission',save='permission-denied',picture=True)
copy_row=next(x for x in controls() if x['label']==label('Enable Copy Detection'))
permission_disabled=copy_row.get('enabled') is False and copy_row.get('value')=='1'
action('Permission');action('AI');action('MCP busy');action('State',save='mcp-restarting')
mcp_model=json.loads((folder/'probe-state.json').read_text())
(folder/'mcp-state.json').write_text(json.dumps(mcp_model,ensure_ascii=False,indent=2)+'\n')
mcp=next(x for x in controls() if x['label']==label('Enable MCP Server'))
mcp_disabled=mcp_model['mcpStatus']=='Restarting' and mcp.get('enabled') is False
auto=next(x for x in controls() if label('Auto AI Parsing') in (x.get('label') or ''))
action(auto['label'],role='AXCheckBox');action('State',save='ai-off')
ai_off=json.loads((folder/'probe-state.json').read_text());assert not ai_off['autoParsing'] and len(controls())==2
auto=next(x for x in controls() if label('Auto AI Parsing') in (x.get('label') or ''));action(auto['label'],role='AXCheckBox')
action('State',save='ai-small-aligned',picture=True)
action('Basic');grid=next(x for x in controls() if label('Grid Column Count') in (x.get('label') or ''))
initial=grid.get('value');action(grid['label'],role='AXCheckBox');action('State',save='grid-toggled')
grid_state=json.loads((folder/'probe-state.json').read_text())
assert grid_state['autoColumns'] == (initial!='1')
grid=next(x for x in controls() if label('Grid Column Count') in (x.get('label') or ''));action(grid['label'],role='AXCheckBox')
action('Advanced');action('Light',save='advanced-light',picture=True);action('Dark',save='advanced-dark',picture=True)
interaction={'copyBindingAndDependentRow':True,'permissionDisabledPreservesValue':permission_disabled,'mcpRestartingDisablesSwitch':mcp_disabled,'aiBindingAndDependentRow':True,'autoColumnBinding':True,'realPermissionsChanged':False,'realServersStarted':False}
(folder/'interaction-results.json').write_text(json.dumps(interaction,ensure_ascii=False,indent=2)+'\n')
print(json.dumps({'matrixCases':len(results),'allRightAligned':all(x['rightAligned'] for x in results),'nativeSizes':all(x['nativeSizes'] for x in results),'interactions':interaction},ensure_ascii=False))
