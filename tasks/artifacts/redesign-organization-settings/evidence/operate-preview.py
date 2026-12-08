import json, subprocess
APP='OrganizationPreview'
WINDOW='w-59031'
def command(*args):
 p=subprocess.run(['agent-desktop',*args],capture_output=True,text=True)
 d=json.loads(p.stdout)
 if not d.get('ok'): raise RuntimeError(d)
 return d

def find(role,name,surface=None):
 args=['snapshot','--app',APP,'--window-id',WINDOW,'--compact','--max-depth',('10' if role=='menubutton' else '4'),'--timeout-ms','15000']
 if surface:args+=['--surface',surface]
 tree=command(*args)['data']['tree']
 matches=[]
 def walk(node):
  if node.get('role')==role and node.get('name')==name and node.get('ref_id'):matches.append(node['ref_id'])
  for child in node.get('children',[]):walk(child)
 walk(tree)
 assert len(matches)==1,(role,name,matches)
 return matches[0]

def click(role,name,surface=None):
 return command('click',find(role,name,surface))

def snapshot(path,surface=None):
 args=['snapshot','--app',APP,'--window-id',WINDOW,'--compact','--timeout-ms','15000']
 if surface:args+=['--surface',surface]
 x=command(*args)
 open(path,'w').write(json.dumps(x,ensure_ascii=False))
 return x

if __name__=='__main__':
 click('button','Organization')
 click('radiobutton','Tag')
 field=find('textfield','Search')
 command('focus',field)
 command('set-value',field,'Tag 159')
 snapshot('/tmp/seahorse-tag-final-search.json')
 command('select',find('menubutton','Tag 159 Edit'),'Edit')
 snapshot('/tmp/seahorse-tag-final-edit.json','sheet')
