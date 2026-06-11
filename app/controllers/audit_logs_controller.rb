class AuditLogsController < ApplicationController
  def index
    authorize AuditLog
    @pagy, @audit_logs = pagy(policy_scope(AuditLog), limit: 20)
  end
end
