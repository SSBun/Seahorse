import json
from pathlib import Path
import unicodedata

root = Path(__file__).resolve().parents[4]
path = root / 'Seahorse/Localizable.xcstrings'
data = json.loads(path.read_text())
strings = data['strings']
langs = ['zh-Hans', 'zh-Hant', 'ja', 'ko']
# 经逐项复核确认的语义修正；源键与格式参数保持原样。
corrections = {
'Enrichment Issues': ['信息补全问题', '資訊補全問題', '情報補完の問題', '정보 보완 문제'],
'Enrichment Issues (%lld)': ['信息补全问题（%lld）', '資訊補全問題（%lld）', '情報補完の問題 (%lld)', '정보 보완 문제 (%lld)'],
'No Enrichment Issues': ['没有信息补全问题', '沒有資訊補全問題', '情報補完の問題はありません', '정보 보완 문제 없음'],
'All bookmark enrichment tasks are complete.': ['所有书签的信息补全任务均已完成。', '所有書籤的資訊補全任務均已完成。', 'すべてのブックマークの情報補完が完了しました。', '모든 북마크의 정보 보완이 완료되었습니다.'],
'Enrichment failed. Click to retry.': ['信息补全失败，点击重试。', '資訊補全失敗，點一下重試。', '情報補完に失敗しました。クリックして再試行してください。', '정보 보완에 실패했습니다. 클릭하여 다시 시도하세요.'],
'Enrichment failure does not prove “%@” is invalid. Move it to Trash only after checking the link. You can restore it later.': ['信息补全失败不代表“%@”的链接已失效。请先检查链接，再决定是否移至回收站。移入后仍可恢复。', '資訊補全失敗不代表「%@」的連結已失效。請先檢查連結，再決定是否移至垃圾桶。移入後仍可還原。', '情報補完の失敗だけでは「%@」のリンク切れとは判断できません。リンクを確認してからゴミ箱への移動を判断してください。後で復元できます。', '정보 보완에 실패해도 “%@”의 링크가 유효하지 않다는 뜻은 아닙니다. 링크를 확인한 후 휴지통으로 이동할지 결정하세요. 나중에 복원할 수 있습니다.'],
'Gone': ['已移除', '已移除', '削除済み', '삭제됨'],
'Kind': ['种类', '種類', '種類', '종류'],
'Newest First': ['最新优先', '最新優先', '新しい順', '최신순'],
'No Notes': ['没有笔记', '沒有筆記', 'メモはありません', '메모 없음'],
'API Key': ['API 密钥', 'API 金鑰', 'API キー', 'API 키'],
'API Base URL': ['API 基础网址', 'API 基礎網址', 'API ベース URL', 'API 기본 URL'],
'Enable Copy Detection': ['启用复制检测', '啟用複製偵測', 'コピー検出を有効にする', '복사 감지 활성화'],
'Cut': ['剪切', '剪下', 'カット', '잘라내기'],
'AI Parsed': ['已由 AI 解析', '已由 AI 解析', 'AI 解析済み', 'AI 분석 완료'],
'Fetch Info': ['获取信息', '取得資訊', '情報を取得', '정보 가져오기'],
'Choose AI Model': ['选择 AI 模型', '選擇 AI 模型', 'AI モデルを選択', 'AI 모델 선택'],
'Choose Model': ['选择模型', '選擇模型', 'モデルを選択', '모델 선택'],
'Enter a model name.': ['请输入模型名称。', '請輸入模型名稱。', 'モデル名を入力してください。', '모델 이름을 입력하세요.'],
'Enter a provider name.': ['请输入服务商名称。', '請輸入供應商名稱。', 'プロバイダ名を入力してください。', '제공업체 이름을 입력하세요.'],
'Enter a valid HTTP or HTTPS API Base URL.': ['请输入有效的 HTTP 或 HTTPS API 基础网址。', '請輸入有效的 HTTP 或 HTTPS API 基礎網址。', '有効な HTTP または HTTPS の API ベース URL を入力してください。', '유효한 HTTP 또는 HTTPS API 기본 URL을 입력하세요.'],
'Enter an API key.': ['请输入 API 密钥。', '請輸入 API 金鑰。', 'API キーを入力してください。', 'API 키를 입력하세요.'],
'Bring All to Front': ['前置全部窗口', '將所有視窗移至最前', 'すべてを手前に移動', '모두 앞으로 가져오기'],
'Hide Others': ['隐藏其他应用', '隱藏其他應用程式', 'ほかを隠す', '다른 앱 가리기'],
'Development': ['开发', '開發', '開発', '개발'],
'Later': ['稍后', '稍後', '後で', '나중에'],
'Item restored': ['条目已恢复', '項目已還原', '項目を復元しました', '항목을 복원했습니다'],
'No Items': ['没有条目', '沒有項目', '項目はありません', '항목 없음'],
'Keep': ['保留', '保留', '保持', '유지'],
'No changes suggested.': ['没有修改建议。', '沒有修改建議。', '変更の提案はありません。', '제안된 변경 사항이 없습니다.'],
'Apply Selected Changes': ['应用所选修改', '套用所選變更', '選択した変更を適用', '선택한 변경 사항 적용'],
'%lld broken': ['%lld 条失效', '%lld 條失效', 'リンク切れ %lld 件', '깨진 링크 %lld개'],
'%lld broken bookmarks found': ['发现 %lld 条失效书签', '發現 %lld 條失效書籤', 'リンク切れのブックマークが %lld 件見つかりました', '깨진 북마크 %lld개를 찾았습니다'],
'%lld issue(s)': ['%lld 个问题', '%lld 個問題', '%lld 件の問題', '문제 %lld개'],
'%lld selected': ['已选择 %lld 项', '已選取 %lld 項', '%lld 件を選択中', '%lld개 선택됨'],
'%lld running': ['%lld 项运行中', '%lld 項執行中', '%lld 件実行中', '%lld개 실행 중'],
'%lld unverified': ['%lld 条未验证', '%lld 條未驗證', '未確認 %lld 件', '확인되지 않은 항목 %lld개'],
'%lld item(s) will be deleted. This cannot be undone.': ['将删除 %lld 个条目，此操作无法撤销。', '將刪除 %lld 個項目，此操作無法復原。', '%lld 件の項目を削除します。この操作は取り消せません。', '항목 %lld개가 삭제됩니다. 이 작업은 되돌릴 수 없습니다.'],
'Checking %lld of %lld...': ['正在检查第 %1$lld 条，共 %2$lld 条…', '正在檢查第 %1$lld 條，共 %2$lld 條…', '%2$lld 件中 %1$lld 件目を確認中…', '총 %2$lld개 중 %1$lld번째 확인 중…'],
'Check Selected (%lld)': ['检查所选条目（%lld）', '檢查所選項目（%lld）', '選択した項目を確認 (%lld)', '선택 항목 확인 (%lld)'],
'Access Denied (401/403)': ['拒绝访问（401/403）', '拒絕存取（401/403）', 'アクセス拒否 (401/403)', '접근 거부 (401/403)'],
'Move Selected to Trash (%lld)': ['将所选条目移至回收站（%lld）', '將所選項目移至垃圾桶（%lld）', '選択した項目をゴミ箱に移動 (%lld)', '선택한 항목을 휴지통으로 이동 (%lld)'],
'Move %lld broken bookmark(s) to Trash? You can restore them later.': ['将 %lld 条失效书签移至回收站？移入后仍可恢复。', '將 %lld 條失效書籤移至垃圾桶？移入後仍可還原。', 'リンク切れのブックマーク %lld 件をゴミ箱に移動しますか？後で復元できます。', '깨진 북마크 %lld개를 휴지통으로 이동할까요? 나중에 복원할 수 있습니다.'],
'Correct Spelling Automatically': ['自动纠正拼写', '自動修正拼字', 'スペルを自動修正', '자동 맞춤법 수정'],
'Check Grammar With Spelling': ['同时检查拼写和语法', '同時檢查拼字與文法', 'スペルと文法をチェック', '맞춤법 및 문법 검사'],
'Capitalize': ['首字母大写', '字首大寫', '語頭を大文字にする', '첫 글자를 대문자로'],
'Card Aspect Ratio': ['卡片宽高比', '卡片長寬比', 'カードの縦横比', '카드 종횡비'],
'Card Spacing': ['卡片间距', '卡片間距', 'カード間隔', '카드 간격'],
'Grid Column Count': ['网格列数', '網格欄數', 'グリッドの列数', '그리드 열 개수'],
'Categorizing Prompt': ['分类提示词', '分類提示詞', '分類プロンプト', '카테고리 분류 프롬프트'],
'Crop Page Snapshot': ['裁剪页面快照', '裁切頁面快照', 'ページのスナップショットを切り抜く', '페이지 스냅샷 자르기'],
'Custom Filters': ['自定义筛选', '自訂篩選', 'カスタムフィルタ', '사용자 지정 필터'],
'Custom Range': ['自定义范围', '自訂範圍', 'カスタム範囲', '사용자 지정 범위'],
'Detail View': ['详情视图', '詳細資訊檢視', '詳細表示', '상세 보기'],
'Double Copy Time Window': ['连续两次复制的时间间隔', '連續兩次複製的時間間隔', '連続コピーの判定時間', '연속 복사 감지 시간'],
'Deleted %@': ['已删除 %@', '已刪除 %@', '%@ を削除しました', '%@ 삭제됨'],
'Deselect All': ['取消全选', '取消全選', 'すべての選択を解除', '모두 선택 해제'],
'Domain': ['域名', '網域', 'ドメイン', '도메인'],
'Add Note': ['添加笔记', '新增筆記', 'メモを追加', '메모 추가'],
'Add Text Note': ['添加文本笔记', '新增文字筆記', 'テキストメモを追加', '텍스트 메모 추가'],
'Edit Text Note': ['编辑文本笔记', '編輯文字筆記', 'テキストメモを編集', '텍스트 메모 편집'],
'Add your first note to get started': ['添加第一条笔记，开始使用', '新增第一則筆記，開始使用', '最初のメモを追加して始めましょう', '첫 번째 메모를 추가하여 시작하세요'],
'Additional Notes': ['补充笔记', '補充筆記', '補足メモ', '추가 메모'],
'Add additional notes or metadata...': ['添加补充笔记或元数据…', '新增補充筆記或中繼資料…', '補足メモやメタデータを追加…', '추가 메모 또는 메타데이터 입력…'],
'Add notes or description...': ['添加笔记或描述…', '新增筆記或描述…', 'メモや説明を追加…', '메모 또는 설명 입력…'],
'No notes match your search': ['没有符合搜索条件的笔记', '沒有符合搜尋條件的筆記', '検索に一致するメモはありません', '검색어와 일치하는 메모가 없습니다'],
'No bookmarks in None category': ['未分类中没有书签', '未分類中沒有書籤', '未分類のブックマークはありません', '미분류 북마크가 없습니다'],
'A smart collection with this name already exists.': ['已存在同名智能收藏。', '已存在同名智慧收藏。', '同じ名前のスマートコレクションがすでに存在します。', '같은 이름의 스마트 컬렉션이 이미 있습니다.'],
'All Good!': ['一切正常！', '一切正常！', '問題ありません！', '모두 정상입니다!'],
'Apple': ['Apple', 'Apple', 'Apple', 'Apple'],
'Apple Developer': ['Apple 开发者', 'Apple 開發者', 'Apple Developer', 'Apple 개발자'],
'Failed to copy image to storage': ['无法将图片复制到存储目录', '無法將圖片複製到儲存目錄', '画像を保存先にコピーできませんでした', '이미지를 저장 위치에 복사하지 못했습니다'],
'Failed to delete data': ['删除数据失败', '刪除資料失敗', 'データの削除に失敗しました', '데이터 삭제에 실패했습니다'],
'Failed to extract ZIP file': ['无法解压 ZIP 文件', '無法解壓縮 ZIP 檔案', 'ZIP ファイルを展開できませんでした', 'ZIP 파일 압축을 풀지 못했습니다'],
'Preference Folder': ['资料文件夹', '資料資料夾', 'データフォルダ', '데이터 폴더'],
'Interrupted when the app closed': ['应用关闭时生成中断', '應用程式關閉時生成中斷', 'アプリの終了により生成が中断されました', '앱 종료로 생성이 중단되었습니다'],
'SwiftUI Documentation - Building Modern Apps': ['SwiftUI 文档：构建现代应用', 'SwiftUI 文件：開發現代應用程式', 'SwiftUI ドキュメント：モダンなアプリの開発', 'SwiftUI 문서: 최신 앱 개발'],
'AI suggested new categories and tags that don\'t exist yet. Select which ones you\'d like to create:': ['AI 建议了尚不存在的分类和标签，请选择要创建的条目：', 'AI 建議了尚不存在的分類和標籤，請選擇要建立的項目：', 'AI が新しいカテゴリとタグを提案しました。作成するものを選択してください：', 'AI가 아직 없는 카테고리와 태그를 제안했습니다. 생성할 항목을 선택하세요:'],
'Add a provider to get started.': ['请先添加服务商。', '請先新增供應商。', 'プロバイダを追加して始めましょう。', '시작하려면 제공업체를 추가하세요.'],
'Copy detection requires Accessibility permission to monitor keyboard events globally.': ['复制检测需要辅助功能权限，以便在全局检测键盘事件。', '複製偵測需要輔助使用權限，以便在全域偵測鍵盤事件。', 'アプリ外のキーボードイベントを検出するには、アクセシビリティ権限が必要です。', '앱 외부의 키보드 이벤트를 감지하려면 손쉬운 사용 권한이 필요합니다.'],
'Drop an image or capture a snapshot to fill this area.': ['拖入图片或捕获快照以设置预览。', '拖入圖片或擷取快照以設定預覽。', '画像をドロップするか、スナップショットを撮影してプレビューを設定してください。', '이미지를 끌어 놓거나 스냅샷을 캡처하여 미리보기를 설정하세요.'],
'No metadata yet. Add a snapshot or drop an image to set a preview.': ['暂无元数据。可添加快照或拖入图片来设置预览。', '尚無中繼資料。可新增快照或拖入圖片來設定預覽。', 'メタデータはまだありません。スナップショットを追加するか画像をドロップして、プレビューを設定してください。', '아직 메타데이터가 없습니다. 스냅샷을 추가하거나 이미지를 끌어 놓아 미리보기를 설정하세요.'],
'No internet': ['未连接互联网', '未連接網際網路', 'インターネット未接続', '인터넷 연결 없음'],
'Cannot connect': ['无法连接', '無法連線', '接続できません', '연결할 수 없음'],
'Forbidden': ['拒绝访问', '拒絕存取', 'アクセス拒否', '접근 거부'],
'Check for Broken Bookmarks': ['检查失效书签', '檢查失效書籤', 'リンク切れのブックマークを確認', '깨진 북마크 확인'],
'No broken bookmarks found yet': ['尚未发现失效书签', '尚未發現失效書籤', 'リンク切れのブックマークはまだ見つかっていません', '아직 깨진 북마크가 발견되지 않았습니다'],
'file:///path/to/image.jpg or https://...': ['file:///path/to/image.jpg 或 https://...', 'file:///path/to/image.jpg 或 https://...', 'file:///path/to/image.jpg または https://...', 'file:///path/to/image.jpg 또는 https://...'],
}
new = {
'The request timed out.': ['请求超时。', '請求逾時。', 'リクエストがタイムアウトしました。', '요청 시간이 초과되었습니다.'],
'The server could not be found.': ['找不到服务器。', '找不到伺服器。', 'サーバが見つかりません。', '서버를 찾을 수 없습니다.'],
'Could not connect to the server.': ['无法连接服务器。', '無法連線至伺服器。', 'サーバに接続できませんでした。', '서버에 연결할 수 없습니다.'],
'The network connection was lost.': ['网络连接已中断。', '網路連線已中斷。', 'ネットワーク接続が切れました。', '네트워크 연결이 끊어졌습니다.'],
'You are not connected to the internet.': ['未连接互联网。', '未連接網際網路。', 'インターネットに接続されていません。', '인터넷에 연결되어 있지 않습니다.'],
'The server returned an invalid response.': ['服务器返回了无效响应。', '伺服器傳回無效回應。', 'サーバから無効な応答が返されました。', '서버에서 잘못된 응답을 받았습니다.'],
'A secure connection could not be established (TLS).': ['无法建立安全连接（TLS）。', '無法建立安全連線（TLS）。', '安全な接続を確立できませんでした（TLS）。', '보안 연결을 설정할 수 없습니다(TLS).'],
'The server certificate is invalid or expired.': ['服务器证书无效或已过期。', '伺服器憑證無效或已過期。', 'サーバの証明書が無効か、有効期限が切れています。', '서버 인증서가 유효하지 않거나 만료되었습니다.'],
'The server certificate is not trusted.': ['服务器证书不受信任。', '伺服器憑證不受信任。', 'サーバの証明書を信頼できません。', '서버 인증서를 신뢰할 수 없습니다.'],
'The server certificate is not yet valid.': ['服务器证书尚未生效。', '伺服器憑證尚未生效。', 'サーバの証明書はまだ有効ではありません。', '서버 인증서가 아직 유효하지 않습니다.'],
'The request was cancelled.': ['请求已取消。', '請求已取消。', 'リクエストはキャンセルされました。', '요청이 취소되었습니다.'],
'Authentication is required (HTTP %lld).': ['需要身份验证（HTTP %lld）。', '需要身分驗證（HTTP %lld）。', '認証が必要です（HTTP %lld）。', '인증이 필요합니다(HTTP %lld).'],
'Access was denied (HTTP %lld).': ['访问被拒绝（HTTP %lld）。', '存取遭拒（HTTP %lld）。', 'アクセスが拒否されました（HTTP %lld）。', '접근이 거부되었습니다(HTTP %lld).'],
'The page was not found (HTTP %lld).': ['找不到网页（HTTP %lld）。', '找不到網頁（HTTP %lld）。', 'ページが見つかりません（HTTP %lld）。', '페이지를 찾을 수 없습니다(HTTP %lld).'],
'The page is no longer available (HTTP %lld).': ['网页已移除（HTTP %lld）。', '網頁已移除（HTTP %lld）。', 'ページは削除されています（HTTP %lld）。', '페이지가 삭제되었습니다(HTTP %lld).'],
'Too many requests. Please try again later (HTTP %lld).': ['请求过于频繁，请稍后重试（HTTP %lld）。', '請求過於頻繁，請稍後重試（HTTP %lld）。', 'リクエストが多すぎます。しばらくしてから再試行してください（HTTP %lld）。', '요청이 너무 많습니다. 나중에 다시 시도하세요(HTTP %lld).'],
'The server encountered an error (HTTP %lld).': ['服务器发生错误（HTTP %lld）。', '伺服器發生錯誤（HTTP %lld）。', 'サーバでエラーが発生しました（HTTP %lld）。', '서버 오류가 발생했습니다(HTTP %lld).'],
'The request failed (HTTP %lld).': ['请求失败（HTTP %lld）。', '請求失敗（HTTP %lld）。', 'リクエストに失敗しました（HTTP %lld）。', '요청에 실패했습니다(HTTP %lld).'],
'Invalid response from server': ['服务器响应无效', '伺服器回應無效', 'サーバからの応答が無効です', '잘못된 서버 응답'],
'Unable to decode HTML content': ['无法解码网页内容', '無法解碼網頁內容', 'ウェブページの内容をデコードできません', '웹페이지 내용을 디코딩할 수 없습니다'],
'Codex image generation is only available on macOS.': ['Codex 图片生成仅支持 macOS。', 'Codex 圖片生成僅支援 macOS。', 'Codex の画像生成は macOS でのみ利用できます。', 'Codex 이미지 생성은 macOS에서만 사용할 수 있습니다.'],
}
changes=[]
for key, values in {**corrections, **new}.items():
    if key not in strings:
        assert key in new, key
        strings[key]={'extractionState':'manual','localizations':{'en':{'stringUnit':{'state':'translated','value':key}}}}
    for lang,value in zip(langs,values):
        unit=strings[key].setdefault('localizations',{}).setdefault(lang,{}).setdefault('stringUnit',{})
        if unit.get('value')!=value:
            changes.append({'key':key,'language':lang,'before':unit.get('value'),'after':value})
        unit.update(state='translated',value=value)
# 同一产品术语统一；不改源键、网址、用户数据或占位符。
replacements={
 'zh-Hans': [('类别','分类'),('图像','图片'),('提供商','服务商'),('提供者','服务商'),('垃圾箱','回收站'),('废纸篓','回收站')],
 'zh-Hant': [('類別','分類'),('影像','圖片'),('提供商','供應商'),('提供者','供應商'),('垃圾箱','垃圾桶'),('廢紙簍','垃圾桶'),('智能','智慧'),('鏈接','連結'),('打開','開啟'),('搜索','搜尋'),('元資料','中繼資料'),('API 密鑰','API 金鑰'),('API密鑰','API 金鑰'),('兼容','相容'),('存儲','儲存'),('圖標','圖示')],
 'ko': [('AI 구문 분석','AI 분석'),('구문 분석','분석'),('커버','표지'),('제공자','제공업체'),('공급자','제공업체')]
}
for key,entry in strings.items():
 for lang,loc in entry.get('localizations',{}).items():
    unit=loc.get('stringUnit')
    if not unit: continue
    before=unit['value']; value=before
    for old,new_value in replacements.get(lang,[]): value=value.replace(old,new_value)
    value=value.replace('\u200b','')
    if lang=='ja':
        value=''.join(unicodedata.normalize('NFKC',c) if ('Ａ'<=c<='Ｚ' or 'ａ'<=c<='ｚ' or '０'<=c<='９') else c for c in value)
    if before!=value:
        unit['value']=value
        changes.append({'key':key,'language':lang,'before':before,'after':value})
# 与 Xcode 的现有格式保持一致。
path.write_text(json.dumps(data,ensure_ascii=False,indent=2)+'\n')
(Path(__file__).parent/'translation-changes.json').write_text(json.dumps(changes,ensure_ascii=False,indent=2)+'\n')
print(f'{len(strings)} keys; {len(changes)} translation updates')
