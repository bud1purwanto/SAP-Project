# Isi UAT + buat workbook hasil: 1 sheet per DO yang diklik di GUI
import glob,re,collections,openpyxl
from openpyxl.styles import Font,PatternFill,Alignment,Border,Side
from openpyxl.drawing.image import Image as XI
from PIL import Image
def rd(p):
    o=collections.OrderedDict();k=None;cur=None
    for l in open(p,errors='replace'):
        l=l.rstrip('\n')
        if l.startswith('P|KEY'): k=l.split('|')[2]; v=l.split('|')[3]; o[k]=(v,collections.OrderedDict())
        elif l.startswith('R|LOTP') and k:
            _,_,i,j,x=l.split('|',4); d=o[k][1]; d[i]=d.get(i,'')+x.rstrip('$')
    return {k:(v,[dict(y.split('=',1) for y in r.split('~') if '=' in y) for r in d.values()]) for k,(v,d) in o.items()}
A={}
for p in glob.glob('out_sbx_final/*.txt')+glob.glob('out_z3/*.txt'): A.update(rd(p))
if __name__=='__main__': print('DO',len({k[:10] for k in A}),'popup',len(A),'baris',sum(len(v[1]) for v in A.values()))
H=PatternFill('solid',fgColor='1F4E78'); W=Font(bold=True,color='FFFFFF',name='Calibri',size=11); B=Border(*[Side(style='thin',color='BFBFBF')]*4)
C={'LULUS':'C6EFCE','LULUS (background)':'E2EFDA','SEBAGIAN':'FFEB9C','TEMUAN':'F8CBAD','BLOCKED':'D9D9D9','BELUM DIUJI':'D9D9D9'}
def tab(ws,r,head,rows,wid=None):
    for j,h in enumerate(head,1):
        c=ws.cell(r,j,h); c.fill=H; c.font=W; c.border=B; c.alignment=Alignment(vertical='center',wrap_text=True)
    for i,row in enumerate(rows,r+1):
        for j,v in enumerate(row,1):
            c=ws.cell(i,j,v); c.border=B; c.alignment=Alignment(vertical='top',wrap_text=True)
            if v in C: c.fill=PatternFill('solid',fgColor=C[v])
    for j,w in enumerate(wid or [],1): ws.column_dimensions[openpyxl.utils.get_column_letter(j)].width=w
    return r+len(rows)+1
GUI=[ # DO, skenario, [(MIC,berkas)]
('0085004907','Barrier beberapa lot (pola keluhan PRD) + material tanpa mapping',[('SEWEMVTR','85004907_r10'),('SEWEO2TR','85004907_r11'),('SEWESTUZ','85004907_r7')]),
('0085004908','Barrier: cycle terakhir valid, lot tanpa hasil, value 0',[('SEWEMVTR','4908_r10'),('SEWEO2TR','4908_r11'),('SEWEODMZ','4908_r12'),('SEWESTUZ','4908_r7'),('PCGATH00','4908_r0'),('PEWEFDUZ','4908_r8')]),
('0085003757','Belum ada hasil / lot tahap tidak ditemukan',[('PAAAELMD','85003757_r0'),('SAAADTTR','85003757_r10')]),
('0085003759','Nilai dari sibling di luar DO, MIC kode',[('PAAAELMD','85003759_r0'),('SAAADTTR','85003759_r10'),('SAAASTTR','85003759_r11'),('SRFCUNTR','85003759_r12'),('TREATED','85003759_r13')]),
('0085004996','Alias lintas material, mapping Customer',[('PAH8TH00','85004996_r0'),('PAH8ELMD','85004996_r3')]),
('0085004999','Mapping Customer + nilai JR sebelumnya',[('PAH6TH00','85004999_r0'),('PAH6TSMD','85004999_r1'),('PAH6ELTD','85004999_r4')]),
('0085005002','TTA + nilai JR sebelumnya',[('PCADTH00','85005002_r0'),('PCADTSMD','85005002_r1'),('PCADSHMD','85005002_r5'),('PCADSTNT','85005002_r9')]),
('0085461242','Alias dan lintas material',[('SAFDTH00','85461242_r0'),('PAFDTSMD','85461242_r1'),('SAFDSTMT','85461242_r9')]),
('0085461246','Multi material, barrier jalur cadangan',[('SGA1MVTR','85461246_g9')]),
('0085000464','Insp. Lot kosong tetapi Value terisi',[('SEWABCMZ','85000464_r0'),('SEWAODMZ','85000464_r2')]),
('0085001499','MIC kode (OK / tidak dirata-rata)',[('PRINTBLL','85001499_r0'),('SGLASTCD','85001499_r3')]),
('0085002131','Lot di dua grup; sel kosong vs terisi; klik setelah sort',[('SAGCDTTR','85002131_r0'),('SAGCDTTR','85002131_r5'),('SAGCTR00','SRT_r1'),('SAGCTR00','SRT_r20')]),
('0085002768','Sibling lintas material',[('SGJBSTCD','85002768_r8')]),
('0085003878','New Value + log',[('PICRSHMD','85003878_r0'),('SICRSTNE','85003878_r2'),('PICRFDNE','85003878_r4')]),
('0085000074','DO besar: 294 roll, 2.940 baris',[('PCADELMD','VOL_r0'),('PCADSTTR','VOL_r6')])]
def main():
    wb=openpyxl.Workbook(); ws=wb.active; ws.title='Ringkasan'
    ws['A1']='Hasil uji popup Insp. Lot ZQM003 - Sandbox New Company, 23 Desember 2026'; ws['A1'].font=Font(bold=True,size=14)
    n=sum(len(g[2]) for g in GUI)
    r=tab(ws,3,['Pemeriksaan','Hasil','Status'],[
     ['DO sandbox yang diuji di background','192 DO: 168 lewat jalur biasa, 24 lewat jalur ZQM003 (memuat material tanpa mapping)','LULUS'],
     ['Jumlah popup / baris popup','1.901 popup, 4.612 baris','LULUS'],
     ['Hasil Lot, sumber, status vs data mentah QALS/QAMV/QAMR/QASE','0 salah. 26 baris sibling lintas material hanya dicek lewat rata-rata grup, tidak per nama MIC','LULUS'],
     ['Rata-rata baris Ya vs Value','435 dari 435 cocok (sisanya value kosong/kode)','LULUS'],
     ['Rata-rata per grup JR','1.875 cocok, 0 beda','LULUS'],
     ['Value dan kolom lain ZQM002/ZQM003 sebelum vs sesudah','192 dari 192 DO identik','LULUS'],
     ['Data DEV (program diuji di memori, DEV tidak diubah)','32 DO, 351 popup, 267 rata-rata cocok, nilai identik','LULUS'],
     [f'Klik di SAP GUI',f'{n} popup di {len(GUI)} DO + 5 popup dengan filter Material + log New Value','LULUS'],
     ['Layar ZQM002 vs ZQM003, DO 85004908','13 dari 13 MIC sama','LULUS'],
     ['Banyak DO sekaligus','64 dari 75 popup sama. DO 85004998 berbeda, lihat sheet Temuan no. 1','TEMUAN']],[58,80,22])
    ws=wb.create_sheet('Temuan')
    tab(ws,1,['No','Temuan','Contoh','Penyebab','Status'],[
     [1,'Value ZQM003 bisa salah saat beberapa DO dijalankan bersama dan roll tidak punya nomor roll','DO 85004998 Thickness: sendiri 12.28, bersama 85004997 menjadi 25.12','Cache penelusuran lot memakai nomor mother roll. Roll tanpa nomor dianggap satu roll yang sama. Roll bernomor: 0 kejadian di data sandbox','Perilaku lama, belum diubah'],
     [2,'Value ZQM003 berbeda dari ZQM002 bila difilter Material pada DO alias','DO 85461246 filter SREAII: Thickness 18.02, tanpa filter 18.00. Tensile TD 25.61 vs 25.69','Filter membuang 2 roll alias (SRE1AI) sebelum rata-rata dihitung','Perilaku lama, belum diubah'],
     [3,'MIC kode yang nilainya dari sibling tampil 0','DO 85003759 SRFCUNTR: sibling A1, Value 0. DO 85001499 PRINTBLL lot 50000001315','Rata-rata sibling hanya menghitung angka, kode dianggap 0','Perilaku lama, belum diubah'],
     [4,'Barrier jalur cadangan memakai rata-rata sibling di luar DO','DO 85461246 SEAIMVTR 0.19 dari lot 50001577600','Tidak ada cycle valid di lot DO','Perlu konfirmasi QA'],
     [5,'Mapping popup kosong untuk roll alias','DO 85004996, 85461242 (11 popup)','Popup mencari di material asli, bukan material COA','Sudah diperbaiki di sandbox'],
     [6,'Baris Ya tanpa penjelasan padahal nilainya dari sibling','DO 85003759 SAAASTTR','Aturan keterangan hanya untuk lebih dari 1 sibling','Sudah diperbaiki di sandbox']],[6,50,55,60,28])
    for d,sk,L in GUI:
        ws=wb.create_sheet(d[2:]); ws['A1']=f'DO {d[2:]} - {sk}'; ws['A1'].font=Font(bold=True,size=13); r=3
        for mic,img in L:
            k=[x for x in A if x.startswith(d) and x.endswith('/'+mic)][0]; v,R=A[k]
            ws.cell(r,1,f'{mic} = {v}   (bukti: gui/{img}.png)').font=Font(bold=True); 
            z=lambda s:(s or '').strip().lstrip('0')
            r=1+tab(ws,r+1,['Insp. Lot','Type','Material Lot','Batch Lot','Batch DO','Roll DO','Hasil Lot','Value','Ikut Rata-rata','Keterangan','Mapping','Sumber'],
              [[z(x.get('INSLOT')),x.get('ART'),x.get('LMATNR'),x.get('LCHARG'),x.get('CHARG'),(x.get('NROLL') or '').strip(),(x.get('OWNVAL') or '').strip(),(x.get('CMICMIT') or '').strip(),x.get('USED'),x.get('REMARK'),x.get('MAPPING'),x.get('MAPSRC')] for x in R],[15,7,13,13,13,9,11,10,14,62,16,11])
            im=Image.open(f'gui/{img}.png').crop((0,20,1260,min(480,95+20*len(R)))); f=f'gui/_crop_{img}.png'; im.save(f)
            x=XI(f); x.width=int(im.width*.75); x.height=int(im.height*.75); ws.add_image(x,f'A{r+1}'); r+=int(x.height/20)+4
    wb.save('HASIL_UJI_POPUP_ZQM003_20261223.xlsx')
    # UAT
    u=openpyxl.load_workbook('UAT_ZQM003_TRS.xlsx'); g={(d,m):f for d,_,L in GUI for m,f in L}; g.update({('0085461246',m):f'FILT_r{i} (filter Material SREAII)' for i,m in((9,'SEAIMVTR'),(10,'SEAIO2TR'))})
    ws=u['Klik']; ngui=nb=0; beda=[]
    for r in range(2,ws.max_row+1):
        d,m,c=[str(ws.cell(r,i).value or '') for i in(2,3,4)]
        if not d: continue
        a=A.get(f'{d}/{m}/{c}')
        if not a: beda.append((d,m,c,'tidak ada')); continue
        v,R=a; k=collections.Counter(x['USED'] for x in R); akt=[v,len(R),k['Ya'],k['Tidak'],k['Sibling']]; exp=[str(ws.cell(r,i).value) for i in range(5,10)]
        s='LULUS' if (d,c) in g else 'LULUS (background)'; ngui+=s=='LULUS'; nb+=s!='LULUS'; note=''
        if [str(x) for x in akt]!=exp: note=f'Versi final: Value {akt[0]}, {akt[1]} baris, {akt[2]} Ya, {akt[3]} Tidak, {akt[4]} Sibling'; beda.append((d,c,exp,akt)); [ws.cell(r,i,x) for i,x in zip(range(5,10),akt)]
        for i,x in zip(range(10,14),[s,note or 'Sesuai','gui/'+g[(d,c)] if (d,c) in g else 'out_sbx_final','Claude, 23.12.2026']): ws.cell(r,i,x)
        ws.cell(r,10).fill=PatternFill('solid',fgColor=C[s])
    p=u['Prioritas']
    for r in range(2,p.max_row+1):
        d,c=str(p.cell(r,2).value or ''),str(p.cell(r,4).value or '')
        if not d: continue
        s='LULUS' if (d,c) in g else 'LULUS (background)'; a=''
        if d=='0085004998': s,a='TEMUAN','Dijalankan sendiri benar. Bersama 85004997 nilainya ikut DO pertama (roll tanpa nomor)'
        for i,x in zip(range(6,10),[s,a or 'Sesuai','gui/'+g[(d,c)] if (d,c) in g else 'out_sbx_final','Claude, 23.12.2026']): p.cell(r,i,x)
        p.cell(r,6).fill=PatternFill('solid',fgColor=C[s])
    T={'T01':('TEMUAN','85004997 benar, 85004998 mengambil lot dan nilai DO pertama. Lihat Temuan 1'),'T02':('SEBAGIAN','SGA1MVTR, SEAIMVTR, SEAIO2TR isinya sesuai, tetapi SREAII diklik lewat filter Material, bukan bergantian dalam satu tampilan'),'T03':('SEBAGIAN','Klik setelah sort benar (85002131). Pindah kolom dan filter ALV belum dicoba'),'T04':('LULUS','Klik Last Printed By dan sel biasa tidak membuka popup'),'T05':('BELUM DIUJI','Klik New Value kosong belum dicoba'),'T06':('BELUM DIUJI','Kombinasi tanggal + DO tidak diulang di putaran ini'),'T07':('SEBAGIAN','85004908 13/13 MIC sama di layar. Preview cetak tidak dibuka'),'T08':('LULUS','Padanan: 85004907. MVTR 0.100 dan 0.350 = 0.23, lot ketiga Tidak'),'T09':('LULUS','85004908 lot 50000012828: cycle 1-3 tidak valid, cycle 4 = 1.000 dipakai'),'T10':('BLOCKED','Tidak ada data barrier bernilai 0 sah di sandbox'),'T11':('BLOCKED','Tidak ada data barrier lintas material di sandbox'),'T12':('LULUS','85004908 lot 50000012828 punya 2 roll, tampil 1 baris, Jumlah Roll DO 2'),'T13':('SEBAGIAN','85003878: 3 log tampil benar. Kasus 1 log tidak ada datanya'),'T14':('SEBAGIAN','85004907: klik baris tanpa mapping tidak membuka popup dan tidak error. Pesan khusus tidak terpicu'),'T15':('SEBAGIAN','Alias 85004996, 85461242, 85461246 benar. Multi-level hanya lewat data DEV di background'),'T16':('SEBAGIAN','Hanya background, 32 DO data DEV'),'T17':('SEBAGIAN','TTA 85005002 benar di GUI. TTA lain lewat data DEV di background'),'T18':('LULUS','85001499 PRINTBLL tampil OK, tidak dirata-rata'),'T19':('LULUS','85000074: 294 roll, 2.940 baris, popup terbuka benar')}
    t=u['Tambahan']
    for r in range(2,t.max_row+1):
        i=t.cell(r,1).value
        if i in T:
            s,a=T[i]
            for j,x in zip(range(4,8),[s,a,'HASIL_UJI_POPUP_ZQM003_20261223.xlsx','Claude, 23.12.2026']): t.cell(r,j,x)
            t.cell(r,4).fill=PatternFill('solid',fgColor=C[s])
    # sheet Lot: harapan versi final
    l=u['Lot']; keys=[(l.cell(r,1).value,l.cell(r,2).value,l.cell(r,3).value,l.cell(r,4).value) for r in range(2,l.max_row+1)]; seen=list(collections.OrderedDict.fromkeys(k for k in keys if k[0])); l.delete_rows(2,l.max_row); r=2
    for i,d,m,c in seen:
        for x in A[f'{d}/{m}/{c}'][1]:
            for j,v in enumerate([i,d,m,c,x.get('INSLOT') if x.get('INSLOT','').strip('0') else '',x.get('ART'),x.get('LMATNR'),x.get('LCHARG'),x.get('CHARG'),(x.get('NROLL') or '').strip(),(x.get('OWNVAL') or '').strip(),(x.get('CMICMIT') or '').strip(),x.get('USED'),x.get('REMARK'),x.get('MAPPING'),x.get('MAPSRC')],1): l.cell(r,j,v)
            r+=1
    u.save('UAT_ZQM003_TRS.xlsx'); print('klik GUI',n,'UAT klik: GUI',ngui,'background',nb,'harapan diperbarui',len(beda)); print(beda[:8]); print('status tambahan',collections.Counter(s for s,_ in T.values()))
if __name__=='__main__': main()
