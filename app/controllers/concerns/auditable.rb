module Auditable
  extend ActiveSupport::Concern

  private

  def log_audit(action, auditable: nil, metadata: {})
    AuditLogger.log(
      user: current_user,
      action: action,
      auditable: auditable,
      metadata: metadata,
      request: request
    )
  end
end
