class AnalyticsPolicy < Struct.new(:user, :analytics)
  def index?
    user.can_view_analytics?
  end
end
