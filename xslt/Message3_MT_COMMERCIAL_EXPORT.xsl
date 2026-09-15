<?xml version="1.0" encoding="UTF-8"?>
<!--
  Message3 – commercial owners (BU_GROUP = ZZMX)
  SAP CPI / Integration Suite – XSLT 2.0
  Input : ZWK_INT_SD_READ_CUSTOMER.Response (optionally wrapped in a:Messages/a:Message1)
  Output: b:MT_COMMERCIAL_EXPORT
-->
<xsl:stylesheet version="2.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:a="http://sap.com/xi/XI/SplitAndMerge"
  xmlns:b="http://wolterskluwer.com/salesforce/wk_generic_services/customer_export"
  xmlns:c="urn:sap-com:document:sap:rfc:functions"
  exclude-result-prefixes="xsl xs a c">

  <xsl:output method="xml" encoding="UTF-8" indent="yes" omit-xml-declaration="no"/>

  <xsl:variable name="customerItems"
    select="(a:Messages/a:Message1/c:ZWK_INT_SD_READ_CUSTOMER.Response
           | c:ZWK_INT_SD_READ_CUSTOMER.Response)/ET_CUSTOMER/item"/>

  <xsl:variable name="selectedOwners"
    select="$customerItems[BU_GROUP = 'ZZMX']"/>

  <xsl:template match="/">
    <xsl:if test="exists($selectedOwners)">
      <b:MT_COMMERCIAL_EXPORT>
        <HEADER>
          <b:Commercial_Owner_ID>"Commercial_Owner_ID"</b:Commercial_Owner_ID>
          <b:Commercial_Owner_name>"Commercial_Owner_name"</b:Commercial_Owner_name>
        </HEADER>
        <xsl:for-each select="$selectedOwners">
          <DETAILS>
            <b:Commercial_Owner_ID>
              <xsl:choose>
                <xsl:when test="string-length(PARTNER) &gt; 0">
                  <xsl:value-of select="concat('&quot;', PARTNER, '&quot;')"/>
                </xsl:when>
                <xsl:otherwise>""</xsl:otherwise>
              </xsl:choose>
            </b:Commercial_Owner_ID>
            <b:Commercial_Owner_name>
              <xsl:choose>
                <xsl:when test="string-length(normalize-space(string-join((NAME_FIRST, NAME_LAST), ' '))) &gt; 0">
                  <xsl:value-of select="concat('&quot;', NAME_FIRST, ' ', NAME_LAST, '&quot;')"/>
                </xsl:when>
                <xsl:otherwise>""</xsl:otherwise>
              </xsl:choose>
            </b:Commercial_Owner_name>
          </DETAILS>
        </xsl:for-each>
      </b:MT_COMMERCIAL_EXPORT>
    </xsl:if>
  </xsl:template>

</xsl:stylesheet>
