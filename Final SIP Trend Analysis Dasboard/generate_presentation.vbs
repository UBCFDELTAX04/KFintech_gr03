' ============================================================================
' Aegis Zero-Admin Mutual Fund Platform - PowerPoint Presentation Generator
' ============================================================================
' This script runs natively on Windows to create a professional 16:9 widescreen
' slide deck representing the problem, solution, tech stack, and workflows.
' ============================================================================

Option Explicit

' Define Constants
Const PpLayoutBlank = 12
Const msoTextOrientationHorizontal = 1
Const msoShapeRoundedRectangle = 5
Const msoShapeRectangle = 1
Const ppAlignCenter = 2
Const ppAlignLeft = 1
Const ppAlignRight = 3
Const msoAnchorMiddle = 3

' Show startup message
MsgBox "Aegis Presentation Generator is starting. PowerPoint will open in the background to build the slide deck. Please wait...", 64, "Aegis Platform"

On Error Resume Next

' Instantiate PowerPoint
Dim objPPT
Set objPPT = CreateObject("PowerPoint.Application")
If Err.Number <> 0 Then
    MsgBox "Failed to open PowerPoint. Please ensure Microsoft PowerPoint is installed on this system.", 16, "Error"
    WScript.Quit
End If
On Error GoTo 0

' Make PowerPoint visible
objPPT.Visible = True

' Create new Presentation
Dim objPres
Set objPres = objPPT.Presentations.Add

' Set Widescreen (16:9) Dimensions: 960 width x 540 height
objPres.PageSetup.SlideWidth = 960
objPres.PageSetup.SlideHeight = 540

' Color Palette variables
Dim colorBg, colorCard, colorTextPri, colorTextSec, colorBlue, colorGreen, colorGold, colorBorder
colorBg = RGB(15, 23, 42)       ' Slate-900 (Deep dark slate background)
colorCard = RGB(30, 41, 59)     ' Slate-800 (Card background)
colorTextPri = RGB(248, 250, 252) ' Slate-50 (Primary white-ish text)
colorTextSec = RGB(148, 163, 184) ' Slate-400 (Secondary gray text)
colorBlue = RGB(59, 130, 246)    ' Blue-500 (Primary blue accent)
colorGreen = RGB(16, 185, 129)   ' Emerald-500 (Auto-approve success accent)
colorGold = RGB(245, 158, 11)    ' Amber-500 (Alert accent)
colorBorder = RGB(71, 85, 105)   ' Slate-600 (Card border)

' Helpers
Sub StyleSlideBackground(objSlide)
    objSlide.FollowMasterBackground = False
    objSlide.Background.Fill.Solid
    objSlide.Background.Fill.ForeColor.RGB = colorBg
End Sub

Function CreateHeader(objSlide, titleText)
    ' Title text box
    Dim objTitleBox
    Set objTitleBox = objSlide.Shapes.AddTextbox(msoTextOrientationHorizontal, 50, 20, 860, 50)
    objTitleBox.TextFrame.TextRange.Text = UCase(titleText)
    objTitleBox.TextFrame.TextRange.Font.Name = "Segoe UI"
    objTitleBox.TextFrame.TextRange.Font.Size = 24
    objTitleBox.TextFrame.TextRange.Font.Bold = True
    objTitleBox.TextFrame.TextRange.Font.Color.RGB = colorTextPri
    
    ' Decorative thin accent line below header
    Dim objLine
    Set objLine = objSlide.Shapes.AddShape(msoShapeRectangle, 50, 72, 860, 2)
    objLine.Fill.Solid
    objLine.Fill.ForeColor.RGB = colorBlue
    objLine.Line.Visible = False
End Function

Function AddCardBackground(objSlide, left, top, width, height)
    Dim objCard
    Set objCard = objSlide.Shapes.AddShape(msoShapeRoundedRectangle, left, top, width, height)
    objCard.Fill.Solid
    objCard.Fill.ForeColor.RGB = colorCard
    objCard.Line.ForeColor.RGB = colorBorder
    objCard.Line.Weight = 1
    Set AddCardBackground = objCard
End Function

Sub AddCardText(objSlide, textVal, left, top, width, height, fontSize, isBold, colorRGB, alignment)
    Dim objBox
    Set objBox = objSlide.Shapes.AddTextbox(msoTextOrientationHorizontal, left, top, width, height)
    objBox.TextFrame.TextRange.Text = textVal
    objBox.TextFrame.TextRange.Font.Name = "Segoe UI"
    objBox.TextFrame.TextRange.Font.Size = fontSize
    objBox.TextFrame.TextRange.Font.Bold = isBold
    objBox.TextFrame.TextRange.Font.Color.RGB = colorRGB
    objBox.TextFrame.TextRange.ParagraphFormat.Alignment = alignment
End Sub

' ============================================================================
' SLIDE 1: Title Slide (Dark slate background with central metadata card)
' ============================================================================
Dim slide1
Set slide1 = objPres.Slides.Add(1, PpLayoutBlank)
Call StyleSlideBackground(slide1)

' Main Title card decoration
Dim cardTitle
Set cardTitle = slide1.Shapes.AddShape(msoShapeRoundedRectangle, 80, 100, 800, 340)
cardTitle.Fill.Solid
cardTitle.Fill.ForeColor.RGB = colorCard
cardTitle.Line.ForeColor.RGB = colorBlue
cardTitle.Line.Weight = 2.5

Call AddCardText(slide1, "📊 AEGIS MUTUAL FUND ANALYTICS PLATFORM", 100, 140, 760, 60, 32, True, colorTextPri, ppAlignCenter)
Call AddCardText(slide1, "FinTrend Analysis & Real-Time Executive Reporting", 100, 210, 760, 40, 18, False, colorTextSec, ppAlignCenter)

' Decorative line inside title slide
Dim lineTitle
Set lineTitle = slide1.Shapes.AddShape(msoShapeRectangle, 380, 260, 200, 2)
lineTitle.Fill.Solid
lineTitle.Fill.ForeColor.RGB = colorBlue
lineTitle.Line.Visible = False

Call AddCardText(slide1, "Asset Management Company (AMC) Operational Overview", 100, 290, 760, 30, 14, True, colorBlue, ppAlignCenter)
Call AddCardText(slide1, "Live Transaction Auditing • Churn Heuristics • Conversational AI (FiNAI)", 100, 320, 760, 30, 12, False, colorTextSec, ppAlignCenter)
Call AddCardText(slide1, "Generated natively on Windows using PowerPoint COM automation VBScript", 100, 380, 760, 30, 10, False, colorTextSec, ppAlignCenter)

' ============================================================================
' SLIDE 2: Problem Statement & Challenges
' ============================================================================
Dim slide2
Set slide2 = objPres.Slides.Add(2, PpLayoutBlank)
Call StyleSlideBackground(slide2)
Call CreateHeader(slide2, "The Core Challenges Facing Modern AMCs")

' Left Card: Technical & Operational Issues
Call AddCardBackground(slide2, 50, 100, 410, 380)
Call AddCardText(slide2, "🔴 OPERATIONAL & TECH BOTTLENECK", 70, 120, 370, 30, 16, True, colorGold, ppAlignLeft)

Dim txtOpsIssues
txtOpsIssues = "• Latency in Analytics" & vbCrLf & _
               "  Portfolio managers lack real-time visibility into active AUM fluctuations and net flows." & vbCrLf & vbCrLf & _
               "• Rigid Alert Overrides" & vbCrLf & _
               "  Compliance officers lack structured case managers to log notes and override false alerts." & vbCrLf & vbCrLf & _
               "• Tool Fragmentation" & vbCrLf & _
               "  Fund managers use disjointed, offline utilities for notes, indexing, and stress testing."
Call AddCardText(slide2, txtOpsIssues, 70, 160, 370, 300, 13, False, colorTextPri, ppAlignLeft)

' Right Card: Compliance & Business Risk
Call AddCardBackground(slide2, 500, 100, 410, 380)
Call AddCardText(slide2, "🔴 COMPLIANCE & BUSINESS RISK", 520, 120, 370, 30, 16, True, colorGold, ppAlignLeft)

Dim txtBusIssues
txtBusIssues = "• Delayed AML Exceptions" & vbCrLf & _
               "  Anti-Money Laundering (AML) audit reviews occur post-settlement, risking compliance alerts." & vbCrLf & vbCrLf & _
               "• Unpredicted Client Churn" & vbCrLf & _
               "  No alerts when HNWIs are preparing to redeem portfolios or pause their active SIPs." & vbCrLf & vbCrLf & _
               "• Ineffective Retention Cycles" & vbCrLf & _
               "  Missed client outreach windows to offer fee-waiver incentives before capital is withdrawn."
Call AddCardText(slide2, txtBusIssues, 520, 160, 370, 300, 13, False, colorTextPri, ppAlignLeft)

' ============================================================================
' SLIDE 3: Proposed Solution
' ============================================================================
Dim slide3
Set slide3 = objPres.Slides.Add(3, PpLayoutBlank)
Call StyleSlideBackground(slide3)
Call CreateHeader(slide3, "The Aegis Platform Solution")

' Card 1: Real-Time Stream
Call AddCardBackground(slide3, 50, 110, 266, 360)
Call AddCardText(slide3, "⚡ REAL-TIME ANALYTICS", 65, 130, 236, 30, 14, True, colorBlue, ppAlignCenter)
Dim txtSol1
txtSol1 = "WebSocket-powered live transaction pipelines feed the Executive Dashboard instantly." & vbCrLf & vbCrLf & _
          "Monitors active AUM, net inflows, and net redemptions immediately as trades are booked."
Call AddCardText(slide3, txtSol1, 65, 180, 236, 260, 12, False, colorTextPri, ppAlignLeft)

' Card 2: Real-Time Compliance
Call AddCardBackground(slide3, 346, 110, 266, 360)
Call AddCardText(slide3, "🛡️ DYNAMIC COMPLIANCE", 361, 130, 236, 30, 14, True, colorGreen, ppAlignCenter)
Dim txtSol2
txtSol2 = "Real-time AML rules engine scans transactions for velocity and value limit warnings." & vbCrLf & vbCrLf & _
          "Provides compliance officers with structured case logging tools and automated overrides."
Call AddCardText(slide3, txtSol2, 361, 180, 236, 260, 12, False, colorTextPri, ppAlignLeft)

' Card 3: Churn & FiNAI
Call AddCardBackground(slide3, 642, 110, 266, 360)
Call AddCardText(slide3, "🤖 PREDICTIVE COGNITION", 657, 130, 236, 30, 14, True, colorGold, ppAlignCenter)
Dim txtSol3
txtSol3 = "Random Forest ensemble classifier flags portfolios with high churn probability." & vbCrLf & vbCrLf & _
          "FiNAI conversational advisor assists fund managers with stress testing and asset allocations."
Call AddCardText(slide3, txtSol3, 657, 180, 236, 260, 12, False, colorTextPri, ppAlignLeft)

' ============================================================================
' SLIDE 4: Seeded Mutual Funds (Interactive Table)
' ============================================================================
Dim slide4
Set slide4 = objPres.Slides.Add(4, PpLayoutBlank)
Call StyleSlideBackground(slide4)
Call CreateHeader(slide4, "Seeded Mutual Funds Portfolio")

Dim tblShape, tbl
Set tblShape = slide4.Shapes.AddTable(11, 5, 80, 100, 800, 380)
Set tbl = tblShape.Table

' Align widths
tbl.Columns(1).Width = 70
tbl.Columns(2).Width = 310
tbl.Columns(3).Width = 110
tbl.Columns(4).Width = 150
tbl.Columns(5).Width = 160

' Define data array (10 rows, 5 elements each)
Dim fundsData(9, 4)
fundsData(0, 0) = "500120" : fundsData(0, 1) = "GrowTech Large Cap Bluechip Fund" : fundsData(0, 2) = "EQUITY" : fundsData(0, 3) = "HIGH" : fundsData(0, 4) = "4,820.50 Cr"
fundsData(1, 0) = "500121" : fundsData(1, 1) = "Apex Mid Cap Opportunities Fund" : fundsData(1, 2) = "EQUITY" : fundsData(1, 3) = "VERY HIGH" : fundsData(1, 4) = "3,150.20 Cr"
fundsData(2, 0) = "500122" : fundsData(2, 1) = "Vanguard Small Cap Momentum Fund" : fundsData(2, 2) = "EQUITY" : fundsData(2, 3) = "VERY HIGH" : fundsData(2, 4) = "1,840.10 Cr"
fundsData(3, 0) = "500123" : fundsData(3, 1) = "Alpha Flexi Cap Multi-Asset Fund" : fundsData(3, 2) = "EQUITY" : fundsData(3, 3) = "HIGH" : fundsData(3, 4) = "5,120.40 Cr"
fundsData(4, 0) = "500124" : fundsData(4, 1) = "TaxSaver ELSS Tax Shield Fund" : fundsData(4, 2) = "ELSS" : fundsData(4, 3) = "HIGH" : fundsData(4, 4) = "1,420.80 Cr"
fundsData(5, 0) = "500125" : fundsData(5, 1) = "Vanguard Hybrid Balanced Allocation Fund" : fundsData(5, 2) = "HYBRID" : fundsData(5, 3) = "MODERATE" : fundsData(5, 4) = "3,120.40 Cr"
fundsData(6, 0) = "500126" : fundsData(6, 1) = "Apex Dynamic Debt Reserve Fund" : fundsData(6, 2) = "DEBT" : fundsData(6, 3) = "LOW" : fundsData(6, 4) = "2,150.80 Cr"
fundsData(7, 0) = "500127" : fundsData(7, 1) = "Sovereign Liquid Cash Reserve Fund" : fundsData(7, 2) = "LIQUID" : fundsData(7, 3) = "LOW" : fundsData(7, 4) = "6,420.10 Cr"
fundsData(8, 0) = "500128" : fundsData(8, 1) = "GrowTech Nifty 50 Index Passive Fund" : fundsData(8, 2) = "INDEX" : fundsData(8, 3) = "HIGH" : fundsData(8, 4) = "2,740.30 Cr"
fundsData(9, 0) = "500129" : fundsData(9, 1) = "GreenEnergy Sectoral ESG Fund" : fundsData(9, 2) = "SECTORAL" : fundsData(9, 3) = "VERY HIGH" : fundsData(9, 4) = "1,240.20 Cr"

Sub FormatCell(cellObj, bgRGB, textVal, isHeader)
    cellObj.Shape.Fill.Solid
    cellObj.Shape.Fill.ForeColor.RGB = bgRGB
    cellObj.MarginLeft = 6
    cellObj.MarginRight = 6
    cellObj.MarginTop = 4
    cellObj.MarginBottom = 4
    
    Dim tRange
    Set tRange = cellObj.Shape.TextFrame.TextRange
    tRange.Text = textVal
    tRange.Font.Name = "Segoe UI"
    tRange.Font.Size = 9.5
    If isHeader Then
        tRange.Font.Bold = True
        tRange.Font.Color.RGB = colorTextPri
        tRange.Font.Size = 10
    Else
        tRange.Font.Bold = False
        tRange.Font.Color.RGB = colorTextPri
    End If
End Sub

' Render Headers
Call FormatCell(tbl.Cell(1, 1), colorBlue, "CODE", True)
Call FormatCell(tbl.Cell(1, 2), colorBlue, "MUTUAL FUND SCHEME NAME", True)
Call FormatCell(tbl.Cell(1, 3), colorBlue, "CATEGORY", True)
Call FormatCell(tbl.Cell(1, 4), colorBlue, "RISK LEVEL", True)
Call FormatCell(tbl.Cell(1, 5), colorBlue, "AUM (CRORES)", True)

' Render Data Rows
Dim r, c
For r = 2 To 11
    For c = 1 To 5
        Call FormatCell(tbl.Cell(r, c), colorCard, fundsData(r - 2, c - 1), False)
    Next
Next

' ============================================================================
' SLIDE 5: System Architecture & Tech Stack
' ============================================================================
Dim slide5
Set slide5 = objPres.Slides.Add(5, PpLayoutBlank)
Call StyleSlideBackground(slide5)
Call CreateHeader(slide5, "System Architecture & Tech Stack")

' Left Column: System Architecture Layers
Call AddCardBackground(slide5, 50, 100, 410, 380)
Call AddCardText(slide5, "🛡️ DECOUPLED THREE-TIER WEB APP", 70, 120, 370, 30, 16, True, colorBlue, ppAlignLeft)

Dim txtArch
txtArch = "• Client / Presentation Layer" & vbCrLf & _
          "  React.js (v18) and Vite for rendering views." & vbCrLf & _
          "  Chart.js displays visual charts and indicators." & vbCrLf & vbCrLf & _
          "• App Server & WebSocket Link" & vbCrLf & _
          "  Node.js + Express API server with WebSocket endpoint." & vbCrLf & _
          "  Pushes live transactional updates without polling." & vbCrLf & vbCrLf & _
          "• Database Gateway Wrapper" & vbCrLf & _
          "  Gateway router prioritizing Supabase PostgreSQL 16." & vbCrLf & _
          "  Falls back to a zero-admin local SQLite 3 DB if offline."
Call AddCardText(slide5, txtArch, 70, 160, 370, 300, 12.5, False, colorTextPri, ppAlignLeft)

' Right Column: AWS Deployment Infrastructure
Call AddCardBackground(slide5, 500, 100, 410, 380)
Call AddCardText(slide5, "☁️ CLOUD DEPLOYMENT (AWS SAM)", 520, 120, 370, 30, 16, True, colorGreen, ppAlignLeft)

Dim txtAws
txtAws = "• Static Client Hosting" & vbCrLf & _
         "  Frontend assets hosted on Amazon S3 and distributed via Amazon CloudFront CDN." & vbCrLf & vbCrLf & _
         "• Fargate Server Compute" & vbCrLf & _
         "  Backend Docker containers run serverlessly on Amazon ECS." & vbCrLf & _
         "  Mapped behind an ALB to handle WebSocket links." & vbCrLf & vbCrLf & _
         "• Isolated Database Tier" & vbCrLf & _
         "  Amazon RDS PostgreSQL instance locked in private subnets." & vbCrLf & _
         "  Access restricted to active Fargate tasks."
Call AddCardText(slide5, txtAws, 520, 160, 370, 300, 12.5, False, colorTextPri, ppAlignLeft)

' ============================================================================
' SLIDE 6: Operational Workflow & Pipeline
' ============================================================================
Dim slide6
Set slide6 = objPres.Slides.Add(6, PpLayoutBlank)
Call StyleSlideBackground(slide6)
Call CreateHeader(slide6, "Platform Operational Lifecycle")

' Draw 4 step cards representing pipeline stages
' Card 1: Onboard
Call AddCardBackground(slide6, 50, 130, 200, 320)
Call AddCardText(slide6, "01. ONBOARD", 60, 150, 180, 30, 14, True, colorBlue, ppAlignCenter)
Dim txtStep1
txtStep1 = "Investor registers profile." & vbCrLf & vbCrLf & _
           "Creates folios, configures base settings, and sets up asset goals."
Call AddCardText(slide6, txtStep1, 60, 200, 180, 230, 12, False, colorTextPri, ppAlignLeft)

' Card 2: Verify
Call AddCardBackground(slide6, 270, 130, 200, 320)
Call AddCardText(slide6, "02. VERIFY", 280, 150, 180, 30, 14, True, colorGreen, ppAlignCenter)
Dim txtStep2
txtStep2 = "System scans investor profile." & vbCrLf & vbCrLf & _
           "Establishes operational limits and activates real-time compliance rules."
Call AddCardText(slide6, txtStep2, 280, 200, 180, 230, 12, False, colorTextPri, ppAlignLeft)

' Card 3: Trade
Call AddCardBackground(slide6, 490, 130, 200, 320)
Call AddCardText(slide6, "03. TRADE", 500, 150, 180, 30, 14, True, colorGold, ppAlignCenter)
Dim txtStep3
txtStep3 = "Trades (Lumpsum, SIP, Switches) are scanned by compliance rules." & vbCrLf & vbCrLf & _
           "Flagged exceptions trigger real-time alerts." & vbCrLf & vbCrLf & _
           "Settled transactions broadcast via WebSockets."
Call AddCardText(slide6, txtStep3, 500, 200, 180, 230, 12, False, colorTextPri, ppAlignLeft)

' Card 4: Analyze
Call AddCardBackground(slide6, 710, 130, 200, 320)
Call AddCardText(slide6, "04. RETEND", 720, 150, 180, 30, 14, True, colorTextSec, ppAlignCenter)
Dim txtStep4
txtStep4 = "Random Forest model evaluates investor churn risk." & vbCrLf & vbCrLf & _
           "Managers identify high-risk folios and trigger email outreach with fee waivers."
Call AddCardText(slide6, txtStep4, 720, 200, 180, 230, 12, False, colorTextPri, ppAlignLeft)

' ============================================================================
' SLIDE 7: Core Features & Functionalities
' ============================================================================
Dim slide7
Set slide7 = objPres.Slides.Add(7, PpLayoutBlank)
Call StyleSlideBackground(slide7)
Call CreateHeader(slide7, "Key Features & Functionalities")

' Quadrant 1: Executive Dashboard
Call AddCardBackground(slide7, 50, 100, 410, 170)
Call AddCardText(slide7, "📊 Live Executive & AUM Dashboards", 70, 115, 370, 25, 14, True, colorBlue, ppAlignLeft)
Call AddCardText(slide7, "Real-time key statistics tracking (AUM, net flows, registrations, redemptions), India-wide geographical asset concentration maps, and interactive market index tickers.", 70, 145, 370, 110, 11.5, False, colorTextPri, ppAlignLeft)

' Quadrant 2: AML Compliance
Call AddCardBackground(slide7, 500, 100, 410, 170)
Call AddCardText(slide7, "🛡️ AML Auditing & Rule Overrides", 520, 115, 370, 25, 14, True, colorGreen, ppAlignLeft)
Call AddCardText(slide7, "Rules engine for transaction monitoring (blocking transactions over ₹30 Cr). Case management interface to assign, log notes, and manually override rules.", 520, 145, 370, 110, 11.5, False, colorTextPri, ppAlignLeft)

' Quadrant 3: Churn Prediction
Call AddCardBackground(slide7, 50, 290, 410, 170)
Call AddCardText(slide7, "🤖 Machine Learning Churn Pipeline", 70, 305, 370, 25, 14, True, colorGold, ppAlignLeft)
Call AddCardText(slide7, "Random Forest ML classifier evaluates activity recency, redemption rates, and SIP status. Proactive campaigns trigger fee-waiver emails to high-risk folios.", 70, 335, 370, 110, 11.5, False, colorTextPri, ppAlignLeft)

' Quadrant 4: FiNAI & Benchmarking
Call AddCardBackground(slide7, 500, 290, 410, 170)
Call AddCardText(slide7, "💬 Conversational Advisor & Indices", 520, 305, 370, 25, 14, True, colorTextSec, ppAlignLeft)
Call AddCardText(slide7, "FiNAI helper responds to queries about AUM, evaluates asset allocations, and stress-tests downturn drawdowns. Compare portfolio returns vs. NIFTY 50 TRI.", 520, 335, 370, 110, 11.5, False, colorTextPri, ppAlignLeft)

' ============================================================================
' SLIDE 8: Summary, Challenges & Future Scope
' ============================================================================
Dim slide8
Set slide8 = objPres.Slides.Add(8, PpLayoutBlank)
Call StyleSlideBackground(slide8)
Call CreateHeader(slide8, "Summary & Future Roadmap")

' Col 1: Platform Uniqueness
Call AddCardBackground(slide8, 50, 110, 266, 360)
Call AddCardText(slide8, "⭐ PLATFORM UNIQUENESS", 65, 130, 236, 30, 13.5, True, colorBlue, ppAlignCenter)
Dim txtRoad1
txtRoad1 = "• Resilient Dual Database Gateway (PG & SQLite Fallback)" & vbCrLf & vbCrLf & _
           "• Decoupled modular rules execution engine" & vbCrLf & vbCrLf & _
           "• Conversational stress-testing assistant (FiNAI)" & vbCrLf & vbCrLf & _
           "• Active audit trail locked by PostgreSQL triggers"
Call AddCardText(slide8, txtRoad1, 65, 185, 236, 260, 11, False, colorTextPri, ppAlignLeft)

' Col 2: Key Challenges
Call AddCardBackground(slide8, 346, 110, 266, 360)
Call AddCardText(slide8, "⚠️ TECHNICAL CHALLENGES", 361, 130, 236, 30, 13.5, True, colorGold, ppAlignCenter)
Dim txtRoad2
txtRoad2 = "• WebSocket Throttling" & vbCrLf & _
           "  Batched state updates prevent rendering bottlenecks during bulk trading spikes." & vbCrLf & vbCrLf & _
           "• Audit Ledger Security" & vbCrLf & _
           "  Integrated DML violation exception handlers to block modifications to the audit logs table."
Call AddCardText(slide8, txtRoad2, 361, 185, 236, 260, 11, False, colorTextPri, ppAlignLeft)

' Col 3: Future Roadmap
Call AddCardBackground(slide8, 642, 110, 266, 360)
Call AddCardText(slide8, "🚀 FUTURE ROADMAP", 657, 130, 236, 30, 13.5, True, colorGreen, ppAlignCenter)
Dim txtRoad3
txtRoad3 = "• Time-Series Models" & vbCrLf & _
           "  Replace static inputs with LSTM recurrent networks for transaction sequence projections." & vbCrLf & vbCrLf & _
           "• Live Market Feeds" & vbCrLf & _
           "  Integrate NSE/BSE APIs to fetch live NAV values." & vbCrLf & vbCrLf & _
           "• Unified Payments" & vbCrLf & _
           "  Add e-Mandate interfaces for automated payments."
Call AddCardText(slide8, txtRoad3, 657, 185, 236, 260, 11, False, colorTextPri, ppAlignLeft)

' Save presentation to workspace folder
Dim filePath
filePath = "d:\Final SIP Trend Analysis Dasboard\Aegis_Project_Presentation.pptx"
On Error Resume Next
objPres.SaveAs filePath
If Err.Number <> 0 Then
    filePath = CreateObject("WScript.Shell").SpecialFolders("Desktop") & "\Aegis_Project_Presentation.pptx"
    objPres.SaveAs filePath
End If
On Error GoTo 0

' Show success notification
MsgBox "Presentation successfully generated and saved!" & vbCrLf & vbCrLf & "Location: " & filePath, 64, "Success"
