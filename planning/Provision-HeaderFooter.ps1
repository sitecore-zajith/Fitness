<#
.SYNOPSIS
    Sitecore PowerShell Extensions (SPE) Script - Provision Header (Navbar) & Footer Datasources and Presentation
.DESCRIPTION
    Provisions the global Header (Navbar) and Footer components for the FitLife site:
      1. Creates global navigation items under:
           master:/sitecore/content/Corporate/FitLife/Data/Global/Header Links (7 NavigationLinkItems)
           master:/sitecore/content/Corporate/FitLife/Data/Global/Footer Quick Links (5 NavigationLinkItems)
           master:/sitecore/content/Corporate/FitLife/Data/Global/Footer Service Links (4 NavigationLinkItems)
      2. Creates Header and Footer datasource items with full fields matching src/sitecore/components:
           master:/sitecore/content/Corporate/FitLife/Data/Navbar/Global Navbar
           master:/sitecore/content/Corporate/FitLife/Data/Footer/Global Footer
      3. Provisions SXA Partial Designs under:
           master:/sitecore/content/Corporate/FitLife/Presentation/Partial Designs/Header (rendering: Navbar -> headless-header)
           master:/sitecore/content/Corporate/FitLife/Presentation/Partial Designs/Footer (rendering: Footer -> headless-footer)
      4. Optionally assigns Header & Footer directly to the Home page layout (if Partial Designs are not used).
    Idempotent: updates existing items and layout instances without duplication.
.NOTES
    Prerequisites : Run Create-SitecoreAITemplates.ps1 first.
    Target        : Sitecore XM Cloud / Sitecore XP with SPE (Execute in Sitecore ISE)
    Encoding      : ASCII-safe
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

# ============================================================================
# 1. CONFIGURATION
# ============================================================================
$SitePath               = "master:/sitecore/content/Corporate/fitlifecoach"
$HomePath               = "$SitePath/Home"
$DataPath               = "$SitePath/Data"
$PresentationPath       = "$SitePath/Presentation"
$PartialDesignsPath     = "$PresentationPath/Partial Designs"
$AvailableRenderingsPath = "$PresentationPath/Available Renderings"

$TemplateFolderId       = "{0437FEE2-44C9-46A6-ABE9-28858D9FEE8C}"
$TemplateItemId         = "{AB86861A-6030-46C5-B394-E8F99E8B87DB}"
$TemplateSectionId      = "{E269FBB5-3750-427A-9149-7AA950B49301}"
$TemplateFieldId        = "{455A3E98-A627-4B40-8035-E683A0331AC7}"
$StandardTemplateId     = "{1930BBEB-7805-471A-A3BE-4858AC7CF696}"
$JsonRenderingId        = "{04646A89-996F-4EE7-878A-FFDBF1F0EF0D}"
$RenderingFolderId      = "{7EE0975B-0698-493E-B3A2-0B2EF33D0522}"

$ProjectRootPath        = "master:/sitecore/templates/Project/Corporate"
$TenantName             = "FitLifeCoach"
$TenantRootPath         = "$ProjectRootPath/$TenantName"
$BaseFolderName         = "Base"
$DatasourceFolderName   = "DatasourceComponents"
$OrganismsFolderName    = "Components"
$BaseFolderPath         = "$TenantRootPath/$BaseFolderName"
$OrganismsPath          = "$TenantRootPath/$OrganismsFolderName"
$DatasourceTplPath      = "$TenantRootPath/$DatasourceFolderName"
$RenderingsRootPath     = "master:/sitecore/layout/Renderings/Project/Corporate"
$RenderingsPath         = "$RenderingsRootPath/$TenantName"

$CommonFolderId         = "{A87A00B1-E6DB-45AB-8B54-636FEC3B5523}"
$PartialDesignFolderTpl = "master:/sitecore/templates/Foundation/Experience Accelerator/Presentation/Partial Designs/Partial Designs Folder"
$PartialDesignItemTpl   = "master:/sitecore/templates/Foundation/Experience Accelerator/Presentation/Partial Designs/Partial Design"

# Placeholder keys for XM Cloud Headless Layout
$HeaderPlaceholder      = "headless-header"
$FooterPlaceholder      = "headless-footer"

# ============================================================================
# 2. HELPER FUNCTIONS
# ============================================================================

function ConvertTo-ItemName {
    param([Parameter(Mandatory = $true)][string]$Text)
    $name = $Text -replace "&", "and" -replace "[^\w\s\-]", ""
    return ($name -replace "\s+", " ").Trim()
}

function Get-TemplateIdByPath {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [string]$FallbackId = ""
    )
    if (Test-Path -Path $Path) {
        return (Get-Item -Path $Path).ID.ToString()
    }
    if ($FallbackId) {
        Write-Warning "[WARN] Template not found: $Path. Using fallback $FallbackId."
        return $FallbackId
    }
    throw "Template not found: $Path. Run Create-SitecoreAITemplates.ps1 first."
}

function Ensure-Item {
    param(
        [Parameter(Mandatory = $true)][string]$ParentPath,
        [Parameter(Mandatory = $true)][string]$Name,
        [Parameter(Mandatory = $true)][string]$TemplateId
    )
    $itemName = ConvertTo-ItemName -Text $Name
    $itemPath = "$ParentPath/$itemName"
    if (Test-Path -Path $itemPath) {
        return Get-Item -Path $itemPath
    }
    Write-Host "[+] Creating: $itemPath" -ForegroundColor Cyan
    return New-Item -Path $ParentPath -Name $itemName -ItemType $TemplateId
}

function Set-ItemFields {
    param(
        [Parameter(Mandatory = $true)]$Item,
        [Parameter(Mandatory = $true)][hashtable]$Fields
    )
    $Item.Editing.BeginEdit() | Out-Null
    foreach ($kvp in $Fields.GetEnumerator()) {
        if ($null -eq $Item.Fields[$kvp.Key]) {
            Write-Warning "[WARN] Field '$($kvp.Key)' not found on '$($Item.Paths.FullPath)'. Skipped."
            continue
        }
        $Item[$kvp.Key] = $kvp.Value
    }
    $Item.Editing.EndEdit() | Out-Null
}

function New-LinkValue {
    param(
        [Parameter(Mandatory = $true)][string]$Url,
        [Parameter(Mandatory = $true)][string]$Text,
        [string]$Target = ""
    )
    $linkType = $(if ($Url -like "http*") { "external" } else { "internal" })
    return "<link linktype=`"$linkType`" url=`"$Url`" text=`"$Text`" target=`"$Target`" />"
}

function Ensure-ChildItems {
    param(
        [Parameter(Mandatory = $true)]$Parent,
        [Parameter(Mandatory = $true)][string]$TemplateId,
        [Parameter(Mandatory = $true)][object[]]$Children
    )
    $ids = @()
    $parentPath = "master:$($Parent.Paths.FullPath)"
    foreach ($child in $Children) {
        $childItem = Ensure-Item -ParentPath $parentPath -Name $child.Name -TemplateId $TemplateId
        Set-ItemFields -Item $childItem -Fields $child.Fields
        $ids += $childItem.ID.ToString()
    }
    return ($ids -join "|")
}

function Ensure-TemplateFolder {
    param(
        [Parameter(Mandatory = $true)][string]$ParentPath,
        [Parameter(Mandatory = $true)][string]$FolderName,
        [string]$FolderTemplateId = $TemplateFolderId
    )
    $fullPath = "$ParentPath/$FolderName"
    if (Test-Path -Path $fullPath) {
        return Get-Item -Path $fullPath
    }
    Write-Host "[+] Creating Folder: $fullPath" -ForegroundColor Cyan
    return New-Item -Path $ParentPath -Name $FolderName -ItemType $FolderTemplateId
}

function Ensure-TemplateSection {
    param(
        [Parameter(Mandatory = $true)][string]$TemplatePath,
        [Parameter(Mandatory = $true)][string]$SectionName,
        [int]$SortOrder = 100
    )
    $sectionPath = "$TemplatePath/$SectionName"
    if (Test-Path -Path $sectionPath) {
        $sectionItem = Get-Item -Path $sectionPath
    }
    else {
        $sectionItem = New-Item -Path $TemplatePath -Name $SectionName -ItemType $TemplateSectionId
    }
    $sectionItem.Editing.BeginEdit() | Out-Null
    $sectionItem["__Sortorder"] = $SortOrder.ToString()
    $sectionItem.Editing.EndEdit() | Out-Null
    return $sectionItem
}

function Add-TemplateField {
    param(
        [Parameter(Mandatory = $true)][string]$TemplatePath,
        [Parameter(Mandatory = $true)][string]$SectionName,
        [Parameter(Mandatory = $true)][string]$FieldName,
        [Parameter(Mandatory = $true)][string]$FieldType,
        [string]$Source = "",
        [int]$SortOrder = 100,
        [int]$SectionSortOrder = 100
    )
    $sectionItem = Ensure-TemplateSection -TemplatePath $TemplatePath -SectionName $SectionName -SortOrder $SectionSortOrder
    $sectionPath = $sectionItem.Paths.FullPath
    $fieldPath = "master:$sectionPath/$FieldName"

    if (Test-Path -Path $fieldPath) {
        $fieldItem = Get-Item -Path $fieldPath
    }
    else {
        $fieldItem = New-Item -Path "master:$sectionPath" -Name $FieldName -ItemType $TemplateFieldId
        Write-Host "    [+] Created field: $FieldName ($FieldType)" -ForegroundColor Green
    }

    $fieldItem.Editing.BeginEdit() | Out-Null
    $fieldItem["Type"] = $FieldType
    $fieldItem["Title"] = $FieldName
    $fieldItem["Source"] = $Source
    $fieldItem["__Sortorder"] = $SortOrder.ToString()
    $fieldItem.Editing.EndEdit() | Out-Null
    return $fieldItem
}

function Ensure-SitecoreTemplate {
    param(
        [Parameter(Mandatory = $true)][string]$ParentPath,
        [Parameter(Mandatory = $true)][string]$TemplateName,
        [string]$Icon = "Office/32x32/document_text.png",
        [string[]]$BaseTemplateIds = @()
    )
    $templatePath = "$ParentPath/$TemplateName"
    if (Test-Path -Path $templatePath) {
        $templateItem = Get-Item -Path $templatePath
    }
    else {
        $templateItem = New-Item -Path $ParentPath -Name $TemplateName -ItemType $TemplateItemId
        Write-Host "[+] Created Template: $templatePath" -ForegroundColor Green
    }

    $allBaseIds = @($StandardTemplateId)
    foreach ($id in $BaseTemplateIds) {
        if (($id) -and ($allBaseIds -notcontains $id)) {
            $allBaseIds += $id
        }
    }

    $templateItem.Editing.BeginEdit() | Out-Null
    $templateItem["__Icon"] = $Icon
    $templateItem["__Base template"] = ($allBaseIds -join "|")
    $templateItem.Editing.EndEdit() | Out-Null

    $stdValuesPath = "$templatePath/__Standard Values"
    if (-not (Test-Path -Path $stdValuesPath)) {
        $stdValuesItem = New-Item -Path $templatePath -Name "__Standard Values" -ItemType $templateItem.ID.ToString()
    }
    else {
        $stdValuesItem = Get-Item -Path $stdValuesPath
    }

    $stdValuesItem.Editing.BeginEdit() | Out-Null
    $stdValuesItem["__Icon"] = $Icon
    $stdValuesItem.Editing.EndEdit() | Out-Null

    $templateItem.Editing.BeginEdit() | Out-Null
    $templateItem["__Standard values"] = $stdValuesItem.ID.ToString()
    $templateItem.Editing.EndEdit() | Out-Null

    return $templateItem
}

function Ensure-JsonRendering {
    param(
        [Parameter(Mandatory = $true)][string]$ParentPath,
        [Parameter(Mandatory = $true)][string]$RenderingName,
        [Parameter(Mandatory = $true)][hashtable]$Fields
    )
    $renderingPath = "$ParentPath/$RenderingName"
    if (Test-Path -Path $renderingPath) {
        $renderingItem = Get-Item -Path $renderingPath
    }
    else {
        $renderingItem = New-Item -Path $ParentPath -Name $RenderingName -ItemType $JsonRenderingId
        Write-Host "[+] Created Rendering: $renderingPath" -ForegroundColor Green
    }

    $renderingItem.Editing.BeginEdit() | Out-Null
    foreach ($kvp in $Fields.GetEnumerator()) {
        if ($null -eq $renderingItem.Fields[$kvp.Key]) {
            Write-Warning "[WARN] Field '$($kvp.Key)' not found on rendering '$RenderingName'. Skipped."
            continue
        }
        $renderingItem[$kvp.Key] = $kvp.Value
    }
    $renderingItem.Editing.EndEdit() | Out-Null
    return $renderingItem
}

function Assign-OrUpdateRendering {
    param(
        [Parameter(Mandatory = $true)]$TargetItem,
        [Parameter(Mandatory = $true)][string]$RenderingPath,
        [Parameter(Mandatory = $true)][string]$DatasourceId,
        [Parameter(Mandatory = $true)][string]$Placeholder,
        [Parameter(Mandatory = $true)]$Device
    )

    if (-not (Test-Path -Path $RenderingPath)) {
        throw "Rendering item not found: $RenderingPath. Run Create-SitecoreAITemplates.ps1 first."
    }
    $renderingItem = Get-Item -Path $RenderingPath

    $existing = @(Get-Rendering -Item $TargetItem -Rendering $renderingItem -Device $Device -FinalLayout -ErrorAction SilentlyContinue)
    if ($existing.Count -gt 0) {
        foreach ($instance in $existing) {
            $instance.Datasource = $DatasourceId
            $instance.Placeholder = $Placeholder
            Set-Rendering -Item $TargetItem -Instance $instance -FinalLayout
        }
        Write-Host "[i] Rebound rendering: $($renderingItem.Name) -> $Placeholder" -ForegroundColor Yellow
    }
    else {
        $instance = $renderingItem | New-Rendering -Placeholder $Placeholder
        Add-Rendering -Item $TargetItem -Instance $instance -Placeholder $Placeholder -DataSource $DatasourceId -Device $Device -FinalLayout
        Write-Host "[+] Added rendering: $($renderingItem.Name) -> $Placeholder" -ForegroundColor Green
    }
}

# ============================================================================
# 3. PROVISION HEADER & FOOTER ITEMS
# ============================================================================
try {
    Write-Host "============================================================" -ForegroundColor Cyan
    Write-Host "[INFO] Provisioning Header and Footer for Sitecore XM Cloud" -ForegroundColor Cyan
    Write-Host "============================================================" -ForegroundColor Cyan

    if (-not (Test-Path -Path $SitePath)) {
        throw "Site path not found: $SitePath. Run Create-SitecoreAITemplates.ps1 first."
    }

    # 3.0 Ensure Header & Footer Templates and Renderings exist under FitLifeCoach
    Write-Host "[INFO] Ensuring Header & Footer templates and renderings..." -ForegroundColor Cyan
    Ensure-TemplateFolder -ParentPath $ProjectRootPath -FolderName $TenantName | Out-Null
    Ensure-TemplateFolder -ParentPath $TenantRootPath -FolderName $BaseFolderName | Out-Null
    Ensure-TemplateFolder -ParentPath $TenantRootPath -FolderName $DatasourceFolderName | Out-Null
    Ensure-TemplateFolder -ParentPath $TenantRootPath -FolderName $OrganismsFolderName | Out-Null

    # Base Templates
    $baseBrandTpl = Ensure-SitecoreTemplate -ParentPath $BaseFolderPath -TemplateName "_BaseBrandIdentity" -Icon "Office/32x32/tag.png"
    Add-TemplateField -TemplatePath "master:$($baseBrandTpl.Paths.FullPath)" -SectionName "Brand Identity" -FieldName "BrandPrefix" -FieldType "Single-Line Text" -SortOrder 100 | Out-Null
    Add-TemplateField -TemplatePath "master:$($baseBrandTpl.Paths.FullPath)" -SectionName "Brand Identity" -FieldName "BrandSuffix" -FieldType "Single-Line Text" -SortOrder 200 | Out-Null

    $baseSocialTpl = Ensure-SitecoreTemplate -ParentPath $BaseFolderPath -TemplateName "_BaseSocialLinks" -Icon "Office/32x32/earth.png"
    Add-TemplateField -TemplatePath "master:$($baseSocialTpl.Paths.FullPath)" -SectionName "Social Links" -FieldName "FacebookLink" -FieldType "General Link" -SortOrder 100 | Out-Null
    Add-TemplateField -TemplatePath "master:$($baseSocialTpl.Paths.FullPath)" -SectionName "Social Links" -FieldName "InstagramLink" -FieldType "General Link" -SortOrder 200 | Out-Null
    Add-TemplateField -TemplatePath "master:$($baseSocialTpl.Paths.FullPath)" -SectionName "Social Links" -FieldName "TwitterLink" -FieldType "General Link" -SortOrder 300 | Out-Null
    Add-TemplateField -TemplatePath "master:$($baseSocialTpl.Paths.FullPath)" -SectionName "Social Links" -FieldName "YoutubeLink" -FieldType "General Link" -SortOrder 400 | Out-Null

    $baseContactTpl = Ensure-SitecoreTemplate -ParentPath $BaseFolderPath -TemplateName "_BaseContactInfo" -Icon "Office/32x32/phone.png"
    Add-TemplateField -TemplatePath "master:$($baseContactTpl.Paths.FullPath)" -SectionName "Contact Info" -FieldName "Address" -FieldType "Single-Line Text" -SortOrder 100 | Out-Null
    Add-TemplateField -TemplatePath "master:$($baseContactTpl.Paths.FullPath)" -SectionName "Contact Info" -FieldName "Email" -FieldType "Single-Line Text" -SortOrder 200 | Out-Null
    Add-TemplateField -TemplatePath "master:$($baseContactTpl.Paths.FullPath)" -SectionName "Contact Info" -FieldName "Phone" -FieldType "Single-Line Text" -SortOrder 300 | Out-Null

    # Datasource Template: NavigationLinkItem
    $navLinkTpl = Ensure-SitecoreTemplate -ParentPath $DatasourceTplPath -TemplateName "NavigationLinkItem" -Icon "Office/32x32/link.png"
    Add-TemplateField -TemplatePath "master:$($navLinkTpl.Paths.FullPath)" -SectionName "Navigation Link" -FieldName "LinkTitle" -FieldType "Single-Line Text" -SortOrder 100 | Out-Null
    Add-TemplateField -TemplatePath "master:$($navLinkTpl.Paths.FullPath)" -SectionName "Navigation Link" -FieldName "TargetLink" -FieldType "General Link" -SortOrder 200 | Out-Null

    # Component Template: Navbar
    $navbarTpl = Ensure-SitecoreTemplate -ParentPath $OrganismsPath -TemplateName "Navbar" -Icon "Office/32x32/navigate_open.png" -BaseTemplateIds @($baseBrandTpl.ID.ToString())
    Add-TemplateField -TemplatePath "master:$($navbarTpl.Paths.FullPath)" -SectionName "Navigation" -FieldName "NavigationLinks" -FieldType "Multilist" -Source "query:./ancestor-or-self::*[@@templatename='Site']/Data/Global/*/*" -SortOrder 100 | Out-Null
    Add-TemplateField -TemplatePath "master:$($navbarTpl.Paths.FullPath)" -SectionName "Actions" -FieldName "DesktopCtaLink" -FieldType "General Link" -SortOrder 200 | Out-Null
    Add-TemplateField -TemplatePath "master:$($navbarTpl.Paths.FullPath)" -SectionName "Actions" -FieldName "MobileCtaLink" -FieldType "General Link" -SortOrder 300 | Out-Null

    # Component Template: Footer
    $footerTpl = Ensure-SitecoreTemplate -ParentPath $OrganismsPath -TemplateName "Footer" -Icon "Office/32x32/document_footer.png" -BaseTemplateIds @($baseBrandTpl.ID.ToString(), $baseSocialTpl.ID.ToString(), $baseContactTpl.ID.ToString())
    Add-TemplateField -TemplatePath "master:$($footerTpl.Paths.FullPath)" -SectionName "Brand" -FieldName "BrandSummary" -FieldType "Multi-Line Text" -SortOrder 100 | Out-Null
    Add-TemplateField -TemplatePath "master:$($footerTpl.Paths.FullPath)" -SectionName "Quick Links" -FieldName "QuickLinksHeading" -FieldType "Single-Line Text" -SortOrder 200 | Out-Null
    Add-TemplateField -TemplatePath "master:$($footerTpl.Paths.FullPath)" -SectionName "Quick Links" -FieldName "QuickLinks" -FieldType "Multilist" -Source "query:./ancestor-or-self::*[@@templatename='Site']/Data/Global/*/*" -SortOrder 300 | Out-Null
    Add-TemplateField -TemplatePath "master:$($footerTpl.Paths.FullPath)" -SectionName "Services" -FieldName "ServicesHeading" -FieldType "Single-Line Text" -SortOrder 400 | Out-Null
    Add-TemplateField -TemplatePath "master:$($footerTpl.Paths.FullPath)" -SectionName "Services" -FieldName "ServiceLinks" -FieldType "Multilist" -Source "query:./ancestor-or-self::*[@@templatename='Site']/Data/Global/*/*" -SortOrder 500 | Out-Null
    Add-TemplateField -TemplatePath "master:$($footerTpl.Paths.FullPath)" -SectionName "Contact" -FieldName "ContactHeading" -FieldType "Single-Line Text" -SortOrder 600 | Out-Null
    Add-TemplateField -TemplatePath "master:$($footerTpl.Paths.FullPath)" -SectionName "Legal" -FieldName "CopyrightText" -FieldType "Single-Line Text" -SortOrder 700 | Out-Null

    # Headless JSON Renderings: Navbar & Footer
    Ensure-TemplateFolder -ParentPath $RenderingsRootPath -FolderName $TenantName -FolderTemplateId $RenderingFolderId | Out-Null
    $navbarRendering = Ensure-JsonRendering -ParentPath $RenderingsPath -RenderingName "Navbar" -Fields @{
        "componentName"       = "Navbar"
        "Datasource Location" = "query:./ancestor-or-self::*[@@templatename='Site']/Data/Navbar"
        "Datasource Template" = $navbarTpl.Paths.FullPath
        "Parameters Template" = ""
        "Placeholder"         = $HeaderPlaceholder
    }
    $footerRendering = Ensure-JsonRendering -ParentPath $RenderingsPath -RenderingName "Footer" -Fields @{
        "componentName"       = "Footer"
        "Datasource Location" = "query:./ancestor-or-self::*[@@templatename='Site']/Data/Footer"
        "Datasource Template" = $footerTpl.Paths.FullPath
        "Parameters Template" = ""
        "Placeholder"         = $FooterPlaceholder
    }

    if (Test-Path -Path $AvailableRenderingsPath) {
        $availGroup = Get-Item -Path "$AvailableRenderingsPath/$TenantName" -ErrorAction SilentlyContinue
        if (-not $availGroup) {
            $availGroup = Get-Item -Path "$AvailableRenderingsPath/FitnessMaster" -ErrorAction SilentlyContinue
        }
        if ($availGroup) {
            $existingRenderings = @($availGroup["Renderings"] -split "\|" | Where-Object { $_ -ne "" })
            foreach ($rId in @($navbarRendering.ID.ToString(), $footerRendering.ID.ToString())) {
                if ($existingRenderings -notcontains $rId) {
                    $existingRenderings += $rId
                }
            }
            $availGroup.Editing.BeginEdit() | Out-Null
            $availGroup["Renderings"] = ($existingRenderings -join "|")
            $availGroup.Editing.EndEdit() | Out-Null
            Write-Host "[+] Updated Available Renderings with Navbar & Footer." -ForegroundColor Green
        }
    }

    # 3.1 Ensure folder structure under Data
    $dataFolder   = Ensure-Item -ParentPath $SitePath -Name "Data" -TemplateId $CommonFolderId
    $globalFolder = Ensure-Item -ParentPath "master:$($dataFolder.Paths.FullPath)" -Name "Global" -TemplateId $CommonFolderId
    $navbarFolder = Ensure-Item -ParentPath "master:$($dataFolder.Paths.FullPath)" -Name "Navbar" -TemplateId $CommonFolderId
    $footerFolder = Ensure-Item -ParentPath "master:$($dataFolder.Paths.FullPath)" -Name "Footer" -TemplateId $CommonFolderId

    # 3.2 Resolve Template IDs
    $navLinkTplId  = $navLinkTpl.ID.ToString()
    $navbarTplId   = $navbarTpl.ID.ToString()
    $footerTplId   = $footerTpl.ID.ToString()

    # ------------------------------------------------------------------------
    # 3.3 Provision Shared Navigation Links
    # ------------------------------------------------------------------------
    $headerLinksFolder = Ensure-Item -ParentPath "master:$($globalFolder.Paths.FullPath)" -Name "Header Links" -TemplateId $CommonFolderId
    $headerLinkDefinitions = @(
        @{ Name = "Home";     Fields = @{ LinkTitle = "Home";     TargetLink = New-LinkValue -Url "/" -Text "Home" } },
        @{ Name = "About";    Fields = @{ LinkTitle = "About";    TargetLink = New-LinkValue -Url "/about" -Text "About" } },
        @{ Name = "Services"; Fields = @{ LinkTitle = "Services"; TargetLink = New-LinkValue -Url "/services" -Text "Services" } },
        @{ Name = "Products"; Fields = @{ LinkTitle = "Products"; TargetLink = New-LinkValue -Url "/products" -Text "Products" } },
        @{ Name = "Gallery";  Fields = @{ LinkTitle = "Gallery";  TargetLink = New-LinkValue -Url "/gallery" -Text "Gallery" } },
        @{ Name = "Blog";     Fields = @{ LinkTitle = "Blog";     TargetLink = New-LinkValue -Url "/blog" -Text "Blog" } },
        @{ Name = "Contact";  Fields = @{ LinkTitle = "Contact";  TargetLink = New-LinkValue -Url "/contact" -Text "Contact" } }
    )
    $headerLinkIds = Ensure-ChildItems -Parent $headerLinksFolder -TemplateId $navLinkTplId -Children $headerLinkDefinitions

    $footerQuickLinksFolder = Ensure-Item -ParentPath "master:$($globalFolder.Paths.FullPath)" -Name "Footer Quick Links" -TemplateId $CommonFolderId
    $footerQuickLinkDefinitions = @(
        @{ Name = "Home";     Fields = @{ LinkTitle = "Home";     TargetLink = New-LinkValue -Url "/" -Text "Home" } },
        @{ Name = "About Us"; Fields = @{ LinkTitle = "About Us"; TargetLink = New-LinkValue -Url "/about" -Text "About Us" } },
        @{ Name = "Services"; Fields = @{ LinkTitle = "Services"; TargetLink = New-LinkValue -Url "/services" -Text "Services" } },
        @{ Name = "Gallery";  Fields = @{ LinkTitle = "Gallery";  TargetLink = New-LinkValue -Url "/gallery" -Text "Gallery" } },
        @{ Name = "Blog";     Fields = @{ LinkTitle = "Blog";     TargetLink = New-LinkValue -Url "/blog" -Text "Blog" } }
    )
    $footerQuickLinkIds = Ensure-ChildItems -Parent $footerQuickLinksFolder -TemplateId $navLinkTplId -Children $footerQuickLinkDefinitions

    $footerServiceLinksFolder = Ensure-Item -ParentPath "master:$($globalFolder.Paths.FullPath)" -Name "Footer Service Links" -TemplateId $CommonFolderId
    $footerServiceLinkDefinitions = @(
        @{ Name = "Weight Loss Program"; Fields = @{ LinkTitle = "Weight Loss Program"; TargetLink = New-LinkValue -Url "/services" -Text "Weight Loss Program" } },
        @{ Name = "Sports Nutrition";    Fields = @{ LinkTitle = "Sports Nutrition";    TargetLink = New-LinkValue -Url "/services" -Text "Sports Nutrition" } },
        @{ Name = "Individual Coaching"; Fields = @{ LinkTitle = "Individual Coaching"; TargetLink = New-LinkValue -Url "/services" -Text "Individual Coaching" } },
        @{ Name = "Workout Routines";    Fields = @{ LinkTitle = "Workout Routines";    TargetLink = New-LinkValue -Url "/services" -Text "Workout Routines" } }
    )
    $footerServiceLinkIds = Ensure-ChildItems -Parent $footerServiceLinksFolder -TemplateId $navLinkTplId -Children $footerServiceLinkDefinitions

    # ------------------------------------------------------------------------
    # 3.4 Provision Navbar Datasource Item
    # ------------------------------------------------------------------------
    $navbarDsItem = Ensure-Item -ParentPath "master:$($navbarFolder.Paths.FullPath)" -Name "Global Navbar" -TemplateId $navbarTplId
    $navbarFields = @{
        BrandPrefix     = "FitLife"
        BrandSuffix     = "Coach"
        DesktopCtaLink  = New-LinkValue -Url "/#appointment" -Text "Appointment"
        MobileCtaLink   = New-LinkValue -Url "/#appointment" -Text "Make an Appointment"
        NavigationLinks = $headerLinkIds
    }
    Set-ItemFields -Item $navbarDsItem -Fields $navbarFields
    Write-Host "[+] Updated Navbar Datasource: $($navbarDsItem.Paths.FullPath)" -ForegroundColor Green

    # ------------------------------------------------------------------------
    # 3.5 Provision Footer Datasource Item
    # ------------------------------------------------------------------------
    $footerDsItem = Ensure-Item -ParentPath "master:$($footerFolder.Paths.FullPath)" -Name "Global Footer" -TemplateId $footerTplId
    $footerFields = @{
        BrandPrefix       = "FitLife"
        BrandSuffix       = "Coach"
        BrandSummary      = "Better Eat, Better Life. Empowering you to achieve your health and wellness goals through personalized coaching, nutrition, and support."
        FacebookLink      = New-LinkValue -Url "https://facebook.com" -Text "Facebook" -Target "_blank"
        InstagramLink     = New-LinkValue -Url "https://instagram.com" -Text "Instagram" -Target "_blank"
        TwitterLink       = New-LinkValue -Url "https://twitter.com" -Text "Twitter" -Target "_blank"
        YoutubeLink       = New-LinkValue -Url "https://youtube.com" -Text "YouTube" -Target "_blank"
        QuickLinksHeading = "Quick Links"
        QuickLinks        = $footerQuickLinkIds
        ServicesHeading   = "Our Services"
        ServiceLinks      = $footerServiceLinkIds
        ContactHeading    = "Contact Us"
        Address           = "123 Fitness Avenue, Wellness City, NY 10001"
        Email             = "info@fitlifecoach.com"
        Phone             = "+1 (555) 123-4567"
        CopyrightText     = "FitLifeCoach. All rights reserved."
    }
    Set-ItemFields -Item $footerDsItem -Fields $footerFields
    Write-Host "[+] Updated Footer Datasource: $($footerDsItem.Paths.FullPath)" -ForegroundColor Green

    # ========================================================================
    # 4. PROVISION SXA PARTIAL DESIGNS (Headless Architecture standard)
    # ========================================================================
    $device = Get-LayoutDevice -Default

    $partialDesignFolderTplId = Get-TemplateIdByPath -Path $PartialDesignFolderTpl -FallbackId $CommonFolderId
    $partialDesignItemTplId   = Get-TemplateIdByPath -Path $PartialDesignItemTpl -FallbackId $CommonFolderId

    if (Test-Path -Path $PresentationPath) {
        $partialDesignsFolder = Ensure-Item -ParentPath $PresentationPath -Name "Partial Designs" -TemplateId $partialDesignFolderTplId

        # 4.1 Header Partial Design
        $headerPartialDesign = Ensure-Item -ParentPath "master:$($partialDesignsFolder.Paths.FullPath)" -Name "Header" -TemplateId $partialDesignItemTplId
        Assign-OrUpdateRendering -TargetItem $headerPartialDesign `
            -RenderingPath "$RenderingsPath/Navbar" `
            -DatasourceId $navbarDsItem.ID.ToString() `
            -Placeholder $HeaderPlaceholder `
            -Device $device

        # 4.2 Footer Partial Design
        $footerPartialDesign = Ensure-Item -ParentPath "master:$($partialDesignsFolder.Paths.FullPath)" -Name "Footer" -TemplateId $partialDesignItemTplId
        Assign-OrUpdateRendering -TargetItem $footerPartialDesign `
            -RenderingPath "$RenderingsPath/Footer" `
            -DatasourceId $footerDsItem.ID.ToString() `
            -Placeholder $FooterPlaceholder `
            -Device $device

        Write-Host "[+] Configured SXA Partial Designs: Header & Footer" -ForegroundColor Green
    }

    # ========================================================================
    # 5. ASSIGN DIRECTLY TO HOME PAGE (for instant standalone testing)
    # ========================================================================
    if (Test-Path -Path $HomePath) {
        $homeItem = Get-Item -Path $HomePath
        Assign-OrUpdateRendering -TargetItem $homeItem `
            -RenderingPath "$RenderingsPath/Navbar" `
            -DatasourceId $navbarDsItem.ID.ToString() `
            -Placeholder $HeaderPlaceholder `
            -Device $device

        Assign-OrUpdateRendering -TargetItem $homeItem `
            -RenderingPath "$RenderingsPath/Footer" `
            -DatasourceId $footerDsItem.ID.ToString() `
            -Placeholder $FooterPlaceholder `
            -Device $device

        Write-Host "[+] Assigned Header & Footer to Home Page Final Layout" -ForegroundColor Green
    }

    Write-Host "============================================================" -ForegroundColor Green
    Write-Host "[OK] Header and Footer provisioning completed successfully!" -ForegroundColor Green
    Write-Host "     Navbar Datasource : $($navbarDsItem.Paths.FullPath)" -ForegroundColor Green
    Write-Host "     Footer Datasource : $($footerDsItem.Paths.FullPath)" -ForegroundColor Green
    Write-Host "     Placeholders      : $HeaderPlaceholder / $FooterPlaceholder" -ForegroundColor Green
    Write-Host "============================================================" -ForegroundColor Green
}
catch {
    Write-Host "[!] Error provisioning Header and Footer: $($_.Exception.Message)" -ForegroundColor Red
    throw
}

