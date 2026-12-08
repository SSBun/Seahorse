const settings = await cua.getApp({pid:15613,windowId:60725});
const main = await cua.getApp({pid:15613,windowId:60714});
const chat = await cua.getApp({pid:15613,windowId:60692});
const generation = await cua.getApp({pid:15613,windowId:60694});
const detail = await cua.getApp({pid:15613,windowId:60695});
const results = [];
for (const [code, name] of [["en","English"],["zh-Hans","简体中文"],["zh-Hant","繁體中文"],["ja","日本語"],["ko","한국어"]]) {
  const before = await settings.getState({include_screenshot:false,max_elements:400});
  const popup = before.tree_markdown.match(/\[(\d+)\] AXPopUpButton/);
  if (!popup) throw new Error("Missing language picker for " + name);
  await settings.click(before.snapshot_id + ":" + popup[1]);
  const options = await settings.getState({include_screenshot:false,max_elements:400});
  const line = options.tree_markdown.split("\n").find(line => line.includes('AXMenuItem "' + name + '"'));
  if (!line) throw new Error("Missing option " + name);
  const option = line.match(/\[(\d+)\]/);
  await settings.click(options.snapshot_id + ":" + option[1]);
  await cua.sleep(450);
  const basic = await settings.getState({include_screenshot:code === "ja" || code === "ko",screenshot_out_file:"/tmp/seahorse-localization/verification-v2/final-basic-"+code+".png",max_elements:400});
  const library = await main.getState({include_screenshot:false,max_elements:350,query:"Save|Help|Unsaved|unsaved-language-check|ブックマーク|书签|書籤|북마크|All Bookmarks"});
  const conversation = await chat.getState({include_screenshot:code === "ja" || code === "ko",screenshot_out_file:"/tmp/seahorse-localization/verification-v2/chat-"+code+".png",max_elements:300});
  const image = await generation.getState({include_screenshot:code === "ja" || code === "ko",screenshot_out_file:"/tmp/seahorse-localization/verification-v2/generation-"+code+".png",max_elements:300});
  const item = await detail.getState({include_screenshot:false,max_elements:300});
  results.push({code,detailWindow:item.window_id,detailTitle:item.window_title,detail:item.tree_markdown,pid:basic.pid,settingsWindow:basic.window_id,settingsTitle:basic.window_title,mainWindow:library.window_id,mainTitle:library.window_title,chatWindow:conversation.window_id,chatTitle:conversation.window_title,generationWindow:image.window_id,generationTitle:image.window_title,basic:basic.tree_markdown,library:library.tree_markdown,conversation:conversation.tree_markdown,generation:image.tree_markdown});
}
return results;
