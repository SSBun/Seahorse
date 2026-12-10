import json,re,subprocess
from pathlib import Path
folder=Path(__file__).parent
target=json.loads(subprocess.check_output(['cua-driver','call','list_windows','{"app":"TranslationPreview"}'],text=True))['windows'][0]
pid=target['pid']; window=target['window_id']
state=json.loads(subprocess.check_output(['cua-driver','call','get_window_state',json.dumps({'pid':pid,'window_id':window,'max_elements':180,'include_screenshot':False})],text=True))
def click(index,name,screenshot=False):
 global state
 observe={'pid':pid,'window_id':window,'since':None,'max_elements':180,'include_screenshot':False}
 if screenshot: observe['screenshot_out_file']=str(folder/(name+'.png'))
 request={'steps':[{'tool':'click','args':{'target':{'kind':'window','pid':pid,'window_id':window},'element_token':f"{state['snapshot_id']}:{index}"}}],'observe':observe}
 raw=subprocess.check_output(['cua-driver','call','run_steps',json.dumps(request)],text=True)
 (folder/(name+'.json')).write_text(raw)
 state=json.loads(raw)['observation']['state']
 return state.get('tree_markdown','')
match=re.search(r'\[(\d+)\] AXButton \(Diagnostics\)',state['tree_markdown'])
click(int(match[1]),'diagnostics-open')
results=[]
for index,code in enumerate(['en','zh-Hans','zh-Hant','ja','ko'],1):
 tree=click(index,'diagnostics-'+code,code=='zh-Hans')
 expected=json.loads((folder/'error-language-matrix.json').read_text())[index-1]['diagnostics']
 results.append({'language':code,'sameWindow':state['window_id']==window,'knownReasonsLocalized':all(text in tree for i,text in enumerate(expected) if i!=5),'rawEnglishReasonsAbsent':code=='en' or all(text not in tree for text in ['Authentication Required','Access Restricted','Rate Limited','Unexpected HTTP Status','SSL Error','Secure connection failed'])})
(folder/'diagnostics-language-matrix.json').write_text(json.dumps(results,ensure_ascii=False,indent=2)+'\n')
print(results)
