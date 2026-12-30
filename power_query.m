// =============================================================
// Power Query (M): load and shape fact_applications
// Replace FolderPath with the folder where you saved /data
// =============================================================
let
    FolderPath = "C:\Enrollment-Funnel\data\",
    Source = Csv.Document(
        File.Contents(FolderPath & "fact_applications.csv"),
        [Delimiter = ",", Encoding = 65001, QuoteStyle = QuoteStyle.Csv]
    ),
    Promoted = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),
    Typed = Table.TransformColumnTypes(Promoted, {
        {"application_id", type text}, {"lead_date", type date},
        {"program_id", type text}, {"market_id", type text},
        {"lead_source", type text}, {"stage_reached", type text},
        {"applied_date", type date}, {"offer_date", type date},
        {"enrolled_date", type date}, {"days_to_offer", Int64.Type}
    }),
    // Stage number lets DAX count everyone who reached a stage or beyond
    AddStageNumber = Table.AddColumn(Typed, "stage_number", each
        if [stage_reached] = "Lead" then 1
        else if [stage_reached] = "Applied" then 2
        else if [stage_reached] = "Offer" then 3
        else if [stage_reached] = "Deposit Paid" then 4
        else 5, Int64.Type),
    AddLeadMonth = Table.AddColumn(AddStageNumber, "lead_month",
        each Date.StartOfMonth([lead_date]), type date),
    // Data quality check: an offer can never come before the application
    ValidRows = Table.SelectRows(AddLeadMonth, each
        [offer_date] = null or [applied_date] = null or [offer_date] >= [applied_date])
in
    ValidRows

// -------------------------------------------------------------
// dim_date (create as a separate blank query)
// -------------------------------------------------------------
// let
//     StartDate = #date(2025, 1, 1),
//     EndDate   = #date(2025, 12, 31),
//     Dates = List.Dates(StartDate, Duration.Days(EndDate - StartDate) + 1, #duration(1,0,0,0)),
//     ToTable = Table.FromList(Dates, Splitter.SplitByNothing(), {"Date"}),
//     Typed = Table.TransformColumnTypes(ToTable, {{"Date", type date}}),
//     AddMonth = Table.AddColumn(Typed, "Month", each Date.ToText([Date], "MMM yyyy"), type text),
//     AddMonthNo = Table.AddColumn(AddMonth, "MonthNo", each Date.Month([Date]), Int64.Type)
// in
//     AddMonthNo
