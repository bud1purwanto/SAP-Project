"""Build a workbook from the SAP GUI 121 test manifest and mapping evidence."""
from collections import Counter
from datetime import datetime
from pathlib import Path
import json

from openpyxl import Workbook, load_workbook
from openpyxl.drawing.image import Image
from openpyxl.styles import Alignment, Font, PatternFill
from openpyxl.utils import get_column_letter

outputs = Path(__file__).resolve().parents[1] / 'outputs'
evidence = outputs / 'gui_121_regresi_shift_20261216'
output = outputs / 'Laporan_GUI_121_Before_After_Cutover_Shift_2027.xlsx'
manifest = json.loads((evidence / 'cases.json').read_text())
mapping = json.loads((evidence / 'data_mapping.json').read_text())
coverage = json.loads((evidence / 'mapping_coverage.json').read_text())
project = json.loads((evidence / 'project47.json').read_text())
seed = json.loads((evidence / 'zgroup_tte_fixture_verified.json').read_text())['after']
samples = json.loads((evidence / 'sample_sources.json').read_text())
navy = '17365D'
blue = '0E6B87'
ink = '20354A'
grey = 'E8EFF5'
white = 'FFFFFF'
status_colors = {'PASS': 'D9EEDC', 'PARTIAL': 'FFF0C6', 'BLOCKED': 'FADDD6',
                 'SMOKE': 'DAEAF4', 'NOT RUN': 'F0ECEB', 'WARN': 'FFF0C6'}
book = Workbook()
summary = book.active
summary.title = 'Ringkasan'


def base(sheet, title, subtitle, widths):
    sheet.sheet_view.showGridLines = False
    sheet.sheet_view.zoomScale = 85
    sheet.sheet_properties.pageSetUpPr.fitToPage = True
    sheet.page_setup.orientation = 'landscape'
    sheet.page_setup.fitToWidth = 1
    sheet.page_setup.fitToHeight = 0
    for col, width in enumerate(widths, 1):
        sheet.column_dimensions[get_column_letter(col)].width = width
    span(sheet, 1, title, len(widths), navy, white, 16, 32)
    span(sheet, 2, subtitle, len(widths), grey, ink, 11, 31)
    sheet.freeze_panes = 'A5'


def span(sheet, row, value, cols, fill, color, size, height):
    sheet.merge_cells(start_row=row, start_column=1, end_row=row, end_column=cols)
    cell = sheet.cell(row, 1, value)
    cell.fill = PatternFill('solid', fgColor=fill)
    cell.font = Font(name='Calibri', size=size, color=color, bold=True)
    cell.alignment = Alignment(vertical='center', wrap_text=True, indent=1)
    sheet.row_dimensions[row].height = height


def link(cell, sheet_name):
    cell.hyperlink = f"#'{sheet_name}'!A1"
    cell.font = Font(name='Calibri', color=blue, bold=True, underline='single')


def headers(sheet, row, values):
    for col, value in enumerate(values, 1):
        cell = sheet.cell(row, col, value)
        cell.fill = PatternFill('solid', fgColor=blue)
        cell.font = Font(name='Calibri', bold=True, color=white)
        cell.alignment = Alignment(vertical='center', wrap_text=True)
    sheet.row_dimensions[row].height = 23


def line(sheet, row, values, height=26):
    for col, value in enumerate(values, 1):
        cell = sheet.cell(row, col, value)
        color = status_colors.get(value, white if row % 2 else 'F1F6FA') if isinstance(value, str) else white
        cell.fill = PatternFill('solid', fgColor=color)
        cell.font = Font(name='Calibri', size=11, color=ink, bold=value in status_colors if isinstance(value, str) else False)
        cell.alignment = Alignment(vertical='center', wrap_text=True)
    sheet.row_dimensions[row].height = height


def picture(sheet, row, shot, cols):
    file = evidence / f"{shot['file']}.png"
    if not file.is_file():
        raise FileNotFoundError(file)
    span(sheet, row, shot['caption'], cols, grey, ink, 11, 20)
    pic = Image(file)
    width = min(pic.width, 1310)
    pic.height = round(pic.height * width / pic.width)
    pic.width = width
    sheet.add_image(pic, f'A{row + 1}')
    count = (pic.height + 19) // 20
    for offset in range(1, count + 1):
        sheet.row_dimensions[row + offset].height = 15
    return row + count + 2


subtitle = 'Sandbox New Company · client 130 · PCR :121 · cutover 31 Des 2026 pukul 23:00:00'
base(summary, 'Hasil uji SAP GUI | Shift Produksi 2027', subtitle, [24, 21, 35, 35, 65])
span(summary, 3, 'Sumber cakupan · Dampak Shift Produksi IT rev2 dan ABAP Git project 47. Varian tambahan ditandai pada ringkasan.', 5, white, ink, 11, 26)
statuses = Counter(c['status'] for c in manifest)
span(summary, 4, 'Hasil per T-code · ' + '  |  '.join(f'{k} {v}' for k,v in statuses.items()), 5, grey, ink, 11, 25)
headers(summary, 6, ['T-code', 'Status GUI', 'Before cutover', 'After cutover', 'Ringkasan hasil'])
for row, case in enumerate(manifest, 7):
    line(summary, row, [case['tcode'], case['status'], case['before'][0], case['after'][0], case['summary']], 38)
    link(summary.cell(row, 1), case['tcode'])
summary.auto_filter.ref = f'A6:E{6 + len(manifest)}'
row = 8 + len(manifest)
for key, detail in [
    ('Basis data', 'Interval ZTMAP_SHIFT, validasi 936 tanggal, contoh fixture, dan roster mentah dapat ditelusuri di sheet bukti data.'),
    ('Project 47', 'Daftar 12 objek dari ABAP Git dan T-code yang terdaftar.'),
    ('Varian ZPP060', 'Pemetaan TSTC dan status cakupan alias sandbox.'),
    ('Hasil RFC', 'Uji teknis tambahan pada FORM, termasuk detik cutover. Kolom teknis dibedakan dari hasil GUI.'),
]:
    line(summary, row, [key, '', '', '', detail], 32)
    link(summary.cell(row, 1), key)
    row += 1
span(summary,row,'PASS = keluaran terlihat dan sesuai | PARTIAL = jalur GUI berjalan, sebagian output belum terlihat | BLOCKED = batas landscape / T-code | SMOKE = akses layar.',5,grey,ink,11,29)
span(summary,row+1,'Transaksi persis pada detik cutover tidak ditemukan pada sampel sandbox. Hasil batas detik berasal dari uji FORM melalui RFC. Jalur bisnis diuji dalam mode tampilan atau preview.',5,white,ink,11,32)

for case in manifest:
    sheet = book.create_sheet(case['tcode'])
    base(sheet, case['tcode'] + ' | SAP GUI', subtitle, [24, 23, 35, 37, 47, 34])
    sheet.cell(3, 1, '‹ Ringkasan')
    link(sheet['A3'], 'Ringkasan')
    span(sheet, 4, case['program'], 6, grey, ink, 11, 24)
    headers(sheet, 5, ['Periode', 'Status', 'Fixture', 'Ekspektasi', 'Hasil aktual', 'Acuan'])
    for row, key, name in [(6,'before','Before cutover'), (7,'after','After cutover')]:
        fixture, expected, actual, reference, status = case[key]
        line(sheet, row, [name,status,fixture,expected,actual,reference], 62)
    sheet.freeze_panes = 'A6'
    cursor=10
    for shot in case['shots']:
        cursor=picture(sheet,cursor,shot,6)

rules=book.create_sheet('Basis data')
base(rules,'Mapping shift dan roster Group',subtitle,[25,23,23,26,32,47])
headers(rules,4,['COUNTER','Jam masuk','Jam akhir inklusif','Label','Tanggal produksi','Sumber'])
for row,m in enumerate(sorted(mapping['map'],key=lambda r:r['START_TIME']),5):
    a=m['START_TIME']
    fmt=lambda s: ':'.join((s[:2],s[2:4],s[4:]))
    line(rules,row,[int(m['COUNTER']),fmt(a),fmt(m['END_TIME']),{'1':'I','2':'II','3':'III'}[m['COUNTER']],'Hari berikutnya khusus slitting' if a=='230000' else 'Hari kalender','ZTMAP_SHIFT / sandbox-new'],34)
headers(rules,11,['Pemeriksaan','Nilai','Cakupan','Status','Sumber','Catatan'])
metrics=[('Celah mapping shift','mapping_uncovered_seconds'),('Overlap mapping shift','mapping_overlap_seconds'),('Celah roster baru','roster_uncovered_seconds'),('Overlap roster baru','roster_overlap_seconds'),('Interval roster invalid','roster_invalid_intervals'),('Group 23:00 dan 00:00 berbeda','roster_night_to_early_mismatch')]
for row,(label,key) in enumerate(metrics,12):
    value=coverage['summary'][key]
    line(rules,row,[label,value,'Per detik' if key.endswith('_seconds') else 'Per interval atau malam','PASS' if value==0 else 'WARN','Baca tabel SAP','31 Des 2026 23:00 s/d 23 Jul 2029 untuk roster'],30)
for row,(sheet_name,detail) in enumerate([
    ('Cakupan roster','Seluruh hari yang diperiksa pada periode aturan baru.'),
    ('Roster mentah','Seluruh roster sejak Des 2026 + tanggal historis yang dipakai sampel.'),
    ('Fixture','Dokumen material, PO, jam pencatatan dan konfirmasi yang ditelusuri.')
],20):
    line(rules,row,[sheet_name,'','','','',detail],31)
    link(rules.cell(row,1),sheet_name)

roster_daily=book.create_sheet('Cakupan roster')
base(roster_daily,'Cakupan roster Group per tanggal','Baris 23:00–00:00 berakhir pada tengah malam dan masuk tanggal kalender sesuai roster.',[18,18,18,18,20,20,20,21])
headers(roster_daily,4,['Tanggal','Interval','Celah (detik)','Overlap (detik)','Interval invalid','Group 23:00','Group besok 00:00','Kesinambungan'])
for row, data in enumerate(coverage['days'],5):
    line(roster_daily,row,[datetime.strptime(data[0],'%Y%m%d').date(),*data[1:]],17)
    roster_daily.cell(row,1).number_format='dd.mm.yyyy'
roster_daily.auto_filter.ref=roster_daily.dimensions.replace('A1','A4')

roster=book.create_sheet('Roster mentah')
base(roster,'Data ZGROUP sandbox','Sampel dummy ditandai. Jam pulang 00:00 pada baris 23:00 bermakna akhir hari.',[20,18,18,16,29,43])
headers(roster,4,['Tanggal kalender','Jam masuk','Jam pulang','Group','Jenis jadwal','Asal data'])
raw={(r['ZZTANGGAL'],r['ZZJAM_MASUK'],r['ZZJAM_KELUAR'],r['ZZGROUP']):r for r in mapping['group']+samples['grp']+seed}
dummy={'20251101','20261201','20261202','20261222','20261230','20261231'}
for row, (dt,a,b,g) in enumerate(sorted(raw),5):
    kind='Baru' if dt>'20261231' or (dt=='20261231' and a>='230000') else 'Lama'
    data=[datetime.strptime(dt,'%Y%m%d').date(),fmt(a),fmt(b),g,kind,'Data uji sandbox' if dt in dummy or kind=='Baru' else 'Roster historis sandbox']
    line(roster,row,data,17)
    roster.cell(row,1).number_format='dd.mm.yyyy'
roster.auto_filter.ref=roster.dimensions.replace('A1','A4')

fixture=book.create_sheet('Fixture')
base(fixture,'Acuan transaksi uji','MKPF/MSEG (tanggal posting dan pencatatan) dan AFRU (selesai konfirmasi).',[20,21,21,18,20,20,25])
headers(fixture,4,['Dokumen','PO','Tanggal posting','Tanggal pencatatan','Jam pencatatan','Plant','Movement / Resource'])
row=5
for doc in samples['docs']:
    for m in doc['items']:
        for h in doc['header']:
            if 'MJAHR' in m and m['MJAHR']!=h['MJAHR']:
                continue
            line(fixture,row,[h['MBLNR'],m['AUFNR'],h['BUDAT'],h['CPUDT'],fmt(h['CPUTM']),m['WERKS'],f"{m['BWART']} · {m['WEMPF']}"],21)
            row+=1
headers(fixture,row+1,['Dokumen','PO','IEDD','IEDZ','STOKZ','STZHL','Sumber'])
row+=2
for r in json.loads((evidence/'fixture_checks.json').read_text())['afru']:
    if not r['LTXA1'].isdigit():
        continue
    line(fixture,row,[r['LTXA1'],r['AUFNR'],r['IEDD'],fmt(r['IEDZ']),r['STOKZ'],r['STZHL'],'AFRU'],19)
    row+=1

objs=book.create_sheet('Project 47')
base(objs,'Objek ABAP Git project 47',project['name']+' · '+project['sandbox_name'],[34,46,32,40])
headers(objs,4,['T-code','Objek','Tipe','Cakupan'])
for row,obj in enumerate(project['objects'],5):
    line(objs,row,[obj['tcode'],obj['program_name'],obj['object_type'],'Terdaftar langsung pada project'],25)
    link(objs.cell(row,1),obj['tcode'])
for row,tcode in enumerate(['ZPP016A','ZPP016NN'],18):
    line(objs,row,[tcode,'ZPPR_SLITTING_REKAP_PC_V2','Varian','Tercantum di deskripsi project dan Excel'],25)
    link(objs.cell(row,1),tcode)

aliases=book.create_sheet('Varian ZPP060')
base(aliases,'Inventaris T-code keluarga ZPP060','Sumber TSTC sandbox; T-code yang memiliki bukti akses tersendiri ditautkan.',[25,47,27,68])
headers(aliases,4,['T-code','Program langsung','Status','Catatan'])
case_by_name={c['tcode']:c for c in manifest}
for row,r in enumerate(mapping['tc'],5):
    t=r['TCODE']
    item=case_by_name.get(t)
    line(aliases,row,[t,r['PGMNA'],item['status'] if item else 'NOT RUN',item['summary'] if item else 'Eksekusi fungsional menggunakan T-code utama program yang terdaftar.'],35)
    if item: link(aliases.cell(row,1),t)

rfc=book.create_sheet('Hasil RFC')
base(rfc,'Uji teknis pelengkap', 'Uji FORM secara baca saja. Hasil layar dan status export SQL tetap dicatat di sheet T-code.',[24,44,48,28,28,20])
headers(rfc,4,['Kasus / area','Objek','Skenario','Ekspektasi','Aktual','Status'])
row=5
for r in json.loads((evidence/'rfc_slitting.json').read_text()):
    line(rfc,row,[r['id'],r['obj'],r['scen'],r['exp'],r['act'],r['status']],28)
    row+=1
for file,key in [('rfc_jr.json','JR'),('rfc_label_group.json','Label & Group')]:
    samples_rfc=json.loads((evidence/file).read_text())
    for program in sorted({x['prog'] for x in samples_rfc}):
        rr=[x for x in samples_rfc if x['prog']==program]
        if key=='JR':
            count=len(rr)
            fail=sum(x['status']!='PASS' for x in rr)
        else:
            count=sum(x['cases'] for x in rr)
            fail=sum(x['fail'] for x in rr)
        line(rfc,row,[key,program,f'{count:,} titik uji',0,fail,'PASS' if fail==0 else 'WARN'],24)
        row+=1
book.active=0
book.save(output)
check=load_workbook(output)
assert all(c['tcode'] in check.sheetnames for c in manifest)
assert sum(len(s._images) for s in check.worksheets)==sum(len(c['shots']) for c in manifest)
print(f'{output}: {len(check.sheetnames)} sheets, {sum(len(s._images) for s in check.worksheets)} images')
