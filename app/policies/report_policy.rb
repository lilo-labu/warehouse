class ReportPolicy < Struct.new(:user, :report)
  def index?
    user.can_view_analytics?
  end

  def export?
    user.can_view_analytics?
  end
end
