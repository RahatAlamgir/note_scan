# Second sample (run from make_sample_docx.py): merged cells, sections, floating picture,
# fields, super/subscript, exact line spacing, borders. Uses helpers defined there.
FEAT = OUT.with_name("features.docx")
fb = []
fb.append(p(run("Features test", b=True, sz=40), None, '<w:jc w:val="center"/>'))
fb.append(p(run("Water is H") + '<w:r><w:rPr><w:vertAlign w:val="subscript"/></w:rPr><w:t>2</w:t></w:r>' + run("O and E=mc") + '<w:r><w:rPr><w:vertAlign w:val="superscript"/></w:rPr><w:t>2</w:t></w:r>' + run(" and 1") + '<w:r><w:rPr><w:vertAlign w:val="superscript"/></w:rPr><w:t>st</w:t></w:r>' + run(" place. ") + '<w:r><w:rPr><w:smallCaps/></w:rPr><w:t>Small Caps Text.</w:t></w:r>'))
fb.append(p(run("Exact 30pt line spacing. " + LOREM), None, '<w:spacing w:line="600" w:lineRule="exact"/>'))
fb.append(p(run("Boxed and shaded paragraph with a border all round. " + LOREM), None, '<w:pBdr><w:top w:val="single" w:sz="8" w:space="4" w:color="2F5496"/><w:left w:val="single" w:sz="8" w:space="4" w:color="2F5496"/><w:bottom w:val="single" w:sz="8" w:space="4" w:color="2F5496"/><w:right w:val="single" w:sz="8" w:space="4" w:color="2F5496"/></w:pBdr><w:shd w:val="clear" w:color="auto" w:fill="EAF1FB"/>'))
fb.append(p(run("Left") + '<w:r><w:tab/></w:r>' + run("Center") + '<w:r><w:tab/></w:r>' + run("Right"), None, '<w:tabs><w:tab w:val="center" w:pos="4513"/><w:tab w:val="right" w:pos="9026"/></w:tabs>'))
fb.append(p('<w:r><w:fldChar w:fldCharType="begin"/></w:r><w:r><w:instrText xml:space="preserve"> TOC \o "1-3" </w:instrText></w:r><w:r><w:fldChar w:fldCharType="separate"/></w:r>' + run("Introduction") + '<w:r><w:tab/></w:r>' + run("3") + '<w:r><w:fldChar w:fldCharType="end"/></w:r>', None, '<w:tabs><w:tab w:val="right" w:leader="dot" w:pos="9026"/></w:tabs>'))
def tc(t, w, extra="", shade=None):
    return f'<w:tc><w:tcPr><w:tcW w:w="{w}" w:type="dxa"/>{extra}' + (f'<w:shd w:val="clear" w:color="auto" w:fill="{shade}"/>' if shade else "") + "</w:tcPr>" + p(run(t)) + "</w:tc>"
fb.append('<w:tbl><w:tblPr><w:tblStyle w:val="TableGrid"/></w:tblPr><w:tblGrid><w:gridCol w:w="3000"/><w:gridCol w:w="3000"/><w:gridCol w:w="3000"/></w:tblGrid>'
          '<w:tr>' + tc("Spans two columns", 6000, '<w:gridSpan w:val="2"/>', "FFF2CC") + tc("C", 3000) + '</w:tr>'
          '<w:tr>' + tc("Merged down", 3000, '<w:vMerge w:val="restart"/>', "E2EFD9") + tc("B2", 3000) + tc("C2", 3000) + '</w:tr>'
          '<w:tr>' + tc("", 3000, '<w:vMerge/>') + tc("B3", 3000) + tc("C3", 3000) + '</w:tr></w:tbl>')
SHAPE = (
    '<w:p><w:r><mc:AlternateContent xmlns:mc="http://schemas.openxmlformats.org/markup-compatibility/2006"><mc:Choice Requires="wps"><w:drawing>'
    '<wp:anchor distT="0" distB="0" distL="0" distR="0" simplePos="0" relativeHeight="1" behindDoc="0" locked="0" layoutInCell="1" allowOverlap="1">'
    '<wp:simplePos x="0" y="0"/><wp:positionH relativeFrom="margin"><wp:align>left</wp:align></wp:positionH><wp:positionV relativeFrom="paragraph"><wp:posOffset>0</wp:posOffset></wp:positionV>'
    '<wp:extent cx="5731510" cy="314325"/><wp:wrapNone/><wp:docPr id="1" name="Rounded"/><a:graphic><a:graphicData uri="http://schemas.microsoft.com/office/word/2010/wordprocessingShape">'
    '<wps:wsp xmlns:wps="http://schemas.microsoft.com/office/word/2010/wordprocessingShape"><wps:spPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="5731510" cy="314325"/></a:xfrm><a:prstGeom prst="roundRect"><a:avLst/></a:prstGeom>'
    '<a:solidFill><a:srgbClr val="95B3D7"/></a:solidFill><a:ln><a:noFill/></a:ln></wps:spPr>'
    '<wps:txbx><w:txbxContent>' + p(run("Shape heading", b=True, sz=26)) + '</w:txbxContent></wps:txbx><wps:bodyPr anchor="ctr"/></wps:wsp></a:graphicData></a:graphic></wp:anchor></w:drawing></mc:Choice></mc:AlternateContent></w:r></w:p>')
fb.append(SHAPE)
fb.append(p(run("Text under the shape heading.")))
fb.append(p(run("Section break next (landscape page follows).")))
sect1 = '<w:p><w:pPr><w:sectPr><w:pgSz w:w="11906" w:h="16838"/><w:pgMar w:top="1440" w:right="1440" w:bottom="1440" w:left="1440" w:header="708" w:footer="708"/></w:sectPr></w:pPr></w:p>'
fb.append(sect1)
fb.append(p(run("Landscape section", b=True, sz=36)))
fb.append(p(run(LOREM * 4), None, '<w:jc w:val="both"/>'))
sect2 = '<w:sectPr><w:pgSz w:w="16838" w:h="11906" w:orient="landscape"/><w:pgMar w:top="1134" w:right="1134" w:bottom="1134" w:left="1134" w:header="708" w:footer="708"/></w:sectPr>'
feat_doc = f'<?xml version="1.0" encoding="UTF-8" standalone="yes"?><w:document {W}><w:body>{"".join(fb)}{sect2}</w:body></w:document>'
write_docx(FEAT, feat_doc)
