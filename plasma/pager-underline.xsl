<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:svg="http://www.w3.org/2000/svg">
  <xsl:template match="@*|node()">
    <xsl:copy><xsl:apply-templates select="@*|node()"/></xsl:copy>
  </xsl:template>

  <!-- Plasma stretches this slice to the width of the current workspace. -->
  <xsl:template match="svg:rect[@id='active-bottom']">
    <svg:rect id="active-hint-stretch-borders" width="1" height="1"/>
    <svg:g id="active-bottom">
      <svg:rect height="2">
        <xsl:copy-of select="@x|@y|@width|@class|@style"/>
      </svg:rect>
      <svg:rect x="{@x + @width * 0.3}" y="{@y}" width="{@width * 0.4}" height="2" fill="#c86b34"/>
    </svg:g>
  </xsl:template>
</xsl:stylesheet>
