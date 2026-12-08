const settings = await cua.getApp({pid:1724,windowId:61562});
const generation = await cua.getApp({pid:1724,windowId:61560});
const results = [];
for (const [code,name] of [["en","English"],["zh-Hans","简体中文"],["zh-Hant","繁體中文"],["ja","日本語"],["ko","한국어"]]) {
  const before = await settings.getState({include_screenshot:false,max_elements:450});
  const popup = before.tree_markdown.match(/\[(\d+)\] AXPopUpButton/);
  await settings.click(before.snapshot_id+":"+popup[1]);
  const options = await settings.getState({include_screenshot:false,max_elements:450});
  const line = options.tree_markdown.split("\n").find(l=>l.includes('AXMenuItem "'+name+'"'));
  await settings.click(options.snapshot_id+":"+line.match(/\[(\d+)\]/)[1]);
  await cua.sleep(450);
  const current = await generation.getState({include_screenshot:code==="en"||code==="ja",screenshot_out_file:"/tmp/seahorse-localization/verification-v2/reloaded-errors-"+code+".png",max_elements:650});
  results.push({code,pid:current.pid,window:current.window_id,title:current.window_title,tree:current.tree_markdown});
}
return results;
