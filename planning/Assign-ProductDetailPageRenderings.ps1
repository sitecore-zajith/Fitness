<#
.SYNOPSIS
    Sitecore PowerShell Extensions (SPE) Script - Provision Product Detail Pages & ProductDetailView Rendering
.DESCRIPTION
    Provisions the first 25 product detail pages directly under the Sitecore Products route:
    Base Parent Route:
        master:/sitecore/content/Corporate/fitlifecoach/Home/Products

    PAGES PROVISIONED (FIRST 25 PRODUCTS from src/data/productData.ts):
            ( 1) pro-iron-olympic-barbell-20kg [FIT-STR-1001] - Pro Iron Olympic Barbell 20kg
            ( 2) commercial-heavy-duty-power-rack-cage [FIT-CAR-1002] - Commercial Heavy Duty Power Rack Cage
            ( 3) adjustable-quick-select-dumbbell-set-32kg [FIT-COA-1003] - Adjustable Quick-Select Dumbbell Set 32kg
            ( 4) competition-cast-iron-kettlebell-24kg [FIT-NUT-1004] - Competition Cast Iron Kettlebell 24kg
            ( 5) commercial-multi-angle-adjustable-bench [FIT-REC-1005] - Commercial Multi-Angle Adjustable Bench
            ( 6) urethane-olympic-bumper-plate-set-100kg [FIT-APP-1006] - Urethane Olympic Bumper Plate Set 100kg
            ( 7) trap-hex-bar-with-dual-high-low-grips [FIT-STR-1007] - Trap Hex Bar with Dual High/Low Grips
            ( 8) heavy-duty-wall-mounted-pull-up-dip-station [FIT-CAR-1008] - Heavy-Duty Wall Mounted Pull-Up & Dip Station
            ( 9) commercial-dual-cable-functional-trainer [FIT-COA-1009] - Commercial Dual Cable Functional Trainer
            (10) adjustable-glute-ham-developer-ghd [FIT-NUT-1010] - Adjustable Glute Ham Developer (GHD)
            (11) quantum-apex-commercial-treadmill-t500 [FIT-REC-1011] - Quantum Apex Commercial Treadmill T500
            (12) hydrorower-water-resistance-rower [FIT-APP-1012] - HydroRower Water Resistance Rower
            (13) commercial-assault-air-bike-pro [FIT-STR-1013] - Commercial Assault Air Bike Pro
            (14) curved-non-motorized-slat-treadmill [FIT-CAR-1014] - Curved Non-Motorized Slat Treadmill
            (15) magnetic-resistance-indoor-cycling-studio-bike [FIT-COA-1015] - Magnetic Resistance Indoor Cycling Studio Bike
            (16) commercial-stepmill-stair-climber [FIT-NUT-1016] - Commercial Stepmill Stair Climber
            (17) 1-on-1-elite-coaching-program-3-months [FIT-REC-1017] - 1-on-1 Elite Coaching Program (3 Months)
            (18) 12-week-body-recomposition-blueprint [FIT-APP-1018] - 12-Week Body Recomposition Blueprint
            (19) clinical-sports-nutrition-meal-planning-consultation [FIT-STR-1019] - Clinical Sports Nutrition & Meal Planning Consultation
            (20) functional-range-mobility-joint-longevity-protocol [FIT-CAR-1020] - Functional Range Mobility & Joint Longevity Protocol
            (21) 100-grass-fed-whey-protein-isolate-2kg [FIT-COA-1021] - 100% Grass-Fed Whey Protein Isolate (2kg)
            (22) pure-micronized-creatine-monohydrate-500g [FIT-NUT-1022] - Pure Micronized Creatine Monohydrate (500g)
            (23) high-potency-electrolyte-hydration-tub-60-servings [FIT-REC-1023] - High-Potency Electrolyte Hydration Tub (60 Servings)
            (24) ultra-pure-molecularly-distilled-omega-3-120-softgels [FIT-APP-1024] - Ultra-Pure Molecularly Distilled Omega-3 (120 Softgels)
            (25) pro-percussive-massage-gun-30-speeds [FIT-STR-1025] - Pro Percussive Massage Gun (30 Speeds)

    Each page includes:
        - Page Route Item : master:/sitecore/content/Corporate/fitlifecoach/Home/Products/<slug>
        - Layout           : Headless Layout inherited from /Home
        - Component        : <ProductDetailView /> in placeholder "headless-main"
        - Datasource Item  : master:/sitecore/content/Corporate/fitlifecoach/Data/Products/<slug>
                             Template: Project/Corporate/FitnessMaster/DatasourceItems/ProductItem
        - Fields Populated : All 21 product, pricing, specifications, gallery, and coaching fields

    Steps executed:
    1. Ensures ProductItem datasource template and ProductDetailView JSON rendering exist.
    2. Registers ProductDetailView into Available Renderings / SXA Toolbox.
    3. Ensures parent container /Home/Products exists with Headless Layout.
    4. Ensures Data/Products container for product datasources.
    5. Iterates through each product page definition:
        - Ensures page route item under /Home/Products using Headless Page template.
        - Sets Title, NavigationTitle, and __Display Name fields.
        - Assigns Headless Layout from Home if missing.
        - Provisions dedicated ProductItem component datasource.
        - Binds component (ProductDetailView) to placeholder "headless-main".
        - Optionally connects global Header (Navbar) and Footer to "headless-header" and "headless-footer".

    Idempotent: Safe to re-run. Updates fields, templates, and layout instances without duplicating items.
.NOTES
    Prerequisites : Run Create-SitecoreAITemplates.ps1 first (or run this self-contained script).
    Target        : Sitecore XM Cloud / Sitecore XP with SPE (Execute in Sitecore ISE)
    Encoding      : ASCII-safe
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

# ============================================================================
# 1. CONFIGURATION & CONSTANTS
# ============================================================================
$TemplateFolderId   = "{0437FEE2-44C9-46A6-ABE9-28858D9FEE8C}"
$TemplateItemId     = "{AB86861A-6030-46C5-B394-E8F99E8B87DB}"
$TemplateSectionId  = "{E269FBB5-3750-427A-9149-7AA950B49301}"
$TemplateFieldId    = "{455A3E98-A627-4B40-8035-E683A0331AC7}"
$StandardTemplateId = "{1930BBEB-7805-471A-A3BE-4858AC7CF696}"
$JsonRenderingId    = "{04646A89-996F-4EE7-878A-FFDBF1F0EF0D}"
$CommonFolderId     = "{A87A00B1-E6DB-45AB-8B54-636FEC3B5523}"

$SitePath           = "master:/sitecore/content/Corporate/fitlifecoach"
$HomePath           = "$SitePath/Home"
$ProductsPath       = "$HomePath/Products"
$DataPath           = "$SitePath/Data"
$ProductsDataPath   = "$DataPath/Products"

# Template Paths
$ProjectRootPath    = "master:/sitecore/templates/Project/Corporate"
$TenantName         = "FitnessMaster"
$TenantRootPath     = "$ProjectRootPath/$TenantName"
$DatasourceTplPath  = "$TenantRootPath/DatasourceItems"
$OrganismsPath      = "$TenantRootPath/Organisms"
$HeadlessPageTpl    = "master:/sitecore/templates/Foundation/JSS Experience Accelerator/Presentation/Page"

# Renderings & Placeholders
$RenderingsRootPath = "master:/sitecore/layout/Renderings/Project/Corporate"
$RenderingsPath     = "$RenderingsRootPath/$TenantName"
$PresentationPath   = "$SitePath/Presentation"
$AvailableRenderingsPath = "$PresentationPath/Available Renderings"

$MainPlaceholder    = "headless-main"
$HeaderPlaceholder  = "headless-header"
$FooterPlaceholder  = "headless-footer"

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
    throw "Template not found: $Path. Ensure templates are provisioned first."
}

function Ensure-TemplateFolder {
    param(
        [Parameter(Mandatory = $true)][string]$ParentPath,
        [Parameter(Mandatory = $true)][string]$FolderName
    )
    $fullPath = "$ParentPath/$FolderName"
    if (Test-Path -Path $fullPath) {
        return Get-Item -Path $fullPath
    }
    Write-Host "[+] Creating Template Folder: $fullPath" -ForegroundColor Cyan
    return New-Item -Path $ParentPath -Name $FolderName -ItemType $TemplateFolderId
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
    } else {
        $sectionItem = New-Item -Path $TemplatePath -Name $SectionName -ItemType $TemplateSectionId
    }
    $sectionItem.Editing.BeginEdit() | Out-Null
    $sectionItem["__Sortorder"] = $SortOrder.ToString()
    $sectionItem.Editing.EndEdit() | Out-Null
    return $sectionItem
}

function Add-SitecoreField {
    param(
        [Parameter(Mandatory = $true)][string]$TemplatePath,
        [Parameter(Mandatory = $true)][string]$SectionName,
        [Parameter(Mandatory = $true)][string]$FieldName,
        [Parameter(Mandatory = $true)][string]$FieldType,
        [string]$FieldTitle = "",
        [string]$Source = "",
        [int]$SortOrder = 100,
        [int]$SectionSortOrder = 100,
        [string]$AIPromptHint = "",
        [string]$DefaultValue = ""
    )

    $sectionItem = Ensure-TemplateSection -TemplatePath $TemplatePath -SectionName $SectionName -SortOrder $SectionSortOrder
    $sectionPath = $sectionItem.Paths.FullPath
    $fieldPath   = "master:$sectionPath/$FieldName"

    if (Test-Path -Path $fieldPath) {
        $fieldItem = Get-Item -Path $fieldPath
    } else {
        $fieldItem = New-Item -Path "master:$sectionPath" -Name $FieldName -ItemType $TemplateFieldId
    }

    $effectiveTitle = if ($FieldTitle) { $FieldTitle } else { $FieldName }

    $fieldItem.Editing.BeginEdit() | Out-Null
    $fieldItem["Type"]                = $FieldType
    $fieldItem["Title"]               = $effectiveTitle
    $fieldItem["Source"]              = $Source
    $fieldItem["__Sortorder"]         = $SortOrder.ToString()
    if ($AIPromptHint) {
        $fieldItem["__Short description"] = $AIPromptHint
        $fieldItem["__Long description"]  = "Sitecore AI Prompt: $AIPromptHint"
    }
    $fieldItem.Editing.EndEdit() | Out-Null

    $stdValuesPath = "$TemplatePath/__Standard Values"
    if (($DefaultValue) -and (Test-Path -Path $stdValuesPath)) {
        $stdValuesItem = Get-Item -Path $stdValuesPath
        $stdValuesItem.Editing.BeginEdit() | Out-Null
        $stdValuesItem[$FieldName] = $DefaultValue
        $stdValuesItem.Editing.EndEdit() | Out-Null
    }

    return $fieldItem
}

function Ensure-SitecoreTemplate {
    param(
        [Parameter(Mandatory = $true)][string]$ParentPath,
        [Parameter(Mandatory = $true)][string]$TemplateName,
        [string]$Icon = "Office/32x32/shopping_cart.png",
        [string[]]$BaseTemplateIds = @(),
        [string[]]$InsertOptionIds = @()
    )

    $templatePath = "$ParentPath/$TemplateName"
    if (Test-Path -Path $templatePath) {
        $templateItem = Get-Item -Path $templatePath
    } else {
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
    $templateItem["__Icon"]          = $Icon
    $templateItem["__Base template"] = ($allBaseIds -join "|")
    $templateItem.Editing.EndEdit() | Out-Null

    # Standard Values
    $stdValuesPath = "$templatePath/__Standard Values"
    if (-not (Test-Path -Path $stdValuesPath)) {
        $stdValuesItem = New-Item -Path $templatePath -Name "__Standard Values" -ItemType $templateItem.ID.ToString()
    } else {
        $stdValuesItem = Get-Item -Path $stdValuesPath
    }

    $stdValuesItem.Editing.BeginEdit() | Out-Null
    $stdValuesItem["__Icon"] = $Icon
    if (($InsertOptionIds) -and ($InsertOptionIds.Count -gt 0)) {
        $stdValuesItem["__Masters"] = ($InsertOptionIds -join "|")
    }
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
        Write-Host "[i] Updating Rendering: $renderingPath" -ForegroundColor Yellow
    } else {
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

function Register-AvailableRendering {
    param(
        [Parameter(Mandatory = $true)][string]$PresentationFolder,
        [Parameter(Mandatory = $true)][string]$RenderingId,
        [string]$SectionName = "FitnessMaster"
    )

    if (-not (Test-Path -Path $PresentationFolder)) {
        return
    }

    $sectionItem = Ensure-Item -ParentPath $PresentationFolder -Name $SectionName -TemplateId "{76D7DB9E-F768-47B7-9BD2-23190F69334A}"
    $sectionItem.Editing.BeginEdit() | Out-Null
    $current = $sectionItem["Renderings"]
    $ids = if ($current) { $current.Split("|") | Where-Object { $_ } } else { @() }
    if ($ids -notcontains $RenderingId) {
        $ids += $RenderingId
        $sectionItem["Renderings"] = ($ids -join "|")
        Write-Host "[+] Registered Rendering in Available Renderings/$SectionName" -ForegroundColor Green
    }
    $sectionItem.Editing.EndEdit() | Out-Null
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
    Write-Host "[+] Creating item: $itemPath" -ForegroundColor Cyan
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

function Assign-OrUpdateRendering {
    param(
        [Parameter(Mandatory = $true)]$TargetItem,
        [Parameter(Mandatory = $true)][string]$RenderingPath,
        [Parameter(Mandatory = $true)][string]$DatasourceId,
        [Parameter(Mandatory = $true)][string]$Placeholder,
        [Parameter(Mandatory = $true)]$Device
    )

    if (-not (Test-Path -Path $RenderingPath)) {
        Write-Warning "[WARN] Rendering item not found: $RenderingPath. Skipped."
        return
    }
    $renderingItem = Get-Item -Path $RenderingPath

    $existing = @(Get-Rendering -Item $TargetItem -Rendering $renderingItem -Device $Device -FinalLayout -ErrorAction SilentlyContinue)
    if ($existing.Count -gt 0) {
        foreach ($instance in $existing) {
            $instance.Datasource  = $DatasourceId
            $instance.Placeholder = $Placeholder
            Set-Rendering -Item $TargetItem -Instance $instance -FinalLayout
        }
        Write-Host "     [i] Rebound rendering: $($renderingItem.Name) -> $Placeholder" -ForegroundColor Yellow
    }
    else {
        $instance = $renderingItem | New-Rendering -Placeholder $Placeholder
        Add-Rendering -Item $TargetItem -Instance $instance -Placeholder $Placeholder -DataSource $DatasourceId -Device $Device -FinalLayout
        Write-Host "     [+] Bound rendering: $($renderingItem.Name) -> $Placeholder" -ForegroundColor Green
    }
}

# ============================================================================
# 3. PAGE SPECIFICATIONS (FIRST 25 PRODUCT DETAIL PAGES)
# ============================================================================

$PagesToCreate = @(

        # ------------------------------------------------------------------------
        # PRODUCT 1 : pro-iron-olympic-barbell-20kg [FIT-STR-1001]
        # ------------------------------------------------------------------------
        @{
            PageName        = "pro-iron-olympic-barbell-20kg"
            DisplayName     = "Pro Iron Olympic Barbell 20kg"
            Components      = @(
                @{
                    Name               = "ProductDetailView"
                    DatasourceTemplate = "ProductItem"
                    DatasourceFolder   = "Products"
                    DatasourceItemName = "pro-iron-olympic-barbell-20kg"
                    Fields             = @{
                        ProductId          = "1"
                        Sku                = "FIT-STR-1001"
                        Slug               = "pro-iron-olympic-barbell-20kg"
                        Title              = "Pro Iron Olympic Barbell 20kg"
                        Price              = "37000"
                        PriceDisplay       = "LKR 37,000"
                        OldPriceDisplay    = "LKR 43,500"
                        Category           = "Strength Equipment"
                        ProductType        = "Equipment"
                        Rating             = "4.6"
                        ReviewsCount       = "28"
                        Stock              = "In Stock"
                        Badge              = ""
                        Image              = "https://images.unsplash.com/photo-1534438327276-14e5300c3a48?q=80&w=800&auto=format&fit=crop"
                        GalleryJson        = '["https://images.unsplash.com/photo-1534438327276-14e5300c3a48?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1540497077202-7c8a3999166f?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1517838277536-f5f99be501cd?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1534438327276-14e5300c3a48?q=80&w=800&auto=format&fit=crop"]'
                        ShortDescription   = "Hardened chrome Olympic barbell with 28mm shaft and 190,000 PSI tensile strength."
                        FullDescription    = "<p>Hardened chrome Olympic barbell with 28mm shaft and 190,000 PSI tensile strength. Designed for discerning fitness enthusiasts, coaches, and commercial gym facilities demanding heavy-duty build quality, bio-mechanical precision, and long-term durability. Thoroughly tested under maximal loading conditions to meet international sports safety standards.</p>"
                        Features           = "190,000 PSI tensile strength`nDual knurl marks for IWF and IPF lifts`n8 needle bearings for smooth sleeve spin`n1500 lb load capacity"
                        SpecificationsJson = '{"Category":"Strength Equipment","Product Type":"Equipment","Warranty":"2 Years Commercial Warranty","Material / Source":"Heavy-Gauge Structural Steel & Alloy","Suitability":"Home Gyms, Commercial Training Facilities & Competitive Athletes"}'
                        CoachTip           = "Recommended by our Head Performance Coach Marcus Vance: Incorporate this into your weekly training split to optimize training density and maintain joint safety."
                        RelatedProducts    = "4, 9, 17, 26"
                    }
                }
            )
        },

        # ------------------------------------------------------------------------
        # PRODUCT 2 : commercial-heavy-duty-power-rack-cage [FIT-CAR-1002]
        # ------------------------------------------------------------------------
        @{
            PageName        = "commercial-heavy-duty-power-rack-cage"
            DisplayName     = "Commercial Heavy Duty Power Rack Cage"
            Components      = @(
                @{
                    Name               = "ProductDetailView"
                    DatasourceTemplate = "ProductItem"
                    DatasourceFolder   = "Products"
                    DatasourceItemName = "commercial-heavy-duty-power-rack-cage"
                    Fields             = @{
                        ProductId          = "2"
                        Sku                = "FIT-CAR-1002"
                        Slug               = "commercial-heavy-duty-power-rack-cage"
                        Title              = "Commercial Heavy Duty Power Rack Cage"
                        Price              = "95000"
                        PriceDisplay       = "LKR 95,000"
                        OldPriceDisplay    = "LKR 112,000"
                        Category           = "Cardio Equipment"
                        ProductType        = "Equipment"
                        Rating             = "4.6"
                        ReviewsCount       = "41"
                        Stock              = "In Stock"
                        Badge              = ""
                        Image              = "https://images.unsplash.com/photo-1581009146145-b5ef050c2e1e?q=80&w=800&auto=format&fit=crop"
                        GalleryJson        = '["https://images.unsplash.com/photo-1581009146145-b5ef050c2e1e?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1540497077202-7c8a3999166f?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1517838277536-f5f99be501cd?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1534438327276-14e5300c3a48?q=80&w=800&auto=format&fit=crop"]'
                        ShortDescription   = "11-gauge 3x3 steel commercial power cage with multi-grip pull-up bar and spotter arms."
                        FullDescription    = "<p>11-gauge 3x3 steel commercial power cage with multi-grip pull-up bar and spotter arms. Designed for discerning fitness enthusiasts, coaches, and commercial gym facilities demanding heavy-duty build quality, bio-mechanical precision, and long-term durability. Thoroughly tested under maximal loading conditions to meet international sports safety standards.</p>"
                        Features           = "3x3 inch 11-gauge structural steel`nWestside hole spacing through bench zone`nLaser-cut numbered uprights`nIncludes sandwich J-cups & safety straps"
                        SpecificationsJson = '{"Category":"Cardio Equipment","Product Type":"Equipment","Warranty":"2 Years Commercial Warranty","Material / Source":"Heavy-Gauge Structural Steel & Alloy","Suitability":"Home Gyms, Commercial Training Facilities & Competitive Athletes"}'
                        CoachTip           = "Recommended by our Head Performance Coach Marcus Vance: Incorporate this into your weekly training split to optimize training density and maintain joint safety."
                        RelatedProducts    = "5, 10, 18, 27"
                    }
                }
            )
        },

        # ------------------------------------------------------------------------
        # PRODUCT 3 : adjustable-quick-select-dumbbell-set-32kg [FIT-COA-1003]
        # ------------------------------------------------------------------------
        @{
            PageName        = "adjustable-quick-select-dumbbell-set-32kg"
            DisplayName     = "Adjustable Quick-Select Dumbbell Set 32kg"
            Components      = @(
                @{
                    Name               = "ProductDetailView"
                    DatasourceTemplate = "ProductItem"
                    DatasourceFolder   = "Products"
                    DatasourceItemName = "adjustable-quick-select-dumbbell-set-32kg"
                    Fields             = @{
                        ProductId          = "3"
                        Sku                = "FIT-COA-1003"
                        Slug               = "adjustable-quick-select-dumbbell-set-32kg"
                        Title              = "Adjustable Quick-Select Dumbbell Set 32kg"
                        Price              = "22500"
                        PriceDisplay       = "LKR 22,500"
                        OldPriceDisplay    = "LKR 26,500"
                        Category           = "Coaching & Programs"
                        ProductType        = "Coaching"
                        Rating             = "4.7"
                        ReviewsCount       = "54"
                        Stock              = "In Stock"
                        Badge              = ""
                        Image              = "https://images.unsplash.com/photo-1583454110551-21f2fa2afe61?q=80&w=800&auto=format&fit=crop"
                        GalleryJson        = '["https://images.unsplash.com/photo-1583454110551-21f2fa2afe61?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1540497077202-7c8a3999166f?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1517838277536-f5f99be501cd?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1534438327276-14e5300c3a48?q=80&w=800&auto=format&fit=crop"]'
                        ShortDescription   = "Replaces 16 pairs of dumbbells in one compact dial-turn mechanism (2kg to 32kg)."
                        FullDescription    = "<p>Replaces 16 pairs of dumbbells in one compact dial-turn mechanism (2kg to 32kg). Designed for discerning fitness enthusiasts, coaches, and commercial gym facilities demanding heavy-duty build quality, bio-mechanical precision, and long-term durability. Thoroughly tested under maximal loading conditions to meet international sports safety standards.</p>"
                        Features           = "16 weight increments from 2kg to 32kg`nAnti-slip knurled aluminum handle`nHeavy-duty steel cradle included`nSpace-saving footprint"
                        SpecificationsJson = '{"Category":"Coaching & Programs","Product Type":"Coaching","Warranty":"100% Satisfaction Guarantee","Material / Source":"Heavy-Gauge Structural Steel & Alloy","Suitability":"Home Gyms, Commercial Training Facilities & Competitive Athletes"}'
                        CoachTip           = "Recommended by our Head Performance Coach Marcus Vance: Incorporate this into your weekly training split to optimize training density and maintain joint safety."
                        RelatedProducts    = "6, 11, 19, 28"
                    }
                }
            )
        },

        # ------------------------------------------------------------------------
        # PRODUCT 4 : competition-cast-iron-kettlebell-24kg [FIT-NUT-1004]
        # ------------------------------------------------------------------------
        @{
            PageName        = "competition-cast-iron-kettlebell-24kg"
            DisplayName     = "Competition Cast Iron Kettlebell 24kg"
            Components      = @(
                @{
                    Name               = "ProductDetailView"
                    DatasourceTemplate = "ProductItem"
                    DatasourceFolder   = "Products"
                    DatasourceItemName = "competition-cast-iron-kettlebell-24kg"
                    Fields             = @{
                        ProductId          = "4"
                        Sku                = "FIT-NUT-1004"
                        Slug               = "competition-cast-iron-kettlebell-24kg"
                        Title              = "Competition Cast Iron Kettlebell 24kg"
                        Price              = "6000"
                        PriceDisplay       = "LKR 6,000"
                        OldPriceDisplay    = "LKR 7,000"
                        Category           = "Nutrition & Supplements"
                        ProductType        = "Supplements"
                        Rating             = "4.8"
                        ReviewsCount       = "67"
                        Stock              = "In Stock"
                        Badge              = ""
                        Image              = "https://images.unsplash.com/photo-1526506114642-54bc2828a2b5?q=80&w=800&auto=format&fit=crop"
                        GalleryJson        = '["https://images.unsplash.com/photo-1526506114642-54bc2828a2b5?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1540497077202-7c8a3999166f?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1517838277536-f5f99be501cd?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1534438327276-14e5300c3a48?q=80&w=800&auto=format&fit=crop"]'
                        ShortDescription   = "Single-piece gravity cast iron kettlebell with color-coded handle and flat machined base."
                        FullDescription    = "<p>Single-piece gravity cast iron kettlebell with color-coded handle and flat machined base. Designed for discerning fitness enthusiasts, coaches, and commercial gym facilities demanding heavy-duty build quality, bio-mechanical precision, and long-term durability. Thoroughly tested under maximal loading conditions to meet international sports safety standards.</p>"
                        Features           = "Single-piece gravity casting for extreme durability`nSmooth unpainted handle for chalk adhesion`nMachined flat base prevents rocking`nStandard competition dimensions"
                        SpecificationsJson = '{"Category":"Nutrition & Supplements","Product Type":"Supplements","Warranty":"2 Years Commercial Warranty","Material / Source":"Pharmaceutical Grade Ingredients","Suitability":"Home Gyms, Commercial Training Facilities & Competitive Athletes"}'
                        CoachTip           = "Recommended by our Head Performance Coach Marcus Vance: Incorporate this into your weekly training split to optimize training density and maintain joint safety."
                        RelatedProducts    = "7, 12, 20, 29"
                    }
                }
            )
        },

        # ------------------------------------------------------------------------
        # PRODUCT 5 : commercial-multi-angle-adjustable-bench [FIT-REC-1005]
        # ------------------------------------------------------------------------
        @{
            PageName        = "commercial-multi-angle-adjustable-bench"
            DisplayName     = "Commercial Multi-Angle Adjustable Bench"
            Components      = @(
                @{
                    Name               = "ProductDetailView"
                    DatasourceTemplate = "ProductItem"
                    DatasourceFolder   = "Products"
                    DatasourceItemName = "commercial-multi-angle-adjustable-bench"
                    Fields             = @{
                        ProductId          = "5"
                        Sku                = "FIT-REC-1005"
                        Slug               = "commercial-multi-angle-adjustable-bench"
                        Title              = "Commercial Multi-Angle Adjustable Bench"
                        Price              = "6000"
                        PriceDisplay       = "LKR 6,000"
                        OldPriceDisplay    = "LKR 7,000"
                        Category           = "Recovery & Mobility"
                        ProductType        = "Recovery"
                        Rating             = "4.8"
                        ReviewsCount       = "80"
                        Stock              = "In Stock"
                        Badge              = "Best Seller"
                        Image              = "https://images.unsplash.com/photo-1517838277536-f5f99be501cd?q=80&w=800&auto=format&fit=crop"
                        GalleryJson        = '["https://images.unsplash.com/photo-1517838277536-f5f99be501cd?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1540497077202-7c8a3999166f?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1517838277536-f5f99be501cd?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1534438327276-14e5300c3a48?q=80&w=800&auto=format&fit=crop"]'
                        ShortDescription   = "Laser-cut ladder back bench with 7 back positions (-15° decline to 85° incline) and zero pad gap."
                        FullDescription    = "<p>Laser-cut ladder back bench with 7 back positions (-15° decline to 85° incline) and zero pad gap. Designed for discerning fitness enthusiasts, coaches, and commercial gym facilities demanding heavy-duty build quality, bio-mechanical precision, and long-term durability. Thoroughly tested under maximal loading conditions to meet international sports safety standards.</p>"
                        Features           = "7 backrest angles (-15°, 0°, 15°, 30°, 45°, 60°, 85°)`nZero pad gap design prevents pelvic pinch`nUltra-dense high-density vinyl padding`nWheels and transport handle"
                        SpecificationsJson = '{"Category":"Recovery & Mobility","Product Type":"Recovery","Warranty":"2 Years Commercial Warranty","Material / Source":"Heavy-Gauge Structural Steel & Alloy","Suitability":"Home Gyms, Commercial Training Facilities & Competitive Athletes"}'
                        CoachTip           = "Recommended by our Head Performance Coach Marcus Vance: Incorporate this into your weekly training split to optimize training density and maintain joint safety."
                        RelatedProducts    = "8, 13, 21, 30"
                    }
                }
            )
        },

        # ------------------------------------------------------------------------
        # PRODUCT 6 : urethane-olympic-bumper-plate-set-100kg [FIT-APP-1006]
        # ------------------------------------------------------------------------
        @{
            PageName        = "urethane-olympic-bumper-plate-set-100kg"
            DisplayName     = "Urethane Olympic Bumper Plate Set 100kg"
            Components      = @(
                @{
                    Name               = "ProductDetailView"
                    DatasourceTemplate = "ProductItem"
                    DatasourceFolder   = "Products"
                    DatasourceItemName = "urethane-olympic-bumper-plate-set-100kg"
                    Fields             = @{
                        ProductId          = "6"
                        Sku                = "FIT-APP-1006"
                        Slug               = "urethane-olympic-bumper-plate-set-100kg"
                        Title              = "Urethane Olympic Bumper Plate Set 100kg"
                        Price              = "4500"
                        PriceDisplay       = "LKR 4,500"
                        OldPriceDisplay    = "LKR 5,500"
                        Category           = "Apparel & Gear"
                        ProductType        = "Gear"
                        Rating             = "4.9"
                        ReviewsCount       = "93"
                        Stock              = "In Stock"
                        Badge              = ""
                        Image              = "https://images.unsplash.com/photo-1517836357463-d25dfeac3438?q=80&w=800&auto=format&fit=crop"
                        GalleryJson        = '["https://images.unsplash.com/photo-1517836357463-d25dfeac3438?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1540497077202-7c8a3999166f?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1517838277536-f5f99be501cd?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1534438327276-14e5300c3a48?q=80&w=800&auto=format&fit=crop"]'
                        ShortDescription   = "Low-bounce premium polyurethane bumper plates with solid steel chrome hubs."
                        FullDescription    = "<p>Low-bounce premium polyurethane bumper plates with solid steel chrome hubs. Designed for discerning fitness enthusiasts, coaches, and commercial gym facilities demanding heavy-duty build quality, bio-mechanical precision, and long-term durability. Thoroughly tested under maximal loading conditions to meet international sports safety standards.</p>"
                        Features           = "Solid cast chrome center hub`nHard durometer urethane for dead-bounce safety`nStandard 450mm diameter across all weights`nRaised white lettering and slim profile"
                        SpecificationsJson = '{"Category":"Apparel & Gear","Product Type":"Gear","Warranty":"2 Years Commercial Warranty","Material / Source":"Heavy-Gauge Structural Steel & Alloy","Suitability":"Home Gyms, Commercial Training Facilities & Competitive Athletes"}'
                        CoachTip           = "Recommended by our Head Performance Coach Marcus Vance: Incorporate this into your weekly training split to optimize training density and maintain joint safety."
                        RelatedProducts    = "9, 14, 22, 31"
                    }
                }
            )
        },

        # ------------------------------------------------------------------------
        # PRODUCT 7 : trap-hex-bar-with-dual-high-low-grips [FIT-STR-1007]
        # ------------------------------------------------------------------------
        @{
            PageName        = "trap-hex-bar-with-dual-high-low-grips"
            DisplayName     = "Trap Hex Bar with Dual High/Low Grips"
            Components      = @(
                @{
                    Name               = "ProductDetailView"
                    DatasourceTemplate = "ProductItem"
                    DatasourceFolder   = "Products"
                    DatasourceItemName = "trap-hex-bar-with-dual-high-low-grips"
                    Fields             = @{
                        ProductId          = "7"
                        Sku                = "FIT-STR-1007"
                        Slug               = "trap-hex-bar-with-dual-high-low-grips"
                        Title              = "Trap Hex Bar with Dual High/Low Grips"
                        Price              = "47500"
                        PriceDisplay       = "LKR 47,500"
                        OldPriceDisplay    = "LKR 56,000"
                        Category           = "Strength Equipment"
                        ProductType        = "Equipment"
                        Rating             = "5"
                        ReviewsCount       = "106"
                        Stock              = "In Stock"
                        Badge              = "Sale"
                        Image              = "https://images.unsplash.com/photo-1574680096145-d05b474e2155?q=80&w=800&auto=format&fit=crop"
                        GalleryJson        = '["https://images.unsplash.com/photo-1574680096145-d05b474e2155?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1540497077202-7c8a3999166f?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1517838277536-f5f99be501cd?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1534438327276-14e5300c3a48?q=80&w=800&auto=format&fit=crop"]'
                        ShortDescription   = "Open-ended or dual-handle trap bar that eliminates lumbar shear stress during deadlifts."
                        FullDescription    = "<p>Open-ended or dual-handle trap bar that eliminates lumbar shear stress during deadlifts. Designed for discerning fitness enthusiasts, coaches, and commercial gym facilities demanding heavy-duty build quality, bio-mechanical precision, and long-term durability. Thoroughly tested under maximal loading conditions to meet international sports safety standards.</p>"
                        Features           = "Dual handle heights: flush and raised 4-inch`nKnurled 28mm grip handles`nBuilt-in bar jack for effortless plate changes`nRated to 800 lbs load capacity"
                        SpecificationsJson = '{"Category":"Strength Equipment","Product Type":"Equipment","Warranty":"2 Years Commercial Warranty","Material / Source":"Heavy-Gauge Structural Steel & Alloy","Suitability":"Home Gyms, Commercial Training Facilities & Competitive Athletes"}'
                        CoachTip           = "Recommended by our Head Performance Coach Marcus Vance: Incorporate this into your weekly training split to optimize training density and maintain joint safety."
                        RelatedProducts    = "10, 15, 23, 32"
                    }
                }
            )
        },

        # ------------------------------------------------------------------------
        # PRODUCT 8 : heavy-duty-wall-mounted-pull-up-dip-station [FIT-CAR-1008]
        # ------------------------------------------------------------------------
        @{
            PageName        = "heavy-duty-wall-mounted-pull-up-dip-station"
            DisplayName     = "Heavy-Duty Wall Mounted Pull-Up & Dip Station"
            Components      = @(
                @{
                    Name               = "ProductDetailView"
                    DatasourceTemplate = "ProductItem"
                    DatasourceFolder   = "Products"
                    DatasourceItemName = "heavy-duty-wall-mounted-pull-up-dip-station"
                    Fields             = @{
                        ProductId          = "8"
                        Sku                = "FIT-CAR-1008"
                        Slug               = "heavy-duty-wall-mounted-pull-up-dip-station"
                        Title              = "Heavy-Duty Wall Mounted Pull-Up & Dip Station"
                        Price              = "110000"
                        PriceDisplay       = "LKR 110,000"
                        OldPriceDisplay    = "LKR 130,000"
                        Category           = "Cardio Equipment"
                        ProductType        = "Equipment"
                        Rating             = "4.6"
                        ReviewsCount       = "119"
                        Stock              = "In Stock"
                        Badge              = ""
                        Image              = "https://images.unsplash.com/photo-1541534741688-6078c6bfb5c5?q=80&w=800&auto=format&fit=crop"
                        GalleryJson        = '["https://images.unsplash.com/photo-1541534741688-6078c6bfb5c5?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1540497077202-7c8a3999166f?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1517838277536-f5f99be501cd?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1534438327276-14e5300c3a48?q=80&w=800&auto=format&fit=crop"]'
                        ShortDescription   = "Reinforced carbon steel wall fixture supporting wide pull-ups, close grips, and tricep dips."
                        FullDescription    = "<p>Reinforced carbon steel wall fixture supporting wide pull-ups, close grips, and tricep dips. Designed for discerning fitness enthusiasts, coaches, and commercial gym facilities demanding heavy-duty build quality, bio-mechanical precision, and long-term durability. Thoroughly tested under maximal loading conditions to meet international sports safety standards.</p>"
                        Features           = "Triangular gusset bracing for rock-solid stability`nMulti-grip ergonomic chin-up handles`nPadded forearm rests for leg raises`n350 kg weight limit"
                        SpecificationsJson = '{"Category":"Cardio Equipment","Product Type":"Equipment","Warranty":"2 Years Commercial Warranty","Material / Source":"Heavy-Gauge Structural Steel & Alloy","Suitability":"Home Gyms, Commercial Training Facilities & Competitive Athletes"}'
                        CoachTip           = "Recommended by our Head Performance Coach Marcus Vance: Incorporate this into your weekly training split to optimize training density and maintain joint safety."
                        RelatedProducts    = "11, 16, 24, 33"
                    }
                }
            )
        },

        # ------------------------------------------------------------------------
        # PRODUCT 9 : commercial-dual-cable-functional-trainer [FIT-COA-1009]
        # ------------------------------------------------------------------------
        @{
            PageName        = "commercial-dual-cable-functional-trainer"
            DisplayName     = "Commercial Dual Cable Functional Trainer"
            Components      = @(
                @{
                    Name               = "ProductDetailView"
                    DatasourceTemplate = "ProductItem"
                    DatasourceFolder   = "Products"
                    DatasourceItemName = "commercial-dual-cable-functional-trainer"
                    Fields             = @{
                        ProductId          = "9"
                        Sku                = "FIT-COA-1009"
                        Slug               = "commercial-dual-cable-functional-trainer"
                        Title              = "Commercial Dual Cable Functional Trainer"
                        Price              = "27000"
                        PriceDisplay       = "LKR 27,000"
                        OldPriceDisplay    = "LKR 32,000"
                        Category           = "Coaching & Programs"
                        ProductType        = "Coaching"
                        Rating             = "4.6"
                        ReviewsCount       = "132"
                        Stock              = "In Stock"
                        Badge              = ""
                        Image              = "https://images.unsplash.com/photo-1534438327276-14e5300c3a48?q=80&w=800&auto=format&fit=crop"
                        GalleryJson        = '["https://images.unsplash.com/photo-1534438327276-14e5300c3a48?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1540497077202-7c8a3999166f?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1517838277536-f5f99be501cd?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1534438327276-14e5300c3a48?q=80&w=800&auto=format&fit=crop"]'
                        ShortDescription   = "Dual 90kg weight stacks with 30-position adjustable pulleys and aircraft-grade steel cables."
                        FullDescription    = "<p>Dual 90kg weight stacks with 30-position adjustable pulleys and aircraft-grade steel cables. Designed for discerning fitness enthusiasts, coaches, and commercial gym facilities demanding heavy-duty build quality, bio-mechanical precision, and long-term durability. Thoroughly tested under maximal loading conditions to meet international sports safety standards.</p>"
                        Features           = "Dual 90kg precision steel weight stacks`n2:1 pulley ratio for smooth explosive movement`nMulti-grip center chin-up bar`nIncludes 6 commercial attachments"
                        SpecificationsJson = '{"Category":"Coaching & Programs","Product Type":"Coaching","Warranty":"100% Satisfaction Guarantee","Material / Source":"Heavy-Gauge Structural Steel & Alloy","Suitability":"Home Gyms, Commercial Training Facilities & Competitive Athletes"}'
                        CoachTip           = "Recommended by our Head Performance Coach Marcus Vance: Incorporate this into your weekly training split to optimize training density and maintain joint safety."
                        RelatedProducts    = "12, 17, 25, 34"
                    }
                }
            )
        },

        # ------------------------------------------------------------------------
        # PRODUCT 10 : adjustable-glute-ham-developer-ghd [FIT-NUT-1010]
        # ------------------------------------------------------------------------
        @{
            PageName        = "adjustable-glute-ham-developer-ghd"
            DisplayName     = "Adjustable Glute Ham Developer (GHD)"
            Components      = @(
                @{
                    Name               = "ProductDetailView"
                    DatasourceTemplate = "ProductItem"
                    DatasourceFolder   = "Products"
                    DatasourceItemName = "adjustable-glute-ham-developer-ghd"
                    Fields             = @{
                        ProductId          = "10"
                        Sku                = "FIT-NUT-1010"
                        Slug               = "adjustable-glute-ham-developer-ghd"
                        Title              = "Adjustable Glute Ham Developer (GHD)"
                        Price              = "7500"
                        PriceDisplay       = "LKR 7,500"
                        OldPriceDisplay    = "LKR 9,000"
                        Category           = "Nutrition & Supplements"
                        ProductType        = "Supplements"
                        Rating             = "4.7"
                        ReviewsCount       = "145"
                        Stock              = "In Stock"
                        Badge              = "Best Seller"
                        Image              = "https://images.unsplash.com/photo-1517838277536-f5f99be501cd?q=80&w=800&auto=format&fit=crop"
                        GalleryJson        = '["https://images.unsplash.com/photo-1517838277536-f5f99be501cd?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1540497077202-7c8a3999166f?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1517838277536-f5f99be501cd?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1534438327276-14e5300c3a48?q=80&w=800&auto=format&fit=crop"]'
                        ShortDescription   = "Heavy commercial GHD machine for bulletproofing the posterior chain, glutes, and hamstrings."
                        FullDescription    = "<p>Heavy commercial GHD machine for bulletproofing the posterior chain, glutes, and hamstrings. Designed for discerning fitness enthusiasts, coaches, and commercial gym facilities demanding heavy-duty build quality, bio-mechanical precision, and long-term durability. Thoroughly tested under maximal loading conditions to meet international sports safety standards.</p>"
                        Features           = "Split crescent pad design for pelvic comfort`nSmooth horizontal and vertical footplate adjustments`nBand pegs for accommodating resistance`nOversized foot roller pads"
                        SpecificationsJson = '{"Category":"Nutrition & Supplements","Product Type":"Supplements","Warranty":"2 Years Commercial Warranty","Material / Source":"Pharmaceutical Grade Ingredients","Suitability":"Home Gyms, Commercial Training Facilities & Competitive Athletes"}'
                        CoachTip           = "Recommended by our Head Performance Coach Marcus Vance: Incorporate this into your weekly training split to optimize training density and maintain joint safety."
                        RelatedProducts    = "13, 18, 26, 35"
                    }
                }
            )
        },

        # ------------------------------------------------------------------------
        # PRODUCT 11 : quantum-apex-commercial-treadmill-t500 [FIT-REC-1011]
        # ------------------------------------------------------------------------
        @{
            PageName        = "quantum-apex-commercial-treadmill-t500"
            DisplayName     = "Quantum Apex Commercial Treadmill T500"
            Components      = @(
                @{
                    Name               = "ProductDetailView"
                    DatasourceTemplate = "ProductItem"
                    DatasourceFolder   = "Products"
                    DatasourceItemName = "quantum-apex-commercial-treadmill-t500"
                    Fields             = @{
                        ProductId          = "11"
                        Sku                = "FIT-REC-1011"
                        Slug               = "quantum-apex-commercial-treadmill-t500"
                        Title              = "Quantum Apex Commercial Treadmill T500"
                        Price              = "8000"
                        PriceDisplay       = "LKR 8,000"
                        OldPriceDisplay    = "LKR 9,500"
                        Category           = "Recovery & Mobility"
                        ProductType        = "Recovery"
                        Rating             = "4.8"
                        ReviewsCount       = "158"
                        Stock              = "In Stock"
                        Badge              = "Hot"
                        Image              = "https://images.unsplash.com/photo-1576678927484-cc907957088c?q=80&w=800&auto=format&fit=crop"
                        GalleryJson        = '["https://images.unsplash.com/photo-1576678927484-cc907957088c?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1540497077202-7c8a3999166f?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1517838277536-f5f99be501cd?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1534438327276-14e5300c3a48?q=80&w=800&auto=format&fit=crop"]'
                        ShortDescription   = "Commercial 4.0 HP AC motor treadmill with 15% motorized incline and orthopedic belt."
                        FullDescription    = "<p>Commercial 4.0 HP AC motor treadmill with 15% motorized incline and orthopedic belt. Designed for discerning fitness enthusiasts, coaches, and commercial gym facilities demanding heavy-duty build quality, bio-mechanical precision, and long-term durability. Thoroughly tested under maximal loading conditions to meet international sports safety standards.</p>"
                        Features           = "4.0 HP continuous AC motor (22 km/h top speed)`n15% auto motorized incline`nMulti-ply commercial orthopedic running deck`n15.6-inch touchscreen console with Bluetooth"
                        SpecificationsJson = '{"Category":"Recovery & Mobility","Product Type":"Recovery","Warranty":"2 Years Commercial Warranty","Material / Source":"Heavy-Gauge Structural Steel & Alloy","Suitability":"Home Gyms, Commercial Training Facilities & Competitive Athletes"}'
                        CoachTip           = "Recommended by our Head Performance Coach Marcus Vance: Incorporate this into your weekly training split to optimize training density and maintain joint safety."
                        RelatedProducts    = "14, 19, 27, 36"
                    }
                }
            )
        },

        # ------------------------------------------------------------------------
        # PRODUCT 12 : hydrorower-water-resistance-rower [FIT-APP-1012]
        # ------------------------------------------------------------------------
        @{
            PageName        = "hydrorower-water-resistance-rower"
            DisplayName     = "HydroRower Water Resistance Rower"
            Components      = @(
                @{
                    Name               = "ProductDetailView"
                    DatasourceTemplate = "ProductItem"
                    DatasourceFolder   = "Products"
                    DatasourceItemName = "hydrorower-water-resistance-rower"
                    Fields             = @{
                        ProductId          = "12"
                        Sku                = "FIT-APP-1012"
                        Slug               = "hydrorower-water-resistance-rower"
                        Title              = "HydroRower Water Resistance Rower"
                        Price              = "6000"
                        PriceDisplay       = "LKR 6,000"
                        OldPriceDisplay    = "LKR 7,000"
                        Category           = "Apparel & Gear"
                        ProductType        = "Gear"
                        Rating             = "4.8"
                        ReviewsCount       = "171"
                        Stock              = "In Stock"
                        Badge              = ""
                        Image              = "https://images.unsplash.com/photo-1540497077202-7c8a3999166f?q=80&w=800&auto=format&fit=crop"
                        GalleryJson        = '["https://images.unsplash.com/photo-1540497077202-7c8a3999166f?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1540497077202-7c8a3999166f?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1517838277536-f5f99be501cd?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1534438327276-14e5300c3a48?q=80&w=800&auto=format&fit=crop"]'
                        ShortDescription   = "Real water flywheel rowing ergometer crafted with solid ash wood and dual-blade impeller."
                        FullDescription    = "<p>Real water flywheel rowing ergometer crafted with solid ash wood and dual-blade impeller. Designed for discerning fitness enthusiasts, coaches, and commercial gym facilities demanding heavy-duty build quality, bio-mechanical precision, and long-term durability. Thoroughly tested under maximal loading conditions to meet international sports safety standards.</p>"
                        Features           = "Natural water flywheel resistance for silent stroke dynamics`nPrecision digital performance monitor with stroke rate`nVertical storage footprint takes under 2 sq ft`nErgonomic contoured seat on dual aluminum rails"
                        SpecificationsJson = '{"Category":"Apparel & Gear","Product Type":"Gear","Warranty":"2 Years Commercial Warranty","Material / Source":"Heavy-Gauge Structural Steel & Alloy","Suitability":"Home Gyms, Commercial Training Facilities & Competitive Athletes"}'
                        CoachTip           = "Recommended by our Head Performance Coach Marcus Vance: Incorporate this into your weekly training split to optimize training density and maintain joint safety."
                        RelatedProducts    = "15, 20, 28, 37"
                    }
                }
            )
        },

        # ------------------------------------------------------------------------
        # PRODUCT 13 : commercial-assault-air-bike-pro [FIT-STR-1013]
        # ------------------------------------------------------------------------
        @{
            PageName        = "commercial-assault-air-bike-pro"
            DisplayName     = "Commercial Assault Air Bike Pro"
            Components      = @(
                @{
                    Name               = "ProductDetailView"
                    DatasourceTemplate = "ProductItem"
                    DatasourceFolder   = "Products"
                    DatasourceItemName = "commercial-assault-air-bike-pro"
                    Fields             = @{
                        ProductId          = "13"
                        Sku                = "FIT-STR-1013"
                        Slug               = "commercial-assault-air-bike-pro"
                        Title              = "Commercial Assault Air Bike Pro"
                        Price              = "58500"
                        PriceDisplay       = "LKR 58,500"
                        OldPriceDisplay    = "LKR 69,000"
                        Category           = "Strength Equipment"
                        ProductType        = "Equipment"
                        Rating             = "4.9"
                        ReviewsCount       = "184"
                        Stock              = "In Stock"
                        Badge              = "New"
                        Image              = "https://images.unsplash.com/photo-1517649763962-0c623066013b?q=80&w=800&auto=format&fit=crop"
                        GalleryJson        = '["https://images.unsplash.com/photo-1517649763962-0c623066013b?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1540497077202-7c8a3999166f?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1517838277536-f5f99be501cd?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1534438327276-14e5300c3a48?q=80&w=800&auto=format&fit=crop"]'
                        ShortDescription   = "Heavy-duty 27-inch steel fan air bike delivering limitless exponential wind resistance."
                        FullDescription    = "<p>Heavy-duty 27-inch steel fan air bike delivering limitless exponential wind resistance. Designed for discerning fitness enthusiasts, coaches, and commercial gym facilities demanding heavy-duty build quality, bio-mechanical precision, and long-term durability. Thoroughly tested under maximal loading conditions to meet international sports safety standards.</p>"
                        Features           = "27-inch diameter steel fan wheel`nSealed cartridge bearings at every pivot point`nIntegrated Tabata and interval programming console`nUniversal multi-grip push/pull handlebars"
                        SpecificationsJson = '{"Category":"Strength Equipment","Product Type":"Equipment","Warranty":"2 Years Commercial Warranty","Material / Source":"Heavy-Gauge Structural Steel & Alloy","Suitability":"Home Gyms, Commercial Training Facilities & Competitive Athletes"}'
                        CoachTip           = "Recommended by our Head Performance Coach Marcus Vance: Incorporate this into your weekly training split to optimize training density and maintain joint safety."
                        RelatedProducts    = "16, 21, 29, 38"
                    }
                }
            )
        },

        # ------------------------------------------------------------------------
        # PRODUCT 14 : curved-non-motorized-slat-treadmill [FIT-CAR-1014]
        # ------------------------------------------------------------------------
        @{
            PageName        = "curved-non-motorized-slat-treadmill"
            DisplayName     = "Curved Non-Motorized Slat Treadmill"
            Components      = @(
                @{
                    Name               = "ProductDetailView"
                    DatasourceTemplate = "ProductItem"
                    DatasourceFolder   = "Products"
                    DatasourceItemName = "curved-non-motorized-slat-treadmill"
                    Fields             = @{
                        ProductId          = "14"
                        Sku                = "FIT-CAR-1014"
                        Slug               = "curved-non-motorized-slat-treadmill"
                        Title              = "Curved Non-Motorized Slat Treadmill"
                        Price              = "125000"
                        PriceDisplay       = "LKR 125,000"
                        OldPriceDisplay    = "LKR 147,500"
                        Category           = "Cardio Equipment"
                        ProductType        = "Equipment"
                        Rating             = "5"
                        ReviewsCount       = "17"
                        Stock              = "In Stock"
                        Badge              = "Sale"
                        Image              = "https://images.unsplash.com/photo-1502680390469-be75c86b636f?q=80&w=800&auto=format&fit=crop"
                        GalleryJson        = '["https://images.unsplash.com/photo-1502680390469-be75c86b636f?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1540497077202-7c8a3999166f?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1517838277536-f5f99be501cd?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1534438327276-14e5300c3a48?q=80&w=800&auto=format&fit=crop"]'
                        ShortDescription   = "Self-powered curved treadmill that forces natural midfoot running and burns 30% more calories."
                        FullDescription    = "<p>Self-powered curved treadmill that forces natural midfoot running and burns 30% more calories. Designed for discerning fitness enthusiasts, coaches, and commercial gym facilities demanding heavy-duty build quality, bio-mechanical precision, and long-term durability. Thoroughly tested under maximal loading conditions to meet international sports safety standards.</p>"
                        Features           = "100% human-powered zero electricity requirement`nHeavy-duty rubberized aluminum slat track`nCurved ergonomic deck promotes proper forefoot striking`nInfinite speed capability for maximal sprint drills"
                        SpecificationsJson = '{"Category":"Cardio Equipment","Product Type":"Equipment","Warranty":"2 Years Commercial Warranty","Material / Source":"Heavy-Gauge Structural Steel & Alloy","Suitability":"Home Gyms, Commercial Training Facilities & Competitive Athletes"}'
                        CoachTip           = "Recommended by our Head Performance Coach Marcus Vance: Incorporate this into your weekly training split to optimize training density and maintain joint safety."
                        RelatedProducts    = "17, 22, 30, 39"
                    }
                }
            )
        },

        # ------------------------------------------------------------------------
        # PRODUCT 15 : magnetic-resistance-indoor-cycling-studio-bike [FIT-COA-1015]
        # ------------------------------------------------------------------------
        @{
            PageName        = "magnetic-resistance-indoor-cycling-studio-bike"
            DisplayName     = "Magnetic Resistance Indoor Cycling Studio Bike"
            Components      = @(
                @{
                    Name               = "ProductDetailView"
                    DatasourceTemplate = "ProductItem"
                    DatasourceFolder   = "Products"
                    DatasourceItemName = "magnetic-resistance-indoor-cycling-studio-bike"
                    Fields             = @{
                        ProductId          = "15"
                        Sku                = "FIT-COA-1015"
                        Slug               = "magnetic-resistance-indoor-cycling-studio-bike"
                        Title              = "Magnetic Resistance Indoor Cycling Studio Bike"
                        Price              = "31500"
                        PriceDisplay       = "LKR 31,500"
                        OldPriceDisplay    = "LKR 37,000"
                        Category           = "Coaching & Programs"
                        ProductType        = "Coaching"
                        Rating             = "4.5"
                        ReviewsCount       = "30"
                        Stock              = "In Stock"
                        Badge              = "Best Seller"
                        Image              = "https://images.unsplash.com/photo-1517649763962-0c623066013b?q=80&w=800&auto=format&fit=crop"
                        GalleryJson        = '["https://images.unsplash.com/photo-1517649763962-0c623066013b?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1540497077202-7c8a3999166f?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1517838277536-f5f99be501cd?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1534438327276-14e5300c3a48?q=80&w=800&auto=format&fit=crop"]'
                        ShortDescription   = "Whisper-quiet magnetic resistance spin bike with 20kg perimeter-weighted flywheel."
                        FullDescription    = "<p>Whisper-quiet magnetic resistance spin bike with 20kg perimeter-weighted flywheel. Designed for discerning fitness enthusiasts, coaches, and commercial gym facilities demanding heavy-duty build quality, bio-mechanical precision, and long-term durability. Thoroughly tested under maximal loading conditions to meet international sports safety standards.</p>"
                        Features           = "Silent magnetic resistance system with emergency stop`n20kg flywheel for authentic road inertia`nDual-sided pedals with SPD clips and toe cages`n4-way adjustable racing seat and aero handlebars"
                        SpecificationsJson = '{"Category":"Coaching & Programs","Product Type":"Coaching","Warranty":"100% Satisfaction Guarantee","Material / Source":"Heavy-Gauge Structural Steel & Alloy","Suitability":"Home Gyms, Commercial Training Facilities & Competitive Athletes"}'
                        CoachTip           = "Recommended by our Head Performance Coach Marcus Vance: Incorporate this into your weekly training split to optimize training density and maintain joint safety."
                        RelatedProducts    = "18, 23, 31, 40"
                    }
                }
            )
        },

        # ------------------------------------------------------------------------
        # PRODUCT 16 : commercial-stepmill-stair-climber [FIT-NUT-1016]
        # ------------------------------------------------------------------------
        @{
            PageName        = "commercial-stepmill-stair-climber"
            DisplayName     = "Commercial Stepmill Stair Climber"
            Components      = @(
                @{
                    Name               = "ProductDetailView"
                    DatasourceTemplate = "ProductItem"
                    DatasourceFolder   = "Products"
                    DatasourceItemName = "commercial-stepmill-stair-climber"
                    Fields             = @{
                        ProductId          = "16"
                        Sku                = "FIT-NUT-1016"
                        Slug               = "commercial-stepmill-stair-climber"
                        Title              = "Commercial Stepmill Stair Climber"
                        Price              = "9000"
                        PriceDisplay       = "LKR 9,000"
                        OldPriceDisplay    = "LKR 10,500"
                        Category           = "Nutrition & Supplements"
                        ProductType        = "Supplements"
                        Rating             = "4.6"
                        ReviewsCount       = "43"
                        Stock              = "In Stock"
                        Badge              = ""
                        Image              = "https://images.unsplash.com/photo-1576678927484-cc907957088c?q=80&w=800&auto=format&fit=crop"
                        GalleryJson        = '["https://images.unsplash.com/photo-1576678927484-cc907957088c?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1540497077202-7c8a3999166f?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1517838277536-f5f99be501cd?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1534438327276-14e5300c3a48?q=80&w=800&auto=format&fit=crop"]'
                        ShortDescription   = "Revolving staircase cardio machine targeting glutes, calves, and extreme aerobic stamina."
                        FullDescription    = "<p>Revolving staircase cardio machine targeting glutes, calves, and extreme aerobic stamina. Designed for discerning fitness enthusiasts, coaches, and commercial gym facilities demanding heavy-duty build quality, bio-mechanical precision, and long-term durability. Thoroughly tested under maximal loading conditions to meet international sports safety standards.</p>"
                        Features           = "Revolving staircase with 8-inch step depth`nInfrared safety stop sensors`n20 resistance levels with 24 to 162 steps per minute`nContact heart rate grips and sweat-resistant console"
                        SpecificationsJson = '{"Category":"Nutrition & Supplements","Product Type":"Supplements","Warranty":"2 Years Commercial Warranty","Material / Source":"Pharmaceutical Grade Ingredients","Suitability":"Home Gyms, Commercial Training Facilities & Competitive Athletes"}'
                        CoachTip           = "Recommended by our Head Performance Coach Marcus Vance: Incorporate this into your weekly training split to optimize training density and maintain joint safety."
                        RelatedProducts    = "19, 24, 32, 41"
                    }
                }
            )
        },

        # ------------------------------------------------------------------------
        # PRODUCT 17 : 1-on-1-elite-coaching-program-3-months [FIT-REC-1017]
        # ------------------------------------------------------------------------
        @{
            PageName        = "1-on-1-elite-coaching-program-3-months"
            DisplayName     = "1-on-1 Elite Coaching Program (3 Months)"
            Components      = @(
                @{
                    Name               = "ProductDetailView"
                    DatasourceTemplate = "ProductItem"
                    DatasourceFolder   = "Products"
                    DatasourceItemName = "1-on-1-elite-coaching-program-3-months"
                    Fields             = @{
                        ProductId          = "17"
                        Sku                = "FIT-REC-1017"
                        Slug               = "1-on-1-elite-coaching-program-3-months"
                        Title              = "1-on-1 Elite Coaching Program (3 Months)"
                        Price              = "10000"
                        PriceDisplay       = "LKR 10,000"
                        OldPriceDisplay    = "LKR 12,000"
                        Category           = "Recovery & Mobility"
                        ProductType        = "Recovery"
                        Rating             = "4.7"
                        ReviewsCount       = "56"
                        Stock              = "In Stock"
                        Badge              = ""
                        Image              = "https://images.unsplash.com/photo-1534528741775-53994a69daeb?q=80&w=800&auto=format&fit=crop"
                        GalleryJson        = '["https://images.unsplash.com/photo-1534528741775-53994a69daeb?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1540497077202-7c8a3999166f?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1517838277536-f5f99be501cd?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1534438327276-14e5300c3a48?q=80&w=800&auto=format&fit=crop"]'
                        ShortDescription   = "Direct weekly 1-on-1 performance coaching, personalized hypertrophy cycles, and nutrition oversight."
                        FullDescription    = "<p>Direct weekly 1-on-1 performance coaching, personalized hypertrophy cycles, and nutrition oversight. Designed for discerning fitness enthusiasts, coaches, and commercial gym facilities demanding heavy-duty build quality, bio-mechanical precision, and long-term durability. Thoroughly tested under maximal loading conditions to meet international sports safety standards.</p>"
                        Features           = "Weekly 45-minute video coaching consultation`nFully individualized training split updated bi-weekly`nDaily WhatsApp accountability and lifting form checks`nPersonalized clinical macronutrient and calorie plan"
                        SpecificationsJson = '{"Category":"Recovery & Mobility","Product Type":"Recovery","Warranty":"2 Years Commercial Warranty","Material / Source":"Heavy-Gauge Structural Steel & Alloy","Suitability":"Home Gyms, Commercial Training Facilities & Competitive Athletes"}'
                        CoachTip           = "Recommended by our Head Performance Coach Marcus Vance: Incorporate this into your weekly training split to optimize training density and maintain joint safety."
                        RelatedProducts    = "20, 25, 33, 42"
                    }
                }
            )
        },

        # ------------------------------------------------------------------------
        # PRODUCT 18 : 12-week-body-recomposition-blueprint [FIT-APP-1018]
        # ------------------------------------------------------------------------
        @{
            PageName        = "12-week-body-recomposition-blueprint"
            DisplayName     = "12-Week Body Recomposition Blueprint"
            Components      = @(
                @{
                    Name               = "ProductDetailView"
                    DatasourceTemplate = "ProductItem"
                    DatasourceFolder   = "Products"
                    DatasourceItemName = "12-week-body-recomposition-blueprint"
                    Fields             = @{
                        ProductId          = "18"
                        Sku                = "FIT-APP-1018"
                        Slug               = "12-week-body-recomposition-blueprint"
                        Title              = "12-Week Body Recomposition Blueprint"
                        Price              = "7000"
                        PriceDisplay       = "LKR 7,000"
                        OldPriceDisplay    = "LKR 8,500"
                        Category           = "Apparel & Gear"
                        ProductType        = "Gear"
                        Rating             = "4.8"
                        ReviewsCount       = "69"
                        Stock              = "Low Stock"
                        Badge              = ""
                        Image              = "https://images.unsplash.com/photo-1580489944761-15a19d654956?q=80&w=800&auto=format&fit=crop"
                        GalleryJson        = '["https://images.unsplash.com/photo-1580489944761-15a19d654956?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1540497077202-7c8a3999166f?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1517838277536-f5f99be501cd?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1534438327276-14e5300c3a48?q=80&w=800&auto=format&fit=crop"]'
                        ShortDescription   = "Comprehensive phase-based strength & nutrition protocol engineered to burn fat and retain muscle."
                        FullDescription    = "<p>Comprehensive phase-based strength & nutrition protocol engineered to burn fat and retain muscle. Designed for discerning fitness enthusiasts, coaches, and commercial gym facilities demanding heavy-duty build quality, bio-mechanical precision, and long-term durability. Thoroughly tested under maximal loading conditions to meet international sports safety standards.</p>"
                        Features           = "3 progressive 4-week mesocycles with video exercise library`nInteractive macro and calorie calculation spreadsheet`nDeload protocols and metabolic rate protection guide`nLifetime community access and private Q&A forum"
                        SpecificationsJson = '{"Category":"Apparel & Gear","Product Type":"Gear","Warranty":"2 Years Commercial Warranty","Material / Source":"Heavy-Gauge Structural Steel & Alloy","Suitability":"Home Gyms, Commercial Training Facilities & Competitive Athletes"}'
                        CoachTip           = "Recommended by our Head Performance Coach Marcus Vance: Incorporate this into your weekly training split to optimize training density and maintain joint safety."
                        RelatedProducts    = "21, 26, 34, 43"
                    }
                }
            )
        },

        # ------------------------------------------------------------------------
        # PRODUCT 19 : clinical-sports-nutrition-meal-planning-consultation [FIT-STR-1019]
        # ------------------------------------------------------------------------
        @{
            PageName        = "clinical-sports-nutrition-meal-planning-consultation"
            DisplayName     = "Clinical Sports Nutrition & Meal Planning Consultation"
            Components      = @(
                @{
                    Name               = "ProductDetailView"
                    DatasourceTemplate = "ProductItem"
                    DatasourceFolder   = "Products"
                    DatasourceItemName = "clinical-sports-nutrition-meal-planning-consultation"
                    Fields             = @{
                        ProductId          = "19"
                        Sku                = "FIT-STR-1019"
                        Slug               = "clinical-sports-nutrition-meal-planning-consultation"
                        Title              = "Clinical Sports Nutrition & Meal Planning Consultation"
                        Price              = "69000"
                        PriceDisplay       = "LKR 69,000"
                        OldPriceDisplay    = "LKR 81,500"
                        Category           = "Strength Equipment"
                        ProductType        = "Equipment"
                        Rating             = "4.8"
                        ReviewsCount       = "82"
                        Stock              = "In Stock"
                        Badge              = ""
                        Image              = "https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?q=80&w=800&auto=format&fit=crop"
                        GalleryJson        = '["https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1540497077202-7c8a3999166f?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1517838277536-f5f99be501cd?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1534438327276-14e5300c3a48?q=80&w=800&auto=format&fit=crop"]'
                        ShortDescription   = "Comprehensive metabolic assessment, blood panel review, and customized meal schedule with Dr. Elena Rostova."
                        FullDescription    = "<p>Comprehensive metabolic assessment, blood panel review, and customized meal schedule with Dr. Elena Rostova. Designed for discerning fitness enthusiasts, coaches, and commercial gym facilities demanding heavy-duty build quality, bio-mechanical precision, and long-term durability. Thoroughly tested under maximal loading conditions to meet international sports safety standards.</p>"
                        Features           = "60-minute in-depth clinical dietary video review`nCustom 7-day meal plan aligned with your work schedule`nTargeted micronutrient, gut health, and supplement stack`n30 days of direct messaging support"
                        SpecificationsJson = '{"Category":"Strength Equipment","Product Type":"Equipment","Warranty":"2 Years Commercial Warranty","Material / Source":"Heavy-Gauge Structural Steel & Alloy","Suitability":"Home Gyms, Commercial Training Facilities & Competitive Athletes"}'
                        CoachTip           = "Recommended by our Head Performance Coach Marcus Vance: Incorporate this into your weekly training split to optimize training density and maintain joint safety."
                        RelatedProducts    = "22, 27, 35, 44"
                    }
                }
            )
        },

        # ------------------------------------------------------------------------
        # PRODUCT 20 : functional-range-mobility-joint-longevity-protocol [FIT-CAR-1020]
        # ------------------------------------------------------------------------
        @{
            PageName        = "functional-range-mobility-joint-longevity-protocol"
            DisplayName     = "Functional Range Mobility & Joint Longevity Protocol"
            Components      = @(
                @{
                    Name               = "ProductDetailView"
                    DatasourceTemplate = "ProductItem"
                    DatasourceFolder   = "Products"
                    DatasourceItemName = "functional-range-mobility-joint-longevity-protocol"
                    Fields             = @{
                        ProductId          = "20"
                        Sku                = "FIT-CAR-1020"
                        Slug               = "functional-range-mobility-joint-longevity-protocol"
                        Title              = "Functional Range Mobility & Joint Longevity Protocol"
                        Price              = "140000"
                        PriceDisplay       = "LKR 140,000"
                        OldPriceDisplay    = "LKR 165,000"
                        Category           = "Cardio Equipment"
                        ProductType        = "Equipment"
                        Rating             = "4.9"
                        ReviewsCount       = "95"
                        Stock              = "In Stock"
                        Badge              = "Best Seller"
                        Image              = "https://images.unsplash.com/photo-1544005313-94ddf0286df2?q=80&w=800&auto=format&fit=crop"
                        GalleryJson        = '["https://images.unsplash.com/photo-1544005313-94ddf0286df2?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1540497077202-7c8a3999166f?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1517838277536-f5f99be501cd?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1534438327276-14e5300c3a48?q=80&w=800&auto=format&fit=crop"]'
                        ShortDescription   = "A 6-week daily joint mobility course with Maya Lin designed to eliminate knee, hip, and shoulder restrictions."
                        FullDescription    = "<p>A 6-week daily joint mobility course with Maya Lin designed to eliminate knee, hip, and shoulder restrictions. Designed for discerning fitness enthusiasts, coaches, and commercial gym facilities demanding heavy-duty build quality, bio-mechanical precision, and long-term durability. Thoroughly tested under maximal loading conditions to meet international sports safety standards.</p>"
                        Features           = "Daily 12-minute follow-along mobility video routines`nSelf-assessment joint diagnostic screening tests`nTargeted CARs (Controlled Articular Rotations) drills`nDownloadable travel and office mobility PDF cheatsheets"
                        SpecificationsJson = '{"Category":"Cardio Equipment","Product Type":"Equipment","Warranty":"2 Years Commercial Warranty","Material / Source":"Heavy-Gauge Structural Steel & Alloy","Suitability":"Home Gyms, Commercial Training Facilities & Competitive Athletes"}'
                        CoachTip           = "Recommended by our Head Performance Coach Marcus Vance: Incorporate this into your weekly training split to optimize training density and maintain joint safety."
                        RelatedProducts    = "23, 28, 36, 45"
                    }
                }
            )
        },

        # ------------------------------------------------------------------------
        # PRODUCT 21 : 100-grass-fed-whey-protein-isolate-2kg [FIT-COA-1021]
        # ------------------------------------------------------------------------
        @{
            PageName        = "100-grass-fed-whey-protein-isolate-2kg"
            DisplayName     = "100% Grass-Fed Whey Protein Isolate (2kg)"
            Components      = @(
                @{
                    Name               = "ProductDetailView"
                    DatasourceTemplate = "ProductItem"
                    DatasourceFolder   = "Products"
                    DatasourceItemName = "100-grass-fed-whey-protein-isolate-2kg"
                    Fields             = @{
                        ProductId          = "21"
                        Sku                = "FIT-COA-1021"
                        Slug               = "100-grass-fed-whey-protein-isolate-2kg"
                        Title              = "100% Grass-Fed Whey Protein Isolate (2kg)"
                        Price              = "36000"
                        PriceDisplay       = "LKR 36,000"
                        OldPriceDisplay    = "LKR 42,500"
                        Category           = "Coaching & Programs"
                        ProductType        = "Coaching"
                        Rating             = "5"
                        ReviewsCount       = "108"
                        Stock              = "In Stock"
                        Badge              = "Sale"
                        Image              = "https://images.unsplash.com/photo-1579722820308-d74e571900a9?q=80&w=800&auto=format&fit=crop"
                        GalleryJson        = '["https://images.unsplash.com/photo-1579722820308-d74e571900a9?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1540497077202-7c8a3999166f?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1517838277536-f5f99be501cd?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1534438327276-14e5300c3a48?q=80&w=800&auto=format&fit=crop"]'
                        ShortDescription   = "Micro-filtered pure grass-fed whey isolate delivering 27g protein, 6.2g BCAAs, and zero sugar per scoop."
                        FullDescription    = "<p>Micro-filtered pure grass-fed whey isolate delivering 27g protein, 6.2g BCAAs, and zero sugar per scoop. Designed for discerning fitness enthusiasts, coaches, and commercial gym facilities demanding heavy-duty build quality, bio-mechanical precision, and long-term durability. Thoroughly tested under maximal loading conditions to meet international sports safety standards.</p>"
                        Features           = "27g protein per 30g scoop with 90% purity`nCold-filtered cross-flow microfiltration preserves immunoglobulins`nZero artificial colors, gums, or chemical fillers`nInformed-Sport certified drug-tested batch validation"
                        SpecificationsJson = '{"Category":"Coaching & Programs","Product Type":"Coaching","Warranty":"100% Satisfaction Guarantee","Material / Source":"Heavy-Gauge Structural Steel & Alloy","Suitability":"Home Gyms, Commercial Training Facilities & Competitive Athletes"}'
                        CoachTip           = "Recommended by our Head Performance Coach Marcus Vance: Incorporate this into your weekly training split to optimize training density and maintain joint safety."
                        RelatedProducts    = "24, 29, 37, 46"
                    }
                }
            )
        },

        # ------------------------------------------------------------------------
        # PRODUCT 22 : pure-micronized-creatine-monohydrate-500g [FIT-NUT-1022]
        # ------------------------------------------------------------------------
        @{
            PageName        = "pure-micronized-creatine-monohydrate-500g"
            DisplayName     = "Pure Micronized Creatine Monohydrate (500g)"
            Components      = @(
                @{
                    Name               = "ProductDetailView"
                    DatasourceTemplate = "ProductItem"
                    DatasourceFolder   = "Products"
                    DatasourceItemName = "pure-micronized-creatine-monohydrate-500g"
                    Fields             = @{
                        ProductId          = "22"
                        Sku                = "FIT-NUT-1022"
                        Slug               = "pure-micronized-creatine-monohydrate-500g"
                        Title              = "Pure Micronized Creatine Monohydrate (500g)"
                        Price              = "10500"
                        PriceDisplay       = "LKR 10,500"
                        OldPriceDisplay    = "LKR 12,500"
                        Category           = "Nutrition & Supplements"
                        ProductType        = "Supplements"
                        Rating             = "4.5"
                        ReviewsCount       = "121"
                        Stock              = "In Stock"
                        Badge              = "Hot"
                        Image              = "https://images.unsplash.com/photo-1546069901-ba9599a7e63c?q=80&w=800&auto=format&fit=crop"
                        GalleryJson        = '["https://images.unsplash.com/photo-1546069901-ba9599a7e63c?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1540497077202-7c8a3999166f?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1517838277536-f5f99be501cd?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1534438327276-14e5300c3a48?q=80&w=800&auto=format&fit=crop"]'
                        ShortDescription   = "200-mesh ultra-fine pure creatine monohydrate for 100% instant solubility and zero stomach upset."
                        FullDescription    = "<p>200-mesh ultra-fine pure creatine monohydrate for 100% instant solubility and zero stomach upset. Designed for discerning fitness enthusiasts, coaches, and commercial gym facilities demanding heavy-duty build quality, bio-mechanical precision, and long-term durability. Thoroughly tested under maximal loading conditions to meet international sports safety standards.</p>"
                        Features           = "100 servings of 5g pure pharmaceutical-grade creatine`n200-mesh particle size dissolves effortlessly without grittiness`nUnflavored: blends seamlessly into any shake or water`nSupports cellular ATP resynthesis and power output"
                        SpecificationsJson = '{"Category":"Nutrition & Supplements","Product Type":"Supplements","Warranty":"2 Years Commercial Warranty","Material / Source":"Pharmaceutical Grade Ingredients","Suitability":"Home Gyms, Commercial Training Facilities & Competitive Athletes"}'
                        CoachTip           = "Recommended by our Head Performance Coach Marcus Vance: Incorporate this into your weekly training split to optimize training density and maintain joint safety."
                        RelatedProducts    = "25, 30, 38, 47"
                    }
                }
            )
        },

        # ------------------------------------------------------------------------
        # PRODUCT 23 : high-potency-electrolyte-hydration-tub-60-servings [FIT-REC-1023]
        # ------------------------------------------------------------------------
        @{
            PageName        = "high-potency-electrolyte-hydration-tub-60-servings"
            DisplayName     = "High-Potency Electrolyte Hydration Tub (60 Servings)"
            Components      = @(
                @{
                    Name               = "ProductDetailView"
                    DatasourceTemplate = "ProductItem"
                    DatasourceFolder   = "Products"
                    DatasourceItemName = "high-potency-electrolyte-hydration-tub-60-servings"
                    Fields             = @{
                        ProductId          = "23"
                        Sku                = "FIT-REC-1023"
                        Slug               = "high-potency-electrolyte-hydration-tub-60-servings"
                        Title              = "High-Potency Electrolyte Hydration Tub (60 Servings)"
                        Price              = "12000"
                        PriceDisplay       = "LKR 12,000"
                        OldPriceDisplay    = "LKR 14,000"
                        Category           = "Recovery & Mobility"
                        ProductType        = "Recovery"
                        Rating             = "4.6"
                        ReviewsCount       = "134"
                        Stock              = "In Stock"
                        Badge              = ""
                        Image              = "https://images.unsplash.com/photo-1559839734-2b71ea197ec2?q=80&w=800&auto=format&fit=crop"
                        GalleryJson        = '["https://images.unsplash.com/photo-1559839734-2b71ea197ec2?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1540497077202-7c8a3999166f?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1517838277536-f5f99be501cd?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1534438327276-14e5300c3a48?q=80&w=800&auto=format&fit=crop"]'
                        ShortDescription   = "Clinical ratio of sodium (1000mg), potassium (200mg), and magnesium malate (60mg) with zero sugar."
                        FullDescription    = "<p>Clinical ratio of sodium (1000mg), potassium (200mg), and magnesium malate (60mg) with zero sugar. Designed for discerning fitness enthusiasts, coaches, and commercial gym facilities demanding heavy-duty build quality, bio-mechanical precision, and long-term durability. Thoroughly tested under maximal loading conditions to meet international sports safety standards.</p>"
                        Features           = "1,000mg natural sodium from Himalayan pink salt`n200mg potassium citrate and 60mg magnesium malate`nSweetened with organic stevia leaf extract and real lime juice`nPrevents exercise cramps, dehydration headaches, and brain fog"
                        SpecificationsJson = '{"Category":"Recovery & Mobility","Product Type":"Recovery","Warranty":"2 Years Commercial Warranty","Material / Source":"Heavy-Gauge Structural Steel & Alloy","Suitability":"Home Gyms, Commercial Training Facilities & Competitive Athletes"}'
                        CoachTip           = "Recommended by our Head Performance Coach Marcus Vance: Incorporate this into your weekly training split to optimize training density and maintain joint safety."
                        RelatedProducts    = "26, 31, 39, 48"
                    }
                }
            )
        },

        # ------------------------------------------------------------------------
        # PRODUCT 24 : ultra-pure-molecularly-distilled-omega-3-120-softgels [FIT-APP-1024]
        # ------------------------------------------------------------------------
        @{
            PageName        = "ultra-pure-molecularly-distilled-omega-3-120-softgels"
            DisplayName     = "Ultra-Pure Molecularly Distilled Omega-3 (120 Softgels)"
            Components      = @(
                @{
                    Name               = "ProductDetailView"
                    DatasourceTemplate = "ProductItem"
                    DatasourceFolder   = "Products"
                    DatasourceItemName = "ultra-pure-molecularly-distilled-omega-3-120-softgels"
                    Fields             = @{
                        ProductId          = "24"
                        Sku                = "FIT-APP-1024"
                        Slug               = "ultra-pure-molecularly-distilled-omega-3-120-softgels"
                        Title              = "Ultra-Pure Molecularly Distilled Omega-3 (120 Softgels)"
                        Price              = "8000"
                        PriceDisplay       = "LKR 8,000"
                        OldPriceDisplay    = "LKR 9,500"
                        Category           = "Apparel & Gear"
                        ProductType        = "Gear"
                        Rating             = "4.7"
                        ReviewsCount       = "147"
                        Stock              = "In Stock"
                        Badge              = ""
                        Image              = "https://images.unsplash.com/photo-1519708227418-c8fd9a32b7a2?q=80&w=800&auto=format&fit=crop"
                        GalleryJson        = '["https://images.unsplash.com/photo-1519708227418-c8fd9a32b7a2?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1540497077202-7c8a3999166f?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1517838277536-f5f99be501cd?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1534438327276-14e5300c3a48?q=80&w=800&auto=format&fit=crop"]'
                        ShortDescription   = "Triglyceride-form wild fish oil providing 1,200mg EPA and 800mg DHA per daily serving."
                        FullDescription    = "<p>Triglyceride-form wild fish oil providing 1,200mg EPA and 800mg DHA per daily serving. Designed for discerning fitness enthusiasts, coaches, and commercial gym facilities demanding heavy-duty build quality, bio-mechanical precision, and long-term durability. Thoroughly tested under maximal loading conditions to meet international sports safety standards.</p>"
                        Features           = "1,200mg EPA and 800mg DHA in high-potency triglyceride form`nMolecularly distilled to eliminate heavy metals and PCBs`nEnteric-coated to prevent fishy aftertaste or burps`nThird-party tested by IFOS (5-star rating)"
                        SpecificationsJson = '{"Category":"Apparel & Gear","Product Type":"Gear","Warranty":"2 Years Commercial Warranty","Material / Source":"Heavy-Gauge Structural Steel & Alloy","Suitability":"Home Gyms, Commercial Training Facilities & Competitive Athletes"}'
                        CoachTip           = "Recommended by our Head Performance Coach Marcus Vance: Incorporate this into your weekly training split to optimize training density and maintain joint safety."
                        RelatedProducts    = "27, 32, 40, 49"
                    }
                }
            )
        },

        # ------------------------------------------------------------------------
        # PRODUCT 25 : pro-percussive-massage-gun-30-speeds [FIT-STR-1025]
        # ------------------------------------------------------------------------
        @{
            PageName        = "pro-percussive-massage-gun-30-speeds"
            DisplayName     = "Pro Percussive Massage Gun (30 Speeds)"
            Components      = @(
                @{
                    Name               = "ProductDetailView"
                    DatasourceTemplate = "ProductItem"
                    DatasourceFolder   = "Products"
                    DatasourceItemName = "pro-percussive-massage-gun-30-speeds"
                    Fields             = @{
                        ProductId          = "25"
                        Sku                = "FIT-STR-1025"
                        Slug               = "pro-percussive-massage-gun-30-speeds"
                        Title              = "Pro Percussive Massage Gun (30 Speeds)"
                        Price              = "80000"
                        PriceDisplay       = "LKR 80,000"
                        OldPriceDisplay    = "LKR 94,500"
                        Category           = "Strength Equipment"
                        ProductType        = "Equipment"
                        Rating             = "4.8"
                        ReviewsCount       = "160"
                        Stock              = "In Stock"
                        Badge              = "Best Seller"
                        Image              = "https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=800&auto=format&fit=crop"
                        GalleryJson        = '["https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1540497077202-7c8a3999166f?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1517838277536-f5f99be501cd?q=80&w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1534438327276-14e5300c3a48?q=80&w=800&auto=format&fit=crop"]'
                        ShortDescription   = "Brushless motor massage gun with 14mm stroke amplitude, 45 lbs stall force, and 6 interchangeable heads."
                        FullDescription    = "<p>Brushless motor massage gun with 14mm stroke amplitude, 45 lbs stall force, and 6 interchangeable heads. Designed for discerning fitness enthusiasts, coaches, and commercial gym facilities demanding heavy-duty build quality, bio-mechanical precision, and long-term durability. Thoroughly tested under maximal loading conditions to meet international sports safety standards.</p>"
                        Features           = "14mm deep tissue stroke amplitude`nBrushless quiet-glide motor (under 45dB)`n6 interchangeable massage attachment heads`n6-hour rechargeable lithium-ion battery life"
                        SpecificationsJson = '{"Category":"Strength Equipment","Product Type":"Equipment","Warranty":"2 Years Commercial Warranty","Material / Source":"Heavy-Gauge Structural Steel & Alloy","Suitability":"Home Gyms, Commercial Training Facilities & Competitive Athletes"}'
                        CoachTip           = "Recommended by our Head Performance Coach Marcus Vance: Incorporate this into your weekly training split to optimize training density and maintain joint safety."
                        RelatedProducts    = "28, 33, 41, 50"
                    }
                }
            )
        }

)

# ============================================================================
# 4. EXECUTION PIPELINE
# ============================================================================
try {
    Write-Host "============================================================" -ForegroundColor Cyan
    Write-Host "[INFO] Starting Sitecore Product Detail Pages Provisioning" -ForegroundColor Cyan
    Write-Host "============================================================" -ForegroundColor Cyan

    if (-not (Test-Path -Path $HomePath)) {
        throw "Home page not found at '$HomePath'. Please verify Sitecore Content Tree path."
    }
    if (-not (Test-Path -Path $DataPath)) {
        New-Item -Path $SitePath -Name "Data" -ItemType $CommonFolderId | Out-Null
    }

    $homeItem   = Get-Item -Path $HomePath
    $device     = Get-LayoutDevice -Default
    $homeLayout = Get-Layout -Item $homeItem -Device $device -ErrorAction SilentlyContinue

    # Resolve Page template ID (SXA Headless Page template with fallback to Home template)
    $pageTemplateId = Get-TemplateIdByPath -Path $HeadlessPageTpl -FallbackId $homeItem.TemplateID.ToString()

    # 4a. Ensure Template & Rendering Infrastructure for Products
    Write-Host ""
    Write-Host "--- Ensuring Product Templates & Renderings ---" -ForegroundColor White
    Ensure-TemplateFolder -ParentPath $ProjectRootPath -FolderName $TenantName | Out-Null
    Ensure-TemplateFolder -ParentPath $TenantRootPath -FolderName "DatasourceItems" | Out-Null

    $productItemTpl = Ensure-SitecoreTemplate -ParentPath $DatasourceTplPath -TemplateName "ProductItem" `
        -Icon "Office/32x32/shopping_cart.png"
    $productItemTplPath = $productItemTpl.Paths.FullPath

    # Product Classification
    Add-SitecoreField -TemplatePath "master:$productItemTplPath" -SectionName "Product Classification" -FieldName "ProductId" `
        -FieldType "Single-Line Text" -AIPromptHint "Unique numerical product ID" -SortOrder 10
    Add-SitecoreField -TemplatePath "master:$productItemTplPath" -SectionName "Product Classification" -FieldName "Sku" `
        -FieldType "Single-Line Text" -AIPromptHint "Unique stock keeping unit code" -SortOrder 20
    Add-SitecoreField -TemplatePath "master:$productItemTplPath" -SectionName "Product Classification" -FieldName "Slug" `
        -FieldType "Single-Line Text" -AIPromptHint "SEO URL-friendly slug formatted in lowercase with hyphens" -SortOrder 30
    Add-SitecoreField -TemplatePath "master:$productItemTplPath" -SectionName "Product Classification" -FieldName "Category" `
        -FieldType "Single-Line Text" -AIPromptHint "Product primary category" -SortOrder 40
    Add-SitecoreField -TemplatePath "master:$productItemTplPath" -SectionName "Product Classification" -FieldName "ProductType" `
        -FieldType "Single-Line Text" -AIPromptHint "Equipment, Coaching, Supplements, Recovery, or Gear" -SortOrder 50
    Add-SitecoreField -TemplatePath "master:$productItemTplPath" -SectionName "Product Classification" -FieldName "Stock" `
        -FieldType "Single-Line Text" -AIPromptHint "In Stock, Low Stock, or Pre-Order" -SortOrder 60 -DefaultValue "In Stock"
    Add-SitecoreField -TemplatePath "master:$productItemTplPath" -SectionName "Product Classification" -FieldName "Badge" `
        -FieldType "Single-Line Text" -AIPromptHint "Sale, New, Hot, or Best Seller" -SortOrder 70

    # Pricing & Metrics
    Add-SitecoreField -TemplatePath "master:$productItemTplPath" -SectionName "Pricing & Metrics" -FieldName "Price" `
        -FieldType "Single-Line Text" -AIPromptHint "Numerical base price" -SortOrder 10
    Add-SitecoreField -TemplatePath "master:$productItemTplPath" -SectionName "Pricing & Metrics" -FieldName "PriceDisplay" `
        -FieldType "Single-Line Text" -AIPromptHint "Formatted price display (e.g. LKR 37,000)" -SortOrder 20
    Add-SitecoreField -TemplatePath "master:$productItemTplPath" -SectionName "Pricing & Metrics" -FieldName "OldPriceDisplay" `
        -FieldType "Single-Line Text" -AIPromptHint "Original price before discount" -SortOrder 30
    Add-SitecoreField -TemplatePath "master:$productItemTplPath" -SectionName "Pricing & Metrics" -FieldName "Rating" `
        -FieldType "Single-Line Text" -AIPromptHint "Average customer rating score (1.0 - 5.0)" -SortOrder 40 -DefaultValue "4.8"
    Add-SitecoreField -TemplatePath "master:$productItemTplPath" -SectionName "Pricing & Metrics" -FieldName "ReviewsCount" `
        -FieldType "Single-Line Text" -AIPromptHint "Total verified customer reviews count" -SortOrder 50 -DefaultValue "12"

    # Product Media
    Add-SitecoreField -TemplatePath "master:$productItemTplPath" -SectionName "Product Media" -FieldName "Image" `
        -FieldType "Single-Line Text" -AIPromptHint "Primary product photo URL" -SortOrder 10
    Add-SitecoreField -TemplatePath "master:$productItemTplPath" -SectionName "Product Media" -FieldName "GalleryJson" `
        -FieldType "Multi-Line Text" -AIPromptHint "JSON array of secondary gallery photo URLs" -SortOrder 20

    # Descriptions & Coaching
    Add-SitecoreField -TemplatePath "master:$productItemTplPath" -SectionName "Descriptions & Coaching" -FieldName "Title" `
        -FieldType "Single-Line Text" -AIPromptHint "Official product title" -SortOrder 10
    Add-SitecoreField -TemplatePath "master:$productItemTplPath" -SectionName "Descriptions & Coaching" -FieldName "ShortDescription" `
        -FieldType "Multi-Line Text" -AIPromptHint "Concise summary for search cards and overview" -SortOrder 20
    Add-SitecoreField -TemplatePath "master:$productItemTplPath" -SectionName "Descriptions & Coaching" -FieldName "FullDescription" `
        -FieldType "Rich Text" -AIPromptHint "Comprehensive product description" -SortOrder 30
    Add-SitecoreField -TemplatePath "master:$productItemTplPath" -SectionName "Descriptions & Coaching" -FieldName "Features" `
        -FieldType "Multi-Line Text" -AIPromptHint "Bullet points of key product features (one per line)" -SortOrder 40
    Add-SitecoreField -TemplatePath "master:$productItemTplPath" -SectionName "Descriptions & Coaching" -FieldName "SpecificationsJson" `
        -FieldType "Multi-Line Text" -AIPromptHint "Key-value JSON dictionary of product technical specifications" -SortOrder 50
    Add-SitecoreField -TemplatePath "master:$productItemTplPath" -SectionName "Descriptions & Coaching" -FieldName "CoachTip" `
        -FieldType "Multi-Line Text" -AIPromptHint "Expert advice from certified coaches on how to utilize this product" -SortOrder 60

    # Relationships
    Add-SitecoreField -TemplatePath "master:$productItemTplPath" -SectionName "Relationships" -FieldName "RelatedProducts" `
        -FieldType "Single-Line Text" -AIPromptHint "Comma-separated IDs or slugs of related products" -SortOrder 10

    # Ensure ProductDetailView JSON Rendering
    Ensure-TemplateFolder -ParentPath $RenderingsRootPath -FolderName $TenantName | Out-Null
    $productDetailRendering = Ensure-JsonRendering -ParentPath $RenderingsPath -RenderingName "ProductDetailView" -Fields @{
        "componentName"       = "ProductDetailView"
        "Placeholder"         = $MainPlaceholder
        "Datasource Location" = "query:./ancestor-or-self::*[@@templatename='Site']/Data/Products"
        "Datasource Template" = $productItemTplPath
    }
    Register-AvailableRendering -PresentationFolder $AvailableRenderingsPath -RenderingId $productDetailRendering.ID.ToString()

    # 4b. Ensure parent Products container exists under Home
    $productsFolderItem = Ensure-Item -ParentPath $HomePath -Name "Products" -TemplateId $pageTemplateId
    if ($homeLayout -and -not (Get-Layout -Item $productsFolderItem -Device $device -ErrorAction SilentlyContinue)) {
        Set-Layout -Item $productsFolderItem -Device $device -Layout $homeLayout
        Write-Host "[+] Assigned Headless Layout to parent Products item." -ForegroundColor Green
    }

    # Ensure Data/Products container
    $productsDataFolder = Ensure-Item -ParentPath $DataPath -Name "Products" -TemplateId $CommonFolderId

    Write-Host "[i] Target Parent Path : $ProductsPath" -ForegroundColor Cyan
    Write-Host "[i] Page Template ID   : $pageTemplateId" -ForegroundColor Cyan
    Write-Host "[i] Total Products     : $($PagesToCreate.Count)" -ForegroundColor Cyan

    # Optional: Check for shared Header / Footer datasources for complete page layout
    $navbarDsItem = Get-Item -Path "$DataPath/Navbar/Global Navbar" -ErrorAction SilentlyContinue
    $footerDsItem = Get-Item -Path "$DataPath/Footer/Global Footer" -ErrorAction SilentlyContinue
    $navbarPath   = "$RenderingsPath/Navbar"
    $footerPath   = "$RenderingsPath/Footer"

    # Process all page definitions under $ProductsPath
    $count = 0
    foreach ($pageDef in $PagesToCreate) {
        $count++
        $pageName = $pageDef.PageName
        $pagePath = "$ProductsPath/$pageName"

        Write-Host ""
        Write-Host "------------------------------------------------------------" -ForegroundColor Yellow
        Write-Host "[*] [$count/$($PagesToCreate.Count)] Provisioning Product Detail Page: $pageName" -ForegroundColor Yellow
        Write-Host "    Target Path: $pagePath" -ForegroundColor Yellow
        Write-Host "------------------------------------------------------------" -ForegroundColor Yellow

        # 4c. Ensure page item exists directly under Content Tree Home/Products
        $pageItem = Ensure-Item -ParentPath $ProductsPath -Name $pageName -TemplateId $pageTemplateId

        # Assign Headless Layout from Home if missing
        if ($homeLayout -and -not (Get-Layout -Item $pageItem -Device $device -ErrorAction SilentlyContinue)) {
            Set-Layout -Item $pageItem -Device $device -Layout $homeLayout
            Write-Host "     [+] Assigned Headless Layout to: $pageName" -ForegroundColor Green
        }

        # Set page Display Name and Title fields if available
        $pageItem.Editing.BeginEdit() | Out-Null
        $pageItem["__Display Name"] = $pageDef.DisplayName
        if ($null -ne $pageItem.Fields["Title"]) {
            $pageItem["Title"] = $pageDef.DisplayName
        }
        if ($null -ne $pageItem.Fields["NavigationTitle"]) {
            $pageItem["NavigationTitle"] = $pageDef.DisplayName
        }
        $pageItem.Editing.EndEdit() | Out-Null

        # 4d. Provision components & datasources
        foreach ($comp in $pageDef.Components) {
            Write-Host "     -> Component: $($comp.Name)" -ForegroundColor White

            if ($comp.ContainsKey("DatasourceTemplate")) {
                $compTplId = Get-TemplateIdByPath "$DatasourceTplPath/$($comp.DatasourceTemplate)"
            }
            else {
                $compTplId = Get-TemplateIdByPath "$OrganismsPath/$($comp.Name)"
            }

            if ($comp.ContainsKey("DatasourceFolder")) {
                $folder = Ensure-Item -ParentPath $DataPath -Name $comp.DatasourceFolder -TemplateId $CommonFolderId
            }
            else {
                $folder = Ensure-Item -ParentPath $DataPath -Name $comp.Name -TemplateId $CommonFolderId
            }

            if ($comp.ContainsKey("DatasourceItemName")) {
                $dsItemName = $comp.DatasourceItemName
            }
            else {
                $dsItemName = "$($comp.DatasourcePrefix) $($comp.Name)"
            }

            $dsItem = Ensure-Item -ParentPath "master:$($folder.Paths.FullPath)" -Name $dsItemName -TemplateId $compTplId

            $dsFields = $comp.Fields.Clone()
            Set-ItemFields -Item $dsItem -Fields $dsFields

            # 4e. Rendering assignment on Page Final Layout (headless-main)
            $renderingPath = "$RenderingsPath/$($comp.Name)"
            if (-not (Test-Path -Path $renderingPath)) {
                throw "Rendering not found: $renderingPath."
            }
            $datasourceId = $dsItem.ID.ToString()

            Assign-OrUpdateRendering -TargetItem $pageItem `
                -RenderingPath $renderingPath `
                -DatasourceId $datasourceId `
                -Placeholder $MainPlaceholder `
                -Device $device
        }

        # 4f. Optional: Bind global Navbar and Footer if they exist on the site
        if ($navbarDsItem -and (Test-Path -Path $navbarPath)) {
            Assign-OrUpdateRendering -TargetItem $pageItem `
                -RenderingPath $navbarPath `
                -DatasourceId $navbarDsItem.ID.ToString() `
                -Placeholder $HeaderPlaceholder `
                -Device $device
        }
        if ($footerDsItem -and (Test-Path -Path $footerPath)) {
            Assign-OrUpdateRendering -TargetItem $pageItem `
                -RenderingPath $footerPath `
                -DatasourceId $footerDsItem.ID.ToString() `
                -Placeholder $FooterPlaceholder `
                -Device $device
        }

        Write-Host "     [OK] Product Detail Page '$pageName' successfully configured." -ForegroundColor Green
    }

    Write-Host ""
    Write-Host "============================================================" -ForegroundColor Green
    Write-Host "[SUCCESS] All $($PagesToCreate.Count) Sitecore product detail pages provisioned under Products!" -ForegroundColor Green
    Write-Host "  Parent Route Path : $ProductsPath (/Home/Products)" -ForegroundColor Green
    Write-Host "  Datasource Path   : $DataPath/Products" -ForegroundColor Green
    Write-Host "  Total Pages       : $($PagesToCreate.Count)" -ForegroundColor Green
    Write-Host "============================================================" -ForegroundColor Green
}
catch {
    Write-Host "[!] Error provisioning product detail pages: $($_.Exception.Message)" -ForegroundColor Red
    throw
}
