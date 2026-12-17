<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns="http://www.w3.org/1999/xhtml"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:xs="http://www.w3.org/2001/XMLSchema"
    version="2.0" exclude-result-prefixes="xsl xs">
    <!-- Ein-/ausklappbarer Infotext am Seitenanfang (z. B. Postwege, Ereignisse).
         Aufruf:
           <xsl:call-template name="info-box">
               <xsl:with-param name="id" select="'event-info'"/>
               <xsl:with-param name="content">
                   <p>…</p>
                   <p>…</p>
               </xsl:with-param>
           </xsl:call-template>
         Gestaltung (max. Zeilenlänge, Absatzabstände) in css/style.css unter ".info-box".
         Die Absätze brauchen keine mb-*-Klassen. Das Skript wird bei mehreren Boxen auf
         einer Seite nur einmal aktiv (Event-Delegation über .info-box-toggle). -->
    <xsl:template name="info-box">
        <xsl:param name="id" as="xs:string"/>
        <xsl:param name="content"/>
        <div class="info-box-wrap">
            <button type="button" class="btn btn-sm btn-outline-secondary info-box-toggle"
                aria-expanded="false" aria-controls="{$id}">
                <span aria-hidden="true">ⓘ</span>
                <xsl:text> </xsl:text>
                <span class="info-box-label">Infotext anzeigen</span>
            </button>
            <div id="{$id}" class="info-box alert alert-light border" hidden="hidden">
                <xsl:copy-of select="$content"/>
            </div>
        </div>
        <script>
            if (!window.infoBoxInit) {
                window.infoBoxInit = true;
                document.addEventListener("click", function (e) {
                    var btn = e.target.closest(".info-box-toggle");
                    if (!btn) return;
                    var box = document.getElementById(btn.getAttribute("aria-controls"));
                    if (!box) return;
                    var open = box.hasAttribute("hidden");
                    if (open) box.removeAttribute("hidden"); else box.setAttribute("hidden", "hidden");
                    btn.setAttribute("aria-expanded", open ? "true" : "false");
                    btn.querySelector(".info-box-label").textContent = open ? "Infotext ausblenden" : "Infotext anzeigen";
                });
            }
        </script>
    </xsl:template>
</xsl:stylesheet>
