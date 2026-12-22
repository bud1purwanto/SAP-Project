import zipfile,re,sys,shutil
f=sys.argv[1]; z=zipfile.ZipFile(f); d=[(i,z.read(i)) for i in z.namelist()]; z.close()
F=[('Roboto','regular'),('Roboto','bold'),('Montserrat','regular'),('Montserrat','bold')]
out=[]
for n,b in d:
    if n=='[Content_Types].xml' and b'fntdata' not in b:
        b=re.sub(rb'(<Types[^>]*>)',rb'\1<Default Extension="fntdata" ContentType="application/x-fontdata"/>',b,count=1)
    if n=='ppt/_rels/presentation.xml.rels':
        b=b.replace(b'</Relationships>',''.join(f'<Relationship Id="rIdF{i}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/font" Target="fonts/{a}-{w}.fntdata"/>' for i,(a,w) in enumerate(F)).encode()+b'</Relationships>')
    if n=='ppt/presentation.xml':
        x='<p:embeddedFontLst><p:embeddedFont><p:font typeface="Roboto"/><p:regular r:id="rIdF0"/><p:bold r:id="rIdF1"/></p:embeddedFont><p:embeddedFont><p:font typeface="Montserrat"/><p:regular r:id="rIdF2"/><p:bold r:id="rIdF3"/></p:embeddedFont></p:embeddedFontLst>'
        b,k=re.subn(rb'(<p:notesSz[^>]*/>)',lambda m:m.group(1)+x.encode(),b,count=1); assert k
    if n=='ppt/presentation.xml' and b'embedTrueTypeFonts' not in b:
        b=b.replace(b'<p:presentation ',b'<p:presentation embedTrueTypeFonts="1" ',1)
    out.append((n,b))
with zipfile.ZipFile(f,'w',zipfile.ZIP_DEFLATED) as z:
    for n,b in out: z.writestr(n,b)
    for a,w in F: z.write(f'tpl/fonts/{a}-{w}.fntdata',f'ppt/fonts/{a}-{w}.fntdata')
