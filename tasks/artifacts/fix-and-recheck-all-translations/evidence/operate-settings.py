import json,re,subprocess
from pathlib import Path
folder=Path(__file__).parent
target=json.loads(subprocess.check_output(['cua-driver','call','list_windows','{"app":"TranslationPreview"}'],text=True))['windows'][0]
pid=target['pid']; window=target['window_id']
state=json.loads(subprocess.check_output(['cua-driver','call','get_window_state',json.dumps({'pid':pid,'window_id':window,'max_elements':180,'include_screenshot':False})],text=True))
def click(index,name):
 global state
 request={'steps':[{'tool':'click','args':{'target':{'kind':'window','pid':pid,'window_id':window},'element_token':f"{state['snapshot_id']}:{index}"}}], 'observe':{'pid':pid,'window_id':window,'since':None,'max_elements':240,'include_screenshot':False}}
 if name in ['settings-ja-basic','settings-ko-basic']:
  request['observe']['screenshot_out_file']=str(folder/(name+'.png'))
 result=subprocess.run(['cua-driver','call','run_steps',json.dumps(request)],capture_output=True,text=True)
 data=json.loads(result.stdout)
 # 界面树可能含隔离预览自行生成的本地 MCP token，归档时移除。
 def redact(value):
  if isinstance(value,str): return re.sub(r'[A-Za-z0-9+/]{40,}={0,2}', '[预览令牌已移除]', value)
  if isinstance(value,list): return [redact(x) for x in value]
  if isinstance(value,dict): return {k:redact(v) for k,v in value.items()}
  return value
 (folder/(name+'.json')).write_text(json.dumps(redact(data),ensure_ascii=False,indent=2))
 if not data.get('observation',{}).get('state'): raise RuntimeError('没有可验证的界面状态')
 state=data['observation']['state']
 return state.get('tree_markdown','')
if 'AXButton (Basic)' not in state.get('tree_markdown',''): click(6,'settings-open')
labels={'en':['Basic','Organization','AI','Advanced','About'],'zh-Hans':['基础','管理','AI','高级','关于'],'zh-Hant':['基本','管理','AI','進階','關於'],'ja':['基本','管理','AI','詳細設定','このアプリについて'],'ko':['기본','관리','AI','고급','정보']}
results=[]
for index,code in enumerate(labels,1):
 click(index,f'settings-language-{code}')
 for page,label in zip(['basic','organization','ai','advanced','about'],['Basic','Organization','AI','Advanced','About']):
  tree=state.get('tree_markdown','')
  match=re.search(r'\[(\d+)\] AXButton \('+re.escape(label)+r'\)',tree)
  if not match: raise RuntimeError((code,label,tree))
  tree=click(int(match[1]),f'settings-{code}-{page}')
  expected={'basic':['General','通用','一般','一般','일반'],'organization':['Category','分类','分類','カテゴリ','카테고리'],'ai':['AI Providers','AI 服务商','AI 供應商','AIプロバイダ','AI 제공업체'],'advanced':['Copy Detection','复制检测','複製偵測','コピーの検出','복사 감지'],'about':['Seahorse','Seahorse','Seahorse','Seahorse','Seahorse']}[page][index-1]
  opened=expected in tree
  results.append({'language':code,'page':page,'sameWindow':state['window_id']==window,'pageOpened':opened,'treeTruncated':state.get('truncated')})
  if not opened: raise RuntimeError((code,page,'缺少预期正文'))
(folder/'settings-language-matrix.json').write_text(json.dumps(results,ensure_ascii=False,indent=2)+'\n')
print('checked',len(results),'page/language combinations')
