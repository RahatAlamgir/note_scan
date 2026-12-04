"""Builds test/fixtures/pptx/sample.pptx by hand (no PowerPoint needed).

It has a master + layout with placeholders, a theme, three visible slides and
one hidden slide. Run:  python scripts/make_sample_pptx.py
"""
import os
import struct
import zlib
import zipfile

NS = ('xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" '
      'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" '
      'xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main"')
REL = 'http://schemas.openxmlformats.org/officeDocument/2006/relationships'
HEAD = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\n'


def png(w, h, rgb):
    raw = b''.join(b'\x00' + bytes(rgb) * w for _ in range(h))
    def chunk(t, d):
        c = struct.pack('>I', len(d)) + t + d
        return c + struct.pack('>I', zlib.crc32(t + d) & 0xffffffff)
    return b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 2, 0, 0, 0)) + chunk(b'IDAT', zlib.compress(raw)) + chunk(b'IEND', b'')


def rels(items):
    body = ''.join(f'<Relationship Id="{i}" Type="{REL}/{t}" Target="{target}"/>' for i, t, target in items)
    return HEAD + f'<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">{body}</Relationships>'


THEME = HEAD + '''<a:theme xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" name="Sample"><a:themeElements>
<a:clrScheme name="Sample"><a:dk1><a:sysClr val="windowText" lastClr="000000"/></a:dk1><a:lt1><a:sysClr val="window" lastClr="FFFFFF"/></a:lt1>
<a:dk2><a:srgbClr val="1F3864"/></a:dk2><a:lt2><a:srgbClr val="E7E6E6"/></a:lt2>
<a:accent1><a:srgbClr val="4472C4"/></a:accent1><a:accent2><a:srgbClr val="ED7D31"/></a:accent2><a:accent3><a:srgbClr val="A5A5A5"/></a:accent3>
<a:accent4><a:srgbClr val="FFC000"/></a:accent4><a:accent5><a:srgbClr val="5B9BD5"/></a:accent5><a:accent6><a:srgbClr val="70AD47"/></a:accent6>
<a:hlink><a:srgbClr val="0563C1"/></a:hlink><a:folHlink><a:srgbClr val="954F72"/></a:folHlink></a:clrScheme>
<a:fontScheme name="Sample"><a:majorFont><a:latin typeface="Calibri Light"/></a:majorFont><a:minorFont><a:latin typeface="Calibri"/></a:minorFont></a:fontScheme>
<a:fmtScheme name="x"/></a:themeElements></a:theme>'''

MASTER = HEAD + f'''<p:sldMaster {NS}><p:cSld><p:bg><p:bgPr><a:solidFill><a:schemeClr val="bg1"/></a:solidFill><a:effectLst/></p:bgPr></p:bg><p:spTree>
<p:nvGrpSpPr><p:cNvPr id="1" name=""/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr><p:grpSpPr/>
<p:sp><p:nvSpPr><p:cNvPr id="2" name="Bar"/><p:cNvSpPr/><p:nvPr/></p:nvSpPr><p:spPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="12192000" cy="228600"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom><a:solidFill><a:schemeClr val="accent1"/></a:solidFill><a:ln><a:noFill/></a:ln></p:spPr></p:sp>
<p:sp><p:nvSpPr><p:cNvPr id="3" name="Title"/><p:cNvSpPr/><p:nvPr><p:ph type="title"/></p:nvPr></p:nvSpPr><p:spPr><a:xfrm><a:off x="838200" y="365125"/><a:ext cx="10515600" cy="1325563"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom></p:spPr><p:txBody><a:bodyPr anchor="ctr"><a:normAutofit/></a:bodyPr><a:lstStyle/><a:p><a:r><a:t>Title</a:t></a:r></a:p></p:txBody></p:sp>
<p:sp><p:nvSpPr><p:cNvPr id="4" name="Body"/><p:cNvSpPr/><p:nvPr><p:ph type="body" idx="1"/></p:nvPr></p:nvSpPr><p:spPr><a:xfrm><a:off x="838200" y="1825625"/><a:ext cx="10515600" cy="4351338"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom></p:spPr><p:txBody><a:bodyPr><a:normAutofit/></a:bodyPr><a:lstStyle/><a:p><a:r><a:t>Text</a:t></a:r></a:p></p:txBody></p:sp>
</p:spTree></p:cSld>
<p:clrMap bg1="lt1" tx1="dk1" bg2="lt2" tx2="dk2" accent1="accent1" accent2="accent2" accent3="accent3" accent4="accent4" accent5="accent5" accent6="accent6" hlink="hlink" folHlink="folHlink"/>
<p:txStyles>
<p:titleStyle><a:lvl1pPr algn="l"><a:lnSpc><a:spcPct val="90000"/></a:lnSpc><a:spcBef><a:spcPct val="0"/></a:spcBef><a:buNone/><a:defRPr sz="4400" b="1"><a:solidFill><a:schemeClr val="tx2"/></a:solidFill><a:latin typeface="+mj-lt"/></a:defRPr></a:lvl1pPr></p:titleStyle>
<p:bodyStyle>
<a:lvl1pPr marL="228600" indent="-228600" algn="l"><a:lnSpc><a:spcPct val="90000"/></a:lnSpc><a:spcBef><a:spcPts val="1000"/></a:spcBef><a:buFont typeface="Arial"/><a:buChar char="&#8226;"/><a:defRPr sz="2800"><a:solidFill><a:schemeClr val="tx1"/></a:solidFill><a:latin typeface="+mn-lt"/></a:defRPr></a:lvl1pPr>
<a:lvl2pPr marL="685800" indent="-228600" algn="l"><a:lnSpc><a:spcPct val="90000"/></a:lnSpc><a:spcBef><a:spcPts val="500"/></a:spcBef><a:buFont typeface="Arial"/><a:buChar char="&#8211;"/><a:defRPr sz="2400"><a:solidFill><a:schemeClr val="tx1"/></a:solidFill></a:defRPr></a:lvl2pPr>
</p:bodyStyle><p:otherStyle><a:lvl1pPr><a:defRPr sz="1800"><a:solidFill><a:schemeClr val="tx1"/></a:solidFill></a:defRPr></a:lvl1pPr></p:otherStyle></p:txStyles></p:sldMaster>'''

LAYOUT = HEAD + f'''<p:sldLayout {NS} type="obj"><p:cSld name="Title and Content"><p:spTree>
<p:nvGrpSpPr><p:cNvPr id="1" name=""/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr><p:grpSpPr/>
<p:sp><p:nvSpPr><p:cNvPr id="2" name="Title"/><p:cNvSpPr/><p:nvPr><p:ph type="title"/></p:nvPr></p:nvSpPr><p:spPr/><p:txBody><a:bodyPr/><a:lstStyle/><a:p><a:r><a:t>t</a:t></a:r></a:p></p:txBody></p:sp>
<p:sp><p:nvSpPr><p:cNvPr id="3" name="Content"/><p:cNvSpPr/><p:nvPr><p:ph idx="1"/></p:nvPr></p:nvSpPr><p:spPr/><p:txBody><a:bodyPr/><a:lstStyle/><a:p><a:r><a:t>t</a:t></a:r></a:p></p:txBody></p:sp>
</p:spTree></p:cSld></p:sldLayout>'''


def sp(id_, name, x, y, w, h, geom, fill, ln, text='', extra_body='', rot=0):
    xf = f'<a:xfrm{f" rot={chr(34)}{rot * 60000}{chr(34)}" if rot else ""}><a:off x="{x}" y="{y}"/><a:ext cx="{w}" cy="{h}"/></a:xfrm>'
    return (f'<p:sp><p:nvSpPr><p:cNvPr id="{id_}" name="{name}"/><p:cNvSpPr/><p:nvPr/></p:nvSpPr><p:spPr>{xf}{geom}{fill}{ln}</p:spPr>'
            f'<p:txBody><a:bodyPr anchor="ctr"{extra_body}/><a:lstStyle/>{text or "<a:p><a:endParaRPr lang=" + chr(34) + "en-US" + chr(34) + "/></a:p>"}</p:txBody></p:sp>')


def prst(n, adj=''):
    return f'<a:prstGeom prst="{n}"><a:avLst>{adj}</a:avLst></a:prstGeom>'


def solid(c):
    return f'<a:solidFill><a:srgbClr val="{c}"/></a:solidFill>' if len(c) == 6 else f'<a:solidFill><a:schemeClr val="{c}"/></a:solidFill>'


def para(t, algn='ctr', sz=2000, color='FFFFFF', b=0):
    return f'<a:p><a:pPr algn="{algn}"/><a:r><a:rPr lang="en-US" sz="{sz}" b="{b}">{solid(color)}</a:rPr><a:t>{t}</a:t></a:r></a:p>'


def slide(shapes, hidden=False):
    show = ' show="0"' if hidden else ''
    return HEAD + (f'<p:sld {NS}{show}><p:cSld><p:spTree><p:nvGrpSpPr><p:cNvPr id="1" name=""/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr><p:grpSpPr/>'
                   f'{shapes}</p:spTree></p:cSld></p:sld>')


def ph_title(text):
    return f'<p:sp><p:nvSpPr><p:cNvPr id="2" name="Title"/><p:cNvSpPr/><p:nvPr><p:ph type="title"/></p:nvPr></p:nvSpPr><p:spPr/><p:txBody><a:bodyPr/><a:lstStyle/><a:p><a:r><a:rPr lang="en-US"/><a:t>{text}</a:t></a:r></a:p></p:txBody></p:sp>'


def ph_body(paras):
    return f'<p:sp><p:nvSpPr><p:cNvPr id="3" name="Content"/><p:cNvSpPr/><p:nvPr><p:ph idx="1"/></p:nvPr></p:nvSpPr><p:spPr/><p:txBody><a:bodyPr/><a:lstStyle/>{paras}</p:txBody></p:sp>'


def bullet(t, lvl=0, extra=''):
    return f'<a:p><a:pPr lvl="{lvl}">{extra}</a:pPr><a:r><a:rPr lang="en-US"/><a:t>{t}</a:t></a:r></a:p>'


S1 = slide(
    ph_title('Quarterly Review')
    + sp(4, 'Banner', 838200, 2200000, 10515600, 1600000, prst('roundRect'),
         '<a:gradFill><a:gsLst><a:gs pos="0"><a:srgbClr val="1F3864"/></a:gs><a:gs pos="100000"><a:srgbClr val="4472C4"/></a:gs></a:gsLst><a:lin ang="0"/></a:gradFill>',
         '<a:ln><a:noFill/></a:ln>', para('Results and plans for the next quarter', sz=3200, b=1))
    + sp(5, 'Circle', 1200000, 4300000, 1500000, 1500000, prst('ellipse'), solid('accent2'), '<a:ln w="38100">' + solid('FFFFFF') + '</a:ln>', para('42%', sz=2800, b=1))
    + sp(6, 'Star', 3200000, 4300000, 1500000, 1500000, prst('star5'), solid('accent4'), '<a:ln><a:noFill/></a:ln>')
    + sp(7, 'Arrow', 5200000, 4500000, 2400000, 1100000, prst('rightArrow'), solid('accent6'), '<a:ln><a:noFill/></a:ln>', para('Next', sz=2000, b=1))
    + sp(8, 'Tilted', 8200000, 4400000, 2800000, 1000000, prst('rect'), solid('accent5'), '<a:ln w="19050">' + solid('1F3864') + '<a:prstDash val="dash"/></a:ln>', para('Rotated -8 degrees', sz=1800), rot=-8 % 360))

S2 = slide(
    ph_title('Highlights')
    + ph_body(
        bullet('Revenue grew 18% year on year')
        + bullet('Strong demand in new regions', 1)
        + bullet('Two product launches shipped', 1)
        + bullet('Hiring plan', 0)
        + bullet('First step', 1, '<a:buFont typeface="+mj-lt"/><a:buAutoNum type="arabicPeriod"/>')
        + bullet('Second step', 1, '<a:buFont typeface="+mj-lt"/><a:buAutoNum type="arabicPeriod"/>')
        + bullet('Third step', 1, '<a:buFont typeface="+mj-lt"/><a:buAutoNum type="arabicPeriod"/>')
        + bullet('A much longer line of text that has to wrap onto a second line so that the hanging indent of the bullet can be checked properly.', 0)
    )
    + '<p:pic><p:nvPicPr><p:cNvPr id="9" name="Pic"/><p:cNvPicPr/><p:nvPr/></p:nvPicPr><p:blipFill><a:blip r:embed="rId2"/><a:stretch><a:fillRect/></a:stretch></p:blipFill>'
      '<p:spPr><a:xfrm><a:off x="9000000" y="1900000"/><a:ext cx="2400000" cy="1800000"/></a:xfrm><a:prstGeom prst="ellipse"><a:avLst/></a:prstGeom></p:spPr></p:pic>')

CELL = lambda t, extra='': f'<a:tc><a:txBody><a:bodyPr/><a:lstStyle/><a:p><a:r><a:rPr lang="en-US" sz="1800"/><a:t>{t}</a:t></a:r></a:p></a:txBody><a:tcPr{extra}/></a:tc>'
TABLE = ('<p:graphicFrame><p:nvGraphicFramePr><p:cNvPr id="4" name="Table"/><p:cNvGraphicFramePr/><p:nvPr/></p:nvGraphicFramePr>'
         '<p:xfrm><a:off x="838200" y="1900000"/><a:ext cx="10515600" cy="2400000"/></p:xfrm><a:graphic><a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/table"><a:tbl>'
         '<a:tblPr firstRow="1" bandRow="1"><a:tableStyleId>{5C22544A-7EE6-4342-B048-85BDC9FD1C3A}</a:tableStyleId></a:tblPr>'
         '<a:tblGrid><a:gridCol w="3500000"/><a:gridCol w="3500000"/><a:gridCol w="3515600"/></a:tblGrid>'
         '<a:tr h="500000">' + CELL('Region') + CELL('Revenue') + CELL('Growth') + '</a:tr>'
         '<a:tr h="500000">' + CELL('Europe') + CELL('$4.2M') + CELL('+12%') + '</a:tr>'
         '<a:tr h="500000">' + CELL('Americas') + CELL('$6.8M') + CELL('+21%') + '</a:tr>'
         '<a:tr h="500000">' + CELL('Asia') + CELL('$3.1M') + CELL('+30%') + '</a:tr>'
         '</a:tbl></a:graphicData></a:graphic></p:graphicFrame>')
GROUP = ('<p:grpSp><p:nvGrpSpPr><p:cNvPr id="20" name="Group"/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr><p:grpSpPr><a:xfrm><a:off x="838200" y="4700000"/><a:ext cx="4000000" cy="1200000"/>'
         '<a:chOff x="0" y="0"/><a:chExt cx="2000000" cy="600000"/></a:xfrm></p:grpSpPr>'
         + sp(21, 'A', 0, 0, 900000, 600000, prst('rect'), solid('accent1'), '<a:ln><a:noFill/></a:ln>', para('A', sz=1800, b=1))
         + sp(22, 'B', 1100000, 0, 900000, 600000, prst('rect'), solid('accent2'), '<a:ln><a:noFill/></a:ln>', para('B', sz=1800, b=1))
         + '</p:grpSp>')
CUST = sp(30, 'Custom', 6500000, 4600000, 3000000, 1400000,
          '<a:custGeom><a:avLst/><a:gdLst/><a:ahLst/><a:cxnLst/><a:rect l="0" t="0" r="r" b="b"/><a:pathLst><a:path w="100" h="100"><a:moveTo><a:pt x="0" y="100"/></a:moveTo>'
          '<a:cubicBezTo><a:pt x="0" y="0"/><a:pt x="100" y="0"/><a:pt x="100" y="100"/></a:cubicBezTo><a:close/></a:path></a:pathLst></a:custGeom>',
          solid('accent3'), '<a:ln w="25400">' + solid('1F3864') + '</a:ln>', para('Custom path', sz=1800, color='000000'))
CHART = ('<p:graphicFrame><p:nvGraphicFramePr><p:cNvPr id="31" name="Chart"/><p:cNvGraphicFramePr/><p:nvPr/></p:nvGraphicFramePr><p:xfrm><a:off x="9800000" y="4600000"/><a:ext cx="1800000" cy="1400000"/></p:xfrm>'
         '<a:graphic><a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/chart"/></a:graphic></p:graphicFrame>')
S3 = slide(ph_title('Numbers by region') + TABLE + GROUP + CUST + CHART)
S4 = slide(ph_title('Hidden slide'), hidden=True)

PRES = HEAD + (f'<p:presentation {NS}><p:sldMasterIdLst><p:sldMasterId id="2147483648" r:id="rId1"/></p:sldMasterIdLst><p:sldIdLst>'
               '<p:sldId id="256" r:id="rId2"/><p:sldId id="257" r:id="rId3"/><p:sldId id="258" r:id="rId4"/><p:sldId id="259" r:id="rId5"/></p:sldIdLst>'
               '<p:sldSz cx="12192000" cy="6858000"/><p:notesSz cx="6858000" cy="9144000"/>'
               '<p:defaultTextStyle><a:lvl1pPr><a:defRPr sz="1800"><a:solidFill><a:schemeClr val="tx1"/></a:solidFill><a:latin typeface="+mn-lt"/></a:defRPr></a:lvl1pPr></p:defaultTextStyle></p:presentation>')

CT = HEAD + ('<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
             '<Default Extension="xml" ContentType="application/xml"/><Default Extension="png" ContentType="image/png"/>'
             '<Override PartName="/ppt/presentation.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.presentation.main+xml"/></Types>')


def build(path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with zipfile.ZipFile(path, 'w', zipfile.ZIP_DEFLATED) as z:
        z.writestr('[Content_Types].xml', CT)
        z.writestr('_rels/.rels', rels([('rId1', 'officeDocument', 'ppt/presentation.xml')]))
        z.writestr('ppt/presentation.xml', PRES)
        z.writestr('ppt/_rels/presentation.xml.rels', rels([('rId1', 'slideMaster', 'slideMasters/slideMaster1.xml')] + [(f'rId{i + 2}', 'slide', f'slides/slide{i + 1}.xml') for i in range(4)]))
        z.writestr('ppt/slideMasters/slideMaster1.xml', MASTER)
        z.writestr('ppt/slideMasters/_rels/slideMaster1.xml.rels', rels([('rId1', 'slideLayout', '../slideLayouts/slideLayout1.xml'), ('rId2', 'theme', '../theme/theme1.xml')]))
        z.writestr('ppt/slideLayouts/slideLayout1.xml', LAYOUT)
        z.writestr('ppt/slideLayouts/_rels/slideLayout1.xml.rels', rels([('rId1', 'slideMaster', '../slideMasters/slideMaster1.xml')]))
        z.writestr('ppt/theme/theme1.xml', THEME)
        for i, s in enumerate([S1, S2, S3, S4]):
            z.writestr(f'ppt/slides/slide{i + 1}.xml', s)
            items = [('rId1', 'slideLayout', '../slideLayouts/slideLayout1.xml')]
            if i == 1:
                items.append(('rId2', 'image', '../media/image1.png'))
            z.writestr(f'ppt/slides/_rels/slide{i + 1}.xml.rels', rels(items))
        z.writestr('ppt/media/image1.png', png(40, 30, (112, 173, 71)))


if __name__ == '__main__':
    build(os.path.join('test', 'fixtures', 'pptx', 'sample.pptx'))
    print('written')
