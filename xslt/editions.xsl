<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns="http://www.w3.org/1999/xhtml"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:tei="http://www.tei-c.org/ns/1.0"
    xmlns:xs="http://www.w3.org/2001/XMLSchema" xmlns:local="http://dse-static.foo.bar"
    xmlns:mam="whatever" version="2.0" exclude-result-prefixes="xsl tei xs">
    <xsl:import href="./partials/shared.xsl"/>
    <xsl:import href="./partials/html_navbar.xsl"/>
    <xsl:import href="./partials/html_head.xsl"/>
    <xsl:import href="./partials/html_footer.xsl"/>
    <xsl:import href="./partials/html_title_navigation.xsl"/>
    <xsl:import href="./partials/view-type.xsl"/>
    <xsl:import href="./partials/entities.xsl"/>
    <xsl:import href="partials/zotero.xsl"/>
    <!-- Einstellungen für die Schnitzler-Chronik. Das entfernte XSL wird nur benützt, wenn fetch-locally auf  -->
    <xsl:import
        href="https://raw.githubusercontent.com/arthur-schnitzler/schnitzler-chronik-static/refs/heads/main/xslt/export/schnitzler-chronik.xsl"/>
    <!--<xsl:import href="../../schnitzler-chronik-static/xslt/export/schnitzler-chronik.xsl"/>-->
    <xsl:output encoding="UTF-8" media-type="text/html" method="xhtml" version="1.0" indent="yes"
        omit-xml-declaration="yes"/>
    <xsl:strip-space elements="*"/>
    <xsl:preserve-space elements="tei:p tei:div tei:span tei:hi tei:emph tei:title tei:foreign"/>
    <xsl:param name="schnitzler-chronik_fetch-locally" as="xs:boolean" select="true()"/>
    <xsl:param name="schnitzler-chronik_current-type" as="xs:string" select="'schnitzler-briefe'"/>
    <xsl:variable name="quotationURL">
        <xsl:value-of
            select="concat('https://schnitzler-briefe.acdh.oeaw.ac.at/', replace(tokenize(base-uri(), '/')[last()], '.xml', '.html'))"
        />
    </xsl:variable>
    <xsl:variable name="currentDate">
        <xsl:value-of select="format-date(current-date(), '[D1].&#160;[M1].&#160;[Y4]')"/>
    </xsl:variable>
    <xsl:variable name="quotationString">
        <xsl:value-of
            select="concat(normalize-space(//tei:titleStmt/tei:title[@level = 'a']), '. In: Arthur Schnitzler: Briefwechsel mit Autorinnen und Autoren. Digitale Edition. Herausgegeben von Martin Anton Müller mit Gerd Hermann Susen, Laura Untner und Selma Jahnke, ', $quotationURL, ' (Abfrage ', $currentDate, ')')"
        />
    </xsl:variable>
    <xsl:variable name="teiSource">
        <xsl:value-of select="data(tei:TEI/@xml:id)"/>
    </xsl:variable>
    <xsl:variable name="teiDoc">
        <xsl:value-of select="concat(data(tei:TEI/@xml:id), '.xml')"/>
    </xsl:variable>
    <xsl:variable name="source_pdf">
        <xsl:value-of select="concat(tei:TEI/@xml:id, '.pdf')"/>
    </xsl:variable>
    <xsl:variable name="link">
        <xsl:value-of select="concat(replace($teiSource, '.xml', ''), '.html')"/>
    </xsl:variable>
    <xsl:variable name="doc_title">
        <xsl:value-of select="descendant::tei:titleStmt/tei:title[@level = 'a'][1]/text()"/>
    </xsl:variable>
    <xsl:param name="chronik-dir">../chronik-data</xsl:param>
    <xsl:variable name="chronik-data"
        select="collection(concat($chronik-dir, '/?select=L0*.xml;recurse=yes'))"/>
    <xsl:param name="back" select="tei:TEI/tei:text/tei:back" as="node()?"/>
    <xsl:template match="/">
        <xsl:variable name="doc_title">
            <xsl:value-of select=".//tei:titleStmt/tei:title[@level = 'a'][1]/text()"/>
        </xsl:variable>
        <xsl:text disable-output-escaping="yes">&lt;!DOCTYPE html&gt;</xsl:text>
        <html xmlns="http://www.w3.org/1999/xhtml" style="hyphens: auto;" lang="de" xml:lang="de">
            <head>
                <xsl:call-template name="html_head">
                    <xsl:with-param name="html_title"
                        select="concat($doc_title, ' | Schnitzler Briefe')"/>
                    <xsl:with-param name="html_description">
                        <xsl:value-of
                            select="concat('Brief: ', $doc_title, '. Digital edierte Korrespondenz aus dem Nachlass Arthur Schnitzlers.')"
                        />
                    </xsl:with-param>
                    <xsl:with-param name="html_url" select="$quotationURL"/>
                </xsl:call-template>
                <xsl:call-template name="zoterMetaTags">
                    <xsl:with-param name="pageId" select="$link"/>
                    <xsl:with-param name="zoteroTitle" select="$doc_title"/>
                </xsl:call-template>
                <!-- Stile ausgelagert nach html/css/style.css -->
                <meta name="Date of publication" class="staticSearch_date">
                    <xsl:attribute name="content">
                        <xsl:value-of
                            select="//tei:titleStmt/tei:title[@type = 'iso-date']/@when-iso"/>
                    </xsl:attribute>
                    <xsl:attribute name="n">
                        <xsl:value-of select="//tei:titleStmt/tei:title[@type = 'iso-date']/@n"/>
                    </xsl:attribute>
                </meta>
                <meta name="docImage" class="staticSearch_docImage">
                    <xsl:attribute name="content">
                        <!--<xsl:variable name="iiif-ext" select="'.jp2/full/,200/0/default.jpg'"/> -->
                        <xsl:variable name="iiif-ext"
                            select="'.jpg?format=iiif&amp;param=/full/,200/0/default.jpg'"/>
                        <xsl:variable name="iiif-domain"
                            select="'https://iiif.acdh-dev.oeaw.ac.at/iiif/images/schnitzler-briefe/'"/>
                        <xsl:variable name="facs_item"
                            select="descendant::tei:pb[not(@facs = '')][1]/@facs"/>
                        <xsl:value-of select="concat($iiif-domain, $facs_item, $iiif-ext)"/>
                    </xsl:attribute>
                </meta>
                <meta name="docTitle" class="staticSearch_docTitle">
                    <xsl:attribute name="content">
                        <xsl:value-of select="//tei:titleStmt/tei:title[@level = 'a']"/>
                    </xsl:attribute>
                </meta>
                <xsl:if test="descendant::tei:back/tei:listPlace/tei:place">
                    <xsl:for-each select="descendant::tei:back/tei:listPlace/tei:place">
                        <meta name="Places" class="staticSearch_feat"
                            content="{if (./tei:settlement) then (./tei:settlement/tei:placeName) else (./tei:placeName)}"
                        > </meta>
                    </xsl:for-each>
                </xsl:if>
                <xsl:if test="descendant::tei:back/tei:listPerson/tei:person">
                    <xsl:for-each select="descendant::tei:back/tei:listPerson/tei:person">
                        <meta name="Persons" class="staticSearch_feat"
                            content="{concat(./tei:persName/tei:surname, ', ', ./tei:persName/tei:forename)}"
                        > </meta>
                    </xsl:for-each>
                </xsl:if>
                <xsl:if test="descendant::tei:back/tei:listOrg/tei:org">
                    <xsl:for-each select="descendant::tei:back/tei:listOrg/tei:org">
                        <meta name="Organizations" class="staticSearch_feat"
                            content="{./tei:orgName}"> </meta>
                    </xsl:for-each>
                </xsl:if>
                <xsl:if test="descendant::tei:back/tei:listBibl[not(parent::tei:person)]/tei:bibl">
                    <xsl:for-each
                        select="descendant::tei:back/tei:listBibl[not(parent::tei:person)]/tei:bibl">
                        <meta name="Literature" class="staticSearch_feat" content="{./tei:title[1]}"
                        > </meta>
                    </xsl:for-each>
                </xsl:if>
                <xsl:if test="descendant::tei:back/tei:listEvent/tei:event">
                    <xsl:for-each select="descendant::tei:back/tei:listEvent/tei:event">
                        <meta name="Events" class="staticSearch_feat" content="{./tei:eventName}"
                        > </meta>
                    </xsl:for-each>
                </xsl:if>
                <!-- JSON-LD structured data for better Wikipedia/search engine recognition -->
                <script type="application/ld+json">
                {
                  "@context": "https://schema.org",
                  "@type": "Letter",
                  "url": "<xsl:value-of select="$quotationURL"/>",
                  "name": "<xsl:value-of select="normalize-space($doc_title)"/>",
                  "dateCreated": "<xsl:value-of select="//tei:titleStmt/tei:title[@type = 'iso-date']/@when-iso"/>",
                  "inLanguage": "de"<xsl:if test="//tei:correspAction[@type = 'sent']/tei:persName">,
                  "author": <xsl:choose>
                    <xsl:when test="count(//tei:correspAction[@type = 'sent']/tei:persName) = 1">
                      <xsl:for-each select="//tei:correspAction[@type = 'sent']/tei:persName">
                        <xsl:variable name="author-id" select="substring-after(@ref, '#')"/>
                        <xsl:variable name="author-gnd" select="//tei:back//tei:person[@xml:id = $author-id]/tei:idno[@type = 'gnd'][1]"/>{
                      "@type": "Person",
                      "name": "<xsl:choose>
                        <xsl:when test="tei:surname and tei:forename"><xsl:value-of select="concat(tei:forename, ' ', tei:surname)"/></xsl:when>
                        <xsl:otherwise><xsl:value-of select="normalize-space(.)"/></xsl:otherwise>
                      </xsl:choose>"<xsl:if test="$author-gnd != ''">,
                      "@id": "<xsl:value-of select="$author-gnd"/>"</xsl:if>
                    }</xsl:for-each>
                    </xsl:when>
                    <xsl:otherwise>[<xsl:for-each select="//tei:correspAction[@type = 'sent']/tei:persName">
                      <xsl:variable name="author-id" select="substring-after(@ref, '#')"/>
                      <xsl:variable name="author-gnd" select="//tei:back//tei:person[@xml:id = $author-id]/tei:idno[@type = 'gnd'][1]"/>
                    {
                      "@type": "Person",
                      "name": "<xsl:choose>
                        <xsl:when test="tei:surname and tei:forename"><xsl:value-of select="concat(tei:forename, ' ', tei:surname)"/></xsl:when>
                        <xsl:otherwise><xsl:value-of select="normalize-space(.)"/></xsl:otherwise>
                      </xsl:choose>"<xsl:if test="$author-gnd != ''">,
                      "@id": "<xsl:value-of select="$author-gnd"/>"</xsl:if>
                    }<xsl:if test="position() != last()">,</xsl:if></xsl:for-each>]</xsl:otherwise>
                  </xsl:choose></xsl:if><xsl:if test="//tei:correspAction[@type = 'received']/tei:persName">,
                  "recipient": <xsl:choose>
                    <xsl:when test="count(//tei:correspAction[@type = 'received']/tei:persName) = 1">
                      <xsl:for-each select="//tei:correspAction[@type = 'received']/tei:persName">
                        <xsl:variable name="recipient-id" select="substring-after(@ref, '#')"/>
                        <xsl:variable name="recipient-gnd" select="//tei:back//tei:person[@xml:id = $recipient-id]/tei:idno[@type = 'gnd'][1]"/>{
                      "@type": "Person",
                      "name": "<xsl:choose>
                        <xsl:when test="tei:surname and tei:forename"><xsl:value-of select="concat(tei:forename, ' ', tei:surname)"/></xsl:when>
                        <xsl:otherwise><xsl:value-of select="normalize-space(.)"/></xsl:otherwise>
                      </xsl:choose>"<xsl:if test="$recipient-gnd != ''">,
                      "@id": "<xsl:value-of select="$recipient-gnd"/>"</xsl:if>
                    }</xsl:for-each>
                    </xsl:when>
                    <xsl:otherwise>[<xsl:for-each select="//tei:correspAction[@type = 'received']/tei:persName">
                      <xsl:variable name="recipient-id" select="substring-after(@ref, '#')"/>
                      <xsl:variable name="recipient-gnd" select="//tei:back//tei:person[@xml:id = $recipient-id]/tei:idno[@type = 'gnd'][1]"/>
                    {
                      "@type": "Person",
                      "name": "<xsl:choose>
                        <xsl:when test="tei:surname and tei:forename"><xsl:value-of select="concat(tei:forename, ' ', tei:surname)"/></xsl:when>
                        <xsl:otherwise><xsl:value-of select="normalize-space(.)"/></xsl:otherwise>
                      </xsl:choose>"<xsl:if test="$recipient-gnd != ''">,
                      "@id": "<xsl:value-of select="$recipient-gnd"/>"</xsl:if>
                    }<xsl:if test="position() != last()">,</xsl:if></xsl:for-each>]</xsl:otherwise>
                  </xsl:choose></xsl:if>,
                  "isPartOf": {
                    "@type": "Collection",
                    "name": "Arthur Schnitzler: Briefwechsel mit Autorinnen und Autoren. Digitale Edition",
                    "editor": [
                      {
                        "@type": "Person",
                        "name": "Martin Anton Müller",
                        "@id": "https://www.wikidata.org/wiki/Q100965214"
                      },
                      {
                        "@type": "Person",
                        "name": "Gerd-Hermann Susen",
                        "@id": "https://www.wikidata.org/wiki/Q112499182"
                      },
                      {
                        "@type": "Person",
                        "name": "Laura Untner",
                        "@id": "https://www.wikidata.org/wiki/Q122733533"
                      },
                      {
                        "@type": "Person",
                        "name": "Selma Jahnke",
                        "@id": "https://www.wikidata.org/wiki/Q133383086"
                      }
                    ]
                  },
                  "publisher": {
                    "@type": "Organization",
                    "name": "Austrian Centre for Digital Humanities",
                    "@id": "https://www.oeaw.ac.at/acdh/"
                  },
                  "license": "https://creativecommons.org/licenses/by/4.0/"
                }
                </script>
                <!-- Leaflet für Postwegkarte im Überlieferungs-Modal -->
                <xsl:if test="//tei:correspAction/tei:placeName/@ref">
                    <link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css"
                        integrity="sha256-p4NxAoJBhIIN+hmNHrzRCf9tD/miZyoHS5obTRR9BMY="
                        crossorigin=""/>
                    <script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js" integrity="sha256-20nQCchB9co0qIjJZRGuk2/Z9VM+kNiyxNV1lvTlZBo=" crossorigin=""/>
                </xsl:if>
            </head>
            <body class="page">
                <div class="hfeed site" id="page">
                    <xsl:call-template name="nav_bar"/>
                    <!-- Zweites Menü: erweitert den Trennstrich unter der Navbar -->
                    <nav class="action-bar" id="actionBar" aria-label="Briefwerkzeuge und Blättern">
                        <div class="inner">
                            <xsl:if
                                test="not(descendant::tei:teiHeader[1]/tei:revisionDesc[1]/@status = 'approved')">
                                <button type="button" class="draft-badge" data-drawer="quality"
                                    aria-expanded="false">Entwurf</button>
                            </xsl:if>
                            <button type="button" data-drawer="settings" aria-expanded="false">
                                <i class="fas fa-solid fa-screwdriver-wrench"/>
                                <xsl:text> Einstellungen</xsl:text>
                            </button>
                            <button type="button" data-drawer="transmission" aria-expanded="false">
                                <i class="fas fa-landmark"/>
                                <xsl:text> Überlieferung</xsl:text>
                            </button>
                            <button type="button" data-drawer="cite" aria-expanded="false">
                                <i class="fas fa-quote-right"/>
                                <xsl:text> Zitieren</xsl:text>
                            </button>
                            <button type="button" data-drawer="download" aria-expanded="false">
                                <i class="fas fa-solid fa-download"/>
                                <xsl:text> Download</xsl:text>
                            </button>
                            <button type="button" data-drawer="chronik" aria-expanded="false">
                                <i class="fas fa-calendar-day"/>
                                <xsl:text> Chronik</xsl:text>
                            </button>
                            <span class="gap"/>
                            <xsl:call-template name="header-nav-arrows"/>
                        </div>
                    </nav>
                    <!-- Drawer, der unter der Action-Bar aufklappt -->
                    <div class="drawer-backdrop" id="drawerBackdrop"/>
                    <div class="action-drawer" id="drawer" role="region"
                        aria-label="Briefwerkzeuge">
                        <div class="drawer-inner">
                            <!-- EINSTELLUNGEN -->
                            <div class="drawer-panel" data-panel="settings">
                                <h3>Einstellungen <button type="button" class="close"
                                        data-close="">schließen ✕</button></h3>
                                <div class="drawer-grid">
                                    <div class="setting-group">
                                        <div class="title">Ansicht</div>
                                        <div class="annotation-toggle" data-type="faksimile"
                                            style="display: block; margin-bottom: 6px;">
                                            <label class="switch">
                                                <input type="checkbox" id="faksimile-slider"
                                                  checked="checked"/>
                                                <span class="i-slider round"
                                                  style="background-color: #A63437;"/>
                                            </label>
                                            <span class="opt-title"> Faksimile</span>
                                        </div>
                                        <div class="annotation-toggle" data-type="imgmode"
                                            style="display: block; margin-bottom: 6px;"
                                            id="imgmode-toggle-container">
                                            <label class="switch">
                                                <input type="checkbox" id="image-mode-slider"
                                                  disabled="disabled"/>
                                                <span class="i-slider round"/>
                                            </label>
                                            <span class="opt-title"> Bilder neben dem Text</span>
                                        </div>
                                    </div>
                                    <div class="setting-group">
                                        <div class="title">Textkritik</div>
                                        <div class="annotation-toggle main-toggle" data-type="ef2">
                                            <label class="switch">
                                                <input type="checkbox" id="ef2-slider"/>
                                                <span class="i-slider round"
                                                  style="background-color: #A63437;"/>
                                            </label>
                                            <span class="opt-title"> Textkritische Zeichen</span>
                                        </div>
                                        <div class="annotation-toggle" data-type="ls"
                                            style="display: block; margin-bottom: 6px;">
                                            <label class="switch">
                                                <input type="checkbox" id="langes-s-slider"/>
                                                <span class="i-slider round"/>
                                            </label>
                                            <span class="opt-title"> Langes-s (ſ)</span>
                                        </div>
                                        <div class="annotation-toggle" data-type="gem-m"
                                            style="display: block; margin-bottom: 6px;">
                                            <label class="switch">
                                                <input type="checkbox" id="gemination-m-slider"/>
                                                <span class="i-slider round"/>
                                            </label>
                                            <span class="opt-title"> Gemination m (m̅)</span>
                                        </div>
                                        <div class="annotation-toggle" data-type="gem-n"
                                            style="display: block; margin-bottom: 6px;">
                                            <label class="switch">
                                                <input type="checkbox" id="gemination-n-slider"/>
                                                <span class="i-slider round"/>
                                            </label>
                                            <span class="opt-title"> Gemination n (n̅)</span>
                                        </div>
                                        <div class="annotation-toggle" data-type="del"
                                            style="display: block; margin-bottom: 6px;">
                                            <label class="switch">
                                                <input type="checkbox" id="deleted-slider"/>
                                                <span class="i-slider round"/>
                                            </label>
                                            <span class="opt-title"> Streichung</span>
                                        </div>
                                        <div class="annotation-toggle" data-type="add"
                                            style="display: block; margin-bottom: 6px;">
                                            <label class="switch">
                                                <input type="checkbox" id="addition-slider"/>
                                                <span class="i-slider round"/>
                                            </label>
                                            <span class="opt-title"> Hinzufügung</span>
                                        </div>
                                    </div>
                                    <div class="setting-group">
                                        <div class="title">Markierung von Entitäten</div>
                                        <div class="entity-toggle main-toggle" data-type="master">
                                            <label class="switch">
                                                <input type="checkbox" checked="checked"
                                                  id="master-entity-toggle"/>
                                                <span class="i-slider round"
                                                  style="background-color: #A63437;"/>
                                            </label>
                                            <span class="opt-title"> Alle Markierungen</span>
                                        </div>
                                        <div class="toggle-columns">
                                            <div class="entity-toggle" data-type="persons"
                                                style="display: block; margin-bottom: 6px;">
                                                <label class="switch">
                                                    <input type="checkbox" checked="checked"/>
                                                    <span class="i-slider round"
                                                      style="background-color: #bf66aa;"/>
                                                </label>
                                                <span class="opt-title"> Personen</span>
                                            </div>
                                            <div class="entity-toggle" data-type="works"
                                                style="display: block; margin-bottom: 6px;">
                                                <label class="switch">
                                                    <input type="checkbox" checked="checked"/>
                                                    <span class="i-slider round"
                                                      style="background-color: #cdae2d;"/>
                                                </label>
                                                <span class="opt-title"> Werke</span>
                                            </div>
                                            <div class="entity-toggle" data-type="places"
                                                style="display: block; margin-bottom: 6px;">
                                                <label class="switch">
                                                    <input type="checkbox" checked="checked"/>
                                                    <span class="i-slider round"
                                                      style="background-color: #1995d3;"/>
                                                </label>
                                                <span class="opt-title"> Orte</span>
                                            </div>
                                            <div class="entity-toggle" data-type="orgs"
                                                style="display: block; margin-bottom: 6px;">
                                                <label class="switch">
                                                    <input type="checkbox" checked="checked"/>
                                                    <span class="i-slider round"
                                                      style="background-color: #6f40bd;"/>
                                                </label>
                                                <span class="opt-title"> Institutionen</span>
                                            </div>
                                            <div class="entity-toggle" data-type="events"
                                                style="display: block; margin-bottom: 6px;">
                                                <label class="switch">
                                                    <input type="checkbox" checked="checked"/>
                                                    <span class="i-slider round"
                                                      style="background-color: #619736;"/>
                                                </label>
                                                <span class="opt-title"> Ereignisse</span>
                                            </div>
                                            <xsl:if test="descendant::tei:rs[@type = 'letter']">
                                                <div class="entity-toggle" data-type="letters"
                                                    style="display: block; margin-bottom: 6px;">
                                                    <label class="switch">
                                                      <input type="checkbox" checked="checked"/>
                                                      <span class="i-slider round"
                                                      style="background-color: #A63437;"/>
                                                    </label>
                                                    <span class="opt-title"> Briefe</span>
                                                </div>
                                            </xsl:if>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            <!-- ÜBERLIEFERUNG -->
                            <div class="drawer-panel" data-panel="transmission">
                                <h3>Überlieferung <button type="button" class="close"
                                        data-close="">schließen ✕</button></h3>
                                <!-- Postwegkarte + Versand/Empfang-Tabelle nebeneinander -->
                                <div class="transmission-layout">
                                <!-- Schritte, die sich auf der Karte verorten lassen -->
                                <xsl:variable name="corresp-actions-geo" select="
                                        //tei:correspAction[tei:placeName[exists(mam:place-geo(@ref))]]"/>
                                <!-- Projektfarben für ersten/letzten Schritt: rot = Schnitzler, blau = Korrespondenzpartner, grün = Umfeldbrief -->
                                <xsl:variable name="schnitzler-sender" select="exists(//tei:correspAction[@type = 'sent'][1]/tei:persName[@ref = '#pmb2121'])"/>
                                <xsl:variable name="schnitzler-empfaenger" select="exists(//tei:correspAction[@type = 'received'][1]/tei:persName[@ref = '#pmb2121'])"/>
                                <xsl:variable name="sent-color" select="
                                        if ($schnitzler-sender) then '#A63437'
                                        else if ($schnitzler-empfaenger) then '#1C6E8C'
                                        else '#68825b'"/>
                                <xsl:variable name="received-color" select="
                                        if ($schnitzler-sender) then '#1C6E8C'
                                        else if ($schnitzler-empfaenger) then '#A63437'
                                        else '#68825b'"/>
                                <xsl:if test="exists($corresp-actions-geo)">
                                    <div class="transmission-map-col">
                                    <div id="corresp-route-map"
                                        style="height:250px;width:100%;border-radius:4px;border:1px solid #dee2e6;"/>
                                    <script>(function(){
var TYPE_INFO={
sent:{label:'Versand',color:'<xsl:value-of select="$sent-color"/>'},
transmitted:{label:'Übermittlung',color:'#e67e22'},
forwarded:{label:'In Transit',color:'#f1c40f'},
in_transit:{label:'In Transit',color:'#f1c40f'},
arrived:{label:'Ankunft am Zielort',color:'#16a085'},
redirected:{label:'Umleitung',color:'#8e44ad'},
delivered:{label:'Zustellung',color:'#34495e'},
received:{label:'Empfang',color:'<xsl:value-of select="$received-color"/>'}
};
var FIRST_COLOR='<xsl:value-of select="$sent-color"/>',LAST_COLOR='<xsl:value-of select="$received-color"/>';
function typeInfo(t){return TYPE_INFO[t]||{label:t,color:'#7f8c8d'};}
var mapPoints=[<xsl:for-each select="$corresp-actions-geo"><xsl:variable name="pn" select="(tei:placeName[exists(mam:place-geo(@ref))])[1]"/><xsl:variable name="geo" select="mam:place-geo($pn/@ref)"/>{lat:<xsl:value-of select="replace(tokenize($geo, ' ')[1], ',', '.')"/>,lng:<xsl:value-of select="replace(tokenize($geo, ' ')[2], ',', '.')"/>,type:'<xsl:value-of select="@type"/>',name:'<xsl:value-of select="replace(string-join((mam:place-city($pn), normalize-space($pn)), ': '), &quot;'&quot;, &quot;\\'&quot;)"/>',date:'<xsl:value-of select="replace(normalize-space(tei:date[1]), &quot;'&quot;, &quot;\\'&quot;)"/>'},</xsl:for-each>];

document.addEventListener('drawer:open',function(ev){
if(ev.detail!=='transmission'){return;}
var el=document.getElementById('corresp-route-map');
if(!el||el._leaflet_id){return;}
var map=L.map(el);
L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',{
attribution:'&#169; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>',maxZoom:18
}).addTo(map);
var pts=mapPoints.map(function(p){return [p.lat,p.lng];});
if(pts[1]){L.polyline(pts,{color:'#888',weight:2,dashArray:'4,4'}).addTo(map);map.fitBounds(L.latLngBounds(pts).pad(0.3),{maxZoom:10});}
else if(pts[0]){map.setView(pts[0],10);}
var clusters=[];
var markerOffset=[];
mapPoints.forEach(function(p,i){
var px=map.latLngToLayerPoint([p.lat,p.lng]);
var cluster=null;
for(var c=0;c!==clusters.length;c++){if(px.distanceTo(clusters[c].anchor)<xsl:text disable-output-escaping="yes">&lt;</xsl:text>28){cluster=clusters[c];break;}}
if(!cluster){cluster={anchor:px,count:0};clusters.push(cluster);}
var idx=cluster.count;
cluster.count=idx+1;
if(idx===0){markerOffset[i]=[0,0];}
else{var ang=idx*2.4;markerOffset[i]=[Math.cos(ang)*22,Math.sin(ang)*22];}
});
mapPoints.forEach(function(p,i){
var info=typeInfo(p.type);
var color=info.color;
if(mapPoints.length===1){color=p.type==='received'?LAST_COLOR:FIRST_COLOR;}
else if(i===0){color=FIRST_COLOR;}
else if(i===mapPoints.length-1){color=LAST_COLOR;}
var off=markerOffset[i];
var icon=L.divIcon({className:'corresp-route-marker',html:'\u003cspan style="background:'+color+'"\u003e'+(i+1)+'\u003c/span\u003e',iconSize:[22,22],iconAnchor:[11-off[0],11-off[1]]});
var popup='\u003cb\u003eStation '+(i+1)+' \u00b7 '+info.label+'\u003c/b\u003e\u003cbr\u003e'+p.name+(p.date?'\u003cbr\u003e'+p.date:'');
L.marker([p.lat,p.lng],{icon:icon}).addTo(map).bindPopup(popup);
});
});
})();</script>
                                    </div>
                                </xsl:if>
                                <div>
                                <table class="table align-top">
                                    <tbody>
                                        <xsl:for-each select="//tei:correspAction">
                                            <xsl:variable name="is-mapped" select="exists(current() intersect $corresp-actions-geo)"/>
                                            <xsl:variable name="station-number" select="
                                                    if ($is-mapped) then
                                                        count($corresp-actions-geo[. &lt;&lt; current()]) + 1
                                                    else
                                                        0"/>
                                            <xsl:variable name="route-dot-color">
                                                <xsl:choose>
                                                  <xsl:when test="$station-number = 1 and count($corresp-actions-geo) = 1"><xsl:value-of select="if (@type = 'received') then $received-color else $sent-color"/></xsl:when>
                                                  <xsl:when test="$station-number = 1"><xsl:value-of select="$sent-color"/></xsl:when>
                                                  <xsl:when test="$station-number != 0 and $station-number = count($corresp-actions-geo)"><xsl:value-of select="$received-color"/></xsl:when>
                                                  <xsl:when test="@type = 'sent'"><xsl:value-of select="$sent-color"/></xsl:when>
                                                  <xsl:when test="@type = 'received'"><xsl:value-of select="$received-color"/></xsl:when>
                                                  <xsl:when test="@type = 'transmitted'">#e67e22</xsl:when>
                                                  <xsl:when test="@type = 'forwarded' or @type = 'in_transit'">#f1c40f</xsl:when>
                                                  <xsl:when test="@type = 'arrived'">#16a085</xsl:when>
                                                  <xsl:when test="@type = 'redirected'">#8e44ad</xsl:when>
                                                  <xsl:when test="@type = 'delivered'">#34495e</xsl:when>
                                                  <xsl:otherwise>#7f8c8d</xsl:otherwise>
                                                </xsl:choose>
                                            </xsl:variable>
                                            <tr>
                                                <th>
                                                  <xsl:choose>
                                                  <xsl:when test="$is-mapped">
                                                  <span class="route-station-badge" style="--dot-color: {$route-dot-color};"><xsl:value-of select="$station-number"/></span>
                                                  </xsl:when>
                                                  <xsl:otherwise>
                                                  <span class="route-dot" style="--dot-color: {$route-dot-color};"/>
                                                  </xsl:otherwise>
                                                  </xsl:choose>
                                                  <xsl:choose>
                                                  <xsl:when test="@type = 'sent'"> Versand: </xsl:when>
                                                  <xsl:when test="@type = 'received'"> Empfang: </xsl:when>
                                                      <xsl:when test="@type = 'forwarded' or @type = 'in_transit'">
                                                  In Transit: </xsl:when>
                                                      <xsl:when test="@type = 'arrived'"> Ankunft am Zielort: </xsl:when>
                                                  <xsl:when test="@type = 'redirected'"> Umleitung: </xsl:when>
                                                  <xsl:when test="@type = 'delivered'"> Zustellung: </xsl:when>
                                                  <xsl:when test="@type = 'transmitted'">
                                                  Übermittlung: </xsl:when>
                                                  </xsl:choose>
                                                </th>
                                                <td> </td>
                                                <td>
                                                  <xsl:if test="./tei:date">
                                                  <xsl:value-of select="./tei:date"/>
                                                  <br/>
                                                  </xsl:if>
                                                  <xsl:for-each select="child::tei:persName">
                                                  <a class="theme-color">
                                                  <xsl:attribute name="href">
                                                  <xsl:value-of
                                                  select="concat(replace((@ref), '#', ''), '.html')"
                                                  />
                                                  </xsl:attribute>
                                                  <xsl:value-of select="."/>
                                                  </a>
                                                  <xsl:choose>
                                                  <xsl:when test="not(position() = last())">
                                                  <xsl:text>; </xsl:text>
                                                  </xsl:when>
                                                  <xsl:otherwise>
                                                  <br/>
                                                  </xsl:otherwise>
                                                  </xsl:choose>
                                                  </xsl:for-each>
                                                  <xsl:for-each select="child::tei:placeName">
                                                  <!-- übergeordneter Ort (aus den CMIF-Dateien), z. B. "Wien: Sternwartestraße 71" -->
                                                  <xsl:variable name="city" select="mam:place-city(.)"/>
                                                  <xsl:if test="$city">
                                                  <span class="places corresp-action-place">
                                                  <xsl:choose>
                                                  <xsl:when test="$places and exists(key('place-lookup', $city/@city-ref, $places))">
                                                  <a class="theme-color" href="{$city/@city-ref}.html">
                                                  <xsl:value-of select="$city"/>
                                                  </a>
                                                  </xsl:when>
                                                  <xsl:otherwise>
                                                  <xsl:value-of select="$city"/>
                                                  </xsl:otherwise>
                                                  </xsl:choose>
                                                  </span>
                                                  <xsl:text>: </xsl:text>
                                                  </xsl:if>
                                                  <span class="places corresp-action-place">
                                                  <a class="theme-color">
                                                  <xsl:attribute name="href">
                                                  <xsl:value-of
                                                  select="concat(replace((@ref), '#', ''), '.html')"
                                                  />
                                                  </xsl:attribute>
                                                  <xsl:value-of select="."/>
                                                  </a>
                                                  </span>
                                                  <xsl:choose>
                                                  <xsl:when test="not(position() = last())">
                                                  <xsl:text>; </xsl:text>
                                                  </xsl:when>
                                                  <xsl:otherwise>
                                                  <br/>
                                                  </xsl:otherwise>
                                                  </xsl:choose>
                                                  </xsl:for-each>
                                                </td>
                                            </tr>
                                        </xsl:for-each>
                                    </tbody>
                                </table>
                                </div>
                                </div>
                                <xsl:for-each select="descendant::tei:witness">
                                    <div class="meta-caption">Textzeuge <xsl:value-of select="@n"
                                        /></div>
                                    <table class="table align-top">
                                        <tbody>
                                            <xsl:if test="tei:msDesc/tei:msIdentifier">
                                                <tr>
                                                  <th>Signatur </th>
                                                  <td>
                                                  <xsl:for-each
                                                  select="tei:msDesc/tei:msIdentifier/child::*">
                                                  <xsl:value-of select="."/>
                                                  <xsl:if test="not(position() = last())">
                                                  <xsl:text>, </xsl:text>
                                                  </xsl:if>
                                                  </xsl:for-each>
                                                  </td>
                                                </tr>
                                            </xsl:if>
                                            <xsl:if test="child::tei:objectType">
                                                <tr>
                                                  <th>Typ</th>
                                                  <td>
                                                  <xsl:apply-templates select="tei:objectType"/>
                                                  </td>
                                                </tr>
                                            </xsl:if>
                                            <xsl:if test="child::tei:msDesc/tei:physDesc">
                                                <tr>
                                                  <th>Beschreibung </th>
                                                  <td>
                                                  <xsl:apply-templates
                                                  select="child::tei:msDesc/tei:physDesc/tei:objectDesc"
                                                  />
                                                  </td>
                                                </tr>
                                                <xsl:if
                                                  test="tei:msDesc/tei:physDesc/tei:typeDesc/tei:typeNote">
                                                  <xsl:apply-templates
                                                  select="tei:msDesc/tei:physDesc/tei:typeDesc/tei:typeNote"
                                                  />
                                                </xsl:if>
                                                <xsl:if
                                                  test="tei:msDesc/tei:physDesc/tei:handDesc">
                                                  <xsl:apply-templates
                                                  select="tei:msDesc/tei:physDesc/tei:handDesc"/>
                                                </xsl:if>
                                                <xsl:if
                                                  test="tei:msDesc/tei:physDesc/tei:additions">
                                                  <tr>
                                                  <th class="mt-1">Zufügungen</th>
                                                  </tr>
                                                  <xsl:apply-templates
                                                  select="tei:msDesc/tei:physDesc/tei:additions"/>
                                                </xsl:if>
                                            </xsl:if>
                                        </tbody>
                                    </table>
                                </xsl:for-each>
                                <xsl:for-each select="//tei:biblStruct">
                                    <div class="meta-caption">Veröffentlichung <xsl:value-of
                                            select="position()"/></div>
                                    <div class="biblio-angabe">
                                        <xsl:call-template name="mam:bibliografische-angabe">
                                            <xsl:with-param name="biblStruct-input" select="."/>
                                        </xsl:call-template>
                                    </div>
                                </xsl:for-each>
                            </div>
                            <!-- TEXTQUALITÄT -->
                            <div class="drawer-panel" data-panel="quality">
                                <h3>Textqualität <button type="button" class="close" data-close=""
                                        >schließen ✕</button></h3>
                                <p style="font-size:13.5px; line-height:1.55; margin:0;"
                                    >Diese Abschrift wurde noch nicht ausreichend mit dem Original
                                    abgeglichen. Sie sollte derzeit nicht – oder nur durch eigenen
                                    Abgleich mit dem Faksimile, falls vorliegend – als Zitatvorlage
                                    dienen.</p>
                            </div>
                            <!-- ZITIEREN -->
                            <div class="drawer-panel" data-panel="cite">
                                <h3>Zitieren <button type="button" class="close" data-close=""
                                        >schließen ✕</button></h3>
                                <div class="meta-caption">Empfohlene Zitierweise</div>
                                <blockquote class="cite-block citation-quote"
                                    style="cursor: pointer; user-select: all;"
                                    onclick="copyToClipboard(this)" title="Klicken zum Kopieren">
                                    <xsl:value-of select="normalize-space($quotationString)"/>
                                </blockquote>
                                <div class="meta-caption">Kurz-Identifier</div>
                                <p style="font-size:13.5px;">Für gekürzte Zitate reicht die Angabe
                                    der Briefnummer aus, die eindeutig und persistent ist:
                                        »<b><xsl:value-of
                                            select="replace(tokenize(base-uri(), '/')[last()], '.xml', '')"
                                        /></b>«.</p>
                                <div class="meta-caption">Wikipedia-Vorlage</div>
                                <blockquote class="cite-block citation-quote"
                                    style="cursor: pointer; user-select: all; margin: 6px 0 16px;"
                                    onclick="copyToClipboard(this)" title="Klicken zum Kopieren">
                                    <code>
                                        <xsl:text>{{Internetquelle |url=https://schnitzler-briefe.acdh.oeaw.ac.at/</xsl:text>
                                        <xsl:value-of select="$link"/>
                                        <xsl:text> |titel=</xsl:text>
                                        <xsl:value-of select="$doc_title"/>
                                        <xsl:text> |werk=Arthur Schnitzler: Briefwechsel mit Autorinnen und Autoren |hrsg=Martin Anton Müller mit Gerd-Hermann Susen, Laura Untner und Selma Jahnke |sprache=de |datum=</xsl:text>
                                        <xsl:value-of
                                            select="//tei:titleStmt/tei:title[@type = 'iso-date']/@when-iso"/>
                                        <xsl:text> |abruf=</xsl:text>
                                        <xsl:value-of
                                            select="format-date(current-date(), '[Y4]-[M02]-[D02]')"/>
                                        <xsl:text> }}</xsl:text>
                                    </code>
                                </blockquote>
                                <div class="meta-caption">Quelldaten</div>
                                <p style="font-size:13.5px;">Die Quelldaten (TEI-XML) dieser Edition
                                    sind über Zenodo dauerhaft archiviert und zitierbar: <a
                                        href="https://doi.org/10.5281/zenodo.20309129"
                                        target="_blank">
                                        <img
                                            src="https://zenodo.org/badge/doi/10.5281/zenodo.20309129.svg"
                                            alt="DOI 10.5281/zenodo.20309129"
                                            style="vertical-align: middle;"/>
                                    </a>
                                </p>
                            </div>
                            <!-- DOWNLOAD -->
                            <div class="drawer-panel" data-panel="download">
                                <h3>Download <button type="button" class="close" data-close=""
                                        >schließen ✕</button></h3>
                                <div class="download-list">
                                    <a data-bs-toggle="tooltip" title="Brief als PDF">
                                        <xsl:attribute name="href">
                                            <xsl:value-of select="$source_pdf"/>
                                        </xsl:attribute>
                                        <i class="far fa-file-pdf"/>
                                        <xsl:text> PDF</xsl:text>
                                    </a>
                                    <a class="secondary" data-bs-toggle="tooltip"
                                        title="Brief als TEI-Datei" target="_blank">
                                        <xsl:attribute name="href">
                                            <xsl:value-of
                                                select="concat('https://github.com/arthur-schnitzler/schnitzler-briefe-data/blob/main/data/editions/', $teiDoc)"
                                            />
                                        </xsl:attribute>
                                        <i class="far fa-file-code"/>
                                        <xsl:text> TEI-XML</xsl:text>
                                    </a>
                                    <a class="secondary" data-bs-toggle="tooltip"
                                        title="Brief als TEI-Datei (raw)" target="_blank">
                                        <xsl:attribute name="href">
                                            <xsl:value-of
                                                select="concat('https://raw.githubusercontent.com/arthur-schnitzler/schnitzler-briefe-data/refs/heads/main/data/editions/', $teiDoc)"
                                            />
                                        </xsl:attribute>
                                        <i class="far fa-file-code"/>
                                        <xsl:text> TEI-XML (raw)</xsl:text>
                                    </a>
                                    <a class="secondary"
                                        href="https://schnitzler-briefe.acdh.oeaw.ac.at/epub.html"
                                        data-bs-toggle="tooltip" title="Alle Briefe als EPUB">
                                        <i class="far fa-file-lines"/>
                                        <xsl:text> EPUB (alle Briefe)</xsl:text>
                                    </a>
                                </div>
                            </div>
                            <!-- CHRONIK -->
                            <div class="drawer-panel" data-panel="chronik">
                                <xsl:variable name="datum-iso">
                                    <xsl:variable name="date"
                                        select="descendant::tei:correspDesc/tei:correspAction[@type = 'sent'][1]/tei:date"
                                        as="node()?"/>
                                    <xsl:choose>
                                        <xsl:when test="$date/@when">
                                            <xsl:value-of select="$date/@when"/>
                                        </xsl:when>
                                        <xsl:when test="$date/@from">
                                            <xsl:value-of select="$date/@from"/>
                                        </xsl:when>
                                        <xsl:when test="$date/@notBefore">
                                            <xsl:value-of select="$date/@notBefore"/>
                                        </xsl:when>
                                        <xsl:when test="$date/@to">
                                            <xsl:value-of select="$date/@to"/>
                                        </xsl:when>
                                        <xsl:otherwise>
                                            <xsl:value-of select="$date/@notAfter"/>
                                        </xsl:otherwise>
                                    </xsl:choose>
                                </xsl:variable>
                                <h3>Chronik <button type="button" class="close" data-close=""
                                        >schließen ✕</button></h3>
                                <!-- Datums-Überschrift kommt zentral aus schnitzler-chronik.xsl -->
                                <!-- SCHNITZLER-CHRONIK. Zuerst wird der Eintrag geladen, weil das schneller ist, wenn er lokal vorliegt -->
                                <xsl:variable name="fetchContentsFromURL" as="node()?">
                                    <xsl:choose>
                                        <xsl:when test="$schnitzler-chronik_fetch-locally">
                                            <xsl:copy-of
                                                select="document(concat('../chronik-data/', $datum-iso, '.xml'))"/>
                                            <!-- das geht davon aus, dass das schnitzler-chronik-repo lokal vorliegt -->
                                        </xsl:when>
                                        <xsl:otherwise>
                                            <xsl:copy-of
                                                select="document(concat('https://raw.githubusercontent.com/arthur-schnitzler/schnitzler-chronik-data/refs/heads/main/editions/data/', $datum-iso, '.xml'))"
                                            />
                                        </xsl:otherwise>
                                    </xsl:choose>
                                </xsl:variable>
                                <xsl:call-template name="mam:schnitzler-chronik">
                                    <xsl:with-param name="datum-iso" select="$datum-iso"/>
                                    <xsl:with-param name="current-type"
                                        select="$schnitzler-chronik_current-type"/>
                                    <xsl:with-param name="teiSource" select="$teiSource"/>
                                    <xsl:with-param name="fetchContentsFromURL"
                                        select="$fetchContentsFromURL" as="node()?"/>
                                </xsl:call-template>
                            </div>
                        </div>
                    </div>
                    <script>
// Action-Bar-Drawer (Einstellungen, Überlieferung, Zitieren, Download, Chronik)
(function(){
var bar=document.getElementById('actionBar');
var drawer=document.getElementById('drawer');
var backdrop=document.getElementById('drawerBackdrop');
if(!bar||!drawer){return;}
var buttons=bar.querySelectorAll('button[data-drawer]');
var panels=drawer.querySelectorAll('.drawer-panel');
function syncTop(){drawer.style.top=bar.offsetHeight+'px';}
syncTop();
window.addEventListener('resize',syncTop);
if(window.ResizeObserver){new ResizeObserver(syncTop).observe(bar);}
function openDrawer(name){
syncTop();
buttons.forEach(function(b){b.setAttribute('aria-expanded',b.getAttribute('data-drawer')===name?'true':'false');});
panels.forEach(function(p){p.classList.toggle('active',p.getAttribute('data-panel')===name);});
drawer.classList.add('open');
if(backdrop){backdrop.classList.add('show');}
var inner=drawer.querySelector('.drawer-inner');
if(inner){inner.scrollTop=0;}
document.dispatchEvent(new CustomEvent('drawer:open',{detail:name}));
}
function closeDrawer(){
buttons.forEach(function(b){b.setAttribute('aria-expanded','false');});
drawer.classList.remove('open');
if(backdrop){backdrop.classList.remove('show');}
}
buttons.forEach(function(b){
b.addEventListener('click',function(){
var name=b.getAttribute('data-drawer');
var expanded=b.getAttribute('aria-expanded')==='true';
if(expanded){closeDrawer();}else{openDrawer(name);}
});
});
drawer.querySelectorAll('[data-close]').forEach(function(c){c.addEventListener('click',closeDrawer);});
// Tipp/Klick auf die abgedunkelte Fläche hinter dem Drawer (mobiler Backdrop) schließt
if(backdrop){backdrop.addEventListener('click',closeDrawer);}
document.addEventListener('keydown',function(e){if(e.key==='Escape'){closeDrawer();}});
})();</script>
                    <div class="container-fluid">
                        <main class="wp-transcript">
                            <!-- Breadcrumbs -->
                            <nav class="crumbs mt-1" aria-label="Brotkrumennavigation" style="--project-color: {$current-colour};">
                                <span class="type-pill">
                                    <xsl:variable name="objectType" select="descendant::tei:objectType[1]" as="node()?"/>
                                    
                                    <xsl:choose>
                                        <xsl:when test="empty($objectType)">
                                            <xsl:text>Brief</xsl:text>
                                        </xsl:when>
                                        <xsl:when test="$objectType/text() != ''">
                                            <!-- für den Fall, dass Textinhalt, wird einfach dieser ausgegeben -->
                                            <xsl:value-of select="normalize-space($objectType)"/>
                                        </xsl:when>
                                        <xsl:when test="$objectType/@ana">
                                            <xsl:choose>
                                                <xsl:when test="$objectType/@ana = 'fotografie'">
                                                  <xsl:text>Fotografie</xsl:text>
                                                </xsl:when>
                                                <xsl:when
                                                  test="$objectType/@ana = 'entwurf' and $objectType/@corresp = 'brief'">
                                                  <xsl:text>Briefentwurf</xsl:text>
                                                </xsl:when>
                                                <xsl:when
                                                  test="$objectType/@ana = 'entwurf' and $objectType/@corresp = 'telegramm'">
                                                  <xsl:text>Telegrammentwurf</xsl:text>
                                                </xsl:when>
                                                <xsl:when test="$objectType/@ana = 'bildpostkarte'">
                                                  <xsl:text>Bildpostkarte</xsl:text>
                                                </xsl:when>
                                                <xsl:when test="$objectType/@ana = 'postkarte'">
                                                  <xsl:text>Postkarte</xsl:text>
                                                </xsl:when>
                                                <xsl:when test="$objectType/@ana = 'briefkarte'">
                                                  <xsl:text>Briefkarte</xsl:text>
                                                </xsl:when>
                                                <xsl:when test="$objectType/@ana = 'visitenkarte'">
                                                  <xsl:text>Visitenkarte</xsl:text>
                                                </xsl:when>
                                                <xsl:when test="$objectType/@corresp = 'widmung'">
                                                  <xsl:choose>
                                                  <xsl:when test="$objectType/@ana = 'widmung_vorsatzblatt'">
                                                  <xsl:text>Widmung am Vorsatzblatt</xsl:text>
                                                  </xsl:when>
                                                  <xsl:when test="$objectType/@ana = 'widmung_titelblatt'">
                                                  <xsl:text>Widmung am Titelblatt</xsl:text>
                                                  </xsl:when>
                                                  <xsl:when test="$objectType/@ana = 'widmung_schmutztitel'">
                                                  <xsl:text>Widmung am Schmutztitel</xsl:text>
                                                  </xsl:when>
                                                  <xsl:when test="$objectType/@ana = 'widmung_umschlag'">
                                                  <xsl:text>Widmung am Umschlag</xsl:text>
                                                  </xsl:when>
                                                  </xsl:choose>
                                                </xsl:when>
                                            </xsl:choose>
                                        </xsl:when>
                                        <!-- ab hier ist nurmehr @corresp zu berücksichtigen, alle @ana-Fälle sind erledigt -->
                                        <xsl:when test="$objectType/@corresp = 'anderes'">
                                            <xsl:text>Sonderfall</xsl:text>
                                        </xsl:when>
                                        <xsl:when test="$objectType/@corresp = 'bild'">
                                            <xsl:text>Bild</xsl:text>
                                        </xsl:when>
                                        <xsl:when test="$objectType/@corresp = 'brief'">
                                            <xsl:text>Brief</xsl:text>
                                        </xsl:when>
                                        <xsl:when test="$objectType/@corresp = 'karte'">
                                            <xsl:text>Karte</xsl:text>
                                        </xsl:when>
                                        <xsl:when test="$objectType/@corresp = 'kartenbrief'">
                                            <xsl:text>Kartenbrief</xsl:text>
                                        </xsl:when>
                                        <xsl:when test="$objectType/@corresp = 'telegramm'">
                                            <xsl:text>Telegramm</xsl:text>
                                        </xsl:when>
                                        <xsl:when test="$objectType/@corresp = 'kuvert'">
                                            <xsl:text>Kuvert</xsl:text>
                                        </xsl:when>
                                        <xsl:when test="$objectType/@corresp = 'widmung'">
                                            <xsl:text>Widmung</xsl:text>
                                        </xsl:when>
                                    </xsl:choose>
                                </span>
                                <a href="toc.html">Korrespondenzstücke</a>
                                <span class="sep">/</span>
                                <xsl:for-each
                                    select="descendant::tei:correspDesc[1]/tei:correspContext[1]/tei:ref[@type = 'belongsToCorrespondence']">
                                    <xsl:element name="a">
                                        <xsl:attribute name="href">
                                            <xsl:value-of select="concat(replace(@target, 'correspondence', 'toc'), '.html')"/>
                                        </xsl:attribute>
                                        <xsl:if test="position() = 1">
                                            <xsl:text>Korrespondenz </xsl:text>
                                        </xsl:if>
                                        <xsl:choose>
                                            <xsl:when test="contains(., ', ')">
                                                <xsl:value-of select="substring-before(., ', ')"/>
                                            </xsl:when>
                                            <xsl:otherwise>
                                                <xsl:value-of select="."/>
                                            </xsl:otherwise>
                                        </xsl:choose>
                                    </xsl:element>
                                    <xsl:if test="not(position() = last())">
                                        <span class="sep">|</span>
                                    </xsl:if>
                                </xsl:for-each>
                                <span class="sep">/</span>
                                <xsl:value-of select="tei:TEI/@xml:id"/>
                            </nav>
                            <!-- Wikipedia-compatible semantic structure with Schema.org microdata -->
                            <article class="card" data-index="true" itemscope=""
                                itemtype="http://schema.org/ScholarlyArticle">
                                <link itemprop="mainEntityOfPage" href="{$quotationURL}"/>
                                <meta itemprop="datePublished"
                                    content="{//tei:titleStmt/tei:title[@type = 'iso-date']/@when-iso}"/>
                                <meta itemprop="publisher"
                                    content="Arthur Schnitzler: Briefwechsel mit Autorinnen und Autoren"/>
                                <meta itemprop="isPartOf"
                                    content="Arthur Schnitzler: Briefwechsel mit Autorinnen und Autoren. Digitale Edition"/>
                                <!-- Author information from correspondence metadata -->
                                <xsl:for-each
                                    select="//tei:correspAction[@type = 'sent']/tei:persName">
                                    <meta itemprop="author" itemscope=""
                                        itemtype="http://schema.org/Person">
                                        <xsl:attribute name="content">
                                            <xsl:choose>
                                                <xsl:when test="tei:surname and tei:forename">
                                                  <xsl:value-of
                                                  select="concat(tei:forename, ' ', tei:surname)"/>
                                                </xsl:when>
                                                <xsl:otherwise>
                                                  <xsl:value-of select="normalize-space(.)"/>
                                                </xsl:otherwise>
                                            </xsl:choose>
                                        </xsl:attribute>
                                    </meta>
                                </xsl:for-each>
                                <header>
                                    <xsl:call-template name="header-nav"/>
                                </header>
                                <div id="container-resize" class="row transcript active"
                                    itemprop="articleBody">
                                    <xsl:for-each select="descendant::tei:body">
                                        <xsl:call-template name="mam:view-type-img"/>
                                    </xsl:for-each>
                                </div>
                            </article>
                            <div class="card-footer" style="clear: both;">
                                <xsl:if
                                    test="descendant::tei:note[@type = 'textConst' or @type = 'commentary']">
                                    <xsl:variable name="anmerkungen-anzahl"
                                        select="count(descendant::tei:note[@type = 'textConst' or @type = 'commentary'])"/>
                                    <div class="card-body-anhang">
                                        <section class="annotations">
                                            <div class="annotations-head">
                                                <span>Anmerkungen</span>
                                                <span class="count">
                                                  <xsl:value-of select="$anmerkungen-anzahl"/>
                                                  <xsl:choose>
                                                  <xsl:when test="$anmerkungen-anzahl = 1">
                                                  <xsl:text> Eintrag</xsl:text>
                                                  </xsl:when>
                                                  <xsl:otherwise>
                                                  <xsl:text> Einträge</xsl:text>
                                                  </xsl:otherwise>
                                                  </xsl:choose>
                                                </span>
                                            </div>
                                            <xsl:apply-templates
                                                select="descendant::tei:note[@type = 'textConst' or @type = 'commentary']"
                                                mode="kommentaranhang"/>
                                        </section>
                                    </div>
                                </xsl:if>
                                <!-- Entitäten-Gruppen unterhalb der Anmerkungen -->
                                <xsl:variable name="corresp-person-ids"
                                    select="//tei:correspDesc//tei:persName/@ref/substring-after(., '#')"/>
                                <xsl:if
                                    test="descendant::tei:text/tei:back/tei:listPerson/tei:person or descendant::tei:text/tei:back/tei:listBibl/tei:bibl or descendant::tei:text/tei:back/tei:listPlace/tei:place or descendant::tei:text/tei:back/tei:listOrg/tei:org or descendant::tei:text/tei:back/tei:listEvent/tei:event or descendant::tei:rs[@type = 'letter']">
                                    <section class="entities-foot">
                                        <!-- Die Kästchen werden erst gesammelt und dann von
                                            ent-pack auf Spalten verteilt (kurze Kästchen übereinander) -->
                                        <xsl:variable name="ent-groups" as="element()*">
                                        <!-- Personen -->
                                        <xsl:if
                                            test="descendant::tei:text/tei:back/tei:listPerson/tei:person">
                                            <div class="ent-group">
                                                <h2>Personen (<xsl:value-of
                                                  select="count(descendant::tei:text/tei:back/tei:listPerson/tei:person)"
                                                  />)</h2>
                                                <ul>
                                                  <xsl:for-each
                                                  select="//tei:correspDesc//tei:persName">
                                                  <li>
                                                  <span class="dot person"/>
                                                  <a class="persons">
                                                  <xsl:attribute name="href">
                                                  <xsl:value-of
                                                  select="concat(substring-after(@ref, '#'), '.html')"
                                                  />
                                                  </xsl:attribute>
                                                  <xsl:value-of select="."/>
                                                  </a>
                                                  <span class="ent-role"> · beteiligt</span>
                                                  </li>
                                                  </xsl:for-each>
                                                  <xsl:for-each
                                                  select="descendant::tei:text/tei:back/tei:listPerson/tei:person[not(@xml:id = $corresp-person-ids)]">
                                                  <xsl:sort
                                                  select="concat(child::tei:persName[1]/tei:surname[1], child::tei:persName[1]/tei:forename[1])"/>
                                                  <xsl:variable name="naname" as="xs:string">
                                                  <xsl:choose>
                                                  <xsl:when
                                                  test="child::tei:persName[1]/tei:surname[1] and child::tei:persName[1]/tei:forename[1]">
                                                  <xsl:value-of
                                                  select="concat(child::tei:persName[1]/tei:surname[1], ' ', child::tei:persName[1]/tei:forename[1])"
                                                  />
                                                  </xsl:when>
                                                  <xsl:when
                                                  test="child::tei:persName[1]/tei:forename[1]">
                                                  <xsl:value-of select="child::tei:forename[1]"/>
                                                  </xsl:when>
                                                  <xsl:when
                                                  test="child::tei:persName[1]/tei:surname[1]">
                                                  <xsl:value-of
                                                  select="child::tei:persName[1]/tei:surname[1]"/>
                                                  </xsl:when>
                                                  <xsl:otherwise>
                                                  <xsl:value-of
                                                  select="normalize-space(child::tei:persName)"/>
                                                  </xsl:otherwise>
                                                  </xsl:choose>
                                                  </xsl:variable>
                                                  <li class="entity-highlight-toggle"
                                                  data-type="person">
                                                  <xsl:attribute name="data-entity-id">
                                                  <xsl:value-of select="data(@xml:id)"/>
                                                  </xsl:attribute>
                                                  <label class="switch" style="flex-shrink: 0;">
                                                  <input type="checkbox"/>
                                                  <span class="i-slider round"
                                                  style="background-color: #ccc;"/>
                                                  </label>
                                                  <span class="opt-title"
                                                  style="margin-left: 10px; flex: 1;">
                                                  <a class="persons">
                                                  <xsl:attribute name="href">
                                                  <xsl:value-of
                                                  select="concat(data(@xml:id), '.html')"/>
                                                  </xsl:attribute>
                                                  <xsl:value-of select="$naname"/>
                                                  </a>
                                                  </span>
                                                  </li>
                                                  </xsl:for-each>
                                                </ul>
                                            </div>
                                        </xsl:if>
                                        <!-- Werke -->
                                        <xsl:if
                                            test="descendant::tei:text/tei:back/tei:listBibl/tei:bibl">
                                            <div class="ent-group">
                                                <h2>Werke (<xsl:value-of
                                                  select="count(descendant::tei:text/tei:back/tei:listBibl/tei:bibl)"
                                                  />)</h2>
                                                <ul>
                                                  <xsl:for-each
                                                  select="descendant::tei:text/tei:back/tei:listBibl/tei:bibl">
                                                  <xsl:sort select="child::tei:title[1]"/>
                                                  <li class="entity-highlight-toggle"
                                                  data-type="work">
                                                  <xsl:attribute name="data-entity-id">
                                                  <xsl:value-of select="data(@xml:id)"/>
                                                  </xsl:attribute>
                                                  <label class="switch" style="flex-shrink: 0;">
                                                  <input type="checkbox"/>
                                                  <span class="i-slider round"
                                                  style="background-color: #ccc;"/>
                                                  </label>
                                                  <span class="opt-title"
                                                  style="margin-left: 10px; flex: 1;">
                                                  <a class="works">
                                                  <xsl:attribute name="href">
                                                  <xsl:value-of
                                                  select="concat(data(@xml:id), '.html')"/>
                                                  </xsl:attribute>
                                                  <xsl:if
                                                  test="child::tei:author[@role = 'hat-geschaffen' or @role = 'author']">
                                                  <xsl:for-each
                                                  select="child::tei:author[@role = 'hat-geschaffen' or @role = 'author']">
                                                  <xsl:sort
                                                  select="concat(., child::tei:surname[1], child::tei:forename[1])"/>
                                                  <xsl:choose>
                                                  <xsl:when
                                                  test="child::tei:surname[1] or child::tei:forename[1]">
                                                  <xsl:choose>
                                                  <xsl:when
                                                  test="child::tei:surname[1] and child::tei:forename[1]">
                                                  <xsl:value-of
                                                  select="concat(child::tei:surname[1], ' ', child::tei:forename[1])"
                                                  />
                                                  </xsl:when>
                                                  <xsl:when test="child::tei:forename[1]">
                                                  <xsl:value-of select="child::tei:forename[1]"/>
                                                  </xsl:when>
                                                  <xsl:otherwise>
                                                  <xsl:value-of select="child::tei:surname[1]"/>
                                                  </xsl:otherwise>
                                                  </xsl:choose>
                                                  <xsl:if test="position() != last()">
                                                  <xsl:text>, </xsl:text>
                                                  </xsl:if>
                                                  </xsl:when>
                                                  <xsl:otherwise>
                                                  <xsl:value-of select="."/>
                                                  <xsl:if test="position() != last()">
                                                  <xsl:text>; </xsl:text>
                                                  </xsl:if>
                                                  </xsl:otherwise>
                                                  </xsl:choose>
                                                  <xsl:if test="position() = last()">
                                                  <xsl:text>: </xsl:text>
                                                  </xsl:if>
                                                  </xsl:for-each>
                                                  </xsl:if>
                                                  <xsl:value-of select="./tei:title[1]"/>
                                                  </a>
                                                  </span>
                                                  </li>
                                                  </xsl:for-each>
                                                </ul>
                                            </div>
                                        </xsl:if>
                                        <!-- Orte -->
                                        <xsl:if
                                            test="descendant::tei:text/tei:back/tei:listPlace/tei:place">
                                            <div class="ent-group">
                                                <h2>Orte (<xsl:value-of
                                                  select="count(descendant::tei:text/tei:back/tei:listPlace/tei:place)"
                                                  />)</h2>
                                                <ul>
                                                  <xsl:for-each
                                                  select="descendant::tei:text/tei:back/tei:listPlace/tei:place">
                                                  <xsl:sort select="child::tei:placeName[1]"/>
                                                  <li class="entity-highlight-toggle"
                                                  data-type="place">
                                                  <xsl:attribute name="data-entity-id">
                                                  <xsl:value-of select="data(@xml:id)"/>
                                                  </xsl:attribute>
                                                  <label class="switch" style="flex-shrink: 0;">
                                                  <input type="checkbox"/>
                                                  <span class="i-slider round"
                                                  style="background-color: #ccc;"/>
                                                  </label>
                                                  <span class="opt-title"
                                                  style="margin-left: 10px; flex: 1;">
                                                  <a class="places">
                                                  <xsl:attribute name="href">
                                                  <xsl:value-of
                                                  select="concat(data(@xml:id), '.html')"/>
                                                  </xsl:attribute>
                                                  <xsl:value-of
                                                  select="child::tei:placeName[1]/text()"/>
                                                  </a>
                                                  <xsl:if
                                                  test="child::tei:placeName[@type = 'alternative-name' or contains(@type, 'namensvariante')][1]">
                                                  <xsl:text> (</xsl:text>
                                                  <xsl:for-each
                                                  select="distinct-values(child::tei:placeName[@type = 'alternative-name' or contains(@type, 'namensvariante')])[position() &lt; 4]">
                                                  <xsl:value-of select="normalize-space(.)"/>
                                                  <xsl:if test="position() != last()">
                                                  <xsl:text>, </xsl:text>
                                                  </xsl:if>
                                                  </xsl:for-each>
                                                  <xsl:text>)</xsl:text>
                                                  </xsl:if>
                                                  <xsl:if
                                                  test="child::tei:location[@type = 'coords']">
                                                  <xsl:text> </xsl:text>
                                                  <xsl:variable name="mlat"
                                                  select="replace(tokenize(tei:location[@type = 'coords'][1]/tei:geo, ' ')[1], ',', '.')"
                                                  as="xs:string"/>
                                                  <xsl:variable name="mlong"
                                                  select="replace(tokenize(tei:location[@type = 'coords'][1]/tei:geo, ' ')[2], ',', '.')"
                                                  as="xs:string"/>
                                                  <xsl:variable name="mappin"
                                                  select="concat('mlat=', $mlat, '&amp;mlon=', $mlong)"
                                                  as="xs:string"/>
                                                  <xsl:variable name="openstreetmapurl"
                                                  select="concat('https://www.openstreetmap.org/?', $mappin, '#map=12/', $mlat, '/', $mlong)"/>
                                                  <a class="theme-color">
                                                  <xsl:attribute name="href">
                                                  <xsl:value-of select="$openstreetmapurl"/>
                                                  </xsl:attribute>
                                                  <xsl:attribute name="target">
                                                  <xsl:text>_blank</xsl:text>
                                                  </xsl:attribute>
                                                  <xsl:attribute name="rel">
                                                  <xsl:text>noopener</xsl:text>
                                                  </xsl:attribute>
                                                  <xsl:attribute name="aria-label">
                                                  <xsl:value-of
                                                  select="concat(normalize-space(child::tei:placeName[1]), ' auf OpenStreetMap anzeigen')"
                                                  />
                                                  </xsl:attribute>
                                                  <i class="fa-solid fa-location-dot"
                                                  aria-hidden="true"/>
                                                  </a>
                                                  </xsl:if>
                                                  </span>
                                                  </li>
                                                  </xsl:for-each>
                                                </ul>
                                            </div>
                                        </xsl:if>
                                        <!-- Institutionen -->
                                        <xsl:if
                                            test="descendant::tei:text/tei:back/tei:listOrg/tei:org">
                                            <div class="ent-group">
                                                <h2>Institutionen (<xsl:value-of
                                                  select="count(descendant::tei:text/tei:back/tei:listOrg/tei:org)"
                                                  />)</h2>
                                                <ul>
                                                  <xsl:for-each
                                                  select="descendant::tei:text/tei:back/tei:listOrg//tei:org">
                                                  <xsl:sort select="child::tei:orgName[1]"/>
                                                  <li class="entity-highlight-toggle"
                                                  data-type="org">
                                                  <xsl:attribute name="data-entity-id">
                                                  <xsl:value-of select="data(@xml:id)"/>
                                                  </xsl:attribute>
                                                  <label class="switch" style="flex-shrink: 0;">
                                                  <input type="checkbox"/>
                                                  <span class="i-slider round"
                                                  style="background-color: #ccc;"/>
                                                  </label>
                                                  <span class="opt-title"
                                                  style="margin-left: 10px; flex: 1;">
                                                  <a class="orgs">
                                                  <xsl:attribute name="href">
                                                  <xsl:value-of
                                                  select="concat(data(@xml:id), '.html')"/>
                                                  </xsl:attribute>
                                                  <xsl:value-of select="./tei:orgName[1]"/>
                                                  </a>
                                                  </span>
                                                  </li>
                                                  </xsl:for-each>
                                                </ul>
                                            </div>
                                        </xsl:if>
                                        <!-- Ereignisse -->
                                        <xsl:if
                                            test="descendant::tei:text/tei:back/tei:listEvent/tei:event">
                                            <div class="ent-group">
                                                <h2>Ereignisse (<xsl:value-of
                                                  select="count(descendant::tei:text/tei:back/tei:listEvent/tei:event)"
                                                  />)</h2>
                                                <ul>
                                                  <xsl:for-each
                                                  select="descendant::tei:text/tei:back/tei:listEvent/tei:event">
                                                  <xsl:sort select="child::tei:eventName[1]"/>
                                                  <li class="entity-highlight-toggle"
                                                  data-type="event">
                                                  <xsl:attribute name="data-entity-id">
                                                  <xsl:value-of select="data(@xml:id)"/>
                                                  </xsl:attribute>
                                                  <label class="switch" style="flex-shrink: 0;">
                                                  <input type="checkbox"/>
                                                  <span class="i-slider round"
                                                  style="background-color: #ccc;"/>
                                                  </label>
                                                  <span class="opt-title"
                                                  style="margin-left: 10px; flex: 1;">
                                                  <a class="events">
                                                  <xsl:attribute name="href">
                                                  <xsl:value-of
                                                  select="concat(data(@xml:id), '.html')"/>
                                                  </xsl:attribute>
                                                  <xsl:value-of select="./tei:eventName[1]"/>
                                                  </a>
                                                  </span>
                                                  </li>
                                                  </xsl:for-each>
                                                </ul>
                                            </div>
                                        </xsl:if>
                                        <!-- Briefe -->
                                        <xsl:if test="descendant::tei:rs[@type = 'letter']">
                                            <xsl:variable name="brief-ids" as="xs:string*"
                                                select="distinct-values(for $r in descendant::tei:rs[@type = 'letter']/@ref, $t in tokenize(normalize-space($r), ' ') return replace($t, '^#', ''))"/>
                                            <div class="ent-group">
                                                <h2>Briefe (<xsl:value-of
                                                  select="count($brief-ids)"/>)</h2>
                                                <ul>
                                                  <xsl:for-each select="$brief-ids">
                                                  <xsl:sort
                                                  select="for $pfad in concat('../data/editions/', ., '.xml') return if (doc-available($pfad)) then string(doc($pfad)/tei:TEI/tei:teiHeader/tei:fileDesc/tei:titleStmt/tei:title[@type = 'iso-date'][1]/@when-iso) else ."/>
                                                  <xsl:variable name="briefTitel" as="xs:string?">
                                                  <xsl:call-template name="brief-titel">
                                                  <xsl:with-param name="id" select="."/>
                                                  </xsl:call-template>
                                                  </xsl:variable>
                                                  <li class="entity-highlight-toggle"
                                                  data-type="letter" data-entity-id="{.}">
                                                  <label class="switch" style="flex-shrink: 0;">
                                                  <input type="checkbox"/>
                                                  <span class="i-slider round"
                                                  style="background-color: #ccc;"/>
                                                  </label>
                                                  <span class="opt-title"
                                                  style="margin-left: 10px; flex: 1;">
                                                  <a class="letters" href="{.}.html">
                                                  <xsl:value-of
                                                  select="if (normalize-space($briefTitel) != '') then $briefTitel else ."
                                                  />
                                                  </a>
                                                  </span>
                                                  </li>
                                                  </xsl:for-each>
                                                </ul>
                                            </div>
                                        </xsl:if>
                                        </xsl:variable>
                                        <xsl:call-template name="ent-pack">
                                            <xsl:with-param name="groups" select="$ent-groups"/>
                                            <xsl:with-param name="counts"
                                                select="local:ent-spalten(for $g in $ent-groups return 1, for $g in $ent-groups return local:ent-hoehe($g))"/>
                                        </xsl:call-template>
                                    </section>
                                </xsl:if>
                            </div>
                        </main>
                        <xsl:call-template name="html_footer"/>
                    </div>
                </div>
                <!-- Hier die Modals für mehrere rs/@refs in einem -->
                <xsl:for-each
                    select="descendant::tei:rs[(not(ancestor::tei:note) and contains(@ref, ' ')) or descendant::tei:rs[not(ancestor::tei:note)]]">
                    <xsl:variable name="modalId1" as="xs:string">
                        <xsl:value-of select="string-join(.//@ref[not(ancestor::tei:note)], '')"/>
                    </xsl:variable>
                    <xsl:variable name="modalId">
                        <xsl:value-of
                            select="xs:string(replace(replace($modalId1, ' #', ''), '#', ''))"/>
                    </xsl:variable>
                    <xsl:call-template name="rsmodal">
                        <xsl:with-param name="modalId" select="replace($modalId, '#', '')"/>
                        <xsl:with-param name="back" select="$back"/>
                    </xsl:call-template>
                </xsl:for-each>
                <!--  rs/@refs in notes brauchen eigenes modal -->
                <xsl:for-each
                    select="descendant::tei:rs[((ancestor::tei:note) and contains(@ref, ' ')) or descendant::tei:rs[(ancestor::tei:note)]]">
                    <xsl:variable name="modalId1" as="xs:string">
                        <xsl:value-of select="string-join(.//@ref[(ancestor::tei:note)], '')"/>
                    </xsl:variable>
                    <xsl:variable name="modalId">
                        <xsl:value-of
                            select="xs:string(replace(replace($modalId1, ' #', ''), '#', ''))"/>
                    </xsl:variable>
                    <xsl:call-template name="rsmodal">
                        <xsl:with-param name="modalId" select="replace($modalId, '#', '')"/>
                        <xsl:with-param name="back" select="$back"/>
                    </xsl:call-template>
                </xsl:for-each>
                <script type="text/javascript" src="js/text-replacer.js"/>
                <script type="text/javascript" src="js/de-editor-config.js"/>
                <script type="text/javascript" src="js/prev-next-urlupdate.js"/>
                <script type="text/javascript" src="js/copy-to-clipboard.js"/>
                <!-- Schema.org JSON-LD -->
                <script type="application/ld+json">
                {
                  "@context": "https://schema.org",
                  "@type": "Letter",
                  "identifier": "<xsl:value-of select="$teiSource"/>",
                  "url": "<xsl:value-of select="$quotationURL"/>",
                  "name": "<xsl:value-of select="normalize-space($doc_title)"/>",
                  <xsl:if test="//tei:correspAction[@type = 'sent']//tei:persName">
                  "author": {
                    "@type": "Person",
                    "name": "<xsl:value-of select="normalize-space(//tei:correspAction[@type = 'sent']//tei:persName[1])"/>"<xsl:if test="//tei:correspAction[@type = 'sent']//tei:persName[1]/@ref">,
                    "@id": "<xsl:value-of select="replace(//tei:correspAction[@type = 'sent']//tei:persName[1]/@ref, '#pmb', 'https://pmb.acdh.oeaw.ac.at/entity/')"/>"</xsl:if>
                  },
                  </xsl:if>
                  <xsl:if test="//tei:correspAction[@type = 'received']//tei:persName">
                  "recipient": {
                    "@type": "Person",
                    "name": "<xsl:value-of select="normalize-space(//tei:correspAction[@type = 'received']//tei:persName[1])"/>"<xsl:if test="//tei:correspAction[@type = 'received']//tei:persName[1]/@ref">,
                    "@id": "<xsl:value-of select="replace(//tei:correspAction[@type = 'received']//tei:persName[1]/@ref, '#pmb', 'https://pmb.acdh.oeaw.ac.at/entity/')"/>"</xsl:if>
                  },
                  </xsl:if>
                  <xsl:if test="//tei:titleStmt/tei:title[@type = 'iso-date']/@when-iso">
                  "dateCreated": "<xsl:value-of select="//tei:titleStmt/tei:title[@type = 'iso-date']/@when-iso"/>",
                  </xsl:if>
                  "inLanguage": "de",
                  "isPartOf": {
                    "@type": "Collection",
                    "name": "Arthur Schnitzler: Briefwechsel mit Autorinnen und Autoren",
                    "url": "https://schnitzler-briefe.acdh.oeaw.ac.at/"
                  },
                  "publisher": {
                    "@type": "Organization",
                    "name": "Austrian Centre for Digital Humanities",
                    "url": "https://www.oeaw.ac.at/acdh/"
                  },
                  "license": "https://creativecommons.org/licenses/by/4.0/"
                }
                </script>
            </body>
        </html>
    </xsl:template>
    <!-- Regeln für Elemente -->
    <xsl:template match="tei:address">
        <xsl:choose>
            <xsl:when test="preceding-sibling::tei:address">
                <div class="column" style="margin-top: 30px;">
                    <xsl:apply-templates/>
                </div>
            </xsl:when>
            <xsl:otherwise>
                <div class="column">
                    <xsl:apply-templates/>
                </div>
            </xsl:otherwise>
        </xsl:choose>
    </xsl:template>
    <xsl:template match="tei:addrLine">
        <div class="editionText addrLine">
            <xsl:apply-templates/>
        </div>
    </xsl:template>
    <xsl:template match="tei:back"/>
    <xsl:template match="tei:text//tei:note[@type = 'commentary' or @type = 'textConst']//tei:bibl">
        <xsl:apply-templates/>
    </xsl:template>
    <xsl:template match="tei:c[@rendition = '#kaufmannsund']">
        <xsl:text>&amp;</xsl:text>
    </xsl:template>
    <xsl:template match="tei:c[@rendition = '#tilde']">~</xsl:template>
    <xsl:template match="tei:c[@rendition = '#geschwungene-klammer-auf']">
        <xsl:text>{</xsl:text>
    </xsl:template>
    <xsl:template match="tei:cell">
        <xsl:element name="td">
            <xsl:attribute name="class">
                <xsl:text>editionText</xsl:text>
            </xsl:attribute>
            <xsl:apply-templates/>
        </xsl:element>
    </xsl:template>
    <!-- Leerraum zusammenfassen, aber nur am Zellanfang/-ende entfernen:
         normalize-space() würde auch die Leerzeichen vor/nach Elementen wie
         tei:hi schlucken ("eH. H.bei" statt "e H. H. bei") -->
    <xsl:template match="tei:cell/text()">
        <xsl:variable name="collapsed" select="replace(., '\s+', ' ')"/>
        <xsl:variable name="trimmed-start"
            select="if (preceding-sibling::node()) then $collapsed else replace($collapsed, '^ ', '')"/>
        <xsl:value-of
            select="if (following-sibling::node()) then $trimmed-start else replace($trimmed-start, ' $', '')"/>
    </xsl:template>
    <xsl:template match="tei:date[@*]">
        <xsl:apply-templates/>
    </xsl:template>
    <xsl:template match="tei:div[not(@type = 'address')]">
        <xsl:apply-templates/>
    </xsl:template>
    <xsl:template match="tei:div[@type = 'address']">
        <div class="address-div">
            <xsl:apply-templates/>
        </div>
        <br/>
    </xsl:template>
    <xsl:template match="tei:gap">
        <xsl:choose>
            <xsl:when test="@reason = 'deleted'">
                <span class="del gap">
                    <xsl:attribute name="alt">
                        <xsl:value-of select="data(@reason)"/>
                    </xsl:attribute>
                    <xsl:text>[</xsl:text>
                    <xsl:apply-templates/>
                    <xsl:text>]</xsl:text>
                </span>
            </xsl:when>
            <xsl:when test="@reason = 'illegible'">
                <span class="gap">
                    <xsl:attribute name="alt">
                        <xsl:value-of select="data(@reason)"/>
                    </xsl:attribute>
                    <xsl:text>[</xsl:text>
                    <xsl:apply-templates/>
                    <xsl:text>]</xsl:text>
                </span>
            </xsl:when>
        </xsl:choose>
    </xsl:template>
    <xsl:template
        match="tei:gap[@unit = 'chars' and (@reason = 'illegible' or @reason = 'textualLoss')]">
        <span class="illegible">
            <xsl:value-of select="mam:gaps(@quantity)"/>
        </span>
    </xsl:template>
    <!-- Koordinaten eines Ortes (Format "48,2 16,3"): eigene Koordinaten, sonst die des nächsten übergeordneten Ortes (located_in_place) -->
    <xsl:function name="mam:place-geo" as="xs:string?">
        <xsl:param name="ref" as="xs:string?"/>
        <xsl:variable name="place" select="$back//tei:place[@xml:id = substring-after($ref, '#')]"/>
        <xsl:sequence select="string(($place/tei:location[@type = 'coords']/tei:geo, $place/tei:location[@type = 'located_in_place']/tei:geo)[normalize-space(.) != ''][1])[. != '']"/>
    </xsl:function>
    <!-- Zuordnung genauer Ort → übergeordneter Ort, erzeugt von python/make_place_city_mapping.py
         aus den beiden CMIF-Dateien; fehlt die Datei, bleibt es bei den genauen Orten -->
    <xsl:variable name="place-city-mapping-path" select="'../data/indices/place-city-mapping.xml'"/>
    <xsl:variable name="place-city-mapping" select="
            if (doc-available($place-city-mapping-path)) then
                doc($place-city-mapping-path)
            else
                ()"/>
    <xsl:key name="city-of-place" match="place" use="@ref"/>
    <!-- übergeordneter Ort eines placeName (Element mit @city-ref, Text = Name), sofern er vom
         genauen Ort abweicht und nicht ohnehin in dessen Namen steht ("Hotel Elefant [Graz]") -->
    <xsl:function name="mam:place-city" as="element()?">
        <xsl:param name="placeName" as="element()?"/>
        <xsl:variable name="city" select="
                if ($place-city-mapping and $placeName/@ref) then
                    key('city-of-place', substring-after($placeName/@ref, '#'), $place-city-mapping)[1]
                else
                    ()"/>
        <xsl:variable name="city-regex" select="replace(normalize-space($city), '([\\.\[\]\(\)\{\}\*\+\?\^\$\|-])', '\\$1')"/>
        <xsl:sequence select="$city[$city-regex != ''][not(matches(normalize-space($placeName), concat('(^|\W)', $city-regex, '(\W|$)')))]"/>
    </xsl:function>
    <xsl:function name="mam:gaps">
        <xsl:param name="anzahl"/>
        <xsl:text>×</xsl:text>
        <xsl:if test="$anzahl &gt; 1">
            <xsl:value-of select="mam:gaps($anzahl - 1)"/>
        </xsl:if>
    </xsl:function>
    <xsl:template match="tei:gap[@unit = 'lines' and @reason = 'illegible']">
        <div class="illegible">
            <xsl:text> [</xsl:text>
            <xsl:choose>
                <xsl:when test="@quantity = 1">
                    <xsl:text>eine Zeile</xsl:text>
                </xsl:when>
                <xsl:otherwise>
                    <xsl:value-of select="@quantity"/>
                    <xsl:text> Zeilen</xsl:text>
                </xsl:otherwise>
            </xsl:choose>
            <xsl:text> unleserlich] </xsl:text>
        </div>
    </xsl:template>
    <xsl:template match="tei:gap[@unit = 'lines' and @reason = 'textualLoss']">
        <div class="illegible">
            <xsl:text> [</xsl:text>
            <xsl:choose>
                <xsl:when test="@quantity = 1">
                    <xsl:text>eine Zeile</xsl:text>
                </xsl:when>
                <xsl:otherwise>
                    <xsl:value-of select="@quantity"/>
                    <xsl:text> Zeilen</xsl:text>
                </xsl:otherwise>
            </xsl:choose>
            <xsl:text> Textverlust] </xsl:text>
        </div>
    </xsl:template>
    <xsl:template match="tei:gap[@reason = 'outOfScope']">
        <span class="outOfScope">[…]</span>
    </xsl:template>
    <!-- Überschriften -->
    <xsl:template match="tei:head">
        <xsl:if test="@xml:id[starts-with(., 'org') or starts-with(., 'ue')]">
            <a>
                <xsl:attribute name="name">
                    <xsl:value-of select="@xml:id"/>
                </xsl:attribute>
                <xsl:text> </xsl:text>
            </a>
        </xsl:if>
        <a>
            <xsl:attribute name="name">
                <xsl:text>hd</xsl:text>
                <xsl:number level="any"/>
            </xsl:attribute>
            <xsl:text> </xsl:text>
        </a>
        <h3>
            <div>
                <xsl:apply-templates/>
            </div>
        </h3>
    </xsl:template>
    <xsl:template match="tei:item">
        <li>
            <xsl:apply-templates/>
        </li>
    </xsl:template>
    <xsl:template match="tei:l">
        <xsl:apply-templates/>
        <br/>
    </xsl:template>
    <xsl:template match="tei:lb">
        <br/>
    </xsl:template>
    <xsl:template match="tei:lg">
        <span style="display:block;margin: 1em 0;">
            <xsl:apply-templates/>
        </span>
    </xsl:template>
    <xsl:template match="tei:lg[@type = 'poem' and not(descendant::lg[@type = 'stanza'])]">
        <div class="editionText poem">
            <ul>
                <xsl:apply-templates/>
            </ul>
        </div>
    </xsl:template>
    <xsl:template match="tei:lg[@type = 'poem' and descendant::lg[@type = 'stanza']]">
        <div class="editionText poem">
            <xsl:apply-templates/>
        </div>
    </xsl:template>
    <xsl:template match="tei:lg[@type = 'stanza']">
        <ul>
            <xsl:apply-templates/>
        </ul>
        <xsl:if test="not(position() = last())">
            <br/>
        </xsl:if>
    </xsl:template>
    <xsl:template match="tei:list">
        <ul>
            <xsl:apply-templates/>
        </ul>
    </xsl:template>
    <!--    footnotes -->
    <xsl:template match="tei:note[@type = 'footnote']">
        <xsl:if test="preceding-sibling::*[1][name() = 'note' and @type = 'footnote']">
            <!-- Sonderregel für zwei Fußnoten in Folge -->
            <sup>
                <xsl:text>,</xsl:text>
            </sup>
        </xsl:if>
        <xsl:element name="a">
            <xsl:attribute name="class">
                <xsl:choose>
                    <xsl:when test="ancestor::tei:hi[@rend = 'pre-print'][ancestor::tei:note]">
                        <xsl:text>pre-print</xsl:text>
                    </xsl:when>
                    <xsl:otherwise>
                        <xsl:text>reference-black</xsl:text>
                    </xsl:otherwise>
                </xsl:choose>
            </xsl:attribute>
            <xsl:attribute name="href">
                <xsl:text>#footnote</xsl:text>
                <xsl:number level="any" count="tei:note[@type = 'footnote']" format="1"/>
            </xsl:attribute>
            <sup>
                <xsl:number level="any" count="tei:note[@type = 'footnote']" format="1"/>
            </sup>
        </xsl:element>
    </xsl:template>
    <xsl:template match="tei:note[@type = 'footnote']" mode="footnote">
        <xsl:element name="li">
            <xsl:attribute name="id">
                <xsl:text>footnote</xsl:text>
                <xsl:number level="any" count="tei:note[@type = 'footnote']" format="1"/>
            </xsl:attribute>
            <xsl:attribute name="class">
                <xsl:choose>
                    <xsl:when test="ancestor::tei:hi[@rend = 'pre-print'][ancestor::tei:note]">
                        <xsl:text>pre-print</xsl:text>
                    </xsl:when>
                    <xsl:otherwise>
                        <xsl:text>reference-black</xsl:text>
                    </xsl:otherwise>
                </xsl:choose>
            </xsl:attribute>
            <sup>
                <xsl:number level="any" count="tei:note[@type = 'footnote']" format="1"/>
            </sup>
            <xsl:text> </xsl:text>
            <xsl:apply-templates mode="footnote"/>
        </xsl:element>
    </xsl:template>
    <xsl:template match="tei:p[parent::tei:note]" mode="footnote">
        <xsl:if test="not(position() = 1)">
            <br/>
        </xsl:if>
        <xsl:apply-templates/>
    </xsl:template>
    <xsl:template match="tei:opener">
        <div class="editionText opener" style="margin-bottom: 0.75em;">
            <xsl:apply-templates/>
        </div>
    </xsl:template>
    <xsl:template match="tei:seg[tei:seg[@rend = 'left'] and tei:seg[@rend = 'right']]">
        <div class="editionText flexContainer">
            <span class="seg-left">
                <xsl:apply-templates select="tei:seg[@rend = 'left']"/>
            </span>
            <xsl:text> </xsl:text>
            <span class="seg-right">
                <xsl:apply-templates select="tei:seg[@rend = 'right']"/>
            </span>
        </div>
    </xsl:template>
    <xsl:template
        match="tei:p[ancestor::tei:body and not(ancestor::tei:note) and not(ancestor::tei:note[@type = 'footnote']) and not(ancestor::tei:caption) and not(parent::tei:bibl) and not(parent::tei:quote) and not(child::tei:space[@dim])] | tei:dateline | tei:closer | tei:seg[not(parent::tei:seg) and not(child::tei:seg[@rend = 'left' or @rend = 'right']) and not(tei:seg[@rend = 'left'] and tei:seg[@rend = 'right'])]">
        <xsl:choose>
            <xsl:when test="child::tei:seg">
                <div class="editionText flexContainer">
                    <span class="seg-left">
                        <xsl:apply-templates select="tei:seg[@rend = 'left']"/>
                    </span>
                    <xsl:text> </xsl:text>
                    <span class="seg-right">
                        <xsl:apply-templates select="tei:seg[@rend = 'right']"/>
                    </span>
                </div>
            </xsl:when>
            <xsl:when test="@rend = 'right'">
                <div align="right" class="editionText">
                    <xsl:apply-templates/>
                </div>
            </xsl:when>
            <xsl:when test="@rend = 'left'">
                <div align="left" class="editionText">
                    <xsl:apply-templates/>
                </div>
            </xsl:when>
            <xsl:when test="@rend = 'center'">
                <div align="center" class="editionText">
                    <xsl:apply-templates/>
                </div>
            </xsl:when>
            <xsl:when test="@rend = 'inline'">
                <div class="inline editionText">
                    <xsl:apply-templates/>
                </div>
            </xsl:when>
            <xsl:otherwise>
                <div class="editionText">
                    <xsl:apply-templates/>
                </div>
            </xsl:otherwise>
        </xsl:choose>
    </xsl:template>
    <xsl:template match="tei:p[parent::tei:quote]">
        <xsl:apply-templates/>
        <xsl:if test="not(position() = last())">
            <xsl:text> / </xsl:text>
        </xsl:if>
    </xsl:template>
    <xsl:template
        match="tei:p[not(parent::tei:quote) and (ancestor::tei:note or ancestor::tei:note[@type = 'footnote'] or ancestor::tei:caption or parent::tei:bibl)]">
        <xsl:choose>
            <xsl:when test="@rend = 'right'">
                <div align="right">
                    <xsl:apply-templates/>
                </div>
            </xsl:when>
            <xsl:when test="@rend = 'left'">
                <div align="left">
                    <xsl:apply-templates/>
                </div>
            </xsl:when>
            <xsl:when test="@rend = 'center'">
                <div align="center">
                    <xsl:apply-templates/>
                </div>
            </xsl:when>
            <xsl:when test="@rend = 'inline'">
                <div style="inline">
                    <xsl:apply-templates/>
                </div>
            </xsl:when>
            <xsl:otherwise>
                <div>
                    <xsl:apply-templates/>
                </div>
            </xsl:otherwise>
        </xsl:choose>
    </xsl:template>
    <xsl:template match="tei:persName[@key | @ref]">
        <xsl:element name="a">
            <xsl:attribute name="class">reference</xsl:attribute>
            <xsl:attribute name="data-type">listperson.xml</xsl:attribute>
            <xsl:attribute name="data-key">
                <xsl:value-of select="@key"/>
                <xsl:value-of select="@ref"/>
            </xsl:attribute>
            <xsl:value-of select="."/>
        </xsl:element>
    </xsl:template>
    <xsl:template match="tei:placeName[@key | @ref]">
        <xsl:element name="a">
            <xsl:attribute name="class">reference</xsl:attribute>
            <xsl:attribute name="data-type">listplace.xml</xsl:attribute>
            <xsl:attribute name="data-key">
                <xsl:value-of select="@key"/>
                <xsl:value-of select="@ref"/>
            </xsl:attribute>
            <xsl:value-of select="."/>
        </xsl:element>
    </xsl:template>
    <xsl:template match="tei:quote">
        <xsl:apply-templates/>
    </xsl:template>
    <xsl:template match="tei:row">
        <xsl:element name="tr">
            <xsl:apply-templates/>
        </xsl:element>
    </xsl:template>
    <xsl:template match="tei:salute[parent::tei:opener]">
        <p class="salute editionText">
            <xsl:apply-templates/>
        </p>
    </xsl:template>
    <xsl:template match="tei:salute[not(parent::tei:opener)]">
        <xsl:apply-templates/>
    </xsl:template>
    <xsl:template match="tei:signed">
        <xsl:if test="not(preceding-sibling::node()[1][self::tei:lb])">
            <xsl:text> </xsl:text>
        </xsl:if>
        <span class="editionText signed">
            <xsl:apply-templates/>
        </span>
    </xsl:template>
    <!--<xsl:template match="tei:space[@unit='chars' and not(@quantity = 1)]">
        <span class="space">
            <xsl:value-of select="
                    string-join((for $i in 1 to @quantity
                    return
                        '&#x00A0;'), '')"/>
        </span>
    </xsl:template>-->
    <xsl:template match="tei:space[@unit = 'chars' and @quantity = '1']">
        <xsl:text>&#x00A0;</xsl:text>
    </xsl:template>
    <xsl:template match="tei:space[@unit = 'chars' and @quantity = '1']" mode="verschachtelteA">
        <xsl:text>&#x00A0;</xsl:text>
    </xsl:template>
    <xsl:template match="tei:c[@rendition = '#gemination-m']" mode="verschachtelteA">
        <span class="gemination-m" data-original="mm" data-replacement="m̅">mm</span>
    </xsl:template>
    <xsl:template match="tei:c[@rendition = '#gemination-n']" mode="verschachtelteA">
        <span class="gemination-n" data-original="nn" data-replacement="n̅">nn</span>
    </xsl:template>
    <xsl:template match="tei:c[@rendition = '#langesS']" mode="verschachtelteA">
        <span class="langes-s" data-original="s" data-replacement="ſ">s</span>
    </xsl:template>
    <xsl:template
        match="text()[matches(., '\s+$') and following-sibling::node()[1][self::tei:space[@unit = 'chars' and @quantity = '1']]]"
        mode="verschachtelteA">
        <xsl:value-of select="replace(., '\s+$', '')"/>
    </xsl:template>
    <xsl:template
        match="text()[matches(., '^\s+') and preceding-sibling::node()[1][self::tei:space[@unit = 'chars' and @quantity = '1']]]"
        mode="verschachtelteA">
        <xsl:value-of select="replace(., '^\s+', '')"/>
    </xsl:template>
    <xsl:template match="tei:note" mode="verschachtelteA"/>
    <xsl:template match="tei:hi" mode="verschachtelteA">
        <xsl:element name="span">
            <xsl:attribute name="class">
                <xsl:choose>
                    <xsl:when test="@rend = 'underline'">
                        <xsl:choose>
                            <xsl:when test="@n = '1'">
                                <xsl:text>underline</xsl:text>
                            </xsl:when>
                            <xsl:when test="@n = '2'">
                                <xsl:text>doubleUnderline</xsl:text>
                            </xsl:when>
                            <xsl:otherwise>
                                <xsl:text>tripleUnderline</xsl:text>
                            </xsl:otherwise>
                        </xsl:choose>
                    </xsl:when>
                    <xsl:otherwise>
                        <xsl:value-of select="@rend"/>
                    </xsl:otherwise>
                </xsl:choose>
            </xsl:attribute>
            <xsl:apply-templates mode="verschachtelteA"/>
        </xsl:element>
    </xsl:template>
    <xsl:template match="tei:space[@unit = 'line']">
        <xsl:value-of select="mam:spaci-space(@quantity, @quantity)"/>
    </xsl:template>
    <xsl:template match="tei:space[@unit = 'chars' and not(@quantity = 1)]">
        <xsl:variable name="weite" select="0.5 * @quantity"/>
        <xsl:element name="span">
            <xsl:attribute name="style">
                <xsl:value-of select="concat('display:inline-block; width: ', $weite, 'em; ')"/>
            </xsl:attribute>
        </xsl:element>
    </xsl:template>
    <xsl:template match="tei:space[@dim = 'vertical' and not(@unit)]">
        <br/>
        <div>
            <xsl:attribute name="style">
                <xsl:choose>
                    <xsl:when test="@quantity">
                        <xsl:value-of select="concat('margin-bottom:', @quantity, 'em;')"/>
                    </xsl:when>
                    <xsl:otherwise>margin-bottom:1em;</xsl:otherwise>
                </xsl:choose>
            </xsl:attribute>
        </div>
    </xsl:template>
    <!-- Tabellen -->
    <xsl:template match="tei:table">
        <xsl:element name="table">
            <xsl:if test="@xml:id">
                <xsl:attribute name="id">
                    <xsl:value-of select="data(@xml:id)"/>
                </xsl:attribute>
            </xsl:if>
            <xsl:attribute name="class">
                <xsl:text>table editionText</xsl:text>
            </xsl:attribute>
            <!-- tbody bewusst ohne Klasse "table": sonst greift Bootstraps
                 ".table > :not(caption) > * > *" eine Ebene zu tief und gibt
                 Inline-Elementen in Zellen (z. B. span.langes-s) 0.5rem Padding -->
            <xsl:element name="tbody">
                <xsl:attribute name="class">
                    <xsl:text>editionText</xsl:text>
                </xsl:attribute>
                <xsl:apply-templates/>
            </xsl:element>
        </xsl:element>
    </xsl:template>
    <xsl:function name="mam:dots">
        <xsl:param name="anzahl"/>
        <xsl:text>.&#160;</xsl:text>
        <xsl:if test="$anzahl &gt; 1">
            <xsl:value-of select="mam:dots($anzahl - 1)"/>
        </xsl:if>
    </xsl:function>
    <!-- Wechsel der Schreiber <handShift -->
    <xsl:template match="tei:handShift[not(@scribe)]">
        <xsl:choose>
            <xsl:when test="@medium = 'typewriter'">
                <span class="typewriter">
                    <xsl:text>[maschinenschriftlich:] </xsl:text>
                </span>
            </xsl:when>
            <xsl:otherwise>
                <span class="handschriftlich">
                    <xsl:text>[handschriftlich:] </xsl:text>
                </span>
            </xsl:otherwise>
        </xsl:choose>
    </xsl:template>
    <xsl:template match="tei:handShift[@scribe]">
        <xsl:variable name="scribe">
            <xsl:value-of select="replace(@scribe, '#', '')"/>
        </xsl:variable>
        <span class="handschriftlich">
            <xsl:text>[handschriftlich </xsl:text>
            <span class="persons badge-item">
                <xsl:element name="a">
                    <xsl:attribute name="href">
                        <xsl:value-of select="concat($scribe, '.html')"/>
                    </xsl:attribute>
                    <xsl:attribute name="class">
                        <xsl:text>reference-black</xsl:text>
                    </xsl:attribute>
                    <xsl:variable name="schreibername"
                        select="ancestor::tei:TEI/tei:text[1]/tei:back[1]/tei:listPerson[1]/tei:person[@xml:id = $scribe]/tei:persName[1]"
                        as="node()"/>
                    <xsl:choose>
                        <xsl:when test="starts-with($schreibername/tei:surname, '??')">
                            <xsl:text>unbekannte Hand</xsl:text>
                        </xsl:when>
                        <xsl:otherwise>
                            <xsl:value-of
                                select="concat($schreibername/tei:forename, ' ', $schreibername/tei:surname)"
                            />
                        </xsl:otherwise>
                    </xsl:choose>
                </xsl:element>
            </span>
            <xsl:text>:] </xsl:text>
        </span>
    </xsl:template>
    <xsl:template match="tei:objectType">
        <!-- VVV -->
        <xsl:choose>
            <xsl:when test="text() != ''">
                <!-- für den Fall, dass Textinhalt, wird einfach dieser ausgegeben -->
                <xsl:value-of select="normalize-space(.)"/>
            </xsl:when>
            <xsl:when test="@ana">
                <xsl:choose>
                    <xsl:when test="@ana = 'fotografie'">
                        <xsl:text>Fotografie</xsl:text>
                    </xsl:when>
                    <xsl:when test="@ana = 'entwurf' and @corresp = 'brief'">
                        <xsl:text>Briefentwurf</xsl:text>
                    </xsl:when>
                    <xsl:when test="@ana = 'entwurf' and @corresp = 'telegramm'">
                        <xsl:text>Telegrammentwurf</xsl:text>
                    </xsl:when>
                    <xsl:when test="@ana = 'bildpostkarte'">
                        <xsl:text>Bildpostkarte</xsl:text>
                    </xsl:when>
                    <xsl:when test="@ana = 'postkarte'">
                        <xsl:text>Postkarte</xsl:text>
                    </xsl:when>
                    <xsl:when test="@ana = 'briefkarte'">
                        <xsl:text>Briefkarte</xsl:text>
                    </xsl:when>
                    <xsl:when test="@ana = 'visitenkarte'">
                        <xsl:text>Visitenkarte</xsl:text>
                    </xsl:when>
                    <xsl:when test="@corresp = 'widmung'">
                        <xsl:choose>
                            <xsl:when test="@ana = 'widmung_vorsatzblatt'">
                                <xsl:text>Widmung am Vorsatzblatt</xsl:text>
                            </xsl:when>
                            <xsl:when test="@ana = 'widmung_titelblatt'">
                                <xsl:text>Widmung am Titelblatt</xsl:text>
                            </xsl:when>
                            <xsl:when test="@ana = 'widmung_schmutztitel'">
                                <xsl:text>Widmung am Schmutztitel</xsl:text>
                            </xsl:when>
                            <xsl:when test="@ana = 'widmung_umschlag'">
                                <xsl:text>Widmung am Umschlag</xsl:text>
                            </xsl:when>
                        </xsl:choose>
                    </xsl:when>
                </xsl:choose>
            </xsl:when>
            <!-- ab hier ist nurmehr @corresp zu berücksichtigen, alle @ana-Fälle sind erledigt -->
            <xsl:when test="@corresp = 'anderes'">
                <xsl:text>Sonderfall</xsl:text>
            </xsl:when>
            <xsl:when test="@corresp = 'bild'">
                <xsl:text>Bild</xsl:text>
            </xsl:when>
            <xsl:when test="@corresp = 'brief'">
                <xsl:text>Brief</xsl:text>
            </xsl:when>
            <xsl:when test="@corresp = 'karte'">
                <xsl:text>Karte</xsl:text>
            </xsl:when>
            <xsl:when test="@corresp = 'kartenbrief'">
                <xsl:text>Kartenbrief</xsl:text>
            </xsl:when>
            <xsl:when test="@corresp = 'telegramm'">
                <xsl:text>Telegramm</xsl:text>
            </xsl:when>
            <xsl:when test="@corresp = 'kuvert'">
                <xsl:text>Kuvert</xsl:text>
            </xsl:when>
            <xsl:when test="@corresp = 'widmung'">
                <xsl:text>Widmung</xsl:text>
            </xsl:when>
        </xsl:choose>
    </xsl:template>
    <!-- Geschätzte Höhe eines Entitäten-Kästchens in Zeilen: Überschrift/Padding
        plus Einträge, lange Einträge (ca. 32 Zeichen pro Zeile) zählen mehrfach -->
    <xsl:function name="local:ent-hoehe" as="xs:double">
        <xsl:param name="g" as="element()"/>
        <xsl:sequence
            select="2 + sum(for $li in $g//*:li return ceiling(string-length(normalize-space($li)) div 32))"
        />
    </xsl:function>
    <!-- Verteilt die Entitäten-Kästchen auf Spalten. Jede Spalte ist eine Folge
        benachbarter Kästchen ($counts = Anzahl Kästchen je Spalte, $heights = geschätzte
        Höhe). Solange es mehr als 4 Spalten sind oder zwei Nachbarn übereinander nicht
        höher wären als die höchste Spalte, wird das niedrigste Nachbarpaar (bei Gleichstand
        das rechte) zu einer Spalte zusammengelegt. -->
    <xsl:function name="local:ent-spalten" as="xs:integer*">
        <xsl:param name="counts" as="xs:integer*"/>
        <xsl:param name="heights" as="xs:double*"/>
        <xsl:variable name="n" select="count($heights)" as="xs:integer"/>
        <xsl:choose>
            <xsl:when test="$n le 1">
                <xsl:sequence select="$counts"/>
            </xsl:when>
            <xsl:otherwise>
                <xsl:variable name="ps" as="xs:double*"
                    select="for $i in 1 to $n - 1 return $heights[$i] + $heights[$i + 1] + 0.8"/>
                <xsl:variable name="m" select="min($ps)" as="xs:double"/>
                <xsl:variable name="i" select="max(index-of($ps, $m))" as="xs:integer"/>
                <xsl:choose>
                    <xsl:when test="$n gt 4 or $m le max($heights)">
                        <xsl:sequence
                            select="local:ent-spalten((subsequence($counts, 1, $i - 1), $counts[$i] + $counts[$i + 1], subsequence($counts, $i + 2)), (subsequence($heights, 1, $i - 1), $m, subsequence($heights, $i + 2)))"
                        />
                    </xsl:when>
                    <xsl:otherwise>
                        <xsl:sequence select="$counts"/>
                    </xsl:otherwise>
                </xsl:choose>
            </xsl:otherwise>
        </xsl:choose>
    </xsl:function>
    <!-- Gibt die Kästchen spaltenweise aus; mehrere Kästchen einer Spalte in div.ent-stack -->
    <xsl:template name="ent-pack">
        <xsl:param name="groups" as="element()*"/>
        <xsl:param name="counts" as="xs:integer*"/>
        <xsl:if test="exists($groups) and exists($counts)">
            <xsl:variable name="n" select="$counts[1]" as="xs:integer"/>
            <xsl:choose>
                <xsl:when test="$n = 1">
                    <xsl:copy-of select="$groups[1]"/>
                </xsl:when>
                <xsl:otherwise>
                    <div class="ent-stack">
                        <xsl:copy-of select="subsequence($groups, 1, $n)"/>
                    </div>
                </xsl:otherwise>
            </xsl:choose>
            <xsl:call-template name="ent-pack">
                <xsl:with-param name="groups" select="subsequence($groups, $n + 1)"/>
                <xsl:with-param name="counts" select="subsequence($counts, 2)"/>
            </xsl:call-template>
        </xsl:if>
    </xsl:template>
    <!-- Titel eines verlinkten Briefs (rs[@type='letter']) aus dessen TEI-Datei -->
    <xsl:template name="brief-titel" as="xs:string?">
        <xsl:param name="id" as="xs:string"/>
        <xsl:variable name="pfad" select="concat('../data/editions/', $id, '.xml')"/>
        <xsl:if test="doc-available($pfad)">
            <xsl:sequence
                select="normalize-space(doc($pfad)/tei:TEI/tei:teiHeader/tei:fileDesc/tei:titleStmt/tei:title[@level = 'a'][1])"
            />
        </xsl:if>
    </xsl:template>
    <xsl:template name="rsmodal">
        <xsl:param name="modalId" as="xs:string"/>
        <xsl:param name="back" as="node()?"/>
        <div class="modal fade" id="{$modalId}" tabindex="-1" aria-labelledby="{$modalId}"
            aria-hidden="true">
            <div class="modal-dialog">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title" id="exampleModalLongTitle4">Auswahl</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"
                            aria-label="Schließen"/>
                    </div>
                    <div class="modal-body">
                        <ul>
                            <xsl:for-each
                                select="tokenize(normalize-space(replace($modalId, '(pmb\d+|L\d+)', ' $1 ')), ' ')">
                                <xsl:variable name="current" select="." as="xs:string"/>
                                <xsl:if test="matches(., '^L\d+$')">
                                    <li>
                                        <xsl:variable name="briefTitel" as="xs:string?">
                                            <xsl:call-template name="brief-titel">
                                                <xsl:with-param name="id" select="$current"/>
                                            </xsl:call-template>
                                        </xsl:variable>
                                        <a href="{$current}.html" class="letters">
                                            <xsl:value-of
                                                select="if (normalize-space($briefTitel) != '') then $briefTitel else $current"
                                            />
                                        </a>
                                    </li>
                                </xsl:if>
                                <xsl:if test=". != '' and not(matches(., '^L\d+$'))">
                                    <li>
                                        <xsl:variable name="eintrag"
                                            select="$back//tei:*[@xml:id = $current][1]"
                                            as="node()?"/>
                                        <xsl:variable name="typ" select="$eintrag/name()"
                                            as="xs:string?"/>
                                        <xsl:element name="a">
                                            <xsl:attribute name="href">
                                                <xsl:value-of select="concat($current, '.html')"/>
                                            </xsl:attribute>
                                            <!-- Add entity-specific CSS class for colored modal links -->
                                            <xsl:attribute name="class">
                                                <xsl:choose>
                                                  <xsl:when test="$typ = 'place'">places</xsl:when>
                                                  <xsl:when test="$typ = 'bibl'">works</xsl:when>
                                                  <xsl:when test="$typ = 'org'">orgs</xsl:when>
                                                  <xsl:when test="$typ = 'event'">events</xsl:when>
                                                  <xsl:when test="$typ = 'person'"
                                                  >persons</xsl:when>
                                                  <xsl:otherwise/>
                                                </xsl:choose>
                                            </xsl:attribute>
                                            <xsl:choose>
                                                <xsl:when test="$typ = 'place'">
                                                  <xsl:value-of select="$eintrag/tei:placeName[1]"/>
                                                </xsl:when>
                                                <xsl:when test="$typ = 'bibl'">
                                                  <xsl:value-of select="$eintrag/tei:title[1]"/>
                                                </xsl:when>
                                                <xsl:when test="$typ = 'org'">
                                                  <xsl:value-of select="$eintrag/tei:orgName[1]"/>
                                                </xsl:when>
                                                <xsl:when test="$typ = 'event'">
                                                  <xsl:value-of select="$eintrag/tei:eventName[1]"/>
                                                </xsl:when>
                                                <xsl:when test="$typ = 'person'">
                                                  <xsl:choose>
                                                  <xsl:when
                                                  test="$eintrag/tei:persName[1]/tei:forename and $eintrag/tei:persName[1]/tei:surname">
                                                  <xsl:value-of
                                                  select="concat($eintrag/tei:persName[1]/tei:forename, ' ', $eintrag/tei:persName[1]/tei:surname)"
                                                  />
                                                  </xsl:when>
                                                  <xsl:otherwise>
                                                  <xsl:value-of select="$eintrag/tei:persName[1]"/>
                                                  </xsl:otherwise>
                                                  </xsl:choose>
                                                </xsl:when>
                                                <xsl:otherwise>
                                                  <xsl:text>offen</xsl:text>
                                                </xsl:otherwise>
                                            </xsl:choose>
                                        </xsl:element>
                                    </li>
                                </xsl:if>
                            </xsl:for-each>
                        </ul>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal"
                            >Schließen</button>
                    </div>
                </div>
            </div>
        </div>
    </xsl:template>
    <!-- tei:rs -->
    <!-- erster Fall: alles ganz einfach, keine Verschachtelung, keine note: -->
    <xsl:template
        match="tei:rs[not(ancestor::tei:note)][not(ancestor::tei:rs) and not(descendant::tei:rs[not(ancestor::tei:note)]) and not(contains(@ref, ' '))] | tei:persName | tei:author | tei:placeName | tei:orgName | tei:eventName">
        <xsl:variable name="entity-typ" as="xs:string">
            <xsl:choose>
                <xsl:when test="@type = 'person'">
                    <xsl:text>persons</xsl:text>
                </xsl:when>
                <xsl:when test="@type = 'work'">
                    <xsl:text>works</xsl:text>
                </xsl:when>
                <xsl:when test="@type = 'place'">
                    <xsl:text>places</xsl:text>
                </xsl:when>
                <xsl:when test="@type = 'org'">
                    <xsl:text>orgs</xsl:text>
                </xsl:when>
                <xsl:when test="@type = 'event'">
                    <xsl:text>events</xsl:text>
                </xsl:when>
                <xsl:when test="@type = 'letter'">
                    <xsl:text>letters</xsl:text>
                </xsl:when>
            </xsl:choose>
        </xsl:variable>
        <span>
            <xsl:attribute name="class">
                <xsl:value-of select="concat($entity-typ, ' badge-item entity')"/>
            </xsl:attribute>
            <xsl:element name="a">
                <xsl:attribute name="href">
                    <xsl:value-of select="concat(replace(@ref, '#', ''), '.html')"/>
                </xsl:attribute>
                <xsl:if test="@type = 'letter'">
                    <xsl:variable name="briefTitel" as="xs:string?">
                        <xsl:call-template name="brief-titel">
                            <xsl:with-param name="id" select="replace(@ref, '#', '')"/>
                        </xsl:call-template>
                    </xsl:variable>
                    <xsl:if test="normalize-space($briefTitel) != ''">
                        <xsl:attribute name="title" select="$briefTitel"/>
                    </xsl:if>
                </xsl:if>
                <xsl:choose>
                    <xsl:when
                        test="ancestor::tei:hi[@rend = 'pre-print'] and not(ancestor::tei:note)">
                        <xsl:attribute name="class">
                            <xsl:text>pre-print</xsl:text>
                        </xsl:attribute>
                    </xsl:when>
                    <xsl:when test="ancestor::tei:note[ancestor::tei:hi[@rend = 'pre-print']]">
                        <xsl:attribute name="class">
                            <xsl:text>reference-black</xsl:text>
                        </xsl:attribute>
                    </xsl:when>
                    <xsl:when
                        test="ancestor::tei:hi[(@rend = 'stamp' and not(ancestor::tei:note)) or (ancestor::tei:note and ancestor::tei:hi[@rend = 'stamp' and ancestor::tei:note])]">
                        <xsl:attribute name="class">
                            <xsl:text>stamp</xsl:text>
                        </xsl:attribute>
                    </xsl:when>
                    <xsl:when test="ancestor::tei:damage">
                        <xsl:attribute name="class">
                            <xsl:text>damage-critical</xsl:text>
                        </xsl:attribute>
                    </xsl:when>
                    <xsl:when
                        test="ancestor::tei:p[ancestor::tei:body and not(ancestor::tei:note) and not(parent::tei:bibl)] or ancestor::tei:opener or ancestor::tei:addrLine or ancestor::tei:signed or ancestor::tei:salute[parent::tei:opener] or ancestor::tei:seg[not(parent::tei:seg)] or ancestor::tei:dateline or ancestor::tei:closer or ancestor::tei:lg or ancestor::tei:l or ancestor::tei:table">
                        <xsl:attribute name="class">
                            <xsl:text>reference-black</xsl:text>
                        </xsl:attribute>
                    </xsl:when>
                </xsl:choose>
                <xsl:apply-templates/>
            </xsl:element>
        </span>
    </xsl:template>
    <!-- zweiter Fall: rs ist nicht in einem note und hat entweder mehrere Werte im @ref oder einen Nachkommen,
    der ebenfalls ein @ref hat (und auch nicht im note steht) -->
    <xsl:template
        match="tei:rs[not(ancestor::tei:note) and contains(@ref, ' ') or descendant::tei:rs[not(ancestor::tei:note)]]">
        <xsl:variable name="modalId1" as="xs:string">
            <xsl:value-of select=".//@ref[not(ancestor::tei:note)]"/>
        </xsl:variable>
        <xsl:variable name="modalId">
            <xsl:value-of select="xs:string(replace(replace($modalId1, ' #', ''), '#', ''))"/>
        </xsl:variable>
        <!-- Create entity-specific span wrapper for colored underlines on nested rs elements -->
        <xsl:variable name="entity-classes">
            <xsl:call-template name="get-nested-entity-classes"/>
        </xsl:variable>
        <span class="{$entity-classes} entity">
            <xsl:element name="a">
                <xsl:attribute name="class">
                    <xsl:text>reference-black</xsl:text>
                </xsl:attribute>
                <xsl:attribute name="data-bs-toggle">modal</xsl:attribute>
                <xsl:attribute name="data-bs-target">
                    <xsl:value-of select="concat('#', $modalId)"/>
                </xsl:attribute>
                <xsl:choose>
                    <xsl:when
                        test="ancestor::tei:hi[(@rend = 'stamp' and not(ancestor::tei:note)) or (ancestor::tei:note and ancestor::tei:hi[@rend = 'stamp' and ancestor::tei:note])]">
                        <span class="stamp">
                            <xsl:apply-templates mode="verschachtelteA"/>
                        </span>
                    </xsl:when>
                    <xsl:when
                        test="ancestor::tei:hi[(@rend = 'pre-print' and not(ancestor::tei:note)) or (ancestor::tei:note and ancestor::tei:hi[@rend = 'pre-print' and ancestor::tei:note])]">
                        <span class="pre-print">
                            <xsl:apply-templates mode="verschachtelteA"/>
                        </span>
                    </xsl:when>
                    <xsl:otherwise>
                        <xsl:apply-templates mode="verschachtelteA"/>
                    </xsl:otherwise>
                </xsl:choose>
                <!-- hier die Sonderregeln für ein solches rs -->
            </xsl:element>
        </span>
    </xsl:template>
    <!-- Ein rs, das in einem anderen enthalten wird, wird ausgegeben, aber nicht mehr weiter zu einem Link etc. -->
    <xsl:template match="tei:rs" mode="verschachtelteA">
        <xsl:variable name="entity-typ" as="xs:string">
            <xsl:choose>
                <xsl:when test="@type = 'person'">persons</xsl:when>
                <xsl:when test="@type = 'work'">works</xsl:when>
                <xsl:when test="@type = 'place'">places</xsl:when>
                <xsl:when test="@type = 'org'">orgs</xsl:when>
                <xsl:when test="@type = 'event'">events</xsl:when>
                <xsl:when test="@type = 'letter'">letters</xsl:when>
                <xsl:otherwise/>
            </xsl:choose>
        </xsl:variable>
        <xsl:choose>
            <xsl:when test="$entity-typ != ''">
                <span class="{$entity-typ} entity">
                    <xsl:apply-templates mode="verschachtelteA"/>
                </span>
            </xsl:when>
            <xsl:otherwise>
                <xsl:apply-templates mode="verschachtelteA"/>
            </xsl:otherwise>
        </xsl:choose>
    </xsl:template>
    <!-- Nun ein einfaches rs in einer note -->
    <xsl:template
        match="tei:rs[ancestor::tei:note][not(ancestor::tei:rs[ancestor::tei:note]) and not(descendant::tei:rs) and not(contains(@ref, ' '))]">
        <xsl:variable name="entity-typ" as="xs:string">
            <xsl:choose>
                <xsl:when test="@type = 'person'">
                    <xsl:text>persons</xsl:text>
                </xsl:when>
                <xsl:when test="@type = 'work'">
                    <xsl:text>works</xsl:text>
                </xsl:when>
                <xsl:when test="@type = 'place'">
                    <xsl:text>places</xsl:text>
                </xsl:when>
                <xsl:when test="@type = 'org'">
                    <xsl:text>orgs</xsl:text>
                </xsl:when>
                <xsl:when test="@type = 'event'">
                    <xsl:text>events</xsl:text>
                </xsl:when>
                <xsl:when test="@type = 'letter'">
                    <xsl:text>letters</xsl:text>
                </xsl:when>
            </xsl:choose>
        </xsl:variable>
        <span>
            <xsl:attribute name="class">
                <xsl:value-of select="concat($entity-typ, ' badge-item entity')"/>
            </xsl:attribute>
            <xsl:element name="a">
                <xsl:attribute name="href">
                    <xsl:value-of select="concat(replace(@ref, '#', ''), '.html')"/>
                </xsl:attribute>
                <xsl:if test="@type = 'letter'">
                    <xsl:variable name="briefTitel" as="xs:string?">
                        <xsl:call-template name="brief-titel">
                            <xsl:with-param name="id" select="replace(@ref, '#', '')"/>
                        </xsl:call-template>
                    </xsl:variable>
                    <xsl:if test="normalize-space($briefTitel) != ''">
                        <xsl:attribute name="title" select="$briefTitel"/>
                    </xsl:if>
                </xsl:if>
                <xsl:choose>
                    <xsl:when test="ancestor::tei:hi[@rend = 'pre-print'][ancestor::tei:note]">
                        <xsl:attribute name="class">
                            <xsl:text>pre-print</xsl:text>
                        </xsl:attribute>
                    </xsl:when>
                    <xsl:when test="ancestor::tei:hi[@rend = 'pre-print']">
                        <xsl:attribute name="class">
                            <xsl:text>reference-black</xsl:text>
                        </xsl:attribute>
                    </xsl:when>
                    <xsl:when
                        test="ancestor::tei:hi[(@rend = 'stamp' and not(ancestor::tei:note)) or (ancestor::tei:note and ancestor::tei:hi[@rend = 'stamp' and ancestor::tei:note])]">
                        <xsl:attribute name="class">
                            <xsl:text>stamp</xsl:text>
                        </xsl:attribute>
                    </xsl:when>
                    <xsl:when test="ancestor::tei:damage">
                        <xsl:attribute name="class">
                            <xsl:text>damage-critical</xsl:text>
                        </xsl:attribute>
                    </xsl:when>
                    <xsl:when
                        test="ancestor::tei:p[ancestor::tei:body and not(ancestor::tei:note) and not(parent::tei:bibl)] or ancestor::tei:opener or ancestor::tei:addrLine or ancestor::tei:signed or ancestor::tei:salute[parent::tei:opener] or ancestor::tei:seg[not(parent::tei:seg)] or ancestor::tei:dateline or ancestor::tei:closer or ancestor::tei:lg">
                        <xsl:attribute name="class">
                            <xsl:text>reference-black</xsl:text>
                        </xsl:attribute>
                    </xsl:when>
                </xsl:choose>
                <xsl:apply-templates/>
            </xsl:element>
        </span>
    </xsl:template>
    <!-- ein verschachteltes rs in note -->
    <xsl:template match="tei:rs[ancestor::tei:note][contains(@ref, ' ') or descendant::tei:rs]">
        <xsl:variable name="modalId1" as="xs:string">
            <xsl:value-of select=".//@ref"/>
        </xsl:variable>
        <xsl:variable name="modalId">
            <xsl:value-of select="xs:string(replace(replace($modalId1, ' #', ''), '#', ''))"/>
        </xsl:variable>
        <!-- Create entity-specific span wrapper for colored underlines on nested rs elements in notes -->
        <xsl:variable name="entity-classes">
            <xsl:call-template name="get-nested-entity-classes-note"/>
        </xsl:variable>
        <span class="{$entity-classes} entity">
            <xsl:element name="a">
                <xsl:attribute name="class">
                    <xsl:text>reference-black</xsl:text>
                </xsl:attribute>
                <xsl:attribute name="data-bs-toggle">modal</xsl:attribute>
                <xsl:attribute name="data-bs-target">
                    <xsl:value-of select="concat('#', $modalId)"/>
                </xsl:attribute>
                <xsl:apply-templates mode="verschachtelteA"/>
                <!-- hier die Sonderregeln für ein solches rs -->
            </xsl:element>
        </span>
    </xsl:template>
    <!-- Template to determine entity classes for nested rs elements -->
    <xsl:template name="get-nested-entity-classes">
        <xsl:param name="back" select="//tei:back" as="node()?"/>
        <xsl:variable name="current-element" select="." as="node()"/>
        <xsl:variable name="all-refs" as="xs:string*">
            <xsl:for-each select=".//@ref[not(ancestor::tei:note)]">
                <xsl:for-each select="tokenize(., ' ')">
                    <xsl:if test="normalize-space(.) != ''">
                        <xsl:value-of select="replace(normalize-space(.), '^#', '')"/>
                    </xsl:if>
                </xsl:for-each>
            </xsl:for-each>
        </xsl:variable>
        <xsl:variable name="entity-types" as="xs:string*">
            <xsl:for-each select="$all-refs">
                <xsl:variable name="ref" select="."/>
                <xsl:variable name="entity" select="$back//tei:*[@xml:id = $ref][1]"/>
                <xsl:choose>
                    <xsl:when test="matches($ref, '^L\d+$')">letters</xsl:when>
                    <xsl:when test="$entity/name() = 'person'">persons</xsl:when>
                    <xsl:when test="$entity/name() = 'place'">places</xsl:when>
                    <xsl:when test="$entity/name() = 'org'">orgs</xsl:when>
                    <xsl:when test="$entity/name() = 'bibl'">works</xsl:when>
                    <xsl:when test="$entity/name() = 'event'">events</xsl:when>
                    <xsl:otherwise>
                        <!-- Fallback to @type of current rs element if entity lookup fails -->
                        <xsl:choose>
                            <xsl:when test="$current-element/@type = 'person'">persons</xsl:when>
                            <xsl:when test="$current-element/@type = 'place'">places</xsl:when>
                            <xsl:when test="$current-element/@type = 'org'">orgs</xsl:when>
                            <xsl:when test="$current-element/@type = 'work'">works</xsl:when>
                            <xsl:when test="$current-element/@type = 'event'">events</xsl:when>
                            <xsl:when test="$current-element/@type = 'letter'">letters</xsl:when>
                        </xsl:choose>
                    </xsl:otherwise>
                </xsl:choose>
            </xsl:for-each>
        </xsl:variable>
        <!-- Return unique entity types joined with space -->
        <xsl:value-of select="string-join(distinct-values($entity-types), ' ')"/>
    </xsl:template>
    <!-- Template to determine entity classes for nested rs elements in notes -->
    <xsl:template name="get-nested-entity-classes-note">
        <xsl:param name="back" select="//tei:back" as="node()?"/>
        <xsl:variable name="current-element" select="." as="node()"/>
        <xsl:variable name="all-refs" as="xs:string*">
            <xsl:for-each select=".//@ref[ancestor::tei:note]">
                <xsl:for-each select="tokenize(., ' ')">
                    <xsl:if test="normalize-space(.) != ''">
                        <xsl:value-of select="replace(normalize-space(.), '^#', '')"/>
                    </xsl:if>
                </xsl:for-each>
            </xsl:for-each>
        </xsl:variable>
        <xsl:variable name="entity-types" as="xs:string*">
            <xsl:for-each select="$all-refs">
                <xsl:variable name="ref" select="."/>
                <xsl:variable name="entity" select="$back//tei:*[@xml:id = $ref][1]"/>
                <xsl:choose>
                    <xsl:when test="matches($ref, '^L\d+$')">letters</xsl:when>
                    <xsl:when test="$entity/name() = 'person'">persons</xsl:when>
                    <xsl:when test="$entity/name() = 'place'">places</xsl:when>
                    <xsl:when test="$entity/name() = 'org'">orgs</xsl:when>
                    <xsl:when test="$entity/name() = 'bibl'">works</xsl:when>
                    <xsl:when test="$entity/name() = 'event'">events</xsl:when>
                    <xsl:otherwise>
                        <!-- Fallback to @type of current rs element if entity lookup fails -->
                        <xsl:choose>
                            <xsl:when test="$current-element/@type = 'person'">persons</xsl:when>
                            <xsl:when test="$current-element/@type = 'place'">places</xsl:when>
                            <xsl:when test="$current-element/@type = 'org'">orgs</xsl:when>
                            <xsl:when test="$current-element/@type = 'work'">works</xsl:when>
                            <xsl:when test="$current-element/@type = 'event'">events</xsl:when>
                            <xsl:when test="$current-element/@type = 'letter'">letters</xsl:when>
                        </xsl:choose>
                    </xsl:otherwise>
                </xsl:choose>
            </xsl:for-each>
        </xsl:variable>
        <!-- Return unique entity types joined with space -->
        <xsl:value-of select="string-join(distinct-values($entity-types), ' ')"/>
    </xsl:template>
    <xsl:template
        match="tei:rs[@type = 'work' and not(ancestor::tei:quote) and ancestor::tei:note[not(@type = 'footnote')] and not(@subtype = 'implied')]/text()">
        <span class="works {substring-after(@rendition, '#')}" id="{@xml:id}">
            <span class="italics">
                <xsl:value-of select="."/>
            </span>
        </span>
    </xsl:template>
    <xsl:template match="tei:ref[@type = 'DOI' or @type = 'URL' and not(ancestor::tei:biblStruct)]">
        <xsl:element name="a">
            <xsl:attribute name="href">
                <xsl:value-of select="@target"/>
            </xsl:attribute>
            <xsl:attribute name="target">
                <xsl:text>_blank</xsl:text>
            </xsl:attribute>
            <xsl:value-of select="@target"/>
        </xsl:element>
    </xsl:template>
    <!-- karte-mit-datum kommt aus schnitzler-chronik.xsl; das generische Template
         behandelt Modal- und Drawer-Fall (drawer:open + IntersectionObserver)
         und bringt die chronik-card-Klassen mit (break-inside: avoid gegen
         Spaltenumbruch der Karte). -->
    <!-- Überschreibt das gleichnamige Template aus schnitzler-chronik.xsl:
         role="img" auf den Icon-<i>-Elementen, weil aria-label sonst auf <i>
         nicht zulässig ist (axe: aria-prohibited-attr). Kann entfallen, sobald
         der Fix im schnitzler-chronik-static-Repo veröffentlicht ist. -->
    <xsl:template match="tei:event/tei:desc" mode="desc">
        <xsl:for-each select="*[starts-with(name(), 'list')]">
            <div class="chronik-entities">
                <xsl:choose>
                    <xsl:when test="self::tei:listPlace">
                        <i class="fa-solid fa-location-dot" role="img" title="Orte"
                            aria-label="Orte"/>
                    </xsl:when>
                    <xsl:when test="self::tei:listPerson">
                        <i class="fa-solid fa-users" role="img" title="Personen"
                            aria-label="Personen"/>
                    </xsl:when>
                    <xsl:when test="self::tei:listOrg">
                        <i class="fa-solid fa-building-columns" role="img" title="Organisationen"
                            aria-label="Organisationen"/>
                    </xsl:when>
                    <xsl:when test="self::tei:listBibl">
                        <i class="fa-regular fa-image" role="img" title="Werke" aria-label="Werke"/>
                    </xsl:when>
                </xsl:choose>
                <xsl:apply-templates select="." mode="desc"/>
            </div>
        </xsl:for-each>
        <xsl:apply-templates select="tei:*[not(starts-with(name(), 'list'))]" mode="desc"/>
        <xsl:if test="text()[normalize-space(.) != '']">
            <p class="chronik-text">
                <xsl:value-of
                    select="normalize-space(string-join(text()[normalize-space(.) != ''], ' '))"/>
            </p>
        </xsl:if>
    </xsl:template>
</xsl:stylesheet>
