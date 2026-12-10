import json, subprocess
from pathlib import Path

folder=Path(__file__).parent
target=json.loads(subprocess.check_output(['cua-driver','call','list_windows','{"app":"TranslationPreview"}'],text=True))['windows'][0]
pid=target['pid']; window=target['window_id']
state=json.loads(subprocess.check_output(['cua-driver','call','get_window_state',json.dumps({'pid':pid,'window_id':window,'max_elements':180,'include_screenshot':False})],text=True))
results=[]
for index,(code,title) in enumerate([('en','Enrichment Issues'),('zh-Hans','信息补全问题'),('zh-Hant','資訊補全問題'),('ja','情報補完の問題'),('ko','정보 보완 문제')],1):
    request={'steps':[{'tool':'click','args':{'target':{'kind':'window','pid':pid,'window_id':window},'element_token':f"{state['snapshot_id']}:{index}"}}], 'observe':{'pid':pid,'window_id':window,'since':None,'max_elements':180,'include_screenshot':False}}
    if code in ['zh-Hans','ja','ko']:
        request['observe']['screenshot_out_file']=str(folder/f'issues-{code}.png')
    result=subprocess.run(['cua-driver','call','run_steps',json.dumps(request)],capture_output=True,text=True)
    (folder/f'issues-{code}.json').write_text(result.stdout)
    data=json.loads(result.stdout)
    if not data.get('ok'): raise RuntimeError(data)
    state=data['observation']['state']
    tree=state.get('tree_markdown','')
    expected=json.loads((folder/'error-language-matrix.json').read_text())[index-1]['legacyAndCanonical']
    sixth=tree.split('AXStaticText = "Original title 6"',1)[-1].split('AXStaticText = "Original title 7"',1)[0]
    seventh=tree.split('AXStaticText = "Original title 7"',1)[-1]
    results.append({'language':code,'sameWindow':state['window_id']==window,'titlePresent':title in tree,'originalTitlesPreserved':all(f'Original title {i}' in tree for i in range(1,8)),
        'newHTTP403Localized':'Original title 6' in tree and expected[1] in sixth,
        'newHTTP429Localized':'Original title 7' in tree and expected[2] in seventh,
        'hasHTTP403':'HTTP 403' in tree,'hasHTTP429':'HTTP 429' in tree,'legacyEnglishErrorAbsent':code=='en' or 'Failed to fetch web content' not in tree,'legacyFoundationErrorAbsent':'NSURLErrorDomain' not in tree})
(folder/'gui-language-matrix.json').write_text(json.dumps(results,ensure_ascii=False,indent=2)+'\n')
print(json.dumps(results,ensure_ascii=False))
