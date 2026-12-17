<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns="http://www.w3.org/1999/xhtml"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:tei="http://www.tei-c.org/ns/1.0"
    xmlns:xs="http://www.w3.org/2001/XMLSchema" xmlns:local="http://dse-static.foo.bar"
    version="2.0" exclude-result-prefixes="xsl tei xs local">
    <xsl:import href="./partials/html_navbar.xsl"/>
    <xsl:import href="./partials/html_head.xsl"/>
    <xsl:import href="partials/html_footer.xsl"/>
    <xsl:output encoding="UTF-8" media-type="text/html" method="xhtml" version="1.0" indent="yes"
        omit-xml-declaration="yes"/>
    <!-- Sprungmarken (Auswahlfeld "Zu Ort springen"): Wien und danach alphabetisch die anderen
         Orte, an denen mindestens $sprungziel-min-briefe Briefe Station machten. Welcher Ort zu
         welcher Stadt gehört, steht in schnitzler-briefe-cmif.xml: Sie enthält dieselben Briefe mit
         denselben Stationen wie die Briefe selbst, die Orte sind aber durch den übergeordneten Ort
         ersetzt (z. B. Wien statt einer Adresse in Wien). Fehlt die Datei oder ein Brief darin,
         zählen für diesen Brief die genauen Orte. -->
    <xsl:variable name="sprungziel-min-briefe" select="10"/>
    <xsl:variable name="listplace" select="document('../data/indices/listplace.xml')"/>
    <xsl:key name="place-by-id" match="tei:place" use="@xml:id"/>
    <xsl:variable name="cmif-staedte-pfad" select="'../data/indices/schnitzler-briefe-cmif.xml'"/>
    <xsl:variable name="cmif-staedte"
        select="if (doc-available($cmif-staedte-pfad)) then doc($cmif-staedte-pfad) else ()"/>
    <xsl:key name="cmif-brief" match="tei:correspDesc" use="@xml:id"/>
    <!-- je Station eines Briefs "Stadt-ID genaue-ID Brief-ID" (IDs ohne "pmb") -->
    <xsl:variable name="stadt-ort-paare" as="xs:string*">
        <xsl:for-each select="collection('../data/editions/?select=*.xml')/tei:TEI">
            <xsl:variable name="brief-id"
                select="replace(tokenize(document-uri(/), '/')[last()], '\.xml$', '')"/>
            <xsl:variable name="cd" select="tei:teiHeader[1]/tei:profileDesc[1]/tei:correspDesc[1]"/>
            <xsl:variable name="stadt-cd" as="element(tei:correspDesc)?"
                select="((if ($cmif-staedte) then key('cmif-brief', $brief-id, $cmif-staedte) else ()), $cd)[1]"/>
            <xsl:for-each select="$cd/tei:correspAction">
                <xsl:variable name="i" select="position()"/>
                <xsl:variable name="genau" select="string(tei:placeName[1]/@ref)"/>
                <xsl:variable name="stadt"
                    select="string($stadt-cd/tei:correspAction[$i]/tei:placeName[1]/@ref)"/>
                <xsl:if test="starts-with($genau, '#pmb') and starts-with($stadt, '#pmb')">
                    <xsl:sequence
                        select="concat(substring-after($stadt, '#pmb'), ' ', substring-after($genau, '#pmb'), ' ', $brief-id)"/>
                </xsl:if>
            </xsl:for-each>
        </xsl:for-each>
    </xsl:variable>
    <xsl:template match="/">
        <xsl:variable name="doc_title" select="'Postwege'"/>
        <xsl:text disable-output-escaping="yes">&lt;!DOCTYPE html&gt;</xsl:text>
        <html xmlns="http://www.w3.org/1999/xhtml" style="hyphens: auto;" lang="de" xml:lang="de">
            <xsl:call-template name="html_head">
                <xsl:with-param name="html_title" select="$doc_title"/>
            </xsl:call-template>
            <link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css"
                integrity="sha256-p4NxAoJBhIIN+hmNHrzRCf9tD/miZyoHS5obTRR9BMY="
                crossorigin=""/>
            <script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js" integrity="sha256-20nQCchB9co0qIjJZRGuk2/Z9VM+kNiyxNV1lvTlZBo=" crossorigin=""/>
            <body class="page">
                <div class="hfeed site" id="page">
                    <xsl:call-template name="nav_bar"/>
                    <div class="container">
                        <!-- Breadcrumbs -->
                        <nav class="crumbs mt-1" aria-label="Brotkrumennavigation" style="--project-color: {$current-colour};">
                            <span class="type-pill">Karten</span> <span class="sep">/</span>
                            <xsl:text>Postwege</xsl:text>
                        </nav>
                        <div class="card">
                            <div class="card-header">
                                <h1>Postwege</h1>
                            </div>
                            <div class="card-body">
                                <div id="container"
                                    style="height:600px; width:100%; margin: 0 auto 20px; border-radius:4px;"/>
                                <script src="js/postwege_weights_directed.js"/>
                                <style type="text/css">
                                    #toggle-uncertain:checked { background-color: #A63437; border-color: #A63437; }
                                    #ort-sprung { width: auto; max-width: 100%; }
                                </style>
                                <div class="mb-2">
                                    <button type="button" class="btn btn-sm btn-outline-secondary"
                                        id="toggle-info" aria-expanded="false"
                                        aria-controls="postwege-info">
                                        <span aria-hidden="true">ⓘ</span> Infotext anzeigen
                                    </button>
                                </div>
                                <div id="postwege-info" class="alert alert-light border mb-3" hidden="hidden">
                                    <p class="mb-2">Die Karte zeigt die Postwege der Korrespondenzstücke in
                                        der Edition: Jede Linie verbindet den Ort, an dem ein Brief
                                        abgeschickt wurde, mit dem Ort, an dem er empfangen wurde, wobei
                                        er über weitere Stationen (z. B. Postämter) geleitet worden sein kann. Je mehr Briefe
                                        denselben Weg nahmen, desto dicker erscheint die Linie; die Größe
                                        der Kreise entspricht der Zahl der Briefe, die an einem Ort
                                        geschrieben oder empfangen wurden. Die <span style="color:#A63437;">rote</span> Projektfarbe verweist
                                        auf von Schnitzler verfasste Korrespondenzstücke, <span style="color:#1C6E8C;">blau</span> auf solche,
                                        die an ihn gerichtet waren. Umfeldbriefe sind in  <span style="color:#68825b;">grün</span>  dargestellt.</p>
                                   <p>Derzeit ist es nicht möglich, Absendeorte statt über die Adresse über
                            den übergeordneten Ort (z. B. Wien) zu finden. An der Behebung wird gearbeitet.</p>
                                    <p>Über das Auswahlfeld »Zu Ort springen« zeigt die Karte
                                        Wien oder einen anderen häufigen Ort im Ausschnitt; alle
                                        Verbindungen bleiben dabei sichtbar.</p>
                                    <p class="mb-0">Die Tabelle darunter steuert die Karte: Wenn Sie
                                        in den Spaltenköpfen filtern, zeigt die Karte nur die
                                        passenden Briefe.</p>
                                </div>
                                <div class="d-flex flex-wrap align-items-center mb-3" style="column-gap: 1.5rem; row-gap: .5rem;">
                                    <div class="d-flex align-items-center" style="gap: .5rem;">
                                        <label class="mb-0 text-nowrap" for="ort-sprung">Zu Ort springen:</label>
                                        <!-- Optionen: Wien zuerst, dann alphabetisch; data-orte = die genauen
                                             Orte (Stationen), die zu diesem Ort gehören, für den Kartenausschnitt -->
                                        <select class="form-select form-select-sm" id="ort-sprung">
                                            <option value="">Gesamtübersicht</option>
                                            <xsl:for-each-group select="$stadt-ort-paare"
                                                group-by="tokenize(., ' ')[1]">
                                                <xsl:sort select="current-grouping-key() != '50'"/>
                                                <!-- alphabetisch ohne Diakritika; Leerzeichen zählen mit
                                                     (Bad Ischl vor Baden bei Wien) -->
                                                <xsl:sort
                                                    select="replace(normalize-unicode(lower-case(normalize-space(key('place-by-id', concat('pmb', current-grouping-key()), $listplace)[1]/tei:placeName[1])), 'NFD'), '\p{M}', '')"/>
                                                <xsl:variable name="id" select="current-grouping-key()"/>
                                                <xsl:variable name="ort"
                                                    select="key('place-by-id', concat('pmb', $id), $listplace)[1]"/>
                                                <xsl:variable name="geo"
                                                    select="tokenize(normalize-space(string($ort/tei:location[@type = 'coords'][1]/tei:geo[1])), ' ')"/>
                                                <xsl:variable name="breite" select="translate(string($geo[1]), ',', '.')"/>
                                                <xsl:variable name="laenge" select="translate(string($geo[2]), ',', '.')"/>
                                                <xsl:variable name="briefe"
                                                    select="count(distinct-values(for $p in current-group() return tokenize($p, ' ')[3]))"/>
                                                <xsl:if
                                                    test="($id = '50' or $briefe ge $sprungziel-min-briefe) and $breite castable as xs:decimal and $laenge castable as xs:decimal and not(starts-with(string($ort/tei:desc[@type = 'entity_type'][1]), 'A.PCL'))">
                                                    <option value="{$id}" data-lat="{xs:decimal($breite)}"
                                                        data-lon="{xs:decimal($laenge)}"
                                                        data-orte="{string-join(distinct-values(($id, for $p in current-group() return tokenize($p, ' ')[2])), ' ')}">
                                                        <xsl:value-of select="normalize-space($ort/tei:placeName[1])"/>
                                                    </option>
                                                </xsl:if>
                                            </xsl:for-each-group>
                                        </select>
                                    </div>
                                    <div class="form-check form-switch mb-0">
                                        <input class="form-check-input" type="checkbox" id="toggle-uncertain" checked="checked"/>
                                        <label class="form-check-label" for="toggle-uncertain">Unsichere Datierungen anzeigen</label>
                                    </div>
                                </div>
                                <div>
                                <table class="table table-sm display"
                                    id="tabulator-table-correspaction">
                                    <thead>
                                        <tr>
                                            <th scope="col" tabulator-headerFilter="input"
                                                tabulator-formatter="html">Titel</th>
                                            <th scope="col" tabulator-headerFilter="input"
                                                tabulator-formatter="html">Sendedatum</th>
                                            <th scope="col" tabulator-headerFilter="input"
                                                tabulator-formatter="html">Sendeort</th>
                                            <th scope="col" tabulator-headerFilter="input"
                                                tabulator-formatter="html">weitere Stationen</th>
                                            <th scope="col" tabulator-headerFilter="input"
                                                tabulator-formatter="html">Empfangsdatum</th>
                                            <th scope="col" tabulator-headerFilter="input"
                                                tabulator-formatter="html">Empfangsort</th>
                                            <!-- tabulator-visible="false" an den versteckten Spalten: Tabulator legt
                                                 zuerst aus den th vorläufige Spalten an (je 40px) und klappt dabei
                                                 schon mobil Spalten ein; dieser Zähler wird nicht zurückgesetzt,
                                                 wenn autoColumns die richtigen Spalten anlegt. Zählten die
                                                 versteckten Spalten mit, klappte mobil die falsche Spalte ein. -->
                                            <th scope="col" tabulator-visible="false">fromId</th>
                                            <th scope="col" tabulator-visible="false">toId</th>
                                            <th scope="col" tabulator-visible="false">routeIds</th>
                                            <th scope="col" tabulator-visible="false">uncertain</th>
                                            <th scope="col" tabulator-visible="false">kategorie</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <xsl:for-each
                                            select="collection('../data/editions/?select=*.xml')/tei:TEI">
                                            <xsl:variable name="full_path">
                                                <xsl:value-of select="document-uri(/)"/>
                                            </xsl:variable>
                                            <xsl:variable name="uncertain">
                                                <xsl:choose>
                                                    <xsl:when test="contains(descendant::tei:teiHeader[1]/tei:profileDesc[1]/tei:correspDesc[1]/tei:correspAction[@type='sent'][1]/tei:date, '?') or contains(descendant::tei:teiHeader[1]/tei:profileDesc[1]/tei:correspDesc[1]/tei:correspAction[@type='received'][1]/tei:date, '?')">
                                                        <xsl:text>true</xsl:text>
                                                    </xsl:when>
                                                    <xsl:otherwise>
                                                        <xsl:text>false</xsl:text>
                                                    </xsl:otherwise>
                                                </xsl:choose>
                                            </xsl:variable>
                                            <xsl:variable name="from-id">
                                                <xsl:value-of select="replace(descendant::tei:teiHeader[1]/tei:profileDesc[1]/tei:correspDesc[1]/tei:correspAction[@type='sent'][1]/tei:placeName[1]/@ref, '#pmb', '')"/>
                                            </xsl:variable>
                                            <xsl:variable name="to-id">
                                                <xsl:value-of select="replace(descendant::tei:teiHeader[1]/tei:profileDesc[1]/tei:correspDesc[1]/tei:correspAction[@type='received'][1]/tei:placeName[1]/@ref, '#pmb', '')"/>
                                            </xsl:variable>
                                            <!-- alle Stationen des Postwegs (nicht nur Versand/Empfang), für die Kartenaktualisierung bei gefilterter Tabelle -->
                                            <xsl:variable name="route-ids">
                                                <xsl:value-of select="
                                                        string-join(
                                                        for $ca in descendant::tei:teiHeader[1]/tei:profileDesc[1]/tei:correspDesc[1]/tei:correspAction[tei:placeName[1]/@ref]
                                                        return replace(string($ca/tei:placeName[1]/@ref), '#pmb', ''),
                                                        '|')
                                                        "/>
                                            </xsl:variable>
                                            <xsl:variable name="schnitzler-als-empfänger">
                                                <xsl:choose>
                                                    <xsl:when test="child::tei:teiHeader[1]/tei:profileDesc[1]/tei:correspDesc[1]/tei:correspAction[@type = 'sent'][1]/tei:persName[@ref = '#pmb2121']">
                                                        <xsl:text>as-sender</xsl:text>
                                                    </xsl:when>
                                                    <xsl:when
                                                        test="not(child::tei:teiHeader[1]/tei:profileDesc[1]/tei:correspDesc[1]/tei:correspAction[@type = 'sent'][1]/tei:persName[@ref = '#pmb2121'][1]) and not(child::tei:teiHeader[1]/tei:profileDesc[1]/tei:correspDesc[1]/tei:correspAction[@type = 'received'][1]/tei:persName[@ref = '#pmb2121'][1])"> 
                                                        <xsl:text>umfeld</xsl:text> </xsl:when>
                                                    <xsl:otherwise> 
                                                        <xsl:text>as-empf</xsl:text>
                                                    </xsl:otherwise>
                                                </xsl:choose>
                                            </xsl:variable>
                                            <tr data-uncertain="{$uncertain}">
                                                <td>
                                                  <span hidden="true">
                                                      <xsl:value-of
                                                          select="descendant::tei:titleStmt/tei:title[@level = 'a'][1]/text()"
                                                      />
                                                  </span>
                                                  
                                                  <a>
                                                      <xsl:attribute name="class">
                                                          <xsl:choose>
                                                              <xsl:when test="$schnitzler-als-empfänger = 'as-empf'">
                                                                  <xsl:text>sender-color</xsl:text>
                                                              </xsl:when>
                                                              <xsl:when test="$schnitzler-als-empfänger = 'umfeld'">
                                                                  <xsl:text>umfeld-color</xsl:text>
                                                              </xsl:when>
                                                              <xsl:otherwise>
                                                                  <xsl:text>theme-color</xsl:text>
                                                              </xsl:otherwise>
                                                          </xsl:choose>
                                                      </xsl:attribute>
                                                  <xsl:attribute name="href">
                                                  <xsl:value-of
                                                  select="replace(tokenize($full_path, '/')[last()], '.xml', '.html')"
                                                  />
                                                  </xsl:attribute>
                                                  <xsl:value-of
                                                  select="descendant::tei:titleStmt/tei:title[@level = 'a'][1]/text()"
                                                  />
                                                  </a>
                                                </td>
                                                <td>
                                                 <span hidden="true">
                                                     <xsl:choose>
                                                         <xsl:when test="descendant::tei:teiHeader[1]/tei:profileDesc[1]/tei:correspDesc[1]/tei:correspAction[1]/tei:date[1]/@when">
                                                             <xsl:value-of select="descendant::tei:teiHeader[1]/tei:profileDesc[1]/tei:correspDesc[1]/tei:correspAction[1]/tei:date[1]/@when"/>
                                                         </xsl:when>
                                                         <xsl:when test="descendant::tei:teiHeader[1]/tei:profileDesc[1]/tei:correspDesc[1]/tei:correspAction[1]/tei:date[1]/@from">
                                                             <xsl:value-of select="descendant::tei:teiHeader[1]/tei:profileDesc[1]/tei:correspDesc[1]/tei:correspAction[1]/tei:date[1]/@from"/>
                                                         </xsl:when>
                                                         <xsl:when test="descendant::tei:teiHeader[1]/tei:profileDesc[1]/tei:correspDesc[1]/tei:correspAction[1]/tei:date[1]/@notBefor">
                                                             <xsl:value-of select="descendant::tei:teiHeader[1]/tei:profileDesc[1]/tei:correspDesc[1]/tei:correspAction[1]/tei:date[1]/@notBefore"/>
                                                         </xsl:when>
                                                         <xsl:when test="descendant::tei:teiHeader[1]/tei:profileDesc[1]/tei:correspDesc[1]/tei:correspAction[1]/tei:date[1]/@notAfter">
                                                             <xsl:value-of select="descendant::tei:teiHeader[1]/tei:profileDesc[1]/tei:correspDesc[1]/tei:correspAction[1]/tei:date[1]/@notAfter"/>
                                                         </xsl:when>
                                                         <xsl:when test="descendant::tei:teiHeader[1]/tei:profileDesc[1]/tei:correspDesc[1]/tei:correspAction[1]/tei:date[1]/@to">
                                                             <xsl:value-of select="descendant::tei:teiHeader[1]/tei:profileDesc[1]/tei:correspDesc[1]/tei:correspAction[1]/tei:date[1]/@to"/>
                                                         </xsl:when>
                                                     </xsl:choose>
                                                  </span>
                                                  <xsl:value-of
                                                  select="descendant::tei:teiHeader[1]/tei:profileDesc[1]/tei:correspDesc[1]/tei:correspAction[1]/tei:date"
                                                  />
                                                </td>
                                                <td>
                                                  <span hidden="true">
                                                      <xsl:value-of
                                                          select="descendant::tei:teiHeader[1]/tei:profileDesc[1]/tei:correspDesc[1]/tei:correspAction[1]/tei:placeName"
                                                      />
                                                  </span>
                                                  <a>
                                                      <xsl:attribute name="class">
                                                          <xsl:choose>
                                                              <xsl:when test="$schnitzler-als-empfänger = 'as-empf'">
                                                                  <xsl:text>sender-color</xsl:text>
                                                              </xsl:when>
                                                              <xsl:when test="$schnitzler-als-empfänger = 'umfeld'">
                                                                  <xsl:text>umfeld-color</xsl:text>
                                                              </xsl:when>
                                                              <xsl:otherwise>
                                                                  <xsl:text>theme-color</xsl:text>
                                                              </xsl:otherwise>
                                                          </xsl:choose>
                                                      </xsl:attribute>
                                                  <xsl:attribute name="href">
                                                  <xsl:value-of
                                                  select="concat(replace(descendant::tei:teiHeader[1]/tei:profileDesc[1]/tei:correspDesc[1]/tei:correspAction[1]/tei:placeName/@ref, '#', ''), '.html')"
                                                  />
                                                  </xsl:attribute>
                                                  <xsl:value-of
                                                  select="descendant::tei:teiHeader[1]/tei:profileDesc[1]/tei:correspDesc[1]/tei:correspAction[1]/tei:placeName"
                                                  />
                                                  </a>
                                                    <xsl:if test="descendant::tei:teiHeader[1]/tei:profileDesc[1]/tei:correspDesc[1]/tei:correspAction[1]/tei:placeName/@evidence='conjecture'">
                                                        <xsl:text> (?)</xsl:text>
                                                    </xsl:if>
                                                </td>
                                                <td>
                                                  <xsl:for-each
                                                  select="descendant::tei:teiHeader[1]/tei:profileDesc[1]/tei:correspDesc[1]/tei:correspAction[not(position() = 1 or position() = last())]">
                                                  <xsl:if test="tei:date">
                                                  <xsl:value-of select="tei:date"/>
                                                  </xsl:if>
                                                  <xsl:if test="tei:date and tei:placeName">
                                                  <xsl:text> </xsl:text>
                                                  </xsl:if>
                                                  <xsl:if test="tei:placeName">
                                                  <a>
                                                      <xsl:attribute name="class">
                                                          <xsl:choose>
                                                              <xsl:when test="$schnitzler-als-empfänger = 'as-empf'">
                                                                  <xsl:text>sender-color</xsl:text>
                                                              </xsl:when>
                                                              <xsl:when test="$schnitzler-als-empfänger = 'umfeld'">
                                                                  <xsl:text>umfeld-color</xsl:text>
                                                              </xsl:when>
                                                              <xsl:otherwise>
                                                                  <xsl:text>theme-color</xsl:text>
                                                              </xsl:otherwise>
                                                          </xsl:choose>
                                                      </xsl:attribute>
                                                  <xsl:attribute name="href">
                                                  <xsl:value-of
                                                  select="concat(replace(tei:placeName/@ref, '#', ''), '.html')"
                                                  />
                                                  </xsl:attribute>
                                                  <xsl:value-of select="tei:placeName"/>
                                                  </a>
                                                      <xsl:if test="@evidence='conjecture'">
                                                          <xsl:text> (?)</xsl:text>
                                                      </xsl:if>
                                                  </xsl:if>
                                                  <xsl:if test="not(position() = last())">
                                                  <br/>
                                                  </xsl:if>
                                                  </xsl:for-each>
                                                </td>
                                                <td>
                                                  <span hidden="true">
                                                      <xsl:choose>
                                                          <xsl:when test="descendant::tei:teiHeader[1]/tei:profileDesc[1]/tei:correspDesc[1]/tei:correspAction[last()]/tei:date[1]/@when">
                                                              <xsl:value-of select="descendant::tei:teiHeader[1]/tei:profileDesc[1]/tei:correspDesc[1]/tei:correspAction[last()]/tei:date[1]/@when"/>
                                                          </xsl:when>
                                                          <xsl:when test="descendant::tei:teiHeader[1]/tei:profileDesc[1]/tei:correspDesc[1]/tei:correspAction[last()]/tei:date[1]/@from">
                                                              <xsl:value-of select="descendant::tei:teiHeader[1]/tei:profileDesc[1]/tei:correspDesc[1]/tei:correspAction[last()]/tei:date[1]/@from"/>
                                                          </xsl:when>
                                                          <xsl:when test="descendant::tei:teiHeader[1]/tei:profileDesc[1]/tei:correspDesc[1]/tei:correspAction[last()]/tei:date[1]/@notBefor">
                                                              <xsl:value-of select="descendant::tei:teiHeader[1]/tei:profileDesc[1]/tei:correspDesc[1]/tei:correspAction[last()]/tei:date[1]/@notBefore"/>
                                                          </xsl:when>
                                                          <xsl:when test="descendant::tei:teiHeader[1]/tei:profileDesc[1]/tei:correspDesc[1]/tei:correspAction[last()]/tei:date[1]/@notAfter">
                                                              <xsl:value-of select="descendant::tei:teiHeader[1]/tei:profileDesc[1]/tei:correspDesc[1]/tei:correspAction[last()]/tei:date[1]/@notAfter"/>
                                                          </xsl:when>
                                                          <xsl:when test="descendant::tei:teiHeader[1]/tei:profileDesc[1]/tei:correspDesc[1]/tei:correspAction[last()]/tei:date[1]/@to">
                                                              <xsl:value-of select="descendant::tei:teiHeader[1]/tei:profileDesc[1]/tei:correspDesc[1]/tei:correspAction[last()]/tei:date[1]/@to"/>
                                                          </xsl:when>
                                                      </xsl:choose>
                                                  </span>
                                                  <xsl:value-of
                                                  select="descendant::tei:teiHeader[1]/tei:profileDesc[1]/tei:correspDesc[1]/tei:correspAction[last()]/tei:date"
                                                  />
                                                </td>
                                                <td>
                                                  <a>
                                                      <xsl:attribute name="class">
                                                          <xsl:choose>
                                                              <xsl:when test="$schnitzler-als-empfänger = 'as-empf'">
                                                                  <xsl:text>sender-color</xsl:text>
                                                              </xsl:when>
                                                              <xsl:when test="$schnitzler-als-empfänger = 'umfeld'">
                                                                  <xsl:text>umfeld-color</xsl:text>
                                                              </xsl:when>
                                                              <xsl:otherwise>
                                                                  <xsl:text>theme-color</xsl:text>
                                                              </xsl:otherwise>
                                                          </xsl:choose>
                                                      </xsl:attribute>
                                                  <xsl:attribute name="href">
                                                  <xsl:value-of
                                                  select="concat(replace(descendant::tei:teiHeader[1]/tei:profileDesc[1]/tei:correspDesc[1]/tei:correspAction[last()]/tei:placeName/@ref, '#', ''), '.html')"
                                                  />
                                                  </xsl:attribute>
                                                  <xsl:value-of
                                                  select="descendant::tei:teiHeader[1]/tei:profileDesc[1]/tei:correspDesc[1]/tei:correspAction[last()]/tei:placeName"
                                                  />
                                                  </a>
                                                    <xsl:if test="descendant::tei:teiHeader[1]/tei:profileDesc[1]/tei:correspDesc[1]/tei:correspAction[last()]/tei:placeName/@evidence='conjecture'">
                                                        <xsl:text> (?)</xsl:text>
                                                    </xsl:if>
                                                </td>
                                                <td><xsl:value-of select="$from-id"/></td>
                                                <td><xsl:value-of select="$to-id"/></td>
                                                <td><xsl:value-of select="$route-ids"/></td>
                                                <td><xsl:value-of select="$uncertain"/></td>
                                                <td><xsl:value-of select="$schnitzler-als-empfänger"/></td>
                                            </tr>
                                        </xsl:for-each>
                                    </tbody>
                                </table>
                                </div>
                            </div>
                        </div>
                    </div>
                    <xsl:call-template name="html_footer"/>
                    <!-- Separate Tabulator config for correspaction -->
                    <link href="https://unpkg.com/tabulator-tables@6.2.1/dist/css/tabulator_bootstrap5.min.css" rel="stylesheet"/>
                    <script type="text/javascript" src="https://unpkg.com/tabulator-tables@6.2.1/dist/js/tabulator.min.js"></script>
                    <script src="tabulator-js/config.js"></script>
                    <script>
                        document.addEventListener('DOMContentLoaded', function() {
                            var table = new Tabulator("#tabulator-table-correspaction", {
                                pagination: "local",
                                paginationSize: 25,
                                paginationCounter: "rows",
                                layout: "fitColumns",
                                responsiveLayout: "collapse",
                                autoResize: true,
                                tooltips: true,
                                addRowPos: "top",
                                history: true,
                                movableColumns: true,
                                resizableRows: false,
                                responsiveLayoutCollapseStartOpen: false,
                                placeholder: "Keine Daten verfügbar",
                                initialSort: [
                                    {column: "sendedatum", dir: "asc"}
                                ],
                                autoColumns: true,
                                autoColumnsDefinitions: function(definitions) {
                                    var hidden = ["id", "fromid", "toid", "routeids", "uncertain", "kategorie"];
                                    var priorities = {"titel":0,"sendedatum":2,"empfangsdatum":3,"sendeort":4,"empfangsort":5,"weitere_stationen":6};
                                    var minWidths = {"titel":160,"sendedatum":95,"empfangsdatum":95,"sendeort":90,"empfangsort":90};
                                    var titles = {"titel":"Titel","sendedatum":"Sendedatum","empfangsdatum":"Empfangsdatum","sendeort":"Sendeort","empfangsort":"Empfangsort","weitere_stationen":"weitere Stationen"};
                                    definitions.forEach(function(column) {
                                        if (hidden.indexOf(column.field) !== -1) {
                                            column.visible = false;
                                        } else {
                                            column.formatter = "html";
                                            column.headerFilter = "input";
                                            if (titles[column.field]) {
                                                column.title = titles[column.field];
                                            } else if (column.title) {
                                                column.title = column.title.charAt(0).toUpperCase() + column.title.slice(1);
                                            }
                                            if (priorities[column.field] !== undefined) { column.responsive = priorities[column.field]; }
                                            if (minWidths[column.field]) { column.minWidth = minWidths[column.field]; }
                                        }
                                    });
                                    definitions.unshift(tabulatorCollapseColumn);
                                    return definitions;
                                }
                            });

                            // Karte initial aus allen Zeilen aufbauen, sobald die Tabelle steht
                            // (liefert routeIds + kategorie je Brief für die Einfärbung der Karte)
                            table.on("tableBuilt", function() {
                                window.postwegeMap.init(table.getData());
                                // Browser können die Auswahl beim Neuladen wiederherstellen
                                var ortSprung = document.getElementById("ort-sprung");
                                if (ortSprung.value) {
                                    window.postwegeMap.jumpTo(ortSprung.options[ortSprung.selectedIndex]);
                                }
                            });

                            // Karte aktualisieren wenn Tabelle gefiltert wird
                            // (nicht beim Toggle-Filter, nur bei Header-Filtern)
                            table.on("dataFiltered", function(filters, rows) {
                                var hasNonToggleFilter = filters.some(function(f) {
                                    return f.field !== "uncertain";
                                });
                                if (hasNonToggleFilter) {
                                    updateMapFromRows(rows);
                                } else if (window.postwegeMap) {
                                    // Headerfilter aufgehoben: Karte wieder aus allen Zeilen aufbauen
                                    window.postwegeMap.resetConnections(table.getData());
                                }
                            });

                            // Infotext ein-/ausblenden
                            document.getElementById("toggle-info").addEventListener("click", function() {
                                var info = document.getElementById("postwege-info");
                                var open = info.hasAttribute("hidden");
                                if (open) info.removeAttribute("hidden"); else info.setAttribute("hidden", "hidden");
                                this.setAttribute("aria-expanded", open ? "true" : "false");
                                this.lastChild.textContent = open ? " Infotext ausblenden" : " Infotext anzeigen";
                            });

                            // Sprungmarke: Karte auf den gewählten Ort ausrichten (blendet nichts aus)
                            document.getElementById("ort-sprung").addEventListener("change", function() {
                                if (!window.postwegeMap) return;
                                window.postwegeMap.jumpTo(this.options[this.selectedIndex]);
                            });

                            // Toggle: unsichere Datierungen aus-/einblenden
                            document.getElementById("toggle-uncertain").addEventListener("change", function() {
                                if (this.checked) {
                                    table.removeFilter("uncertain", "!=", "true");
                                } else {
                                    table.addFilter("uncertain", "!=", "true");
                                }
                            });

                            // Download buttons (nur wenn vorhanden)
                            var dlCsv = document.getElementById("download-csv");
                            if (dlCsv) dlCsv.addEventListener("click", function() { table.download("csv", "postwege.csv"); });
                            var dlJson = document.getElementById("download-json");
                            if (dlJson) dlJson.addEventListener("click", function() { table.download("json", "postwege.json"); });
                            var dlXlsx = document.getElementById("download-xlsx");
                            if (dlXlsx) dlXlsx.addEventListener("click", function() { table.download("xlsx", "postwege.xlsx", {sheetName: "Postwege"}); });
                        });

                        function updateMapFromRows(rows) {
                            if (!window.postwegeMap) return;
                            window.postwegeMap.setConnections(rows.map(function(row) {
                                return row.getData();
                            }));
                        }
                    </script>
                </div>
            </body>
        </html>
    </xsl:template>
    <xsl:template match="tei:div//tei:head">
        <h2 id="{generate-id()}">
            <xsl:apply-templates/>
        </h2>
    </xsl:template>
    <xsl:template match="tei:p">
        <p id="{generate-id()}">
            <xsl:apply-templates/>
        </p>
    </xsl:template>
    <xsl:template match="tei:list">
        <ul id="{generate-id()}">
            <xsl:apply-templates/>
        </ul>
    </xsl:template>
    <xsl:template match="tei:item">
        <li id="{generate-id()}">
            <xsl:apply-templates/>
        </li>
    </xsl:template>
    <xsl:template match="tei:ref">
        <xsl:choose>
            <xsl:when test="starts-with(data(@target), 'http')">
                <a>
                    <xsl:attribute name="href">
                        <xsl:value-of select="@target"/>
                    </xsl:attribute>
                    <xsl:value-of select="."/>
                </a>
            </xsl:when>
            <xsl:otherwise>
                <xsl:apply-templates/>
            </xsl:otherwise>
        </xsl:choose>
    </xsl:template>
</xsl:stylesheet>
