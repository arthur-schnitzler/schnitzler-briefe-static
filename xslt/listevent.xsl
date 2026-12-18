<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns="http://www.w3.org/1999/xhtml"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:tei="http://www.tei-c.org/ns/1.0"
    xmlns:mam="whatever" xmlns:xs="http://www.w3.org/2001/XMLSchema" version="2.0"
    exclude-result-prefixes="xsl tei xs">
    <xsl:import href="./partials/html_navbar.xsl"/>
    <xsl:import href="./partials/html_head.xsl"/>
    <xsl:import href="./partials/html_footer.xsl"/>
    <xsl:import href="./partials/entities.xsl"/>
    <xsl:import href="./partials/tabulator_js.xsl"/>
    <xsl:import href="./partials/info-box.xsl"/>
    <xsl:output encoding="UTF-8" media-type="text/html" method="xhtml" version="1.0" indent="yes"
        omit-xml-declaration="yes"/>
    <xsl:variable name="teiSource" select="'listevent.xml'"/>
    <xsl:template match="/">
        <xsl:variable name="doc_title" select="'Verzeichnis der Ereignisse'"/>
        <xsl:text disable-output-escaping="yes">&lt;!DOCTYPE html&gt;</xsl:text>
        <html xmlns="http://www.w3.org/1999/xhtml" style="hyphens: auto;" lang="de" xml:lang="de">
            <xsl:call-template name="html_head">
                <xsl:with-param name="html_title" select="$doc_title"/>
            </xsl:call-template>
            <body class="page">
                <div class="hfeed site" id="page">
                    <xsl:call-template name="nav_bar"/>
                    <div class="container">
                        <!-- Breadcrumbs -->
                        <nav class="crumbs mt-1" aria-label="Brotkrumennavigation" style="--project-color: {$current-colour};">
                            <span class="type-pill">Ereignisse</span> 
                        </nav>
                        <div class="card">
                            <div class="card-header" style="text-align:center">
                                <h1>
                                    <xsl:value-of select="$doc_title"/>
                                </h1>
                            </div>
                            <div class="card-body">
                                <xsl:call-template name="info-box">
                                    <xsl:with-param name="id" select="'event-info'"/>
                                    <xsl:with-param name="content">
                                        <p>Hier werden »Ereignisse« im engeren Sinne verstanden: als eine kulturelle Veranstaltung.</p>
                                        <p>Für Ereignisse, die von Schnitzler besucht wurden, existiert eine separate Website: <a href="https://schnitzler-kultur.acdh.oeaw.at">https://schnitzler-kultur.acdh.oeaw.at</a>.</p>
                                    </xsl:with-param>
                                </xsl:call-template>
                                <table class="table table-sm display" id="tabulator-table-event">
                                    <thead>
                                        <tr>
                                            <th scope="col" tabulator-headerFilter="input"
                                                tabulator-formatter="html">Datum</th>
                                            <th scope="col" tabulator-headerFilter="input"
                                                tabulator-formatter="html">Ereignis</th>
                                            <th scope="col" tabulator-headerFilter="input"
                                                tabulator-formatter="html">Werk</th>
                                            <th scope="col" tabulator-headerFilter="input"
                                                tabulator-formatter="html">Ort</th>
                                            <th scope="col" tabulator-headerFilter="input"
                                                tabulator-formatter="html">Typ</th>
                                            <th scope="col" tabulator-headerFilter="input"
                                                tabulator-formatter="html">Mitwirkende</th>
                                            <th scope="col" tabulator-headerFilter="input"
                                                tabulator-formatter="html">Teilnehmende</th>
                                            <th scope="col" tabulator-headerFilter="input"
                                                tabulator-formatter="html">Organisation</th>
                                        </tr>
                                    </thead>
                            <tbody>
                                <xsl:for-each select=".//tei:event[@xml:id]">
                                    <xsl:sort
                                        select="if (@when-iso) then @when-iso else if (@from-iso) then @from-iso else @to-iso"
                                        order="ascending"/>
                                    <xsl:variable name="id">
                                        <xsl:value-of select="data(@xml:id)"/>
                                    </xsl:variable>
                                    <xsl:variable name="idhtml" select="concat($id, '.html')"/>
                                    <tr>
                                        <td>
                                            <xsl:choose>
                                                <xsl:when test="@when-iso">
                                                    <xsl:value-of select="@when-iso"/>
                                                </xsl:when>
                                                <xsl:when test="@from-iso and @to-iso">
                                                    <xsl:value-of select="@from-iso"/>
                                                    <xsl:text> bis </xsl:text>
                                                    <xsl:value-of select="@to-iso"/>
                                                </xsl:when>
                                                <xsl:when test="@from-iso">
                                                    <xsl:value-of select="@from-iso"/>
                                                </xsl:when>
                                                <xsl:when test="@to-iso">
                                                    <xsl:value-of select="@to-iso"/>
                                                </xsl:when>
                                            </xsl:choose>
                                        </td>
                                        <td>
                                            <span hidden="hidden">
                                                <xsl:value-of select="./tei:eventName[1]/text()"/>
                                            </span>
                                            <a>
                                                <xsl:attribute name="href">
                                                  <xsl:value-of select="$idhtml"/>
                                                </xsl:attribute>
                                                <xsl:value-of select="./tei:eventName[1]/text()"/>
                                            </a>
                                        </td>
                                        
                                        <td>
                                            <xsl:for-each
                                                select="tei:listBibl/tei:bibl[not(tei:note[contains(., 'rezensi')]) and normalize-space(tei:title)]">
                                                <xsl:element name="a">
                                                  <xsl:attribute name="href">
                                                  <xsl:value-of
                                                  select="concat(tei:title/@key, '.html')"/>
                                                  </xsl:attribute>
                                                  <xsl:value-of select="normalize-space(tei:title)"
                                                  />
                                                </xsl:element>
                                                <xsl:if test="not(position() = last())">
                                                  <br/>
                                                </xsl:if>
                                            </xsl:for-each>
                                        </td>
                                        <td>
                                            <xsl:for-each select="tei:listPlace/tei:place">
                                                <xsl:element name="a">
                                                  <xsl:attribute name="href">
                                                  <xsl:value-of
                                                  select="concat(tei:placeName/@key, '.html')"/>
                                                  </xsl:attribute>
                                                  <xsl:value-of select="tei:placeName"/>
                                                </xsl:element>
                                                <xsl:if test="not(position() = last())">
                                                  <xsl:text>; </xsl:text>
                                                </xsl:if>
                                            </xsl:for-each>
                                        </td>
                                        <td>
                                            <xsl:value-of select="tei:eventName/@n"/>
                                        </td>
                                        <td>
                                            <xsl:if
                                                test="tei:listPerson/tei:person[@role = 'hat als Arbeitskraft' or contains(@role, 'mitwirkend')]/tei:persName/@key = 'pmb2121'">
                                                <xsl:text>AS</xsl:text>
                                                <xsl:if
                                                    test="tei:listPerson/tei:person[@role = 'hat als Arbeitskraft' or contains(@role, 'mitwirkend')][2]">
                                                    <xsl:text>; </xsl:text>
                                                </xsl:if>
                                            </xsl:if>
                                            <xsl:for-each
                                                select="tei:listPerson/tei:person[(@role = 'hat als Arbeitskraft' or contains(@role, 'mitwirkend')) and not(tei:persName/@key = 'pmb2121')]">
                                                <xsl:variable name="name" select="tei:persName"/>
                                                <xsl:choose>
                                                    <!-- Wenn genau ein Komma enthalten ist -->
                                                    <xsl:when
                                                        test="matches($name, '^[^,]+,\s*[^,]+$')">
                                                        <xsl:element name="a">
                                                            <xsl:attribute name="href">
                                                                <xsl:value-of select="concat($name/@key, '.html')"
                                                                />
                                                            </xsl:attribute>
                                                            <xsl:analyze-string select="$name"
                                                                regex="^([^,]+),\s*(.+)$">
                                                                <xsl:matching-substring>
                                                                    <xsl:value-of select="regex-group(2)"/>
                                                                    <xsl:text> </xsl:text>
                                                                    <xsl:value-of select="regex-group(1)"/>
                                                                </xsl:matching-substring>
                                                                <xsl:non-matching-substring>
                                                                    <xsl:value-of select="."/>
                                                                </xsl:non-matching-substring>
                                                            </xsl:analyze-string>
                                                        </xsl:element>
                                                    </xsl:when>
                                                    <!-- Wenn kein oder mehr als ein Komma enthalten ist -->
                                                    <xsl:otherwise>
                                                        <xsl:element name="a">
                                                            <xsl:attribute name="href">
                                                                <xsl:value-of select="concat($name/@key, '.html')"
                                                                />
                                                            </xsl:attribute>
                                                            <xsl:value-of select="$name"/>
                                                        </xsl:element>
                                                    </xsl:otherwise>
                                                </xsl:choose>
                                                <!-- Semikolon nur, wenn nicht letztes Element -->
                                                <xsl:if test="not(position() = last())">
                                                    <xsl:text>; </xsl:text>
                                                </xsl:if>
                                            </xsl:for-each>
                                        </td>
                                        <td>
                                            <xsl:if
                                                test="tei:listPerson/tei:person[(@role = 'hat als Teilnehmer:in' or contains(@role, 'teilnehmend'))]/tei:persName/@key = 'pmb2121'">
                                                <xsl:text>AS</xsl:text>
                                                <xsl:if
                                                    test="tei:listPerson/tei:person[(@role = 'hat als Teilnehmer:in' or contains(@role, 'teilnehmend'))][2]">
                                                    <xsl:text>; </xsl:text>
                                                </xsl:if>
                                            </xsl:if>
                                            <xsl:for-each
                                                select="tei:listPerson/tei:person[(@role = 'hat als Teilnehmer:in' or contains(@role, 'teilnehmend')) and not(tei:persName/@key = 'pmb2121')]">
                                                <xsl:variable name="name" select="tei:persName"/>
                                                <xsl:choose>
                                                    <!-- Wenn genau ein Komma enthalten ist -->
                                                    <xsl:when
                                                        test="matches($name, '^[^,]+,\s*[^,]+$')">
                                                        <xsl:element name="a">
                                                            <xsl:attribute name="href">
                                                                <xsl:value-of select="concat($name/@key, '.html')"
                                                                />
                                                            </xsl:attribute>
                                                            <xsl:analyze-string select="$name"
                                                                regex="^([^,]+),\s*(.+)$">
                                                                <xsl:matching-substring>
                                                                    <xsl:value-of select="regex-group(2)"/>
                                                                    <xsl:text> </xsl:text>
                                                                    <xsl:value-of select="regex-group(1)"/>
                                                                </xsl:matching-substring>
                                                                <xsl:non-matching-substring>
                                                                    <xsl:value-of select="."/>
                                                                </xsl:non-matching-substring>
                                                            </xsl:analyze-string>
                                                        </xsl:element>
                                                    </xsl:when>
                                                    <!-- Wenn kein oder mehr als ein Komma enthalten ist -->
                                                    <xsl:otherwise>
                                                        <xsl:element name="a">
                                                            <xsl:attribute name="href">
                                                                <xsl:value-of select="concat($name/@key, '.html')"
                                                                />
                                                            </xsl:attribute>
                                                            <xsl:value-of select="$name"/>
                                                        </xsl:element>
                                                    </xsl:otherwise>
                                                </xsl:choose>
                                                <!-- Semikolon nur, wenn nicht letztes Element -->
                                                <xsl:if test="not(position() = last())">
                                                    <xsl:text>; </xsl:text>
                                                </xsl:if>
                                            </xsl:for-each>
                                        </td>
                                        <td>
                                            <xsl:for-each
                                                select="tei:note[@type = 'listorg']/tei:listOrg/tei:org">
                                                <xsl:element name="a">
                                                  <xsl:attribute name="href">
                                                  <xsl:value-of
                                                  select="concat(tei:orgName/@key, '.html')"/>
                                                  </xsl:attribute>
                                                  <xsl:value-of select="tei:orgName"/>
                                                </xsl:element>
                                                <xsl:if test="not(position() = last())">
                                                  <xsl:text>; </xsl:text>
                                                </xsl:if>
                                            </xsl:for-each>
                                        </td>
                                        
                                        
                                        <!--<td>
                                            <a>
                                                <xsl:attribute name="href">
                                                  <xsl:value-of select="$idhtml"/>
                                                </xsl:attribute>
                                                <xsl:value-of select="$id"/>
                                            </a>
                                        </td>-->
                                    </tr>
                                </xsl:for-each>
                                    </tbody>
                                </table>
                                <xsl:call-template name="tabulator_dl_buttons"/>
                            </div>
                        </div>
                    </div>
                    <xsl:call-template name="html_footer"/>
                    <xsl:call-template name="tabulator_event_js"/>
                </div>
            </body>
        </html>
        <xsl:for-each select=".//tei:event[@xml:id]">
            <xsl:variable name="filename" select="concat(./@xml:id, '.html')"/>
            <xsl:variable name="name"
                select="normalize-space(string-join(./tei:eventName[1]//text()))"/>
            <xsl:result-document href="{$filename}">
                <html class="h-100" lang="de">
                    <head>
                        <xsl:call-template name="html_head">
                            <xsl:with-param name="html_title" select="$name"/>
                        </xsl:call-template>
                        <link rel="stylesheet"
                            href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css"
                            integrity="sha256-p4NxAoJBhIIN+hmNHrzRCf9tD/miZyoHS5obTRR9BMY="
                            crossorigin=""/>
                        <script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js" integrity="sha256-20nQCchB9co0qIjJZRGuk2/Z9VM+kNiyxNV1lvTlZBo=" crossorigin=""/>
                        <link rel="stylesheet"
                            href="https://unpkg.com/leaflet.markercluster@1.4.1/dist/MarkerCluster.css"/>
                        <link rel="stylesheet"
                            href="https://unpkg.com/leaflet.markercluster@1.4.1/dist/MarkerCluster.Default.css"/>
                        <script src="https://unpkg.com/leaflet.markercluster@1.4.1/dist/leaflet.markercluster.js"/>
                    </head>
                    <body class="page">
                        <div class="hfeed site" id="page">
                            <xsl:call-template name="nav_bar"/>
                            <div style="max-width: 2000px; margin: 0 auto;">
                                <xsl:call-template name="event_detail"/>
                            </div>
                            <xsl:call-template name="html_footer"/>
                        </div>
                    </body>
                    <link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css"
                        integrity="sha256-p4NxAoJBhIIN+hmNHrzRCf9tD/miZyoHS5obTRR9BMY="
                        crossorigin=""/>
                    <script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js" integrity="sha256-20nQCchB9co0qIjJZRGuk2/Z9VM+kNiyxNV1lvTlZBo=" crossorigin=""/>
                    <xsl:variable name="orte" select="tei:listPlace/tei:place[tei:location/tei:geo/text()]"/>
                    <xsl:if test="$orte">
                        <script>
                            var orte = [<xsl:for-each select="$orte">
                                <xsl:variable name="geo" select="tokenize(normalize-space(tei:location[1]/tei:geo[1]), ' ')"/>
                                <xsl:text>{lat: </xsl:text>
                                <xsl:value-of select="replace($geo[1], ',', '.')"/>
                                <xsl:text>, lng: </xsl:text>
                                <xsl:value-of select="replace($geo[2], ',', '.')"/>
                                <xsl:text>, name: "</xsl:text>
                                <xsl:value-of select="replace(normalize-space(tei:placeName[1]), '([&quot;\\])', '\\$1')"/>
                                <xsl:text>"}</xsl:text>
                                <xsl:if test="position() != last()">, </xsl:if>
                            </xsl:for-each>];
                            var map = L.map('map_detail');
                            L.tileLayer('https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png?key=cb1_33gl_1_b29d3b881005df8691857e49', {
                            maxZoom: 19,
                            attribution: '© <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors © <a href="https://carto.com/attributions">CARTO</a>'
                            }).addTo(map);
                            map.fitBounds(orte.map(function (o) { return [o.lat, o.lng]; }), {padding: [30, 30], maxZoom: <xsl:value-of select="if (count($orte) gt 1) then 16 else 13"/>});
                            orte.forEach(function (o) {
                                L.marker([o.lat, o.lng]).addTo(map).bindTooltip(o.name);
                            });
                        </script>
                    </xsl:if>
                    <link
                        href="https://unpkg.com/tabulator-tables@6.2.1/dist/css/tabulator_bootstrap5.min.css"
                        rel="stylesheet"/>
                    
                </html>
            </xsl:result-document>
        </xsl:for-each>
    </xsl:template>
</xsl:stylesheet>
