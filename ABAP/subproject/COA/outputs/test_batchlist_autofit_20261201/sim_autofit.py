# Simulasi Batch List setelah patch AutoFit (lebar ~ panjang isi + 1 sebagai pendekatan AutoFit Excel)
import openpyxl, sys
from openpyxl.styles import Font, Alignment, Border, Side
from openpyxl.utils import get_column_letter as L
out=sys.argv[1]
thin=Side(style='thin'); B=Border(left=thin,right=thin,top=thin,bottom=thin)
hdr=[('Customer','SARIGUNA PRIMATIRTA, PT.'),('Delivery Number','85006272'),('Product','MZOB-50'),('Quantity','11,029.20 kg'),('Width','1,010 mm')]
cols=['HU Number','Type','Roll Number','Width','Length','Weight Per Roll']
rows=[]
for i in range(14): rows.append(['6000036487','MZOB-50','G EAS 076 004 9K %02d %02d'%(i//2+1,i%2+1),'1010','12000','551.46'])
for i in range(6): rows.append(['6000036488','MZOB-50','V EAS 086 002 9K %02d %02d'%(i//2+1,i%2+1),'1010','8000','367.64'])
n=len(cols); wb=openpyxl.Workbook(); ws=wb.active; ws.title='Batch List'
tr=len(hdr)+4
ws.cell(1,1,'Batch List').font=Font(size=16,bold=True); ws.merge_cells(start_row=1,start_column=1,end_row=1,end_column=n); ws.cell(1,1).alignment=Alignment(horizontal='center')
W=[]
for c,lab in enumerate(cols,1):
    x=ws.cell(tr,c,lab); x.font=Font(bold=True); x.alignment=Alignment(horizontal='center',vertical='center',wrap_text=True); x.border=B
    fit=max(len(r[c-1]) for r in rows)+1+2; lw=max(len(w) for w in lab.split())+3
    W.append(max(fit,lw,6))
for c,w in enumerate(W,1): ws.column_dimensions[L(c)].width=w
need=max(len(k) for k,_ in hdr)+2; k=0; s=0
while k<n-1 and s<need: k+=1; s+=W[k-1]
for i,(a,v) in enumerate(hdr):
    r=3+i; ws.cell(r,1,a).font=Font(bold=True)
    if k>1: ws.merge_cells(start_row=r,start_column=1,end_row=r,end_column=k)
    ws.cell(r,k+1,': '+v)
    if k+1<n: ws.merge_cells(start_row=r,start_column=k+1,end_row=r,end_column=n)
for j,row in enumerate(rows):
    for c,v in enumerate(row,1):
        x=ws.cell(tr+1+j,c,v); x.alignment=Alignment(horizontal='center',vertical='center'); x.border=B
pt=sum((int(w*7+5))*0.75 for w in W)
ps=ws.page_setup; ps.paperSize=9; ps.orientation='landscape' if pt>559 else 'portrait'
ws.sheet_properties.pageSetUpPr.fitToPage=True; ps.fitToWidth=1; ps.fitToHeight=0
m=ws.page_margins; m.left=m.right=0.25; m.top=m.bottom=0.5; ws.print_options.horizontalCentered=True
ws.print_area=f'A1:{L(n)}{tr+len(rows)}'
wb.save(out+'/DO_85006272_autofit_sim.xlsx'); print('lebar',W,'label span A..',L(k),'total pt',round(pt),'->',ps.orientation)
