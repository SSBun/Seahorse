import json
from pathlib import Path

folder=Path(__file__).parent
matrix=json.loads((folder/'error-language-matrix.json').read_text())
queue=json.loads((folder/'queue-error-matrix.json').read_text())
errors=[]
for row in matrix:
    if not all(row['canonicalHTTPMatchesLegacy']): errors.append([row['language'],'canonical-http'])
    if row['directHTTPMessages']!=row['legacyAndCanonical'][1:3]: errors.append([row['language'],'direct-http'])
    if row['unknown']!='Backend supplied detail 123': errors.append([row['language'],'unknown-changed'])
for row in queue:
    if not all(row[k] for k in ['failed','originalContentPreserved','codableRoundTrip']): errors.append([row['case'],'queue-roundtrip'])
    for language in matrix:
        if row['case']=='http-403': expected=language['legacyAndCanonical'][1]
        elif row['case']=='http-429': expected=language['legacyAndCanonical'][2]
        else: expected=language['live'][['timeout','tls','invalid-response','offline'].index(row['case'])]
        if row['restoredMessages'][language['language']]!=expected: errors.append([row['case'],language['language'],'restored-message'])
    if row['case']=='http-403' and not row['savedError'].endswith('HTTP 403: forbidden'): errors.append(['canonical-403-detail'])
    if row['case']=='http-429' and not row['savedError'].endswith('HTTP 429: client error'): errors.append(['canonical-429-detail'])
for name in ['gui-language-matrix.json','settings-language-matrix.json','diagnostics-language-matrix.json']:
    for row in json.loads((folder/name).read_text()):
        if any(v is False for k,v in row.items() if k!='treeTruncated'): errors.append([name,row])
report={'canonicalLanguages':len(matrix),'queueScenarios':len(queue),'httpCases':['403','429'],'errors':errors,'scope':'真实Debug模块、内存队列及JSON往返、实际视图隔离预览；不是项目测试套件'}
(folder/'verification-summary.json').write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n')
print(json.dumps(report,ensure_ascii=False))
raise SystemExit(bool(errors))
