class AuditLogger
  def self.log(user:, action:, auditable: nil, metadata: {}, request: nil)
    AuditLog.create!(
      user: user,
      action: action,
      auditable: auditable,
      metadata: metadata,
      ip_address: request&.remote_ip
    )
  end
end
