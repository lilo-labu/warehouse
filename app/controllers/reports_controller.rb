class ReportsController < ApplicationController
  include Auditable

  REPORT_TYPES = {
    "stocks" => "остатки",
    "movements" => "операции",
    "inventory_checks" => "инвентаризации"
  }.freeze

  def index
    authorize :report, :index?, policy_class: ReportPolicy
    @report_types = REPORT_TYPES
  end

  def export
    authorize :report, :export?, policy_class: ReportPolicy

    type = params[:type]
    unless REPORT_TYPES.key?(type)
      redirect_to reports_path, alert: "Неизвестный тип отчёта."
      return
    end

    warehouse_ids = current_user.accessible_warehouse_ids
    csv_data = case type
               when "stocks" then ReportExporter.stock_levels(warehouse_ids)
               when "movements" then ReportExporter.stock_movements(warehouse_ids)
               when "inventory_checks" then ReportExporter.inventory_checks(warehouse_ids)
               end

    log_audit("report.exported", metadata: { type: type, warehouse_ids: warehouse_ids })

    send_data csv_data,
              filename: "warehouse-#{type}-#{Date.current}.csv",
              type: "text/csv; charset=utf-8",
              disposition: "attachment"
  end
end
