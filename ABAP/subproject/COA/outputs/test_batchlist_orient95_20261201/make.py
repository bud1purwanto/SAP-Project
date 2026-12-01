import openpyxl, sys
from openpyxl.styles import Font, Alignment, Border, Side
from openpyxl.utils import get_column_letter as L
P={'S':12,'M':18,'L':24}
cases={
 'A_DOMG_DEV_sekarang':[('HU Number','M'),('Type','S'),('Roll Number','L'),('Width','M'),('Length','M'),('Weight Per Roll','M')],
 'B_DOMG_mapping_Mas':[('HU Number','M'),('Type','S'),('Roll Number','L'),('Width (mm)','S'),('Length (m)','S'),('Weight (kg)','S')],
 'C_DOMG_bawaan_baru':[('HU Number','S'),('Type','S'),('Roll Number','L'),('Width','S'),('Length','S'),('Weight Per Roll','S')],
}
hdr=[('Customer','VODA INDONESIA, PT.'),('Delivery Number','85000699'),('Product','KZMB-12'),('Quantity','5,292.00 kg'),('Width','1050 mm')]
thin=Side(style='thin'); B=Border(left=thin,right=thin,top=thin,bottom=thin)
for name,cols in cases.items():
    wb=openpyxl.Workbook(); ws=wb.active; ws.title='Batch List'
    n=len(cols); W=sum(P[s] for _,s in cols)
    ws.cell(1,1,'Batch List').font=Font(size=16,bold=True); ws.merge_cells(start_row=1,start_column=1,end_row=1,end_column=n)
    ws.cell(1,1).alignment=Alignment(horizontal='center')
    r=3; lbl=0
    for k,v in hdr:
        ws.cell(r,1,k).font=Font(bold=True); ws.cell(r,2,': '+v); ws.merge_cells(start_row=r,start_column=2,end_row=r,end_column=n); lbl=max(lbl,len(k)); r+=1
    tr=r+1
    for i,(lab,s) in enumerate(cols,1):
        c=ws.cell(tr,i,lab); c.font=Font(bold=True); c.alignment=Alignment(horizontal='center',vertical='center',wrap_text=True); c.border=B
        w=P[s]*(120/W if W>120 else 1); ws.column_dimensions[L(i)].width=w
    if ws.column_dimensions['A'].width < lbl+2: ws.column_dimensions['A'].width=lbl+2
    for j in range(25):
        row=['60000362%02d'%(j//5),'KZMB-12','2 ACL 013 215 9K 01 01 06 %02d'%(j+1),'1050','12000','211.68']
        for i,v in enumerate(row,1):
            c=ws.cell(tr+1+j,i,v); c.alignment=Alignment(horizontal='center',vertical='center'); c.border=B
    ps=ws.page_setup; ps.paperSize=9; ps.orientation='landscape' if W>95 else 'portrait'
    ws.sheet_properties.pageSetUpPr.fitToPage=True; ps.fitToWidth=1; ps.fitToHeight=0
    m=ws.page_margins; m.left=m.right=0.25; m.top=m.bottom=0.5; m.header=m.footer=0.25
    ws.print_options.horizontalCentered=True
    ws.print_area=f'A1:{L(n)}{tr+25}'
    wb.save(f'{sys.argv[1]}/{name}.xlsx'); print(name,'poin',W,'->',ps.orientation)
