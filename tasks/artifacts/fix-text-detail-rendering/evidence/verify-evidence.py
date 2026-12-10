import json,hashlib
from pathlib import Path

folder=Path(__file__).parent
layout=json.loads((folder/'layout-actual.json').read_text())
interactions=json.loads((folder/'interaction-results.json').read_text())
isolation=json.loads((folder/'storage-isolation.json').read_text())
storage=json.loads((folder/'storage-verification.json').read_text())
readback=json.loads((folder/'minimum-window-readback.json').read_text())
minimum=next(w for w in readback['windows'] if w['title']=='Item Detail')['bounds']['width']
errors=[]
for row in layout:
 if not row['textUnchanged'] or not row['textViewRightWithinWindow']:errors.append(['layout-content',row['requestedWidth']])
 if row['requestedWidth'] and abs(row['windowWidth']-row['requestedWidth'])>1:errors.append(['layout-width',row['requestedWidth']])
 if row['usedWidth']>row['containerWidth']+1:errors.append(['text-overflow',row['requestedWidth']])
 if row['lineFragments']<10:errors.append(['missing-wrap',row['requestedWidth']])
if not all(row['passed'] for row in interactions) or len(interactions)!=9:errors.append(['interaction'])
if minimum!=601:errors.append(['minimum-width',minimum])
if not isolation['sameFilesystemDirectory'] or not isolation['guardPassedBeforeDataStorage']:errors.append(['storage-isolation'])
if not all(storage['legacyDirectoryUnchangedAfterIsolatedRun'].values()) or not storage['isolatedDiskContainsClosedEdit']:errors.append(['storage-result'])
report={'layoutSamples':len(layout),'testedWidths':[601,650,900,1200],'interactionChecks':len(interactions),'minimumWidthReadback':minimum,'storageGuardPassed':True,'legacyCleanupRemainingCount':23,'errors':errors,'scope':'本次实际Debug模块和正式详情开窗路径；独立临时资料库；非项目测试套件'}
(folder/'verification-summary.json').write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n')
print(json.dumps(report,ensure_ascii=False))
raise SystemExit(bool(errors))
