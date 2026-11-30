<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:svg="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink">
  <xsl:template match="@*|node()">
    <xsl:copy><xsl:apply-templates select="@*|node()"/></xsl:copy>
  </xsl:template>

  <!-- Full-height task buttons ignore panel margins. Extend the outer bounds
       of their Breeze frame slices while keeping the painted edges in place. -->
  <xsl:template match="svg:g[starts-with(@id, 'north-') and
                             (contains(@id, '-top') or contains(@id, '-bottom'))]">
    <svg:g id="{@id}">
      <svg:g id="{@id}-paint">
        <xsl:copy-of select="@*[name() != 'id']|node()"/>
      </svg:g>
      <svg:use xlink:href="#{@id}-paint" opacity="0">
        <xsl:attribute name="y"><xsl:choose>
          <xsl:when test="contains(@id, '-top')">-3</xsl:when>
          <xsl:otherwise>3</xsl:otherwise>
        </xsl:choose></xsl:attribute>
      </svg:use>
    </svg:g>
  </xsl:template>
</xsl:stylesheet>
