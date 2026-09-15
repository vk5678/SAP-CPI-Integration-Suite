<?xml version="1.0" encoding="UTF-8"?>
<!--
  SAP CPI / Integration Suite compatible XSLT Mapping
  - XSLT 2.0 (Saxon-HE / CPI XSLT Mapping step)
  - Well-formed namespace declarations (required for iFlow import)
  - Multimapping structure: Messages / Message1 / Message2 / Message3

  Usage in CPI:
  1. Open your iFlow
  2. Add an "XSLT Mapping" step (or Mapping > XSLT Mapping)
  3. Upload this .xsl file as the stylesheet resource
  4. Ensure incoming payload uses the SplitAndMerge Messages envelope
  5. In the XSLT Mapping step, set stylesheet version / engine to XSLT 2.0 if prompted
-->
<xsl:stylesheet version="2.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:a="http://sap.com/xi/XI/SplitAndMerge"
  xmlns:b="http://wolterskluwer.com/salesforce/wk_generic_services/customer_export"
  xmlns:c="urn:sap-com:document:sap:rfc:functions"
  exclude-result-prefixes="xsl xs c">

  <xsl:output method="xml" encoding="UTF-8" indent="yes" omit-xml-declaration="no"/>

  <!-- XPath 2.0 sequence for named-account sales groups -->
  <xsl:variable name="VKGRP_SF_LIST" as="xs:string+"
    select="('N01','N02','N03','N04','N05','N06','N07','N08','N09','N10','N11')"/>

  <!-- Sold-to (Z001) with sales groups N01-N11 that already have Salesforce ID (ZNLSF) -->
  <xsl:variable name="BU_GROUP_Z001_VKGRP_SF"
    select="a:Messages/a:Message1/c:ZWK_INT_SD_READ_CUSTOMER.Response/ET_CUSTOMER/item[
      BU_GROUP = 'Z001'
      and VKGRP = $VKGRP_SF_LIST
      and IDENTIFICATIONS/item/IDENTIFICATIONCATEGORY = 'ZNLSF'
    ]"/>

  <!-- Sold-to (Z001) with sales groups N01-N11 without Salesforce ID -->
  <xsl:variable name="BU_GROUP_Z001_VKGRP_not_SF"
    select="a:Messages/a:Message1/c:ZWK_INT_SD_READ_CUSTOMER.Response/ET_CUSTOMER/item[
      BU_GROUP = 'Z001'
      and VKGRP = $VKGRP_SF_LIST
      and not(IDENTIFICATIONS/item/IDENTIFICATIONCATEGORY = 'ZNLSF')
    ]"/>

  <xsl:template match="/">
    <a:Messages>
      <!-- Message1: customers WITH Salesforce ID -->
      <a:Message1>
        <xsl:if test="exists($BU_GROUP_Z001_VKGRP_SF)">
          <b:MT_CUSTOMER_EXPORT_SF_ID>
            <HEADER>
              <b:Account_name>"Account_name"</b:Account_name>
              <b:Account_name1>"Account_name1"</b:Account_name1>
              <b:Account_name2>"Account_name2"</b:Account_name2>
              <b:Account_name3>"Account_name3"</b:Account_name3>
              <b:First_name>"First_name"</b:First_name>
              <b:Last_name>"Last_name"</b:Last_name>
              <b:Initials_name>"Initials_name"</b:Initials_name>
              <b:Account_Category>"Account_Category"</b:Account_Category>
              <b:Account_title>"Account_title"</b:Account_title>
              <b:Account_status>"Account_status"</b:Account_status>
              <b:Account_SAP_ID>"Account_SAP_ID"</b:Account_SAP_ID>
              <b:Account_group>"Account_group"</b:Account_group>
              <b:Salesforce_ID>"Salesforce_ID"</b:Salesforce_ID>
              <b:SAP_Search_term1>"SAP_Search_term1"</b:SAP_Search_term1>
              <b:SAP_Search_term2>"SAP_Search_term2"</b:SAP_Search_term2>
              <b:Telephone_number>"Telephone_number"</b:Telephone_number>
              <b:Mobile_phone_number>"Mobile_phone_number"</b:Mobile_phone_number>
              <b:Fax_number>"Fax_number"</b:Fax_number>
              <b:Customer_URL>"Customer_URL"</b:Customer_URL>
              <b:Account_Address_Street>"Account_Address_Street"</b:Account_Address_Street>
              <b:Account_Street_2>"Account_Street_2"</b:Account_Street_2>
              <b:Account_Street_3>"Account_Street_3"</b:Account_Street_3>
              <b:Account_Address_Housenumber>"Account_Address_Housenumber"</b:Account_Address_Housenumber>
              <b:Account_Address_Supplement>"Account_Address_Supplement"</b:Account_Address_Supplement>
              <b:Account_Postal_code>"Account_Postal_code"</b:Account_Postal_code>
              <b:Account_city>"Account_city"</b:Account_city>
              <b:Account_country>"Account_country"</b:Account_country>
              <b:Account_email>"Account_email"</b:Account_email>
              <b:PO_Box>"PO_Box"</b:PO_Box>
              <b:PO_Box_number>"PO_Box_number"</b:PO_Box_number>
              <b:PO_box_postal_code>"PO_box_postal_code"</b:PO_box_postal_code>
              <b:PO_box_city>"PO_box_city"</b:PO_box_city>
              <b:PO_Box_country>"PO_Box_country"</b:PO_Box_country>
              <b:Province_name>"Province_name"</b:Province_name>
              <b:Named_account>"Named_account"</b:Named_account>
              <b:Invoice_Output_Method>"Invoice_Output_Method"</b:Invoice_Output_Method>
              <b:Contract_value>"Contract_value"</b:Contract_value>
              <b:Commercial_Owner_ID>"Commercial_Owner_ID"</b:Commercial_Owner_ID>
              <b:Commercial_Owner_name>"Commercial_Owner_name"</b:Commercial_Owner_name>
            </HEADER>
            <xsl:for-each select="$BU_GROUP_Z001_VKGRP_SF">
              <xsl:variable name="salesforceID" as="xs:string"
                select="string(IDENTIFICATIONS/item[IDENTIFICATIONCATEGORY = 'ZNLSF']/IDENTIFICATIONNUMBER)"/>
              <xsl:if test="string-length(normalize-space($salesforceID)) &gt; 0">
                <DETAILS>
                  <xsl:call-template name="mapCustomerDetails">
                    <xsl:with-param name="salesforceID" select="$salesforceID"/>
                    <xsl:with-param name="hasSalesforceID" select="true()"/>
                  </xsl:call-template>
                </DETAILS>
              </xsl:if>
            </xsl:for-each>
          </b:MT_CUSTOMER_EXPORT_SF_ID>
        </xsl:if>
      </a:Message1>

      <!-- Message2: customers WITHOUT Salesforce ID -->
      <a:Message2>
        <xsl:if test="exists($BU_GROUP_Z001_VKGRP_not_SF)">
          <b:MT_CUSTOMER_EXPORT>
            <HEADER>
              <b:Account_name>"Account_name"</b:Account_name>
              <b:Account_name1>"Account_name1"</b:Account_name1>
              <b:Account_name2>"Account_name2"</b:Account_name2>
              <b:Account_name3>"Account_name3"</b:Account_name3>
              <b:First_name>"First_name"</b:First_name>
              <b:Last_name>"Last_name"</b:Last_name>
              <b:Initials_name>"Initials_name"</b:Initials_name>
              <b:Account_Category>"Account_Category"</b:Account_Category>
              <b:Account_title>"Account_title"</b:Account_title>
              <b:Account_status>"Account_status"</b:Account_status>
              <b:Account_SAP_ID>"Account_SAP_ID"</b:Account_SAP_ID>
              <b:Account_group>"Account_group"</b:Account_group>
              <b:Salesforce_ID>"Salesforce_ID"</b:Salesforce_ID>
              <b:SAP_Search_term1>"SAP_Search_term1"</b:SAP_Search_term1>
              <b:SAP_Search_term2>"SAP_Search_term2"</b:SAP_Search_term2>
              <b:Telephone_number>"Telephone_number"</b:Telephone_number>
              <b:Mobile_phone_number>"Mobile_phone_number"</b:Mobile_phone_number>
              <b:Fax_number>"Fax_number"</b:Fax_number>
              <b:Customer_URL>"Customer_URL"</b:Customer_URL>
              <b:Account_Address_Street>"Account_Address_Street"</b:Account_Address_Street>
              <b:Account_Street_2>"Account_Street_2"</b:Account_Street_2>
              <b:Account_Street_3>"Account_Street_3"</b:Account_Street_3>
              <b:Account_Address_Housenumber>"Account_Address_Housenumber"</b:Account_Address_Housenumber>
              <b:Account_Address_Supplement>"Account_Address_Supplement"</b:Account_Address_Supplement>
              <b:Account_Postal_code>"Account_Postal_code"</b:Account_Postal_code>
              <b:Account_city>"Account_city"</b:Account_city>
              <b:Account_country>"Account_country"</b:Account_country>
              <b:Account_email>"Account_email"</b:Account_email>
              <b:PO_Box>"PO_Box"</b:PO_Box>
              <b:PO_Box_number>"PO_Box_number"</b:PO_Box_number>
              <b:PO_box_postal_code>"PO_box_postal_code"</b:PO_box_postal_code>
              <b:PO_box_city>"PO_box_city"</b:PO_box_city>
              <b:PO_Box_country>"PO_Box_country"</b:PO_Box_country>
              <b:Province_name>"Province_name"</b:Province_name>
              <b:Named_account>"Named_account"</b:Named_account>
              <b:Invoice_Output_Method>"Invoice_Output_Method"</b:Invoice_Output_Method>
              <b:Contract_value>"Contract_value"</b:Contract_value>
              <b:Commercial_Owner_ID>"Commercial_Owner_ID"</b:Commercial_Owner_ID>
              <b:Commercial_Owner_name>"Commercial_Owner_name"</b:Commercial_Owner_name>
            </HEADER>
            <xsl:for-each select="$BU_GROUP_Z001_VKGRP_not_SF">
              <DETAILS>
                <xsl:call-template name="mapCustomerDetails">
                  <xsl:with-param name="salesforceID" select="''"/>
                  <xsl:with-param name="hasSalesforceID" select="false()"/>
                </xsl:call-template>
              </DETAILS>
            </xsl:for-each>
          </b:MT_CUSTOMER_EXPORT>
        </xsl:if>
      </a:Message2>

      <!-- Message3: Commercial owners (ZZMX) -->
      <a:Message3>
        <xsl:if test="exists(a:Messages/a:Message1/c:ZWK_INT_SD_READ_CUSTOMER.Response/ET_CUSTOMER/item[BU_GROUP = 'ZZMX'])">
          <b:MT_COMMERCIAL_EXPORT>
            <HEADER>
              <b:Commercial_Owner_ID>"Commercial_Owner_ID"</b:Commercial_Owner_ID>
              <b:Commercial_Owner_name>"Commercial_Owner_name"</b:Commercial_Owner_name>
            </HEADER>
            <xsl:for-each select="a:Messages/a:Message1/c:ZWK_INT_SD_READ_CUSTOMER.Response/ET_CUSTOMER/item[BU_GROUP = 'ZZMX']">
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
      </a:Message3>
    </a:Messages>
  </xsl:template>

  <!-- Shared field mapping for SF and non-SF customer DETAIL rows -->
  <xsl:template name="mapCustomerDetails">
    <xsl:param name="salesforceID" as="xs:string"/>
    <xsl:param name="hasSalesforceID" as="xs:boolean" select="false()"/>

    <b:Account_name>
      <xsl:choose>
        <xsl:when test="string-length(NAME_ORG1) &gt; 0">
          <xsl:value-of select="concat('&quot;', translate(NAME_ORG1, '&quot;', ''), '&quot;')"/>
        </xsl:when>
        <xsl:otherwise>
          <xsl:value-of select="concat('&quot;', translate(NAME_FIRST, '&quot;', ''), ' ', translate(NAME_LAST, '&quot;', ''), '&quot;')"/>
        </xsl:otherwise>
      </xsl:choose>
    </b:Account_name>
    <b:Account_name1>
      <xsl:choose>
        <xsl:when test="string-length(NAME_ORG2) &gt; 0">
          <xsl:value-of select="concat('&quot;', translate(NAME_ORG2, '&quot;', ''), '&quot;')"/>
        </xsl:when>
        <xsl:otherwise>#N/A</xsl:otherwise>
      </xsl:choose>
    </b:Account_name1>
    <b:Account_name2>
      <xsl:choose>
        <xsl:when test="string-length(NAME_ORG3) &gt; 0">
          <xsl:value-of select="concat('&quot;', translate(NAME_ORG3, '&quot;', ''), '&quot;')"/>
        </xsl:when>
        <xsl:otherwise>#N/A</xsl:otherwise>
      </xsl:choose>
    </b:Account_name2>
    <b:Account_name3>
      <xsl:choose>
        <xsl:when test="string-length(NAME_ORG4) &gt; 0">
          <xsl:value-of select="concat('&quot;', translate(NAME_ORG4, '&quot;', ''), '&quot;')"/>
        </xsl:when>
        <xsl:otherwise>#N/A</xsl:otherwise>
      </xsl:choose>
    </b:Account_name3>
    <b:First_name>
      <xsl:choose>
        <xsl:when test="string-length(NAME_FIRST) &gt; 0">
          <xsl:value-of select="concat('&quot;', NAME_FIRST, '&quot;')"/>
        </xsl:when>
        <xsl:otherwise>#N/A</xsl:otherwise>
      </xsl:choose>
    </b:First_name>
    <b:Last_name>
      <xsl:choose>
        <xsl:when test="string-length(NAME_LAST) &gt; 0">
          <xsl:value-of select="concat('&quot;', NAME_LAST, '&quot;')"/>
        </xsl:when>
        <xsl:otherwise>#N/A</xsl:otherwise>
      </xsl:choose>
    </b:Last_name>
    <b:Initials_name>
      <xsl:choose>
        <xsl:when test="string-length(INITIALS) &gt; 0">
          <xsl:value-of select="concat('&quot;', INITIALS, '&quot;')"/>
        </xsl:when>
        <xsl:otherwise>#N/A</xsl:otherwise>
      </xsl:choose>
    </b:Initials_name>
    <b:Account_Category>
      <xsl:choose>
        <xsl:when test="TYPE = 1">"person"</xsl:when>
        <xsl:when test="TYPE = 2">"organisation"</xsl:when>
        <xsl:otherwise>#N/A</xsl:otherwise>
      </xsl:choose>
    </b:Account_Category>
    <b:Account_title>
      <xsl:choose>
        <xsl:when test="TITLE = '0001'">"Mr"</xsl:when>
        <xsl:when test="TITLE = '0002'">"Mrs"</xsl:when>
        <xsl:when test="TITLE = '0003'">"Company"</xsl:when>
        <xsl:when test="TITLE = '0006'">#N/A</xsl:when>
        <xsl:otherwise>#N/A</xsl:otherwise>
      </xsl:choose>
    </b:Account_title>
    <b:Account_status>
      <xsl:choose>
        <xsl:when test="AUFSD = 'Z1'">"Address block"</xsl:when>
        <xsl:when test="AUFSD = 'Z2'">"Debtor block"</xsl:when>
        <xsl:when test="AUFSD = 'Z3'">"Claim Dispute"</xsl:when>
        <xsl:when test="AUFSD = 'Z4'">"Customer Dispute"</xsl:when>
        <xsl:when test="AUFSD = 'Z5'">"Customer Deceased"</xsl:when>
        <xsl:when test="AUFSD = 'Z6'">"Customer Bankrupt"</xsl:when>
        <xsl:when test="AUFSD = 'Z7'">"Customer Stopped"</xsl:when>
        <xsl:when test="AUFSD = 'Z8'">"Customer Duplicate"</xsl:when>
        <xsl:when test="AUFSD = 'Z9'">"Sales Prospect"</xsl:when>
        <xsl:when test="AUFSD = 'ZA'">"Customer Inactive"</xsl:when>
        <xsl:otherwise>"Active"</xsl:otherwise>
      </xsl:choose>
    </b:Account_status>
    <b:Account_SAP_ID>
      <xsl:choose>
        <xsl:when test="string-length(PARTNER) &gt; 0">
          <xsl:value-of select="concat('&quot;', PARTNER, '&quot;')"/>
        </xsl:when>
        <xsl:otherwise>#N/A</xsl:otherwise>
      </xsl:choose>
    </b:Account_SAP_ID>
    <b:Account_group>
      <xsl:choose>
        <xsl:when test="BU_GROUP = 'Z001'">"Sold-to"</xsl:when>
        <xsl:when test="BU_GROUP = 'Z002'">"Ship-to"</xsl:when>
        <xsl:when test="BU_GROUP = 'Z003'">"Bill to"</xsl:when>
        <xsl:when test="BU_GROUP = 'Z004'">"Contact"</xsl:when>
        <xsl:otherwise>#N/A</xsl:otherwise>
      </xsl:choose>
    </b:Account_group>
    <b:Salesforce_ID>
      <xsl:choose>
        <xsl:when test="$hasSalesforceID">
          <xsl:value-of select="concat('&quot;', $salesforceID, '&quot;')"/>
        </xsl:when>
        <xsl:otherwise>#N/A</xsl:otherwise>
      </xsl:choose>
    </b:Salesforce_ID>
    <b:SAP_Search_term1>
      <xsl:choose>
        <xsl:when test="string-length(BU_SORT1) &gt; 0">
          <xsl:value-of select="concat('&quot;', translate(BU_SORT1, '&quot;', ''), '&quot;')"/>
        </xsl:when>
        <xsl:otherwise>#N/A</xsl:otherwise>
      </xsl:choose>
    </b:SAP_Search_term1>
    <b:SAP_Search_term2>
      <xsl:choose>
        <xsl:when test="string-length(BU_SORT2) &gt; 0">
          <xsl:value-of select="concat('&quot;', translate(BU_SORT2, '&quot;', ''), '&quot;')"/>
        </xsl:when>
        <xsl:otherwise>#N/A</xsl:otherwise>
      </xsl:choose>
    </b:SAP_Search_term2>
    <b:Telephone_number>
      <xsl:choose>
        <xsl:when test="string-length(TELEPHONE) &gt; 0">
          <xsl:value-of select="concat('&quot;', TELEPHONE, '&quot;')"/>
        </xsl:when>
        <xsl:otherwise>#N/A</xsl:otherwise>
      </xsl:choose>
    </b:Telephone_number>
    <b:Mobile_phone_number>
      <xsl:choose>
        <xsl:when test="string-length(MOBILEPHONE) &gt; 0">
          <xsl:value-of select="concat('&quot;', MOBILEPHONE, '&quot;')"/>
        </xsl:when>
        <xsl:otherwise>#N/A</xsl:otherwise>
      </xsl:choose>
    </b:Mobile_phone_number>
    <b:Fax_number>
      <xsl:choose>
        <xsl:when test="string-length(FAX) &gt; 0">
          <xsl:value-of select="concat('&quot;', FAX, '&quot;')"/>
        </xsl:when>
        <xsl:otherwise>#N/A</xsl:otherwise>
      </xsl:choose>
    </b:Fax_number>
    <b:Customer_URL>
      <xsl:choose>
        <xsl:when test="string-length(URI) &gt; 0">
          <xsl:value-of select="concat('&quot;', URI, '&quot;')"/>
        </xsl:when>
        <xsl:otherwise>#N/A</xsl:otherwise>
      </xsl:choose>
    </b:Customer_URL>
    <b:Account_Address_Street>
      <xsl:choose>
        <xsl:when test="string-length(STREET) &gt; 0">
          <xsl:value-of select="concat('&quot;', STREET, '&quot;')"/>
        </xsl:when>
        <xsl:otherwise>#N/A</xsl:otherwise>
      </xsl:choose>
    </b:Account_Address_Street>
    <b:Account_Street_2>
      <xsl:choose>
        <xsl:when test="string-length(STR_SUPPL1) &gt; 0 and string-length(STREET) &gt; 0">
          <xsl:value-of select="concat('&quot;', STR_SUPPL1, '&quot;')"/>
        </xsl:when>
        <xsl:otherwise>#N/A</xsl:otherwise>
      </xsl:choose>
    </b:Account_Street_2>
    <b:Account_Street_3>
      <xsl:choose>
        <xsl:when test="string-length(STR_SUPPL2) &gt; 0 and string-length(STREET) &gt; 0">
          <xsl:value-of select="concat('&quot;', STR_SUPPL2, '&quot;')"/>
        </xsl:when>
        <xsl:otherwise>#N/A</xsl:otherwise>
      </xsl:choose>
    </b:Account_Street_3>
    <b:Account_Address_Housenumber>
      <xsl:choose>
        <xsl:when test="string-length(HOUSE_NO) &gt; 0 and string-length(STREET) &gt; 0">
          <xsl:value-of select="concat('&quot;', HOUSE_NO, '&quot;')"/>
        </xsl:when>
        <xsl:otherwise>#N/A</xsl:otherwise>
      </xsl:choose>
    </b:Account_Address_Housenumber>
    <b:Account_Address_Supplement>
      <xsl:choose>
        <!-- before it was STR_SUPPL3 changed into HOUSE_NO2 (2015-11-16) -->
        <xsl:when test="string-length(HOUSE_NO2) &gt; 0 and string-length(STREET) &gt; 0">
          <xsl:value-of select="concat('&quot;', HOUSE_NO2, '&quot;')"/>
        </xsl:when>
        <xsl:otherwise>#N/A</xsl:otherwise>
      </xsl:choose>
    </b:Account_Address_Supplement>
    <b:Account_Postal_code>
      <xsl:choose>
        <xsl:when test="string-length(POSTL_COD1) &gt; 0 and string-length(STREET) &gt; 0">
          <xsl:value-of select="concat('&quot;', POSTL_COD1, '&quot;')"/>
        </xsl:when>
        <xsl:otherwise>#N/A</xsl:otherwise>
      </xsl:choose>
    </b:Account_Postal_code>
    <b:Account_city>
      <xsl:choose>
        <xsl:when test="string-length(CITY) &gt; 0 and string-length(STREET) &gt; 0">
          <xsl:value-of select="concat('&quot;', CITY, '&quot;')"/>
        </xsl:when>
        <xsl:otherwise>#N/A</xsl:otherwise>
      </xsl:choose>
    </b:Account_city>
    <b:Account_country>
      <xsl:choose>
        <xsl:when test="string-length(COUNTRY_NAME) &gt; 0 and string-length(STREET) &gt; 0">
          <xsl:value-of select="translate(COUNTRY_NAME, ',', ' ')"/>
        </xsl:when>
        <xsl:otherwise>#N/A</xsl:otherwise>
      </xsl:choose>
    </b:Account_country>
    <b:Account_email>
      <xsl:choose>
        <xsl:when test="string-length(E_MAIL) &gt; 0">
          <xsl:value-of select="concat('&quot;', E_MAIL, '&quot;')"/>
        </xsl:when>
        <xsl:otherwise>#N/A</xsl:otherwise>
      </xsl:choose>
    </b:Account_email>
    <b:PO_Box>
      <xsl:choose>
        <xsl:when test="string-length(PO_BOX) &gt; 0">"Postbus"</xsl:when>
        <xsl:otherwise>#N/A</xsl:otherwise>
      </xsl:choose>
    </b:PO_Box>
    <b:PO_Box_number>
      <xsl:choose>
        <xsl:when test="string-length(PO_BOX) &gt; 0">
          <xsl:value-of select="concat('&quot;', PO_BOX, '&quot;')"/>
        </xsl:when>
        <xsl:otherwise>#N/A</xsl:otherwise>
      </xsl:choose>
    </b:PO_Box_number>
    <b:PO_box_postal_code>
      <xsl:choose>
        <xsl:when test="string-length(POSTL_COD2) &gt; 0">
          <xsl:value-of select="concat('&quot;', POSTL_COD2, '&quot;')"/>
        </xsl:when>
        <xsl:otherwise>#N/A</xsl:otherwise>
      </xsl:choose>
    </b:PO_box_postal_code>
    <b:PO_box_city>
      <xsl:choose>
        <xsl:when test="string-length(PO_BOX_CIT) &gt; 0 and string-length(PO_BOX) &gt; 0">
          <xsl:value-of select="concat('&quot;', PO_BOX_CIT, '&quot;')"/>
        </xsl:when>
        <xsl:when test="string-length(PO_BOX_CIT) = 0 and string-length(PO_BOX) &gt; 0">
          <xsl:value-of select="concat('&quot;', CITY, '&quot;')"/>
        </xsl:when>
        <xsl:otherwise>#N/A</xsl:otherwise>
      </xsl:choose>
    </b:PO_box_city>
    <b:PO_Box_country>
      <xsl:choose>
        <xsl:when test="string-length(POBOX_CTRY_NAME) &gt; 0">
          <xsl:value-of select="translate(POBOX_CTRY_NAME, ',', ' ')"/>
        </xsl:when>
        <xsl:when test="string-length(POBOX_CTRY) = 0 and string-length(PO_BOX) &gt; 0">
          <xsl:value-of select="translate(COUNTRY_NAME, ',', ' ')"/>
        </xsl:when>
        <xsl:otherwise>#N/A</xsl:otherwise>
      </xsl:choose>
    </b:PO_Box_country>
    <b:Province_name>
      <xsl:choose>
        <xsl:when test="COUNTY_NO = '01'">"Drenthe"</xsl:when>
        <xsl:when test="COUNTY_NO = '02'">"Flevoland"</xsl:when>
        <xsl:when test="COUNTY_NO = '03'">"Friesland"</xsl:when>
        <xsl:when test="COUNTY_NO = '04'">"Gelderland"</xsl:when>
        <xsl:when test="COUNTY_NO = '05'">"Groningen"</xsl:when>
        <xsl:when test="COUNTY_NO = '06'">"Limburg"</xsl:when>
        <xsl:when test="COUNTY_NO = '07'">"Noord-Brabant"</xsl:when>
        <xsl:when test="COUNTY_NO = '08'">"Noord-Holland"</xsl:when>
        <xsl:when test="COUNTY_NO = '09'">"Overijssel"</xsl:when>
        <xsl:when test="COUNTY_NO = '10'">"Utrecht"</xsl:when>
        <xsl:when test="COUNTY_NO = '11'">"Zeeland"</xsl:when>
        <xsl:when test="COUNTY_NO = '12'">"Zuid-Holland"</xsl:when>
        <xsl:otherwise>#N/A</xsl:otherwise>
      </xsl:choose>
    </b:Province_name>
    <b:Named_account>
      <xsl:choose>
        <xsl:when test="VKGRP = 'N01'">"Fieldsales 1"</xsl:when>
        <xsl:when test="VKGRP = 'N02'">"Fieldsales 2"</xsl:when>
        <xsl:when test="VKGRP = 'N03'">"Relation telesales 3"</xsl:when>
        <xsl:when test="VKGRP = 'N04'">"Renewal 6"</xsl:when>
        <xsl:when test="VKGRP = 'N05'">"Prospectsales 11"</xsl:when>
        <xsl:when test="VKGRP = 'N06'">"Telesales 4"</xsl:when>
        <xsl:when test="VKGRP = 'N07'">"Ecommerce 5"</xsl:when>
        <xsl:when test="VKGRP = 'N08'">"SF cust not yet spec"</xsl:when>
        <xsl:when test="VKGRP = 'N09'">"Retail sales 7"</xsl:when>
        <xsl:when test="VKGRP = 'N10'">"Individual sales 8"</xsl:when>
        <xsl:when test="VKGRP = 'N11'">"Foreign countries 9"</xsl:when>
        <xsl:otherwise>#N/A</xsl:otherwise>
      </xsl:choose>
    </b:Named_account>
    <b:Invoice_Output_Method>
      <xsl:choose>
        <xsl:when test="string-length(KATR9) &gt; 0">
          <xsl:value-of select="KATR9"/>
        </xsl:when>
        <xsl:otherwise>"P"</xsl:otherwise>
      </xsl:choose>
    </b:Invoice_Output_Method>
    <b:Contract_value>
      <xsl:choose>
        <xsl:when test="string-length(KATR10) &gt; 0">
          <xsl:value-of select="KATR10"/>
        </xsl:when>
        <xsl:otherwise>"NL1"</xsl:otherwise>
      </xsl:choose>
    </b:Contract_value>
    <b:Commercial_Owner_ID>
      <xsl:choose>
        <xsl:when test="string-length(COM_OWNER_ID) &gt; 0">
          <xsl:value-of select="concat('&quot;', COM_OWNER_ID, '&quot;')"/>
        </xsl:when>
        <xsl:otherwise>""</xsl:otherwise>
      </xsl:choose>
    </b:Commercial_Owner_ID>
    <b:Commercial_Owner_name>
      <xsl:choose>
        <xsl:when test="string-length(COM_OWNER_NAME) &gt; 0">
          <xsl:value-of select="concat('&quot;', COM_OWNER_NAME, '&quot;')"/>
        </xsl:when>
        <xsl:otherwise>""</xsl:otherwise>
      </xsl:choose>
    </b:Commercial_Owner_name>
  </xsl:template>

</xsl:stylesheet>
