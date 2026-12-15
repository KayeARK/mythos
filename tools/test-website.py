from playwright.sync_api import sync_playwright
from pathlib import Path
p=Path(__file__).resolve().parents[1]/'website/index.html'
with sync_playwright() as pw:
 b=pw.chromium.launch(executable_path=__import__('os').environ.get('CHROMIUM_PATH'),args=['--no-sandbox']); page=b.new_page(viewport={'width':1440,'height':1000}); errors=[]; page.on('pageerror',lambda e:errors.append(str(e))); page.set_content(p.read_text()); page.wait_for_selector('.card'); assert page.locator('.card').count()==12; assert '60 matching' in page.locator('#count').inner_text(); 
 page.select_option('#type','cyclic'); assert page.locator('.card').count()==4; page.select_option('#variant','white'); assert page.locator('.card').count()==0; assert page.locator('.empty').is_visible(); page.click('#reset'); page.fill('#search','Athena'); assert page.locator('.card').count()>=1; page.fill('#search',''); page.select_option('#type','categorical'); page.select_option('#vision','deutan'); assert page.locator('#severity').is_enabled(); page.fill('#severity','5'); assert page.locator('#severity-value').inner_text()=='50%'; page.check('#compare'); page.click('#reset'); page.select_option('#variant','unadjusted'); assert '60 matching' in page.locator('#count').inner_text(); page.click('#reset'); page.click('#more'); assert page.locator('.card').count()==24; page.click('#more');page.click('#more');page.click('#more');assert page.locator('.card').count()==60; assert page.locator('#more').is_hidden(); page.click('#reset'); page.fill('#search','Athena'); page.locator('.card').filter(has=page.get_by_role('heading',name='Athena',exact=True)).get_by_role('button',name='Copy R').click();
 # On file:// clipboard may be permitted or fallback; both are valid.
 if page.locator('#copy-dialog').is_visible(): assert page.locator('#copy-text').input_value()=='mythos("Athena")'; page.click('#close-dialog')
 else: assert page.locator('#toast').is_visible()
 with page.expect_download() as download: page.locator('.card').filter(has=page.get_by_role('heading',name='Athena',exact=True)).get_by_role('button',name='CSV').click()
 assert download.value.suggested_filename=='mythos-Athena-minimum_change.csv'
 assert not errors,errors
 print('Desktop: 60 records, filters, variants, severity, compare, pagination, copy, CSV; no JS errors')
 page=b.new_page(viewport={'width':390,'height':844});page.set_content(p.read_text());page.wait_for_selector('.card'); assert page.evaluate('document.documentElement.scrollWidth<=innerWidth'); print('Mobile: 390px no horizontal overflow')
 # verify against known native R output supplied earlier
 actual=page.evaluate("byName.Athena.variants.minimum_change.map(c=>simulate(c,'deutan',10))")
 print('Athena deutan 100%',actual); assert actual==['#404553','#848894','#B4B3B1','#766E46','#B2A983','#B7A64E']
 b.close()
